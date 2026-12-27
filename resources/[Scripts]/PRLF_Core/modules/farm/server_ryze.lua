local _ENV = PRLF_Core.Env("farm") -- environnement isolé du module (évite les conflits de variables)
if not PRLF_Core.IsEnabled("farm") then return end

-- =========================================================
-- Armurerie Gruppe (SERVER) - corrigé + opti + complet
-- ✅ Vérifs + retours rapides (fast path)
-- ✅ Évite shadow de "source"
-- ✅ Hook ox_inventory simplifié + return true explicite
-- ✅ Logs/Drop sécurisés
-- =========================================================

RegisterNetEvent("ryze:depositStuffBrinks")
AddEventHandler("ryze:depositStuffBrinks", function()
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    local job = xPlayer.getJob and xPlayer:getJob() or xPlayer.getJob()
    if not job or job.name ~= "gruppe" then return end

    local inv = exports.ox_inventory:GetInventoryItems(src)
    if not inv then return end

    for _, v in pairs(inv) do
        if v and v.metadata and v.metadata.ryzeDetected then
            exports.ox_inventory:RemoveItem(src, v.name, v.count)
        end
    end
end)

RegisterNetEvent('ryze:armurerieBrinks')
AddEventHandler('ryze:armurerieBrinks', function(item, count)
    local src = source
    local xPlayer = ESX.GetPlayerFromId(src)
    if not xPlayer then return end

    local job = xPlayer.getJob and xPlayer:getJob() or xPlayer.getJob()
    if not job or job.name ~= "gruppe" then
        print("[Armurerie] Tentative d'utilisation non autorisée:", src, item, count,
            xPlayer.getName and xPlayer:getName() or "unknown")
        DropPlayer(src, "Vous n'êtes pas autorisé.")
        return
    end

    if type(item) ~= "string" or item == "" then return end
    count = tonumber(count) or 1
    if count < 1 then return end
    if count > 10 then count = 10 end -- petit garde-fou anti abuse (ajuste si besoin)

    local playerName = xPlayer.getName and xPlayer:getName() or xPlayer.getName()
    local jobLabel = job.label or "Gruppe"

    exports.ox_inventory:AddItem(src, item, count, {
        description = ("Arme de %s\nMétier: %s"):format(playerName, jobLabel),
        ryzeDetected = true
    })

    PRLF_Core.NotifyPlayer(src, "Vous avez reçu votre arme~b~")
end)

-- ✅ Hook global: bloque le transfert d'items ryzeDetected vers un autre inventaire
-- Optimisé: early-return si pas de metadata ryzeDetected
exports.ox_inventory:registerHook('swapItems', function(payload)
    local slot = payload and payload.fromSlot
    if not slot or not slot.metadata or not slot.metadata.ryzeDetected then
        return true
    end

    -- même inventaire = ok
    if payload.toInventory == payload.fromInventory then
        return true
    end

    PRLF_Core.NotifyPlayer(payload.source,
        "~r~Votre tentative vient d'être envoyée à l'équipe staff !")
    return false
end)
