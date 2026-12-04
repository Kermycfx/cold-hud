local cfg = Config.Heal or {}
if not cfg.Enabled then return end

RegisterNetEvent('cold-hud:heal', function()
    local ped = PlayerPedId()
    SetEntityHealth(ped, GetEntityMaxHealth(ped))
    ClearPedBloodDamage(ped)
    lib.notify({ description = 'You have been healed', type = 'success', icon = 'heart' })
end)

RegisterNetEvent('cold-hud:armour', function()
    SetPedArmour(PlayerPedId(), 100)
    lib.notify({ description = 'Your armour has been refilled', type = 'success', icon = 'shield' })
end)

CreateThread(function()
    Wait(2000)
    if GetResourceState('coldcore') == 'started' then return end
    TriggerEvent('chat:addSuggestion', '/' .. (cfg.HealCommand or 'heal'), 'Heal yourself (or a player)', { { name = 'id', help = 'Player ID (optional)' } })
    TriggerEvent('chat:addSuggestion', '/' .. (cfg.ArmourCommand or 'armour'), 'Refill your armour (or a player\'s)', { { name = 'id', help = 'Player ID (optional)' } })
end)
