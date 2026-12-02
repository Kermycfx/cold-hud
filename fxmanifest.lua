fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'cold-hud'
description 'Player and vehicle HUD for coldcore, with Discord profile from cold-api.'
author 'discord.gg/coldscripts'
version '1.0.0'

dependencies {
    'ox_lib',
    'coldcore',
    'cold-api'
}

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua'
}

client_script 'client.lua'
server_script 'server.lua'

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/app.js'
}
