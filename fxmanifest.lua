fx_version 'cerulean'
game 'rdr3'

rdr3_warning 'I acknowledge that this is a prerelease build of RedM, and I am aware my resources *will* become incompatible once RedM ships.'

author '___ WS CORE ___'
description 'RSG report system with ox_lib UI, status, teleport, reply, delete, config, and Discord embed webhook logs'

shared_script '@ox_lib/init.lua'
shared_script 'config.lua'

client_script 'client.lua'
server_script 'server.lua'

escrow_ignore {
    'config.lua',
    'fxmanifest.lua',
    'README.MD'
}