-- Player count and the Discord profile shown in the server card.
-- Profile data comes from cold-api (which reads it through coldcore's Discord bot).

local function api() return GetResourceState('cold-api') == 'started' and exports['cold-api'] or nil end

local function updateCount() GlobalState.coldPlayers = #GetPlayers() end
AddEventHandler('playerJoining', updateCount)
AddEventHandler('playerDropped', function() SetTimeout(0, updateCount) end)
AddEventHandler('onResourceStart', function(res) if res == GetCurrentResourceName() then updateCount() end end)

lib.callback.register('cold-hud:profile', function(src)
    local profile = { id = src, name = GetPlayerName(src), maxPlayers = GetConvarInt('sv_maxclients', 48) }
    local a = api()
    if a then
        local ok, name = pcall(a.GetDiscordName, a, src)
        if ok and name then profile.discordName = name end
        local ok2, avatar = pcall(a.GetDiscordAvatar, a, src)
        if ok2 and avatar then profile.avatar = avatar end
        local ok3, level = pcall(a.GetStaffLevel, a, src)
        if ok3 and level then profile.staff = level end
    end
    return profile
end)
