local cfg = Config.Heal or {}
local function coreResource()
    local name = GlobalState.coldcoreResource
    if name and GetResourceState(name) == 'started' then return name end
    for _, n in ipairs({ 'coldcore', 'cold-core' }) do
        if GetResourceState(n) == 'started' then return n end
    end
end
if not cfg.Enabled then return end

local lastUsed = {}

local function allowed(src, ace)
    return src == 0 or not ace or ace == '' or IsPlayerAceAllowed(src, ace)
end

local function notify(src, text, kind)
    if src == 0 then return print(text) end
    TriggerClientEvent('ox_lib:notify', src, { description = text, type = kind or 'inform' })
end

local function register(name, kind)
    RegisterCommand(name, function(src, args)
        if not allowed(src, cfg.Ace) then return notify(src, "You can't use this", 'error') end
        local target = tonumber(args[1]) or src
        if target ~= src and not allowed(src, cfg.OthersAce) then return notify(src, "You can only use this on yourself", 'error') end
        if target == 0 or not GetPlayerName(target) then return notify(src, 'Player not found', 'error') end
        local cooldown = tonumber(cfg.Cooldown) or 0
        if src ~= 0 and cooldown > 0 and not (cfg.BypassAce and cfg.BypassAce ~= '' and IsPlayerAceAllowed(src, cfg.BypassAce)) then
            lastUsed[kind] = lastUsed[kind] or {}
            local last = lastUsed[kind][src]
            local left = last and (last + cooldown - os.time()) or 0
            if left > 0 then
                return notify(src, ('You can use /%s again in %s'):format(name, left >= 60 and (math.ceil(left / 60) .. ' min') or (left .. 's')), 'error')
            end
            lastUsed[kind][src] = os.time()
        end
        TriggerClientEvent('cold-hud:' .. kind, target)
        if target ~= src then notify(src, ('Used /%s on %s'):format(name, GetPlayerName(target)), 'success') end
    end, false)
end

CreateThread(function()
    Wait(1000)
    if coreResource() then return end
    register(cfg.HealCommand or 'heal', 'heal')
    register(cfg.ArmourCommand or 'armour', 'armour')
end)

AddEventHandler('playerDropped', function()
    for _, t in pairs(lastUsed) do t[source] = nil end
end)
