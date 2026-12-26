fx_version 'cerulean'

lua54 'yes'

name 'sneakyac'

description 'sneakyac - An open source FiveM anticheat'

version '1.5.0'

game 'gta5'

client_scripts {
    'client**/cl_*.lua'
}

server_scripts {
    'server**/sv_*.lua',
    'log/sv_log.lua'
}
