function DrawCenteredText(msg, scale, outline)
    SetTextFont(4)
    SetTextScale(scale or 1.0, scale or 1.0)
    SetTextColour(255, 255, 255, 255)
    SetTextCentre(true)
    if outline then SetTextOutline() end
    BeginTextCommandDisplayText("STRING")
    AddTextComponentSubstringPlayerName(msg)
    EndTextCommandDisplayText(0.5, 0.45)
end

-- Palette alignée avec le reste du HUD (client/newRenvendication.lua)
local HUD_BG     = { 13, 19, 31 }
local HUD_ACCENT = { 220, 38, 38 }

local function DrawDangerBanner(title, subtitle)
    DrawRect(0.5, 0.135, 0.30, 0.075, HUD_BG[1], HUD_BG[2], HUD_BG[3], 210)
    DrawRect(0.5, 0.0995, 0.30, 0.004, HUD_ACCENT[1], HUD_ACCENT[2], HUD_ACCENT[3], 255)

    SetTextFont(4)
    SetTextProportional(1)
    SetTextScale(0.48, 0.48)
    SetTextColour(235, 60, 60, 255)
    SetTextCentre(true)
    SetTextOutline()
    BeginTextCommandDisplayText("STRING")
    AddTextComponentSubstringPlayerName(title)
    EndTextCommandDisplayText(0.5, 0.115)

    SetTextFont(4)
    SetTextProportional(1)
    SetTextScale(0.36, 0.36)
    SetTextColour(235, 238, 244, 255)
    SetTextCentre(true)
    SetTextOutline()
    BeginTextCommandDisplayText("STRING")
    AddTextComponentSubstringPlayerName(subtitle)
    EndTextCommandDisplayText(0.5, 0.148)
end

local GRACE_MS = 5000 -- 5 secondes
local NEAR_DIST = 500.0

CreateThread(function()
    while true do
        local sleep = 1000
        local now = GetGameTimer()
        local ped = PlayerPedId()
        local pCoords = GetEntityCoords(ped)

        if next(ActiveZones) ~= nil then
            for revId, z in pairs(ActiveZones) do
                local dist = #(pCoords - z.center)

                if dist < NEAR_DIST then
                    sleep = 5
                    DrawMarker(1, z.center.x, z.center.y, z.center.z - 1.0,
                        0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
                        z.radius * 2.0, z.radius * 2.0, 900.0,
                        255, 0, 0, 60, false, false, 2, false, nil, nil, false)
                end

                if now >= z.endsAt then
                    if z.blip then RemoveBlip(z.blip) end
                    if z.point then RemoveBlip(z.point) end
                    if z.pinId then exports.bulletin:Unpin(z.pinId) end
                    ActiveZones[revId] = nil
                else
                    local inside = (dist <= (z.radius + 0.0))

                    if inside then
                        if z.graceActive then
                            z.graceActive = false
                            z.graceEndsAt = nil
                            PlaySoundFrontend(-1, "CONFIRM_BEEP", "HUD_MINI_GAME_SOUNDSET", true)
                        end
                    else
                        if not z.graceActive then
                            z.graceActive = true
                            z.graceEndsAt = now + GRACE_MS
                            PlaySoundFrontend(-1, "ERROR", "HUD_AMMO_SHOP_SOUNDSET", true)
                        end

                        if z.graceActive and z.graceEndsAt then
                            sleep = 5
                            local leftMs = math.max(0, z.graceEndsAt - now)
                            local leftSec = math.ceil(leftMs / 1000)

                            DrawDangerBanner("⚠ HORS ZONE", ("Rentre dans la zone dans %ds"):format(leftSec))

                            if leftMs <= 0 then
                                TriggerServerEvent("revendication:leaveZone", revId)
                                if z.blip then RemoveBlip(z.blip) end
                                if z.point then RemoveBlip(z.point) end
                                if z.pinId then exports.bulletin:Unpin(z.pinId) end
                                ActiveZones[revId] = nil
                            end
                        end
                    end
                end
            end
        end

        Wait(sleep)
    end
end)


local lastAliveState = true
local sendCooldown = 0

CreateThread(function()
    while true do
        local sleep = 1000 -- 1 check par seconde suffit
        local alive = Config.CheckIfPlayerDie(GetPlayerServerId(PlayerId()))
        local now = GetGameTimer()

        if now >= sendCooldown then
            if alive ~= lastAliveState then
                if ActiveZones and next(ActiveZones) ~= nil then
                    for revId, _ in pairs(ActiveZones) do
                        TriggerServerEvent('revendication:setAliveState', revId, alive)
                    end
                else
                    TriggerServerEvent('revendication:setAliveState', nil, alive)
                end

                lastAliveState = alive
                sendCooldown = now + 400
            end
        end

        Wait(sleep)
    end
end)
