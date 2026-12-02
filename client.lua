-- cold-hud client. coldcore talks to the HUD through these exports (set
-- coldcore Config.Server.UINameTemp = 'cold-hud'):
--   toggleHUD(state), update_job_data(job, callsign), update_headtags(head, gang), GetAccentColour()

local KVP = 'cold-hud:settings'
local settings = {}
local hiddenBy = {}       -- reasons the HUD is hidden: { manual = true, coldcore = true }
local nuiVisible = nil
local spawned = false

local function send(action, data) SendNUIMessage({ action = action, data = data }) end

-- ---------------------------------------------------------------------------
-- Settings
-- ---------------------------------------------------------------------------
local function loadSettings()
    settings = {}
    for k, v in pairs(Config.Defaults) do settings[k] = v end
    local saved = GetResourceKvpString(KVP)
    local ok, data = pcall(json.decode, saved or '')
    if ok and type(data) == 'table' then
        for k, v in pairs(data) do if Config.Defaults[k] ~= nil then settings[k] = v end end
    end
end

local function pushSettings()
    send('settings', settings)
end

local function saveSettings()
    SetResourceKvp(KVP, json.encode(settings))
    pushSettings()
end

-- ---------------------------------------------------------------------------
-- Visibility
-- ---------------------------------------------------------------------------
local function shouldShow()
    if not spawned or next(hiddenBy) then return false end
    if IsPauseMenuActive() or IsScreenFadedOut() then return false end
    return true
end

local function setHidden(reason, hidden)
    hiddenBy[reason] = hidden or nil
end

-- ---------------------------------------------------------------------------
-- Exports used by coldcore
-- ---------------------------------------------------------------------------
exports('toggleHUD', function(state) setHidden('coldcore', state == false) end)
exports('update_job_data', function(job, callsign) send('job', { job = job, callsign = callsign }) end)
exports('update_headtags', function(head, gang) send('tags', { head = head, gang = gang }) end)
exports('GetAccentColour', function() return settings.accent end)
exports('IsVisible', function() return nuiVisible == true end)

RegisterNetEvent('coldcore-hud:UpdateTagClient', function(tag) send('tags', { head = tag }) end)

-- ---------------------------------------------------------------------------
-- Commands
-- ---------------------------------------------------------------------------
RegisterCommand(Config.ToggleCommand, function()
    setHidden('manual', not hiddenBy.manual)
end, false)

RegisterCommand(Config.SettingsCommand, function()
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

-- ---------------------------------------------------------------------------
-- Profile (Discord name/avatar from cold-api)
-- ---------------------------------------------------------------------------
local function refreshProfile()
    local profile = lib.callback.await('cold-hud:profile', false)
    if profile then
        profile.serverName = Config.ServerName
        profile.logo = Config.Logo
        send('profile', profile)
    end
end

-- ---------------------------------------------------------------------------
-- Update loops
-- ---------------------------------------------------------------------------
local DIRECTIONS = { 'N', 'NE', 'E', 'SE', 'S', 'SW', 'W', 'NW' }
local function direction(heading)
    return DIRECTIONS[math.floor(((360.0 - heading) + 22.5) % 360 / 45) + 1]
end

local function pct(value, max) return math.max(0, math.min(100, math.floor(value / max * 100 + 0.5))) end

CreateThread(function()
    loadSettings()
    pushSettings()
    while true do
        local show = shouldShow()
        if show ~= nuiVisible then
            nuiVisible = show
            send('visible', show)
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
                players = GlobalState.coldPlayers,
            })

            DisplayRadar(cache.vehicle ~= false or settings.minimapOnFoot)
        end
        Wait(show and 250 or 500)
    end
end)

-- Vehicle data updates faster for a smooth speedometer.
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

-- Hide GTA's own HUD pieces that this replaces.
CreateThread(function()
    while true do
        if nuiVisible then
            HideHudComponentThisFrame(6)  -- vehicle name
            HideHudComponentThisFrame(7)  -- area name
            HideHudComponentThisFrame(8)  -- vehicle class
            HideHudComponentThisFrame(9)  -- street name
            Wait(0)
        else
            Wait(250)
        end
    end
end)

-- ---------------------------------------------------------------------------
-- Start
-- ---------------------------------------------------------------------------
local function start()
    spawned = true
    refreshProfile()
end

AddEventHandler('playerSpawned', function() if not spawned then start() end end)

AddEventHandler('onResourceStart', function(res)
    if res ~= GetCurrentResourceName() then return end
    if NetworkIsPlayerActive(PlayerId()) and DoesEntityExist(PlayerPedId()) then
        SetTimeout(1000, start)
    end
end)

-- Profile can change (Discord roles refresh), so re-read it now and then.
CreateThread(function()
    while true do
        Wait(300000)
        if spawned then refreshProfile() end
    end
end)
