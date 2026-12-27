-- Variables globales
local nuiReady = false

-- Callback NUI pour confirmer que l'interface est prête
RegisterNUICallback("nuiReady", function(data, cb)
    nuiReady = true
    print("[dNotif] NUI Interface Ready")
    cb("ok")
end)

-- Fonction pour envoyer une notification basique
function SendBasicNotif(message, time, colorTimer)
    SendNUIMessage({
        action = "open",
        type = "basic",
        message = message,
        time = time or 5000,
        colorTimer = colorTimer or "VERT"
    })
end

-- Fonction pour envoyer une notification avec icône
function SendIconNotif(message, icon, time, colorTimer)
    SendNUIMessage({
        action = "open",
        type = "icon",
        message = message,
        icon = icon or "check.png",
        time = time or 5000,
        colorTimer = colorTimer or "VERT"
    })
end

-- Fonction pour envoyer une notification d'annonce
function SendAnnouncementNotif(title, logo, announcementMessage, message, time, colorAnnouncement, colorTimer)
    SendNUIMessage({
        action = "open",
        type = "announcement",
        title = title,
        logo = logo or "lspd.png",
        announcementMessage = announcementMessage,
        message = message,
        time = time or 7000,
        colorAnnouncement = colorAnnouncement or "VERT",
        colorTimer = colorTimer or "VERT"
    })
end

-- Fonction pour envoyer une notification Weazel
function SendWeazelNotif(message, image, time, colorTimer)
    SendNUIMessage({
        action = "open",
        type = "weazel",
        message = message,
        image = image or "affiche.png",
        time = time or 10000,
        colorTimer = colorTimer or "VERT"
    })
end

-- Notification « Parislife RP » (logo, titre, sous-titre, mots colorés avec ~g~ ~r~ ~b~ ~o~ ~y~ ~s~)
function SendBrandNotif(message, time, subtitle, title, logo)
    SendNUIMessage({
        action = "brandNotif",
        message = message,
        time = time or 5000,
        subtitle = subtitle or "Général",
        title = title or "Parislife RP",
        logo = logo or "parislife.png"
    })
end

-- Événements réseau pour les notifications
RegisterNetEvent("dNotif:SendBrandNotif")
AddEventHandler("dNotif:SendBrandNotif", function(message, time, subtitle, title, logo)
    SendBrandNotif(message, time, subtitle, title, logo)
end)

RegisterNetEvent("dNotif:SendBasicNotif")
AddEventHandler("dNotif:SendBasicNotif", function(message, time, colorTimer)
    SendBasicNotif(message, time, colorTimer)
end)

RegisterNetEvent("dNotif:SendIconNotif")
AddEventHandler("dNotif:SendIconNotif", function(message, icon, time, colorTimer)
    SendIconNotif(message, icon, time, colorTimer)
end)

RegisterNetEvent("dNotif:SendAnnouncementNotif")
AddEventHandler("dNotif:SendAnnouncementNotif", function(title, logo, announcementMessage, message, time, colorAnnouncement, colorTimer)
    SendAnnouncementNotif(title, logo, announcementMessage, message, time, colorAnnouncement, colorTimer)
end)

RegisterNetEvent("dNotif:SendWeazelNotif")
AddEventHandler("dNotif:SendWeazelNotif", function(message, image, time, colorTimer)
    SendWeazelNotif(message, image, time, colorTimer)
end)

-- Exports des fonctions
exports("SendBrandNotif", SendBrandNotif)
exports("SendBasicNotif", SendBasicNotif)
exports("SendIconNotif", SendIconNotif)
exports("SendAnnouncementNotif", SendAnnouncementNotif)
exports("SendWeazelNotif", SendWeazelNotif)


-- Test : /testnotifparislife
RegisterCommand("testnotifparislife", function()
    SendBrandNotif("Achat ~g~effectué")
end)
