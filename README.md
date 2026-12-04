# cold-hud

A clean player and vehicle HUD that works on any server: standalone, **coldcore**, **QBCore** or **ESX**. It shows the player's Discord profile when **cold-api** or **coldcore** is running.

> Using coldcore? It already has this HUD built in (`modules/hud`). You don't need this resource. If you run both, coldcore's copy switches itself off.

- Server card: server name, logo, your ID, players online, in-game time
- Discord name, avatar and staff level (from cold-api or coldcore)
- Job: coldcore department and callsign, QBCore job and grade, or ESX job and grade, picked up automatically
- Head and gang tags from coldcore
- Health, armour, stamina and oxygen, with a low-value warning
- Voice indicator (pma-voice range + talking)
- Street, area and compass above the minimap
- Speedometer with RPM arc, gear, fuel, engine health, lights and lock status
- `/hud` to hide it, `/hudsettings` to change colour, MPH/KMH and which parts show (saved per player)

## Install
```
ensure ox_lib
ensure cold-hud
```
Start it after your framework (and after coldcore / cold-api if you use them). Its only requirement is ox_lib.

Edit `config.lua` for the server name, logo and default settings.

## Commands

| Command | What |
|---|---|
| `/hud` | Show or hide the HUD |
| `/hudsettings` | Change colour, MPH/KMH and which parts show (saved per player) |

Both names can be changed in `config.lua`.

## Exports (client)
| Export | What it does |
| --- | --- |
| `toggleHUD(state)` | Show (`true`) or hide (`false`) the HUD |
| `update_job_data(job, callsign)` | Department chip |
| `update_headtags(head, gang)` | Tag chips |
| `GetAccentColour()` | The player's HUD colour |
| `IsVisible()` | Whether the HUD is showing |

## License
MIT

## Credits

- Inspired by [Nex HUD](https://nexeum-studios.tebex.io/package/6591574) by Nexeum Studios. cold-hud is written from scratch and contains no code from it.
- Built with [ox_lib](https://github.com/overextended/ox_lib) by Overextended.

## Support

Need help? Join our Discord: [discord.gg/coldscripts](https://discord.gg/coldscripts)
