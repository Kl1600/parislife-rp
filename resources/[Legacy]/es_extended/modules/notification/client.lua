---Shows a notification
---@param notifyText string | table<number, string> if the type of passed value is table, the first element reflects the title and the second one reflects the message
---@param notifyType? "success" | "error" | "inform" | "info"
---@param notifyDuration? number | integer
---@param notifyExtra? table ox_lib's notify related properties such as position, style, icon, and iconColor and title
-- =====================================================================
--  ParislifeRP : notifications ESX -> dNotif (style « Parislife RP »)
--  Si dNotif n'est pas démarré, on repasse sur bulletin comme avant.
--  Codes couleur gardés : ~g~ vert, ~r~ rouge, ~b~ bleu, ~o~ orange, ~y~ jaune, ~s~/~w~ blanc
-- =====================================================================
local DNOTIF_TIME = 5000
local DNOTIF_SUBTITLE = "Général"

local function DNotifReady()
    return GetResourceState("dNotif") == "started"
end

-- Titre / sous-titre : texte simple (sans codes couleur)
local function CleanLabel(text)
    if text == nil then return nil end
    text = tostring(text):gsub("~[%a]~", ""):gsub("^%s+", ""):gsub("%s+$", "")
    if text == "" then return nil end
    return text
end

local function CleanMessage(msg)
    return (tostring(msg or ""):gsub("~n~", "\n"))
end

function ESX.ShowNotification(notifyText, notifyType, notifyDuration, notifyExtra) ---@diagnostic disable-line: duplicate-set-field
    if not DNotifReady() then
        return exports.bulletin:Send(notifyText, notifyDuration or nil)
    end

    local subtitle, message = nil, notifyText
    if type(notifyText) == "table" then -- { titre, message }
        subtitle, message = notifyText[1], notifyText[2]
    end
    if type(notifyExtra) == "table" and notifyExtra.title then
        subtitle = notifyExtra.title
    end

    exports.dNotif:SendBrandNotif(CleanMessage(message), tonumber(notifyDuration) or DNOTIF_TIME,
        CleanLabel(subtitle) or DNOTIF_SUBTITLE)
end

---Shows an advanced GTA-based type notification
---@param sender string
---@param subject string
---@param msg string
---@param textureDict string
---@param iconType number
---@param flash? boolean
---@param saveToBrief? boolean
---@param hudColorIndex? number
function ESX.ShowAdvancedNotification(sender, subject, msg, textureDict, iconType, flash, saveToBrief, hudColorIndex)
    if not DNotifReady() then
        return exports.bulletin:SendAdvanced(msg, sender, subject, textureDict)
    end

    -- titre = expéditeur, sous-titre = sujet, logo = icône GTA convertie en image dNotif
    local logo = ESX.DNotifLogos and textureDict and ESX.DNotifLogos[tostring(textureDict):upper()] or nil
    exports.dNotif:SendBrandNotif(CleanMessage(msg), 8000,
        CleanLabel(subject) or DNOTIF_SUBTITLE, CleanLabel(sender), logo)
end

---Shows a GTA-based type help notification
---@param msg string
---@param thisFrame? boolean
---@param beep? boolean
---@param duration? number
function ESX.ShowHelpNotification(msg, thisFrame, beep, duration)
    AddTextEntry("esxHelpNotification", msg)

    if thisFrame then
        DisplayHelpTextThisFrame("esxHelpNotification", false)
    else
        if beep == nil then beep = true end

        BeginTextCommandDisplayHelp("esxHelpNotification")
        EndTextCommandDisplayHelp(0, false, beep, duration or -1)
    end
end

---Shows a GTA-based type floating help notification
---@param msg string
---@param coords vector3
function ESX.ShowFloatingHelpNotification(msg, coords)
    AddTextEntry("esxFloatingHelpNotification", msg)
    SetFloatingHelpTextWorldPosition(1, coords.x, coords.y, coords.z)
    SetFloatingHelpTextStyle(1, 1, 2, -1, 3, 0)
    BeginTextCommandDisplayHelp("esxFloatingHelpNotification")
    EndTextCommandDisplayHelp(2, false, false, -1)
end

ESX.RegisterSafeEvent("esx:showNotification", function(value)
    TriggerEvent("esx:showNotification", value.message, value.type, value.duration, value.extra)
end)

ESX.RegisterSafeEvent("esx:showAdvancedNotification", function(value)
    TriggerEvent("esx:showAdvancedNotification", value.sender, value.subject, value.message, value.textureDict, value.iconType, value.flash, value.saveToBrief, value.hudColorIndex)
end)

ESX.RegisterSafeEvent("esx:showHelpNotification", function(value)
    TriggerEvent("esx:showHelpNotification", value.message, value.thisFrame, value.beep, value.duration)
end)

RegisterNetEvent("esx:showNotification")
RegisterNetEvent("esx:showHelpNotification")
RegisterNetEvent("esx:showAdvancedNotification")

AddEventHandler("esx:showNotification", ESX.ShowNotification)
AddEventHandler("esx:showHelpNotification", ESX.ShowHelpNotification)
AddEventHandler("esx:showAdvancedNotification", ESX.ShowAdvancedNotification)
