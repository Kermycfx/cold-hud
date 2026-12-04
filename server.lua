local CALLBACK = HudCallback or 'cold-hud:profile'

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
    if GetResourceState('coldcore') ~= 'started' then return false end
    local core = exports['coldcore']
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
