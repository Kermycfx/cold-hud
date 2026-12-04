fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'cold-hud'
description 'Player and vehicle HUD. Works on its own, with coldcore, cold-api, QBCore or ESX.'
author 'discord.gg/coldscripts'
version '2.0.0'

dependency 'ox_lib'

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
    'html/app.js',
    'html/logo.png'
}
