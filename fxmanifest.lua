-- CS Progressbar by Crocodile Scripts (byCrocodile) - https://cs-script-s.tebex.store
-- Free to use and modify (MIT licence, see LICENSE). Keep this credit.
fx_version 'cerulean'
lua54 'yes'
game 'gta5'

name        'cs-progressbar'
author      'byCrocodile'
license 'MIT'
version     '1.0.0'
description 'CS Progressbar'

provide 'progressbar'                                   -- scripts that still call the old qb progressbar use this one

ui_page 'html/index.html'

shared_script 'config.lua'
client_script 'client.lua'

files {
    'html/index.html',
    'html/style.css',
    'html/script.js',
}
