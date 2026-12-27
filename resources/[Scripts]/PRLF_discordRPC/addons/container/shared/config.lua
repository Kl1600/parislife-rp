-- =====================================================================
--  Braquage de conteneurs (ancien YveltContainer), intégré à PRLF_discordRPC
-- =====================================================================
-- variables gardées dans les conteneurs (pas de conflit avec le reste de PRLF_discordRPC)
PRLF_CONTAINER_ENV = PRLF_CONTAINER_ENV or setmetatable({}, { __index = _G })
local _ENV = PRLF_CONTAINER_ENV

config = {
    policeMin = 3,
    policeJobs = { 'police', 'gn' }, -- métiers qui reçoivent l'appel et comptent pour policeMin
    notifTitle = 'Conteneur',               -- sous-titre des notifications dNotif
    -- appel police (notif dNotif Police / Gendarmerie + [E] pour prendre l'appel)
    callTitle = 'Braquage de conteneur',
    callMessage = 'Un braquage de conteneur est en cours sur le port !',
    framework = 'esx', -- 'esx' : for ESX Legacy/Old | 'qbcore' : 'for qb-core framework' | 'custom' : for yours functions
    rewardItems = {
        {item = 'black_money', ammout = {2000, 4000}, chance = 99},
    },
    pos = {
        {
            props = {'prop_container_04a', 'prop_cntrdoor_ld_r', 'prop_cntrdoor_ld_l'},
            pos = {vec3(961.735840, -3088.096436, 5.87038), 91.810375},
            isOpen = false,
            cooldown = 2 * 60 * 60, -- Cooldown en SECONDES (ici 2 heures)
        },
        {
            props = {'prop_container_04a', 'prop_cntrdoor_ld_r', 'prop_cntrdoor_ld_l'},
            pos = {vec3(996.522217, -3090.125488, 5.88890), 269.52493286133},
            isOpen = false,
            cooldown = 2 * 60 * 60, -- Cooldown en SECONDES (ici 2 heures)
        },
        {
            props = {'prop_container_04a', 'prop_cntrdoor_ld_r', 'prop_cntrdoor_ld_l'},
            pos = {vec3(1056.2260742188,-3048.1481933594,5.9082112312317), 270.52493286133},
            isOpen = false,
            cooldown = 2 * 60 * 60, -- Cooldown en SECONDES (ici 2 heures)
        },
        {
            props = {'prop_container_04a', 'prop_cntrdoor_ld_r', 'prop_cntrdoor_ld_l'},
            pos = {vec3(1113.5239257812,-3031.6027832031,5.9010362625122), 270.52493286133},
            isOpen = false,
            cooldown = 2 * 60 * 60, -- Cooldown en SECONDES (ici 2 heures)
        },
        {
            props = {'prop_container_04a', 'prop_cntrdoor_ld_r', 'prop_cntrdoor_ld_l'},
            pos = {vec3(1168.0885009766,-2976.4909667969,5.8948378562927), 90.0},
            isOpen = false,
            cooldown = 2 * 60 * 60, -- Cooldown en SECONDES (ici 2 heures)
        },
        {
            props = {'prop_container_04a', 'prop_cntrdoor_ld_r', 'prop_cntrdoor_ld_l'},
            pos = {vec3(1182.4301757812,-2994.1604003906,5.895679473877), 270.0},
            isOpen = false,
            cooldown = 2 * 60 * 60, -- Cooldown en SECONDES (ici 2 heures)
        },
    },
}

object = {
    ['esx'] = function()
        Framework = exports.es_extended:getSharedObject()
    end,

}

if not object[config.framework] then
    return print('ERROR: Framework is not loaded...')
else
    object[config.framework]()
end

functions = {
    ['esx'] = {
        client = {
            -- ParislifeRP : notifications dNotif
            displayNotification = function(text)
                return PRLF_Notify({ title = config.notifTitle or 'Conteneur', description = text })
            end,
            displayHelpNotification = function(text)
                return Framework.ShowHelpNotification(text)
            end,
        },
        server = {
            giveItem = function(targetId, item, count)
                if not Framework then return false, print('ERROR: Framework is not loaded...') end
                local player = Framework.GetPlayerFromId(targetId)
                if player then
                    -- player.addInvetoryItem(item, count)
                    exports.ox_inventory:AddItem(player.source, item, count)
                    return true 
                end
                return false 
            end,
            checkPoliceCount = function()
                if not Framework then 
                    print('ERROR: Framework is not loaded...')
                    return false 
                end

                local jobs = config.policeJobs or { 'police', 'gn' }
                local policeCount = 0

                for _, jobName in ipairs(jobs) do
                    local players = Framework.GetExtendedPlayers('job', jobName)
                    if players and #players > 0 then
                        policeCount = policeCount + #players
                    end
                end

                if policeCount >= config.policeMin then
                    return true
                end
            return false
         end
        },
        ['qb'] = {
            client = {
                displayNotification = function(text)
                    return Framework.Functions.Notify(text)
                end,
                displayHelpNotification = function(text)
                    AddTextEntry('YVELT_HELP_TXT', text)
                    BeginTextCommandDisplayHelp('YVELT_HELP_TXT')
                    EndTextCommandDisplayHelp(0, false, true, -1)
                    return true
                end,
            },
            server = {
                giveItem = function(targetId, item, count, metadata)
                    if not Framework then return false, print('ERROR: Framework is not loaded...') end
                    local Player = Framework.Functions.GetPlayer(tonumber(targetId))
                    if not Player then return false end

                    local added = Player.Functions.AddItem(item, count or 1, false, metadata)
                    if added then
                        return true
                    end
                    return false
                end,
                checkPoliceCount = function()
                    if not Framework then return false, print('ERROR: Framework is not loaded...') end
                    local players = Framework.Functions.GetQBPlayers()
                    local count = 0
                    for _, ply in pairs(players) do
                        local job = ply.PlayerData and ply.PlayerData.job
                        if job and job.name == 'police' or job.name == "gn" then
                            if not config.countOnlyOnDuty or job.onduty then
                                count = count + 1
                            end
                        end
                    end
                    return count >= (config.policeMin or 0)
                end
            },
        },
        ['custom'] = {
            client = {
                displayNotification = function(text)
                    SetNotificationTextEntry('STRING')
                    AddTextComponentSubstringPlayerName(text)
                    DrawNotification(false, false)
                    return true
                end,
                displayHelpNotification = function(text)
                    AddTextEntry('YVELT_HELP_TXT', text)
                    BeginTextCommandDisplayHelp('YVELT_HELP_TXT')
                    EndTextCommandDisplayHelp(0, false, true, -1)
                    return true
                end,
            },
            server = {
                giveItem = function(targetId, item, count, metadata)
                    if not Framework then return false, print('ERROR: Framework is not loaded...') end
                    return false
                end,
                checkPoliceCount = function()
                    if not Framework then return false, print('ERROR: Framework is not loaded...') end
                    return false
                end
            },
        },
    },
}