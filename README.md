# cold-hud

A player and vehicle HUD that works on any server: standalone, **coldcore**, **QBCore** or **ESX**. It shows the player's Discord profile when **cold-api** or **coldcore** is running.

> Using coldcore? It already has this HUD built in (`modules/hud`). You don't need this resource. If you run both, cold-hud switches itself off and coldcore's HUD is used. Set `Enabled = false` in coldcore's `modules/hud/config.lua` to use cold-hud instead.

- Server bar above the minimap: logo, your ID, Discord invite and time
- Status bar under the minimap: microphone (lights up when talking), health and armour
- Compass, street (with postal from nearest-postal) and area next to the minimap
- Details: username and headtags, area of play, peacetime, priority zones (Blaine County, Los Santos, optional Fort Zancudo and Banks) and job / callsign
- Area notifications when you cross into another region, with its priority status
- Staff panel (`/hudadmin`): peacetime per region (blocks shooting), priority zones with cooldown / hold timers, area of play, and area of play votes with live results
- Player settings panel (`/hudsettings`): show or hide each section, details bottom left or top right, minimap always or only in vehicles, area notifications, speed unit and 14 accent colours. Saved on the player's PC, no database.
- Speedometer with gear, fuel, engine health, lights and lock status
- Works with coldcore, QBCore and ESX jobs, and cold-api or coldcore for Discord names

## Install
```
ensure ox_lib
ensure cold-hud
```
Start it after your framework (and after coldcore / cold-api if you use them). Its only requirement is ox_lib.

Edit `config.lua` for the server name, logo, Discord invite, regions and default settings. Replace `html/logo.png` with your own logo.

Give staff the panel: `add_ace group.admin cold-hud.admin allow`

## Commands

| Command | What |
|---|---|
| `/hud` | Show or hide the HUD |
| `/hudsettings` | Settings panel |
| `/hudadmin` | Staff panel: peacetime, priorities, area of play and votes (`cold-hud.admin` ACE, or coldcore staff) |
| `/vote` | Vote on the area of play |
| `/togglevotes` | Show or hide live vote results |
| `/heal [id]` | Heal yourself (5 minute cooldown). Healing others needs `cold-hud.heal.others` |
| `/armour [id]` | Refill your armour (5 minute cooldown). Others need `cold-hud.heal.others` |

Command names, the cooldown and who can use `/heal` and `/armour` are in `config.lua` (`Config.Heal`). `/heal` and `/armour` turn off when coldcore is running, because coldcore has its own.

## Exports (client)
| Export | What it does |
| --- | --- |
| `toggleHUD(state)` | Show (`true`) or hide (`false`) the HUD |
| `update_job_data(job, callsign)` | Department chip |
| `update_headtags(head, gang)` | Tag chips |
| `GetAccentColour()` | The player's HUD colour |
| `IsVisible()` | Whether the HUD is showing |

Server exports: `GetAOP()`, `SetAOP(text)`, `GetPriority(zone)`, `SetPriority(zone, status, minutes)`, `IsPeacetime(region)`.

## License
MIT

## Credits

- Inspired by [Nex HUD](https://nexeum-studios.tebex.io/package/6591574) by Nexeum Studios. cold-hud is written from scratch and contains no code from it.
- Built with [ox_lib](https://github.com/overextended/ox_lib) by Overextended.

## Support

Need help? Join our Discord: [discord.gg/coldscripts](https://discord.gg/coldscripts)
