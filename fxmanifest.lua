-- zex_interact: what to press, at the bottom right of the screen. It needs nothing else and works with any script.
fx_version 'cerulean'
game 'gta6'
lua54 'yes'

name 'zex_interact'
description 'The prompts: the key to press, the key to hold, and the help texts of FiveM scripts'
version '1.0.0'

client_scripts { 'config.lua', 'client/minimap.lua', 'client/interact.lua' }

ui_page 'page/index.html'
files { 'page/index.html', 'page/pose.css', 'page/pose.js', 'page/fonts/*' }
