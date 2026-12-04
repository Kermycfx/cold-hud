statusDirty = false
local Config = HudConfig or Config
local PREFIX = HudPrefix or ''
local KVP = HudKvp or 'cold-hud:settings'
local CALLBACK = HudCallback or 'cold-hud:profile'
local EVENT = HudEvent or 'cold-hud'
local STATE = HudStateKey or 'coldHud'
local isActive = HudActive or function() return not GlobalState.coldcoreHudOn end
local exportFn = HudExport or function(name, fn) exports(name, fn) end

local settings = {}
local hiddenBy = {}
local nuiVisible = nil
local spawned = false
local lastJob = nil
local focused = false
local votesHidden = false
local lastRegion = nil

local function send(action, data) SendNUIMessage({ action = PREFIX .. action, data = data }) end

local function loadSettings()
    settings = {}
    for k, v in pairs(Config.Defaults) do settings[k] = v end
    local ok, data = pcall(json.decode, GetResourceKvpString(KVP) or '')
    if ok and type(data) == 'table' then
        for k, v in pairs(data) do if Config.Defaults[k] ~= nil then settings[k] = v end end
    end
    if Config.LockAccent then settings.accent = Config.Defaults.accent end
end

local function pushSettings()
    send('settings', { settings = settings, colours = Config.LockAccent and {} or Config.AccentColours })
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
RegisterNetEvent('coldcore-hud:UpdateGangTagClient', function(tag) if isActive() then send('tags', { gang = tag }) end end)
RegisterNetEvent('coldcore-hud:UpdateDeptCallsignClient', function(job, callsign) if isActive() then setJob(job, callsign) end end)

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
        profile.discord = Config.Discord
        send('profile', profile)
    end
end

local function minimapAnchor()
    local safe = GetSafeZoneSize()
    local ratio = GetAspectRatio(false)
    local rx, ry = GetActiveScreenResolution()
    local xs, ys = 1.0 / rx, 1.0 / ry
    local width = xs * (rx / (4 * ratio))
    local height = ys * (ry / 5.674)
    local pad = math.abs(safe - 1.0) * 10 / 20
    local left = xs * (rx * pad)
    local bottom = 1.0 - ys * (ry * pad)
    if ratio > 2.0 then
        left = left + width * 0.845
        width = width * 0.76
    elseif ratio > 1.8 then
        left = left + width * 0.2225
        width = width * 0.995
    end
    return { left = left, bottom = bottom, width = width, height = height }
end

local function setFocus(state)
    focused = state
    SetNuiFocus(state, state)
end

local function open(name)
    if not isActive() then return end
    send('open', name)
    setFocus(true)
end

RegisterNUICallback(PREFIX .. 'close', function(_, cb) setFocus(false); cb(true) end)

RegisterNUICallback(PREFIX .. 'saveSettings', function(data, cb)
    if type(data) == 'table' then
        for k in pairs(Config.Defaults) do
            if data[k] ~= nil then settings[k] = data[k] end
        end
        if Config.LockAccent then settings.accent = Config.Defaults.accent end
        SetResourceKvp(KVP, json.encode(settings))
        pushSettings()
    end
    cb(true)
end)

RegisterNUICallback(PREFIX .. 'castVote', function(data, cb)
    TriggerServerEvent(EVENT .. ':castVote', tonumber(data.option))
    cb(true)
end)

RegisterNUICallback(PREFIX .. 'admin', function(data, cb)
    TriggerServerEvent(EVENT .. ':admin', data)
    cb(true)
end)

local commandsReady = false
local function registerCommands()
    if commandsReady then return end
    commandsReady = true
    RegisterCommand(Config.ToggleCommand, function()
        if isActive() then hiddenBy.manual = not hiddenBy.manual or nil end
    end, false)
    RegisterCommand(Config.SettingsCommand, function() open('settings') end, false)
    RegisterCommand(Config.AdminCommand, function()
        if not isActive() then return end
        if lib.callback.await(EVENT .. ':isAdmin', false) then open('admin')
        else lib.notify({ description = 'You can\'t use this', type = 'error' }) end
    end, false)
    RegisterCommand(Config.VoteCommand, function() open('vote') end, false)
    RegisterCommand(Config.ToggleVotesCommand, function()
        votesHidden = not votesHidden
        send('votesHidden', votesHidden)
    end, false)
    TriggerEvent('chat:addSuggestion', '/' .. Config.ToggleCommand, 'Show or hide the HUD')
    TriggerEvent('chat:addSuggestion', '/' .. Config.SettingsCommand, 'HUD settings')
    TriggerEvent('chat:addSuggestion', '/' .. Config.AdminCommand, 'Peacetime, priorities and area of play')
    TriggerEvent('chat:addSuggestion', '/' .. Config.VoteCommand, 'Vote on the area of play')
    TriggerEvent('chat:addSuggestion', '/' .. Config.ToggleVotesCommand, 'Show or hide live vote results')
end

local function start()
    if spawned then return end
    spawned = true
    send('anchor', minimapAnchor())
    send('profile', { id = GetPlayerServerId(PlayerId()), name = GetPlayerName(PlayerId()), serverName = Config.ServerName, logo = Config.Logo, discord = Config.Discord })
    CreateThread(refreshProfile)
    refreshFrameworkJob()
    if lastJob then send('job', lastJob) end
end

local DIRECTIONS = { 'N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW' }
local function direction(heading)
    return DIRECTIONS[math.floor(((360.0 - heading) + 22.5) % 360 / 45) + 1]
end

local function pct(value, max) return math.max(0, math.min(100, math.floor(value / max * 100 + 0.5))) end

local function regionAt(coords)
    local zone = GetNameOfZone(coords.x, coords.y, coords.z)
    if zone == 'ARMYB' and Config.ExtraPriorities then return 'Fort Zancudo' end
    return coords.y > (Config.CountyLine or 1000.0) and Config.Regions[1] or Config.Regions[2]
end

local function postal()
    if HudPostal then
        local code = HudPostal()
        if code then return code end
    end
    for _, res in ipairs({ 'nearest-postal', 'npostal', 'postals' }) do
        if GetResourceState(res) == 'started' then
            local ok, code = pcall(function() return exports[res]:getPostal() end)
            if ok and code then return type(code) == 'table' and (code.code or code[1]) or code end
        end
    end
end

local function minutesText(ends, now)
    local left = math.max(0, math.ceil(((ends or 0) - now) / 60))
    return left .. (left == 1 and ' Minute' or ' Minutes')
end

local function priorityText(p, now)
    if not p or p.status == 'available' then return 'Available' end
    if p.status == 'active' then return 'In Progress' end
    if p.status == 'cooldown' then return 'On Cooldown: ' .. (p.ends and minutesText(p.ends, now) or '') end
    if p.status == 'hold' then return 'On Hold' .. (p.ends and (': ' .. minutesText(p.ends, now)) or '') end
    return 'Available'
end

local function worldData()
    local s = GlobalState[STATE]
    if type(s) ~= 'table' then return nil end
    local now = GetCloudTimeAsInt()
    local zones = {}
    for _, name in ipairs(s.zones or {}) do
        zones[#zones + 1] = { name = name, text = priorityText((s.priorities or {})[name], now) }
    end
    local pt, ptList = {}, {}
    for _, region in ipairs(s.regions or {}) do
        local p = (s.peacetime or {})[region]
        if p then
            local txt = (p.ends and p.ends > 0) and (minutesText(p.ends, now) .. ' left') or 'Enabled'
            ptList[region] = txt
            pt[#pt + 1] = region
        end
    end
    local vote
    if s.vote then
        vote = { left = s.vote.ends - now, options = {}, mine = s.vote.voters and s.vote.voters[tostring(GetPlayerServerId(PlayerId()))] }
        for i, label in ipairs(s.vote.options) do vote.options[i] = { label = label, votes = s.vote.counts[i] or 0 } end
    end
    return {
        aop = s.aop,
        aopFor = minutesText(now + (now - (s.aopSince or now)), now),
        peacetime = #pt == 0 and 'Disabled' or (#pt == #(s.regions or {}) and 'Enabled' or table.concat(pt, ', ')),
        peacetimeList = ptList,
        regionList = s.regions,
        priorities = zones,
        vote = vote,
    }
end

local function inPeacetime(region)
    local s = GlobalState[STATE]
    local p = type(s) == 'table' and s.peacetime and s.peacetime[region]
    return p ~= nil and p ~= false
end

CreateThread(function()
    loadSettings()
    while GetIsLoadingScreenActive() or not NetworkIsPlayerActive(PlayerId()) do Wait(500) end
    Wait(1500)
    if isActive() then registerCommands() end
    pushSettings()
    start()
end)

AddEventHandler('playerSpawned', function() start() end)

CreateThread(function()
    local minimap = RequestScaleformMovie('minimap')
    while not HasScaleformMovieLoaded(minimap) do Wait(0) end
    SetRadarBigmapEnabled(true, false)
    Wait(0)
    SetRadarBigmapEnabled(false, false)
    local lastAnchor = 0
    local lastWorld = 0
    while true do
        local show = shouldShow()
        if show ~= nuiVisible then
            nuiVisible = show
            send('visible', show)
            if show then registerCommands(); pushSettings() end
            if not show and focused then setFocus(false) end
        end

        if show then
            local ped = cache.ped
            local pid = cache.playerId
            local maxHealth = GetEntityMaxHealth(ped) - 100
            local coords = GetEntityCoords(ped)
            local streetHash, crossHash = GetStreetNameAtCoord(coords.x, coords.y, coords.z)
            local cross = crossHash ~= 0 and GetStreetNameFromHashKey(crossHash) or nil
            local proximity = LocalPlayer.state.proximity
            local mapHidden = settings.mapVisibility == 'vehicle' and not cache.vehicle

            send('status', {
                health = IsPedFatallyInjured(ped) and 0 or pct(GetEntityHealth(ped) - 100, maxHealth > 0 and maxHealth or 100),
                armour = GetPedArmour(ped),
                talking = NetworkIsPlayerTalking(pid),
                voice = proximity and (Config.VoiceModes[proximity.index] or proximity.mode) or nil,
                street = GetStreetNameFromHashKey(streetHash),
                postal = postal(),
                zone = GetLabelText(GetNameOfZone(coords.x, coords.y, coords.z)),
                heading = direction(GetEntityHeading(ped)),
                deg = (360.0 - GetGameplayCamRot(2).z) % 360,
                cross = cross ~= '' and cross or nil,
                time = ('%02d:%02d'):format(GetClockHours(), GetClockMinutes()),
                mapHidden = mapHidden,
            })
            DisplayRadar(not mapHidden)

            local now = GetGameTimer()
            if now - lastWorld > 1000 then
                lastWorld = now
                local w = worldData()
                if w then send('world', w) end
                local region = regionAt(coords)
                if region ~= lastRegion then
                    if lastRegion ~= nil then
                        local s = GlobalState[STATE]
                        local p = type(s) == 'table' and s.priorities and s.priorities[region]
                        local status, time
                        if p and p.status ~= 'available' then
                            local txt = priorityText(p, GetCloudTimeAsInt())
                            status, time = txt:match('^([^:]+):?%s*(.*)$')
                        end
                        send('area', { region = region, status = status, time = time })
                    end
                    lastRegion = region
                end
            end
            if now - lastAnchor > 5000 then
                lastAnchor = now
                send('anchor', minimapAnchor())
            end
            if HasScaleformMovieLoaded(minimap) then
                BeginScaleformMovieMethod(minimap, 'SETUP_HEALTH_ARMOUR')
                ScaleformMovieMethodAddParamInt(3)
                EndScaleformMovieMethod()
            end
        end
        local t = GetGameTimer() + (show and 250 or 500)
        while GetGameTimer() < t and not statusDirty do Wait(show and 50 or 250) end
        statusDirty = false
    end
end)

AddEventHandler('gameEventTriggered', function(name)
    if name == 'CEventNetworkEntityDamage' then statusDirty = true end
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
            Wait(80)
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
            if Config.PeacetimeBlocksShooting and lastRegion and inPeacetime(lastRegion) and not LocalPlayer.state.peacetimeExempt then
                DisablePlayerFiring(cache.playerId, true)
                DisableControlAction(0, 140, true)
                DisableControlAction(0, 141, true)
                DisableControlAction(0, 142, true)
            end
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
