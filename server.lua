local function coreResource()
    local name = GlobalState.coldcoreResource
    if name and GetResourceState(name) == 'started' then return name end
    for _, n in ipairs({ 'coldcore', 'cold-core' }) do
        if GetResourceState(n) == 'started' then return n end
    end
end

local Config = HudConfig or Config
local CALLBACK = HudCallback or 'cold-hud:profile'
local EVENT = HudEvent or 'cold-hud'
local STATE = HudStateKey or 'coldHud'
local isAdmin = HudIsAdmin or function(src)
    if IsPlayerAceAllowed(src, Config.AdminAce or 'cold-hud.admin') then return true end
    local res = coreResource()
    if res then
        local ok, perms = pcall(function() return exports[res]:discordGetUserPermissions(src) end)
        if ok and type(perms) == 'table' and (perms.IsOwner or perms.IsManagement or perms.IsStaff) then return true end
    end
    return false
end
local serverActive = HudServerActive or function() return not GlobalState.coldcoreHudOn end

local function updateCount() GlobalState.coldPlayers = #GetPlayers() end
AddEventHandler('playerJoining', updateCount)
AddEventHandler('playerDropped', function() SetTimeout(0, updateCount) end)
AddEventHandler('onResourceStart', function(res) if res == GetCurrentResourceName() then updateCount() end end)

local function fromColdApi(src, profile)
    if GetResourceState('cold-api') ~= 'started' then return false end
    local api = exports['cold-api']
    local ok, name = pcall(function() return api:GetDiscordName(src) end)
    if ok and name then profile.discordName = name end
    local ok2, avatar = pcall(function() return api:GetDiscordAvatar(src) end)
    if ok2 and avatar then profile.avatar = avatar end
    local ok3, level = pcall(function() return api:GetStaffLevel(src) end)
    if ok3 and level then profile.staff = level end
    return true
end

local function fromColdcore(src, profile)
    local res = coreResource()
    if not res then return false end
    local core = exports[res]
    local ok, data = pcall(function() return core:discordData(src) end)
    if ok and type(data) == 'table' then
        profile.discordName = data.name
        profile.avatar = data.avatar
    end
    local ok2, perms = pcall(function() return core:discordGetUserPermissions(src) end)
    if ok2 and type(perms) == 'table' then
        profile.staff = perms.IsOwner and 'owner' or perms.IsManagement and 'management' or perms.IsStaff and 'staff' or nil
    end
    return true
end

HudProfileSources = HudProfileSources or { fromColdApi, fromColdcore }

lib.callback.register(CALLBACK, function(src)
    local profile = { id = src, name = GetPlayerName(src), maxPlayers = GetConvarInt('sv_maxclients', 48) }
    for _, source in ipairs(HudProfileSources) do
        if source(src, profile) then break end
    end
    return profile
end)

local state = { aop = Config.DefaultAOP or 'State Wide', aopSince = os.time(), regions = {}, zones = {}, peacetime = {}, priorities = {} }
for _, r in ipairs(Config.Regions) do state.regions[#state.regions + 1] = r end
for _, r in ipairs(Config.Regions) do state.zones[#state.zones + 1] = r end
if Config.ExtraPriorities then
    for _, r in ipairs(Config.ExtraZones or { 'Fort Zancudo', 'Banks' }) do state.zones[#state.zones + 1] = r end
end
for _, z in ipairs(state.zones) do state.priorities[z] = { status = 'available' } end

local function publish()
    if serverActive() then GlobalState[STATE] = state end
end

local function has(list, value)
    for _, v in ipairs(list) do if v == value then return true end end
    return false
end

local function announce(text)
    TriggerClientEvent('ox_lib:notify', -1, { title = 'Server', description = text, type = 'inform', position = 'top', duration = 6000 })
end

local function finishVote()
    local v = state.vote
    if not v then return end
    state.vote = nil
    local best, bestCount = nil, -1
    for i, label in ipairs(v.options) do
        if (v.counts[i] or 0) > bestCount then best, bestCount = label, v.counts[i] or 0 end
    end
    if best and bestCount > 0 then
        state.aop = best
        state.aopSince = os.time()
        announce(('Area of play vote finished: %s'):format(best))
    else
        announce('Area of play vote ended with no votes')
    end
    publish()
end

CreateThread(function()
    publish()
    while true do
        Wait(5000)
        local now, changed = os.time(), false
        for region, p in pairs(state.peacetime) do
            if p.ends and p.ends > 0 and p.ends <= now then state.peacetime[region] = nil; changed = true end
        end
        for _, p in pairs(state.priorities) do
            if p.ends and p.ends <= now and (p.status == 'cooldown' or p.status == 'hold') then
                p.status, p.ends = 'available', nil
                changed = true
            end
        end
        if state.vote and state.vote.ends <= now then finishVote() elseif changed then publish() end
    end
end)

lib.callback.register(EVENT .. ':isAdmin', function(src) return isAdmin(src) end)

RegisterNetEvent(EVENT .. ':admin', function(data)
    local src = source
    if not serverActive() or not isAdmin(src) or type(data) ~= 'table' then return end
    local who = GetPlayerName(src) or 'Staff'
    if data.type == 'aop' and type(data.aop) == 'string' and data.aop ~= '' then
        state.aop = data.aop:sub(1, 40)
        state.aopSince = os.time()
        announce(('Area of play is now %s'):format(state.aop))
    elseif data.type == 'peacetime' and has(state.regions, data.region) then
        if data.enabled then
            local minutes = math.max(0, math.min(600, tonumber(data.minutes) or 0))
            state.peacetime[data.region] = { ends = minutes > 0 and os.time() + minutes * 60 or 0 }
            announce(('Peacetime is on in %s%s'):format(data.region, minutes > 0 and (' for ' .. minutes .. ' minutes') or ''))
        else
            state.peacetime[data.region] = nil
            announce(('Peacetime is off in %s'):format(data.region))
        end
    elseif data.type == 'priority' and state.priorities[data.zone] then
        local status = data.status
        if status ~= 'available' and status ~= 'active' and status ~= 'cooldown' and status ~= 'hold' then return end
        local minutes = math.max(0, math.min(600, tonumber(data.minutes) or 0))
        state.priorities[data.zone] = { status = status, ends = minutes > 0 and os.time() + minutes * 60 or nil, by = who }
        if status == 'cooldown' and minutes == 0 then state.priorities[data.zone].ends = os.time() + (Config.DefaultCooldown or 20) * 60 end
    elseif data.type == 'vote' and type(data.options) == 'table' and not state.vote then
        local options = {}
        for i = 1, math.min(#data.options, 6) do
            if type(data.options[i]) == 'string' and data.options[i] ~= '' then options[#options + 1] = data.options[i]:sub(1, 40) end
        end
        if #options < 2 then return end
        local seconds = math.max(15, math.min(600, tonumber(data.seconds) or 120))
        state.vote = { options = options, counts = {}, voters = {}, ends = os.time() + seconds }
        for i = 1, #options do state.vote.counts[i] = 0 end
        announce(('Area of play vote started, use /%s to vote'):format(Config.VoteCommand or 'vote'))
    elseif data.type == 'endVote' then
        finishVote()
        return
    else
        return
    end
    publish()
end)

RegisterNetEvent(EVENT .. ':castVote', function(option)
    local src = source
    local v = state.vote
    option = tonumber(option)
    if not serverActive() or not v or not option or not v.options[option] then return end
    local key = tostring(src)
    local prev = v.voters[key]
    if prev == option then return end
    if prev then v.counts[prev] = math.max(0, (v.counts[prev] or 1) - 1) end
    v.voters[key] = option
    v.counts[option] = (v.counts[option] or 0) + 1
    publish()
end)

exports('GetAOP', function() return state.aop end)
exports('SetAOP', function(aop) state.aop = tostring(aop); state.aopSince = os.time(); publish() end)
exports('GetPriority', function(zone) return state.priorities[zone] end)
exports('SetPriority', function(zone, status, minutes)
    if not state.priorities[zone] then return false end
    state.priorities[zone] = { status = status, ends = minutes and minutes > 0 and os.time() + minutes * 60 or nil }
    publish()
    return true
end)
exports('IsPeacetime', function(region) return state.peacetime[region] ~= nil end)
