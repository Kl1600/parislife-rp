-- =====================================================================
--  ParislifeRP : menu Jail (fenêtre fond noir transparent)
--  Ouvert par « Jail » dans le menu staff et dans le menu contextuel (Staff > Jail).
--  Sanctions prédéfinies avec leur temps + « Autre » (raison et temps libres).
--  Le jail passe par la commande /jail de wolf-admin (droits vérifiés par le serveur).
-- =====================================================================
JailSanctions = {
    { label = "Alt F4 et/ou refus de scène",                  minutes = 30 },
    { label = "No Fear (et/ou NF Police)",                    minutes = 30 },
    { label = "No Pain",                                      minutes = 30 },
    { label = "Freekill",                                     minutes = 30 },
    { label = "HRP",                                          minutes = 30 },
    { label = "Insultes répétitives",                         minutes = 30 },
    { label = "Troll",                                        minutes = 30 },
    { label = "Parle coma",                                   minutes = 30 },
    { label = "Pit",                                          minutes = 30 },
    { label = "Powergaming",                                  minutes = 30 },
    { label = "Méta Gaming / Stream-Hack",                    minutes = 25 },
    { label = "Course poursuite en moto sans FDO motorisé",   minutes = 30 },
    { label = "Moto en émeutes",                              minutes = 30 },
    { label = "Free-Loot",                                    minutes = 30 },
    { label = "Double-Voc",                                   minutes = 30 },
    { label = "Frappe/Kill Zone Safe",                        minutes = 30 },
}

local jailTarget = nil

function OpenJailMenu(targetId, targetName)
    targetId = tonumber(targetId)
    if not targetId then return end
    jailTarget = targetId
    if not targetName or targetName == '' then
        local p = GetPlayerFromServerId(targetId)
        targetName = p ~= -1 and GetPlayerName(p) or 'Inconnu'
    end
    SendNUIMessage({ action = 'openJail', id = targetId, name = targetName, sanctions = JailSanctions })
    SetNuiFocus(true, true)
end

local function CloseJailMenu()
    jailTarget = nil
    SetNuiFocus(false, false)
end

RegisterNUICallback('jailConfirm', function(data, cb)
    cb('ok')
    local target = jailTarget
    CloseJailMenu()
    local minutes = math.floor(tonumber(data and data.minutes) or 0)
    local reason = tostring(data and data.reason or ''):gsub('[\r\n]', ' '):sub(1, 100)
    if not target or minutes <= 0 or minutes > 1440 or reason == '' then return end
    ExecuteCommand(("jail %s %s %s"):format(target, minutes, reason))
end)

RegisterNUICallback('jailClose', function(_, cb)
    cb('ok')
    CloseJailMenu()
end)

AddEventHandler('onResourceStop', function(res)
    if res == GetCurrentResourceName() and jailTarget then SetNuiFocus(false, false) end
end)
