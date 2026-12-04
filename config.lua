-- cold-hud settings. Inspired by Nex HUD by Nexeum Studios.
Config = {}

-- Shown above the minimap.
Config.ServerName = 'Cold RP'
Config.Logo = 'logo.png'                 -- image path or URL
Config.Discord = 'discord.gg/coldscripts'

-- Defaults for each player. Players change these with /hudsettings (saved on their PC, no database).
Config.Defaults = {
    accent = '#4a90e2',              -- interface colour (also used for coldcore notification icons)
    speedUnit = 'mph',               -- 'mph' or 'kmh'
    playerDetails = true,            -- username and headtags
    detailsLocation = 'bottom-left', -- 'bottom-left' or 'top-right'
    mapVisibility = 'always',        -- 'always' or 'vehicle'
    priorityDetails = true,          -- pin priority zones to the interface
    serverDetails = true,            -- ID / Discord / time bar above the minimap
    areaNotifications = 'all',       -- 'hidden', 'priorities' or 'all'
    showSpeedo = true,
    showCompass = true,          -- compass, street and postal at the top of the screen
}
Config.LockAccent = false                -- true = everyone uses the default accent
Config.AccentColours = { '#d9534f', '#c0392b', '#c87533', '#e8913f', '#e0b422', '#8fd12a', '#22c55e', '#1fcf9a', '#7fa6d6', '#2e86de', '#6d28d9', '#a21caf', '#d61fd6', '#db2777' }

-- Regions for peacetime and priorities. Players north of CountyLine are in the first region.
Config.Regions = { 'Blaine County', 'Los Santos' }
Config.CountyLine = 1000.0
Config.ExtraPriorities = false           -- also add Fort Zancudo and Banks as priority zones
Config.ExtraZones = { 'Fort Zancudo', 'Banks' }
Config.DefaultAOP = 'State Wide'
Config.DefaultCooldown = 20              -- minutes, used when a cooldown is set without minutes
Config.PeacetimeBlocksShooting = true    -- players can't shoot in a region with peacetime on
Config.AdminAce = 'cold-hud.admin'                -- who can use /hudadmin (staff from coldcore can too)

-- Commands
Config.ToggleCommand = 'hud'
Config.SettingsCommand = 'hudsettings'
Config.AdminCommand = 'hudadmin'
Config.VoteCommand = 'vote'
Config.ToggleVotesCommand = 'togglevotes'

-- Labels for pma-voice proximity modes (by index).
Config.VoiceModes = { 'Whisper', 'Normal', 'Shout' }

-- /heal and /armour. Turns itself off if coldcore is running (coldcore has its own).
Config.Heal = {
    Enabled = true,
    Cooldown = 300,                       -- seconds before the same player can use it again (0 = none)
    Ace = '',                             -- ACE needed to use it ('' = everyone, on themselves)
    OthersAce = 'cold-hud.heal.others',   -- ACE needed to use it on another player: /heal <id>
    BypassAce = 'cold-hud.heal.bypass',   -- ACE that skips the cooldown
    HealCommand = 'heal',
    ArmourCommand = 'armour',
}
