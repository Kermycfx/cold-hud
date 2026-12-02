# cold-hud

A clean player and vehicle HUD for **coldcore**, with the player's Discord profile from **cold-api**.

- Server card: server name, logo, your ID, players online, in-game time
- Discord name, avatar and staff level (from cold-api), plus your department/callsign and head/gang tags from coldcore
- Health, armour, stamina and oxygen, with a low-value warning
- Voice indicator (pma-voice range + talking)
- Street, area and compass above the minimap
- Speedometer with RPM arc, gear, fuel, engine health, lights and lock status
- `/hud` to hide it, `/hudsettings` to change colour, MPH/KMH and which parts show (saved per player)

## Install
```
ensure ox_lib
ensure coldcore
ensure cold-api
ensure cold-hud
```
In coldcore's `config.lua` set:
```lua
UINameTemp = 'cold-hud',
```
Edit `config.lua` for the server name, logo and default settings.

## Exports (client)
| Export | What it does |
| --- | --- |
| `toggleHUD(state)` | Show (`true`) or hide (`false`) the HUD |
| `update_job_data(job, callsign)` | Department chip |
| `update_headtags(head, gang)` | Tag chips |
| `GetAccentColour()` | The player's HUD colour |
| `IsVisible()` | Whether the HUD is showing |

## Inspiration

Inspired by [Nex HUD](https://nexeum-studios.tebex.io/package/6591574) by Nexeum Studios. cold-hud is written from scratch and contains no code from it.

## License
MIT

## Support

Need help? Join our Discord: [discord.gg/coldscripts](https://discord.gg/coldscripts)
