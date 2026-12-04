local Config = HudConfig or Config
local PREFIX = HudPrefix or ''
local KVP = HudKvp or 'cold-hud:settings'
local CALLBACK = HudCallback or 'cold-hud:profile'
local isActive = HudActive or function() return true end
local exportFn = HudExport or function(name, fn) exports(name, fn) end

local settings = {}
local hiddenBy = {}
local nuiVisible = nil
local spawned = false
local lastJob = nil

local function send(action, data) SendNUIMessage({ action = PREFIX .. action, data = data }) end

local function loadSettings()
    settings = {}
    for k, v in pairs(Config.Defaults) do settings[k] = v end
    local ok, data = pcall(json.decode, GetResourceKvpString(KVP) or '')
    if ok and type(data) == 'table' then
        for k, v in pairs(data) do if Config.Defaults[k] ~= nil then settings[k] = v end end
    end
end

local function saveSettings()
    SetResourceKvp(KVP, json.encode(settings))
    send('settings', settings)
end

local function shouldShow()
    if not isActive() or not spawned or next(hiddenBy) then return false end
    return not IsPauseMenuActive() and not IsScreenFadedOut()
end

local function setJob(job, callsign)
    lastJob = { job = job, callsign = callsign }
    send('job', lastJob)
end

exportFn('toggleHUD', function(state) hiddenBy.script = state == false or nil end)
exportFn('update_job_data', setJob)
exportFn('update_headtags', function(head, gang) send('tags', { head = head, gang = gang }) end)
exportFn('GetAccentColour', function() return settings.accent end)
exportFn('IsVisible', function() return nuiVisible == true end)

RegisterNetEvent('coldcore-hud:UpdateTagClient', function(tag) if isActive() then send('tags', { head = tag }) end end)

local function frameworkJob()
    if GetResourceState('qb-core') == 'started' then
        local ok, data = pcall(function() return exports['qb-core']:GetCoreObject().Functions.GetPlayerData() end)
        local job = ok and data and data.job
        if job and job.name then return job.label or job.name, job.grade and job.grade.name or nil end
    end
    if GetResourceState('es_extended') == 'started' then
        local ok, data = pcall(function() return exports.es_extended:getSharedObject().GetPlayerData() end)
        local job = ok and data and data.job
        if job and job.name then return job.label or job.name, job.grade_label end
    end
    return nil
end

local function refreshFrameworkJob()
    local job, grade = frameworkJob()
    if job then setJob(job, grade) end
end

RegisterNetEvent('QBCore:Client:OnJobUpdate', function(job)
    if job then setJob(job.label or job.name, job.grade and job.grade.name or nil) end
end)
RegisterNetEvent('esx:setJob', function(job)
    if job then setJob(job.label or job.name, job.grade_label) end
end)
RegisterNetEvent('QBCore:Client:OnPlayerLoaded', refreshFrameworkJob)
RegisterNetEvent('esx:playerLoaded', function() SetTimeout(1000, refreshFrameworkJob) end)

local function refreshProfile()
    local profile = lib.callback.await(CALLBACK, false)
    if profile then
        profile.serverName = Config.ServerName
        profile.logo = Config.Logo
        send('profile', profile)
    end
end

local function start()
    if spawned then return end
    spawned = true
    refreshProfile()
    refreshFrameworkJob()
    if lastJob then send('job', lastJob) end
end

local commandsReady = false
local function registerCommands()
    if commandsReady then return end
    commandsReady = true
    RegisterCommand(Config.ToggleCommand, function()
        if isActive() then hiddenBy.manual = not hiddenBy.manual or nil end
    end, false)

    RegisterCommand(Config.SettingsCommand, function()
        if not isActive() then return end
        local input = lib.inputDialog('HUD Settings', {
            { type = 'color', label = 'Colour', default = settings.accent, format = 'hex' },
            { type = 'select', label = 'Speed unit', default = settings.speedUnit,
              options = { { value = 'mph', label = 'MPH' }, { value = 'kmh', label = 'KM/H' } } },
            { type = 'checkbox', label = 'Server card', checked = settings.showServerCard },
            { type = 'checkbox', label = 'Health, armour & voice', checked = settings.showStatus },
            { type = 'checkbox', label = 'Street & compass', checked = settings.showLocation },
            { type = 'checkbox', label = 'Speedometer', checked = settings.showSpeedo },
            { type = 'checkbox', label = 'Minimap on foot', checked = settings.minimapOnFoot },
        })
        if not input then return end
        settings.accent = input[1] or settings.accent
        settings.speedUnit = input[2] or settings.speedUnit
        settings.showServerCard = input[3] == true
        settings.showStatus = input[4] == true
        settings.showLocation = input[5] == true
        settings.showSpeedo = input[6] == true
        settings.minimapOnFoot = input[7] == true
        saveSettings()
    end, false)

    TriggerEvent('chat:addSuggestion', '/' .. Config.ToggleCommand, 'Show or hide the HUD')
    TriggerEvent('chat:addSuggestion', '/' .. Config.SettingsCommand, 'Change HUD colour, units and layout')
end

local DIRECTIONS = { 'N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW' }
local function direction(heading)
    return DIRECTIONS[math.floor(((360.0 - heading) + 22.5) % 360 / 45) + 1]
end

local function pct(value, max) return math.max(0, math.min(100, math.floor(value / max * 100 + 0.5))) end

CreateThread(function()
    loadSettings()
    while GetIsLoadingScreenActive() or not NetworkIsPlayerActive(PlayerId()) do Wait(500) end
    Wait(1500)
    if isActive() then registerCommands() end
    send('settings', settings)
    start()
end)

AddEventHandler('playerSpawned', function() start() end)

CreateThread(function()
    while true do
        local show = shouldShow()
        if show ~= nuiVisible then
            nuiVisible = show
            send('visible', show)
            if show then registerCommands() end
        end

        if show then
            local ped = cache.ped
            local pid = cache.playerId
            local maxHealth = GetEntityMaxHealth(ped) - 100
            local coords = GetEntityCoords(ped)
            local streetHash, crossHash = GetStreetNameAtCoord(coords.x, coords.y, coords.z)
            local proximity = LocalPlayer.state.proximity
            local underwater = IsPedSwimmingUnderWater(ped)

            send('status', {
                health = IsPedFatallyInjured(ped) and 0 or pct(GetEntityHealth(ped) - 100, maxHealth > 0 and maxHealth or 100),
                armour = GetPedArmour(ped),
                stamina = pct(GetPlayerSprintStaminaRemaining(pid), 100),
                oxygen = underwater and pct(GetPlayerUnderwaterTimeRemaining(pid), 10) or nil,
                talking = NetworkIsPlayerTalking(pid),
                voice = proximity and (Config.VoiceModes[proximity.index] or proximity.mode) or nil,
                street = GetStreetNameFromHashKey(streetHash),
                cross = crossHash ~= 0 and GetStreetNameFromHashKey(crossHash) or nil,
                zone = GetLabelText(GetNameOfZone(coords.x, coords.y, coords.z)),
                heading = direction(GetEntityHeading(ped)),
                time = ('%02d:%02d'):format(GetClockHours(), GetClockMinutes()),
                players = GlobalState.coldPlayers or #GetActivePlayers(),
            })

            DisplayRadar(cache.vehicle ~= false or settings.minimapOnFoot)
        end
        Wait(show and 250 or 500)
    end
end)

CreateThread(function()
    local wasInVehicle = false
    while true do
        local veh = cache.vehicle
        if veh and nuiVisible then
            wasInVehicle = true
            local speed = GetEntitySpeed(veh) * (settings.speedUnit == 'kmh' and 3.6 or 2.236936)
            local _, lights, highbeams = GetVehicleLightsState(veh)
            send('vehicle', {
                speed = math.floor(speed),
                unit = settings.speedUnit,
                rpm = GetIsVehicleEngineRunning(veh) and GetVehicleCurrentRpm(veh) or 0,
                gear = GetVehicleCurrentGear(veh),
                fuel = math.floor(GetVehicleFuelLevel(veh)),
                engine = pct(GetVehicleEngineHealth(veh), 1000),
                lights = highbeams == 1 and 'high' or lights == 1 and 'on' or 'off',
                locked = GetVehicleDoorLockStatus(veh) >= 2,
            })
            Wait(60)
        else
            if wasInVehicle then send('vehicle', false) wasInVehicle = false end
            Wait(300)
        end
    end
end)

CreateThread(function()
    while true do
        if nuiVisible then
            HideHudComponentThisFrame(6)
            HideHudComponentThisFrame(7)
            HideHudComponentThisFrame(8)
            HideHudComponentThisFrame(9)
            Wait(0)
        else
            Wait(250)
        end
    end
end)

CreateThread(function()
    while true do
        Wait(300000)
        if spawned and isActive() then refreshProfile() end
    end
end)
