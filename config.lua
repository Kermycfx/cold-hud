Config = {}

-- Shown in the server card (top right).
Config.ServerName = 'Cold RP'
Config.Logo = 'https://files.catbox.moe/i5g6xg.png'

-- Defaults for each player. Players can change these with /hudsettings (saved on their PC).
Config.Defaults = {
    accent = '#5ac8fa',      -- HUD colour (also used for coldcore notification icons)
    speedUnit = 'mph',       -- 'mph' or 'kmh'
    showServerCard = true,   -- server name, ID, players, Discord profile
    showStatus = true,       -- health / armour / stamina / voice
    showLocation = true,     -- street, area and compass
    showSpeedo = true,       -- speedometer in vehicles
    minimapOnFoot = false,   -- show the minimap when not in a vehicle
}

-- Commands
Config.ToggleCommand = 'hud'
Config.SettingsCommand = 'hudsettings'

-- Labels for pma-voice proximity modes (by index). Leave as is if you don't use pma-voice.
Config.VoiceModes = { 'Whisper', 'Normal', 'Shout' }
