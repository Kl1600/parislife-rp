-- ============================================================
-- WolfAdmin - Fenêtre d'avis staff (côté joueur)
-- ============================================================

WolfRatingOpen = false
local ratingTimeoutId = 0

local function closeRating(sendSkip)
    if not WolfRatingOpen then return end
    WolfRatingOpen = false
    ratingTimeoutId = ratingTimeoutId + 1

    SetNuiFocus(false, false)
    SendNUIMessage({ action = "closeRating" })

    if sendSkip then
        exports["wolf-admin"]:GetAllFunction("WolfAdmin:rating:skip")
    end
end

-- Exposé pour le filet de sécurité "Échap" de client/main/main.lua
function CloseRatingUI(sendSkip)
    closeRating(sendSkip)
end

RegisterNetEvent("WolfAdmin:rating:open", function(data)
    data = data or {}

    -- Si le joueur est déjà dans une saisie NUI (clavier), on attend qu'il ait fini
    local waited = 0
    while IsNuiFocused() and not WolfRatingOpen and waited < 15000 do
        Wait(250)
        waited = waited + 250
    end

    WolfRatingOpen = true
    SetNuiFocus(true, true)
    SendNUIMessage({
        action = "openRating",
        staffName = data.staffName or "Staff",
        staffGrade = data.staffGrade or "Inconnu",
        reason = data.reason or "",
        timeout = data.timeout or 90,
        commentMaxLength = data.commentMaxLength or 0,
        imageWebhook = data.imageWebhook,
    })

    -- Fermeture automatique côté Lua (au cas où la NUI ne répondrait plus)
    ratingTimeoutId = ratingTimeoutId + 1
    local myId = ratingTimeoutId
    SetTimeout(((data.timeout or 90) + 3) * 1000, function()
        if WolfRatingOpen and myId == ratingTimeoutId then
            closeRating(true)
        end
    end)
end)

RegisterNUICallback("ratingSubmit", function(data, cb)
    cb("ok")
    if not WolfRatingOpen then return end

    local stars = tonumber(data and data.stars) or 0
    if stars < 1 or stars > 5 then return end

    -- La NUI affiche son message de remerciement puis se ferme d'elle-même
    WolfRatingOpen = false
    ratingTimeoutId = ratingTimeoutId + 1
    SetNuiFocus(false, false)

    CreateThread(function()
        exports["wolf-admin"]:GetAllFunction("WolfAdmin:rating:submit", math.floor(stars), data.comment or "")
    end)
end)

-- La NUI a déposé la capture sur le webhook de stockage : on transmet juste le lien
RegisterNUICallback("ratingImage", function(data, cb)
    cb("ok")
    TriggerServerEvent("WolfAdmin:rating:image", data and data.url or nil, data and data.error or nil)
end)

-- Mode 1 message : le serveur confie le texte final, la NUI le publie avec la capture
RegisterNetEvent("WolfAdmin:rating:post", function(data)
    SendNUIMessage({
        action = "postRating",
        webhook = data.webhook,
        content = data.content,
        pings = data.pings or {},
        username = data.username,
        avatar = data.avatar,
    })
end)

RegisterNUICallback("ratingPosted", function(data, cb)
    cb("ok")
    TriggerServerEvent("WolfAdmin:rating:posted", data and data.ok == true, data and data.error or nil)
end)

RegisterNUICallback("ratingSkip", function(_, cb)
    cb("ok")
    closeRating(true)
end)

AddEventHandler("onResourceStop", function(res)
    if res == GetCurrentResourceName() and WolfRatingOpen then
        SetNuiFocus(false, false)
    end
end)
