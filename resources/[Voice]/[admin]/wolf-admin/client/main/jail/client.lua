local isInJail = false
local jailEndTime = 0
local jailReason = nil
local jailAdmin = nil -- staff qui a mis le jail
local jailAdminGrade = nil -- et son grade
local jailCoords = nil
local jailRemainingSeconds = 0

local jailMenu = nil
local jailMenuVisible = false

local JailTenue = {
    ["h"] = {
        ['tshirt_1'] = 15,
        ['tshirt_2'] = 0,
        ['torso_1'] = 345,
        ['torso_2'] = 0,
        ['mask_1'] = 0,
        ['mask_2'] = 0,
        ['helmet_1'] = -1,
        ['helmet_2'] = 0,
        ['pants_1'] = 27,
        ['pants_2'] = 2,
        ['shoes_1'] = 51,
        ['shoes_2'] = 0,
        ['arms'] = 0,
        ['arms_2'] = 0,
        ['decals_1'] = 1,
        ['decals_2'] = 0,
    },
    ["f"] = {
        ['tshirt_1'] = 14,
        ['tshirt_2'] = 0,
        ['torso_1'] = 180,
        ['torso_2'] = 3,
        ['pants_1'] = 79,
        ['pants_2'] = 3,
        ['shoes_1'] = 58,
        ['shoes_2'] = 3,
        ['helmet_1'] = 91,
        ['helmet_2'] = 3,
    }
}

local function clampSeconds(seconds)
    seconds = tonumber(seconds) or 0
    if seconds < 0 then
        return 0
    end

    return math.floor(seconds)
end

local function ensureJailMenu()
    if jailMenu then
        return
    end

    jailMenu = RageUI.CreateMenu("Prison", "D\195\169tention en cours")
    jailMenu.Closable = false
    jailMenu:DisplayNavigation(false)
    jailMenu:DisplayInstructionalButton(false)
    jailMenu:DisplayPageCounter(false)
end

local function closeJailMenu()
    if not jailMenuVisible then
        return
    end

    jailMenuVisible = false
    RageUI.Visible(jailMenu, false)
end

local function formatRemaining(seconds)
    seconds = clampSeconds(seconds)

    local hours = math.floor(seconds / 3600)
    local minutes = math.floor((seconds % 3600) / 60)
    local secs = seconds % 60

    if hours > 0 then
        return string.format("%02d:%02d:%02d", hours, minutes, secs)
    end

    return string.format("%02d:%02d", minutes, secs)
end

local function openJailMenu()
    ensureJailMenu()

    if jailMenuVisible then
        return
    end

    jailMenuVisible = true
    RageUI.Visible(jailMenu, true)

    Citizen.CreateThread(function()
        while jailMenuVisible do
            Citizen.Wait(0)

            RageUI.IsVisible(jailMenu, function()
                RageUI.Separator("Temps restant : ~b~" .. formatRemaining(jailRemainingSeconds))
                RageUI.Separator("Raison : ~y~" .. (jailReason or "Aucune"))
                RageUI.Separator("Jail par : ~o~" .. (jailAdmin or "Inconnu")
                    .. (jailAdminGrade and (" ~s~(~b~" .. jailAdminGrade .. "~s~)") or ""))
                RageUI.Separator("~r~Vous ne pouvez pas quitter la prison.")
            end)
        end
    end)
end

RegisterNetEvent('WolfAdmin:TpPrison')
AddEventHandler('WolfAdmin:TpPrison', function(time, coords, reason, releaseTimestamp, serverTimestamp, admin, adminGrade)
    local secondsRemaining = clampSeconds(time)

    if releaseTimestamp and serverTimestamp then
        secondsRemaining = clampSeconds(releaseTimestamp - serverTimestamp)
    end

    isInJail = true
    -- ParislifeRP : la voix (pma-voice) reste active en jail : on peut parler aux joueurs à proximité
    pcall(function() exports['pma-voice']:resetProximityCheck() end)
    jailReason = (type(reason) == "string" and reason ~= "" and reason) or "Aucune"
    jailAdmin = (type(admin) == "string" and admin ~= "" and admin) or "Inconnu"
    jailAdminGrade = (type(adminGrade) == "string" and adminGrade ~= "" and adminGrade) or nil
    jailCoords = vector3(coords.x, coords.y, coords.z)
    jailEndTime = GetGameTimer() + (secondsRemaining * 1000)
    jailRemainingSeconds = secondsRemaining

    TriggerEvent("WolfAdmin:ForceDisableNoClip")

    local playerPed = PlayerPedId()
    SetEntityCoords(playerPed, jailCoords.x, jailCoords.y, jailCoords.z, true, false, false, false)

    local jailSkin = JailTenue[gettype()]
    if jailSkin then
        for k, v in pairs(jailSkin) do
            TriggerEvent('skinchanger:change', k, v)
        end
    end

    openJailMenu()

    Citizen.CreateThread(function()
        while isInJail do
            Citizen.Wait(500)

            local playerPed = PlayerPedId()
            local playerCoords = GetEntityCoords(playerPed)

            if jailCoords and #(playerCoords - jailCoords) > 50.0 then
                SetEntityCoords(playerPed, jailCoords.x, jailCoords.y, jailCoords.z, true, false, false, false)
            end

            local remainingTime = clampSeconds((jailEndTime - GetGameTimer()) / 1000)

            if remainingTime > 0 then
                jailRemainingSeconds = remainingTime
            else
                isInJail = false
                exports["wolf-admin"]:GetAllFunction('WolfAdmin:unJail')
                resetPlayerSkin()
            end
        end

        if not isInJail then
            closeJailMenu()
        end
    end)
end)

exports("isInJail", function()
    return isInJail
end)

RegisterNetEvent("WolfAdmin:unJail")
AddEventHandler("WolfAdmin:unJail", function()
    isInJail = false
    exports['pma-voice']:resetProximityCheck()
    jailEndTime = 0
    jailCoords = nil
    jailReason = nil
    jailAdmin = nil
    jailAdminGrade = nil
    jailRemainingSeconds = 0
    closeJailMenu()
    resetPlayerSkin()
end)
