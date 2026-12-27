Thank you for purchasing rtx_fireworks we're grateful for your support. If you'd ever have a question and / or need our help, please reach out to us by sending an email or go ahead and create a ticket on our discord: https://discord.gg/P6KdaDpgAk

Install instructions (Standalone):
1. Put rtx_fireworks folder to your resources
2. Configure your config.lua to your preferences
3. Edit server/other.lua file to your framework
4. Put rtx_fireworks to the server.cfg

Install instructions (QBCore):
1. Put rtx_fireworks folder to your resources
2. Open config.lua file
3. Replace Config.Framework = "standalone" with Config.Framework = "qbcore"
4. Configure your config.lua to your preferences
5. Put rtx_fireworks to the server.cfg
6. Add new items to qb-core/shared/items.lua - items name: fireworks_box_normal, fireworks_box_mega, fireworks_box_ultimate, fireworks_rocket, fireworks_pyro_small, fireworks_pyro_medium, fireworks_pyro_large, fireworks_pyro_mega, fireworks_solar_flare, fireworks_pyro_flare1, fireworks_pyro_flare2, fireworks_pyro_flare3, fireworks_pyro_fontain, fireworks_pyro_rug, fireworks_pyro_ruglong, fireworks_pyro_pirate
Example items line for items.lua:
['fireworks_box_normal'] = {['name'] = 'fireworks_box_normal', ['label'] = 'Fireworks Normal', ['weight'] = 1000, ['type'] = 'item', ['image'] = 'fireworks_box_normal.png', ['unique'] = false, ['useable'] = true, ['shouldClose'] = true, ['combinable'] = nil, ['description'] = 'Fireworks'},
['fireworks_box_mega'] = {['name'] = 'fireworks_box_mega', ['label'] = 'Fireworks Mega', ['weight'] = 1000, ['type'] = 'item', ['image'] = 'fireworks_box_mega.png', ['unique'] = false, ['useable'] = true, ['shouldClose'] = true, ['combinable'] = nil, ['description'] = 'Fireworks'},
['fireworks_box_ultimate'] = {['name'] = 'fireworks_box_ultimate', ['label'] = 'Fireworks Ultimate', ['weight'] = 1000, ['type'] = 'item', ['image'] = 'fireworks_box_ultimate.png', ['unique'] = false, ['useable'] = true, ['shouldClose'] = true, ['combinable'] = nil, ['description'] = 'Fireworks'},
['fireworks_solar_flare'] = {['name'] = 'fireworks_solar_flare', ['label'] = 'Solar Flare', ['weight'] = 1000, ['type'] = 'item', ['image'] = 'fireworks_solar_flare.png', ['unique'] = false, ['useable'] = true, ['shouldClose'] = true, ['combinable'] = nil, ['description'] = 'Fireworks'},
['fireworks_rocket'] = {['name'] = 'fireworks_rocket', ['label'] = 'Rocket', ['weight'] = 1000, ['type'] = 'item', ['image'] = 'fireworks_rocket.png', ['unique'] = false, ['useable'] = true, ['shouldClose'] = true, ['combinable'] = nil, ['description'] = 'Fireworks'},
['fireworks_pyro_small'] = {['name'] = 'fireworks_pyro_small', ['label'] = 'Pyro Small', ['weight'] = 1000, ['type'] = 'item', ['image'] = 'fireworks_pyro_small.png', ['unique'] = false, ['useable'] = true, ['shouldClose'] = true, ['combinable'] = nil, ['description'] = 'Fireworks'},
['fireworks_pyro_medium'] = {['name'] = 'fireworks_pyro_medium', ['label'] = 'Pyro Medium', ['weight'] = 1000, ['type'] = 'item', ['image'] = 'fireworks_pyro_medium.png', ['unique'] = false, ['useable'] = true, ['shouldClose'] = true, ['combinable'] = nil, ['description'] = 'Fireworks'},
['fireworks_pyro_large'] = {['name'] = 'fireworks_pyro_large', ['label'] = 'Pyro Large', ['weight'] = 1000, ['type'] = 'item', ['image'] = 'fireworks_pyro_large.png', ['unique'] = false, ['useable'] = true, ['shouldClose'] = true, ['combinable'] = nil, ['description'] = 'Fireworks'},
['fireworks_pyro_mega'] = {['name'] = 'fireworks_pyro_mega', ['label'] = 'Pyro Mega', ['weight'] = 1000, ['type'] = 'item', ['image'] = 'fireworks_pyro_mega.png', ['unique'] = false, ['useable'] = true, ['shouldClose'] = true, ['combinable'] = nil, ['description'] = 'Fireworks'},
['fireworks_pyro_pirate'] = {['name'] = 'fireworks_pyro_pirate', ['label'] = 'Pyro Pirate', ['weight'] = 1000, ['type'] = 'item', ['image'] = 'fireworks_pyro_pirate.png', ['unique'] = false, ['useable'] = true, ['shouldClose'] = true, ['combinable'] = nil, ['description'] = 'Fireworks'},
['fireworks_pyro_rug'] = {['name'] = 'fireworks_pyro_rug', ['label'] = 'Pyro Rug', ['weight'] = 1000, ['type'] = 'item', ['image'] = 'fireworks_pyro_rug.png', ['unique'] = false, ['useable'] = true, ['shouldClose'] = true, ['combinable'] = nil, ['description'] = 'Fireworks'},
['fireworks_pyro_ruglong'] = {['name'] = 'fireworks_pyro_ruglong', ['label'] = 'Pyro Rug Long', ['weight'] = 1000, ['type'] = 'item', ['image'] = 'fireworks_pyro_ruglong.png', ['unique'] = false, ['useable'] = true, ['shouldClose'] = true, ['combinable'] = nil, ['description'] = 'Fireworks'},
['fireworks_pyro_flare1'] = {['name'] = 'fireworks_pyro_flare1', ['label'] = 'Flare 1', ['weight'] = 1000, ['type'] = 'item', ['image'] = 'fireworks_pyro_flare1.png', ['unique'] = false, ['useable'] = true, ['shouldClose'] = true, ['combinable'] = nil, ['description'] = 'Fireworks'},
['fireworks_pyro_flare2'] = {['name'] = 'fireworks_pyro_flare2', ['label'] = 'Flare 2', ['weight'] = 1000, ['type'] = 'item', ['image'] = 'fireworks_pyro_flare2.png', ['unique'] = false, ['useable'] = true, ['shouldClose'] = true, ['combinable'] = nil, ['description'] = 'Fireworks'},
['fireworks_pyro_flare3'] = {['name'] = 'fireworks_pyro_flare3', ['label'] = 'Flare 3', ['weight'] = 1000, ['type'] = 'item', ['image'] = 'fireworks_pyro_flare3.png', ['unique'] = false, ['useable'] = true, ['shouldClose'] = true, ['combinable'] = nil, ['description'] = 'Fireworks'},
['fireworks_pyro_fontain'] = {['name'] = 'fireworks_pyro_fontain', ['label'] = 'Fontain', ['weight'] = 1000, ['type'] = 'item', ['image'] = 'fireworks_pyro_fontain.png', ['unique'] = false, ['useable'] = true, ['shouldClose'] = true, ['combinable'] = nil, ['description'] = 'Fireworks'},

Install instructions (ESX):
1. Put rtx_fireworks folder to your resources
2. Open config.lua file
3. Replace Config.Framework = "standalone" with Config.Framework = "esx"
4. Configure your config.lua to your preferences
5. Upload sql sql_ESX.sql file to your mysql database.
6. Put rtx_fireworks to the server.cfg

License agreement / Terms of Service
1. Any purchase is non-refundable.
2. Each product is to be used on a singular server, with the exception of a test server.
3. Any form of redistribution of our content is considered copyright infringement.
4. If any of these rules are broken, legal actions can be taken.
© 2022 RTX Development, all rights reserved.