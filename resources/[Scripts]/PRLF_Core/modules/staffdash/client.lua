local _ENV = PRLF_Core.Env("staffdash") -- environnement isolé du module (évite les conflits de variables)
if not PRLF_Core.IsEnabled("staffdash") then return end

-- =====================================================================
--  PRLF_Core : dashboard du staff (client)  —  /staffdash
-- =====================================================================
local Config = ConfigStaffdash
local open = false

local function close()
    if not open then return end
    open = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'staffdashClose' })
    TriggerServerEvent('prlf_staffdash:viewing', false)
end

-- Ouverture depuis le menu wolf-admin (bouton « Dashboard staff ») : plus de commande /staffdash
local function openDashboard()
    if open then return close() end
    if not lib.callback.await('prlf_staffdash:canOpen', false) then
        return PRLF_Core.Notify(Config.FounderOnly and "~o~TAZE est en cours de développement~s~ : accès réservé au Fondateur." or "~r~TAZE : accès réservé à la direction du staff et aux référents.")
    end
    local data = lib.callback.await('prlf_staffdash:get', false, Config.DefaultPeriod)
    if not data then return PRLF_Core.Notify("~r~Impossible de charger le dashboard (wolf-admin est-il lancé ?).") end
    open = true
    SendNUIMessage({ action = 'staffdashOpen', data = data })
    SetNuiFocus(true, true)
    TriggerServerEvent('prlf_staffdash:viewing', true) -- reçoit les mises à jour en direct
end

-- une information a changé côté serveur : l'onglet affiché se met à jour tout de suite
RegisterNetEvent('prlf_staffdash:changed', function(topics)
    if not open then return end
    SendNUIMessage({ action = 'staffdashChanged', topics = topics })
end)
AddEventHandler('prlf_staffdash:open', openDashboard)

RegisterNUICallback('staffdash_close', function(_, cb) close(); cb({}) end)

RegisterNUICallback('staffdash_period', function(d, cb)
    cb(lib.callback.await('prlf_staffdash:get', false, tonumber(d and d.days) or Config.DefaultPeriod) or {})
end)

RegisterNUICallback('staffdash_setRank', function(d, cb)
    local r = lib.callback.await('prlf_staffdash:setRank', false, d and d.identifier, d and d.group) or {}
    PRLF_Core.Notify((r.ok and '' or '~r~') .. tostring(r.msg or ''), 'Staff', 7000)
    cb(r)
end)

RegisterNUICallback('staffdash_linkDiscord', function(d, cb)
    local r = lib.callback.await('prlf_staffdash:linkDiscord', false, d and d.identifier, d and d.discordId) or {}
    PRLF_Core.Notify((r.ok and '' or '~r~') .. tostring(r.msg or ''), 'Staff', 6000)
    cb(r)
end)

RegisterNUICallback('staffdash_member', function(d, cb)
    cb(lib.callback.await('prlf_staffdash:member', false, d and d.identifier) or {})
end)

-- Référents
local function refCall(name, ...)
    local r = lib.callback.await(name, false, ...) or {}
    if r.msg then PRLF_Core.Notify((r.ok and '' or '~r~') .. tostring(r.msg), 'Référents', 6000) end
    return r
end
RegisterNUICallback('staffdash_refAssign', function(d, cb) cb(refCall('prlf_staffdash:refAssign', d.job, d.identifier)) end)
RegisterNUICallback('staffdash_refRemove', function(d, cb) cb(refCall('prlf_staffdash:refRemove', d.job, d.identifier)) end)
RegisterNUICallback('staffdash_refPost', function(d, cb) cb(refCall('prlf_staffdash:refPost', d.job, d.type, d.text)) end)
RegisterNUICallback('staffdash_refStatus', function(d, cb) cb(refCall('prlf_staffdash:refStatus', d.id, d.status)) end)
RegisterNUICallback('staffdash_refDiscordSave', function(d, cb) cb(refCall('prlf_staffdash:refDiscordSave', d.job, d.url, d.role, d.remove == true)) end)
RegisterNUICallback('staffdash_refDiscordTest', function(d, cb) cb(refCall('prlf_staffdash:refDiscordTest', d.job)) end)

RegisterNUICallback('staffdash_jobStats', function(d, cb)
    cb(lib.callback.await('prlf_staffdash:jobStats', false, d and d.job) or {})
end)

RegisterNUICallback('staffdash_absenceAdd', function(d, cb)
    cb(refCall('prlf_staffdash:absenceAdd', d.identifier, d.start, d.finish, d.reason))
end)
RegisterNUICallback('staffdash_absenceRemove', function(d, cb)
    cb(refCall('prlf_staffdash:absenceRemove', d.id))
end)

RegisterNUICallback('staffdash_players', function(d, cb) cb(lib.callback.await('prlf_staffdash:players', false, d) or {}) end)
RegisterNUICallback('staffdash_playerDetail', function(d, cb) cb(lib.callback.await('prlf_staffdash:playerDetail', false, d and d.identifier) or {}) end)
RegisterNUICallback('staffdash_analysis', function(_, cb) cb(lib.callback.await('prlf_staffdash:analysis', false) or {}) end)

-- Bannir sur txAdmin : joueur connecté -> menu txAdmin en jeu directement sur ce joueur (« /tx ID »)
RegisterNUICallback('staffdash_txmenu', function(d, cb)
    local id = tonumber(d and d.id)
    cb({ ok = id ~= nil })
    if not id then return end
    close()
    SetTimeout(300, function() ExecuteCommand(('tx %d'):format(id)) end)
end)

-- ouvre une adresse (txAdmin) dans le navigateur de Windows
RegisterNUICallback('staffdash_openurl', function(d, cb)
    cb({})
    local url = tostring(d and d.url or '')
    if not url:match('^https?://') then return end
    SendNUIMessage({ action = 'prlfOpenUrl', url = url })
end)

RegisterNUICallback('staffdash_jobsOverview', function(_, cb) cb(lib.callback.await('prlf_staffdash:jobsOverview', false) or {}) end)

RegisterNUICallback('staffdash_afk', function(_, cb) cb(lib.callback.await('prlf_staffdash:afk', false) or {}) end)
RegisterNUICallback('staffdash_vehicles', function(_, cb) cb(lib.callback.await('prlf_staffdash:vehicles', false) or {}) end)
RegisterNUICallback('staffdash_vehicleDelete', function(d, cb) cb(lib.callback.await('prlf_staffdash:vehicleDelete', false, d) or {}) end)
RegisterNUICallback('staffdash_vehicleRestore', function(d, cb) cb(lib.callback.await('prlf_staffdash:vehicleRestore', false, d) or {}) end)

RegisterNUICallback('staffdash_jobCallPreview', function(d, cb) cb(lib.callback.await('prlf_staffdash:jobCallPreview', false, d) or {}) end)
RegisterNUICallback('staffdash_jobCallSend', function(d, cb) cb(lib.callback.await('prlf_staffdash:jobCallSend', false, d) or {}) end)

RegisterNUICallback('staffdash_dmLog', function(d, cb) cb(lib.callback.await('prlf_staffdash:dmLog', false, d) or {}) end)

RegisterNUICallback('staffdash_dmQueue', function(_, cb) cb(lib.callback.await('prlf_staffdash:dmQueue', false) or {}) end)

RegisterNUICallback('staffdash_history', function(d, cb)
    cb(lib.callback.await('prlf_staffdash:history', false, d and d.identifier) or {})
end)

AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() and open then SetNuiFocus(false, false) end
end)
