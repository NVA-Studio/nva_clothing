-- nva_clothing by NVA Studio (https://nva-studio.store)
-- Free resource, NVA Studio Free Resource License: no reselling, re-uploading or removing credits. See LICENSE.

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'nva_clothing'
author 'NVA Studio'
description 'Character creator, clothing stores, barber shops and saved outfits, drawn with nva_lib'
version '1.0.0'

dependency 'nva_lib'

shared_scripts {
    'config.lua',
    'shared/data.lua',
}

client_scripts {
    '@nva_lib/imports/menu.lua',
    'bridge/client.lua',
    'client/storage.lua',
    'client/appearance.lua',
    'client/camera.lua',
    'client/menus.lua',
    'client/locations.lua',
    'client/main.lua',
}

server_scripts {
    'bridge/server.lua',
    'server/main.lua',
}

escrow_ignore {
    'config.lua',
    'bridge/*.lua',
}
