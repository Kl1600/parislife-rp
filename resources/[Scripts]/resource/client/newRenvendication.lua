local ActiveGF = {}         -- [revId] = { center=vec3|{x,y,z}, radius=number, outSince=nil }
local GFEliminated = {}     -- [revId] = true
local GFScore = {}          -- [revId] = { atkJob, defJob, atkAlive, defAlive, atkTotal, defTotal, shrinking }
local GFEndTimer = {}       -- [revId] = GetGameTimer() ms when GF ends
local GFShrinkStart = {}    -- [revId] = GetGameTimer() when shrink started
local GFShrinkDuration = {} -- [revId] = seconds
local attackerWarnedAt = {} -- [revId] = GetGameTimer() du dernier avertissement (limite 10m attaquant)

local function StopGFZone(revId)
    ActiveGF[revId] = nil
    GFEliminated[revId] = nil
    GFScore[revId] = nil
    GFEndTimer[revId] = nil
    GFShrinkStart[revId] = nil
    GFShrinkDuration[revId] = nil
    attackerWarnedAt[revId] = nil
end

local function _mergePoints()
    local idx = {}
    if Config.RevPoints then
        for _, p in ipairs(Config.RevPoints) do
            if p.id and p.coords then
                idx[p.id] = {
                    id     = p.id,
                    name   = p.name or p.id,
                    coords = p.coords,
                    radius = p.radius or (Config.Rev and Config.Rev.DefaultRadius or 60.0)
                }
            end
        end
    end
    if Config.Points then
        for _, p in ipairs(Config.Points) do
            if p.id and p.coords and not idx[p.id] then
                idx[p.id] = {
                    id     = p.id,
                    name   = p.name or p.id,
                    coords = p.coords,
                    radius = p.radius or (Config.Rev and Config.Rev.DefaultRadius or 60.0)
                }
            end
        end
    end
    return idx
end

local function _getPointsInArea(origin, maxDist)
    local out = {}
    local all = _mergePoints()
    local r = maxDist or 5.0
    for id, p in pairs(all) do
        if #(origin - p.coords) <= r then
            out[id] = p
        end
    end
    return next(out) and out or nil
end

if not Config.GetPointsInArea then
    Config.GetPointsInArea = _getPointsInArea
end

-- ===================== HUD Drawing =====================

-- Palette commune, alignée avec le thème du menu (fond sombre + rouge).
local HUD = {
    bg      = { 13, 19, 31 },
    accent  = { 220, 38, 38 },   -- rouge (danger / combat)
    safe    = { 34, 197, 94 },   -- vert (zone ok)
    warn    = { 245, 185, 66 },  -- ambre (urgence / temps)
    text    = { 235, 238, 244 },
    muted   = { 150, 158, 172 },
}

local function DrawPanelBg(cx, cy, w, h, alpha)
    DrawRect(cx, cy, w, h, HUD.bg[1], HUD.bg[2], HUD.bg[3], alpha or 205)
end

local function DrawAccentBar(cx, cy, w, h, color)
    color = color or HUD.accent
    DrawRect(cx, cy, w, h, color[1], color[2], color[3], 255)
end

local function DrawHudLine(txt, scale, x, y, r, g, b, font)
    SetTextFont(font or 4)
    SetTextProportional(1)
    SetTextScale(scale or 0.35, scale or 0.35)
    SetTextColour(r or HUD.text[1], g or HUD.text[2], b or HUD.text[3], 255)
    SetTextOutline()
    SetTextCentre(true)
    SetTextEntry("STRING")
    AddTextComponentString(txt)
    DrawText(x or 0.5, y)
end

local function DrawHudTextCenter(txt, scale, y)
    DrawHudLine(txt, scale, 0.5, y or 0.08)
end

local function DrawHudText(txt, scale, x, y, r, g, b)
    DrawHudLine(txt, scale, x or 0.5, y or 0.08, r, g, b)
end

-- =====================================================================
--  BARRE COMPACTE (même style que la barre staff de wolf-admin)
--  [PASTILLE] TEXTE | 3/5 TEXTE | 12:34 ...
-- =====================================================================
local BAR = {
    y      = 0.085,  -- position verticale de la barre principale (0 = haut de l'écran)
    scale  = 0.34,   -- taille du texte
    font   = 4,      -- police condensée de GTA
    h      = 0.030,  -- hauteur de la barre
    pad    = 0.006,  -- marge intérieure gauche / droite
    gap    = 0.004,  -- espace entre deux éléments
    sepW   = 0.008,  -- largeur occupée par un séparateur
    bg     = { 2, 2, 2, 102 },   -- même transparence que les menus Parislife (0.4)
}

local COLORS = {
    white = { 232, 234, 240 },
    red   = { 227, 38, 46 },
    blue  = { 59, 156, 255 },
    navy  = { 15, 36, 99 },      -- bleu foncé Parislife
    green = { 74, 222, 128 },
    amber = { 245, 185, 66 },
    dark  = { 30, 6, 6 },
}

local function TextWidth(txt, scale)
    BeginTextCommandGetWidth("STRING")
    AddTextComponentSubstringPlayerName(txt)
    SetTextFont(BAR.font)
    SetTextScale(scale, scale)
    return EndTextCommandGetWidth(true)
end

local function DrawBarText(txt, x, y, scale, col)
    SetTextFont(BAR.font)
    SetTextProportional(1)
    SetTextScale(scale, scale)
    SetTextColour(col[1], col[2], col[3], 255)
    SetTextJustification(1)
    SetTextDropShadow()
    BeginTextCommandDisplayText("STRING")
    AddTextComponentSubstringPlayerName(txt)
    EndTextCommandDisplayText(x, y)
end

-- items = { { text = "REPORT", color = COLORS.white, pill = COLORS.red }, "sep", ... }
local function DrawCompactBar(items, y, scale)
    y = y or BAR.y
    scale = scale or BAR.scale
    local k = scale / BAR.scale            -- tout grandit avec la taille du texte
    local h = BAR.h * k
    local pillPad = 0.004 * k

    local total = 0
    for i, it in ipairs(items) do
        if it == "sep" then
            it = { sep = true }
            items[i] = it
        end
        if it.sep then
            it._w = BAR.sepW * k
        else
            it._w = TextWidth(it.text, scale) + (it.pill and pillPad * 2 or 0)
        end
        total = total + it._w + (i > 1 and BAR.gap * k or 0)
    end

    local width = total + BAR.pad * 2 * k
    DrawRect(0.5, y, width, h, BAR.bg[1], BAR.bg[2], BAR.bg[3], BAR.bg[4])

    local x = 0.5 - total / 2
    local ty = y - h * 0.5 + (h - scale * 0.058) * 0.5
    for i, it in ipairs(items) do
        if i > 1 then x = x + BAR.gap * k end
        if it.sep then
            DrawRect(x + it._w / 2, y, 0.0012, h * 0.45, 255, 255, 255, 115)
        else
            if it.pill then
                DrawRect(x + it._w / 2, y, it._w, h * 0.72, it.pill[1], it.pill[2], it.pill[3], 255)
                DrawBarText(it.text, x + pillPad, ty, scale, it.color or COLORS.white)
            else
                DrawBarText(it.text, x, ty, scale, it.color or COLORS.white)
            end
        end
        x = x + it._w
    end
end

local function FormatTimer(seconds)
    if seconds <= 0 then return "0:00" end
    local m = math.floor(seconds / 60)
    local s = math.floor(seconds % 60)
    return ("%d:%02d"):format(m, s)
end

-- ===================== Sound Helpers =====================

local function PlayGFSound(soundName, soundSet)
    PlaySoundFrontend(-1, soundName, soundSet or "HUD_FRONTEND_DEFAULT_SOUNDSET", true)
end

-- ===================== Nearby Point Detection =====================

local nearbyPoint = nil
local nearbyPointId = nil

Citizen.CreateThread(function()
    while true do
        local ped = PlayerPedId()
        local myCoords = GetEntityCoords(ped)
        local near = Config.GetPointsInArea(myCoords, 20.0)

        if near then
            local closestDist = 999
            local closestPoint = nil
            local closestId = nil

            for k, v in pairs(near) do
                local dist = #(myCoords - v.coords)
                if dist < closestDist then
                    closestDist = dist
                    closestPoint = v
                    closestId = k
                end
            end

            nearbyPoint = closestPoint
            nearbyPointId = closestId
        else
            nearbyPoint = nil
            nearbyPointId = nil
        end

        if nearbyPoint then
            Citizen.Wait(200)
        else
            Citizen.Wait(1000)
        end
    end
end)

-- Bulle « E Attaque de zone » au-dessus du point (même style que les autres menus)
local attackPromptVisible = false

local function HideAttackPrompt()
    if attackPromptVisible then
        SendNUIMessage({ type = "prompt:hide" })
        attackPromptVisible = false
    end
end

local function ShowAttackPrompt(coords, name)
    local onScreen, x, y = GetScreenCoordFromWorldCoord(coords.x, coords.y, coords.z + 1.0)
    if not onScreen or IsNuiFocused() then return HideAttackPrompt() end
    SendNUIMessage({ type = "prompt:show", x = x, y = y, key = "E", label = "Attaque de zone", name = name })
    attackPromptVisible = true
end

Citizen.CreateThread(function()
    while true do
        if nearbyPoint then
            local ped = PlayerPedId()
            local myCoords = GetEntityCoords(ped)
            local v = nearbyPoint
            local k = nearbyPointId
            local distance = #(myCoords - v.coords)

            if distance < 15.0 then
                DrawMarker(
                    1, v.coords.x, v.coords.y, v.coords.z,
                    0.0, 0.0, 0.0, 0.0, 0.0, 0.0,
                    2.0, 2.0, 0.2,
                    255, 0, 0, 50,
                    false, true, 2, false, nil, nil, false
                )

                ShowAttackPrompt(v.coords, v.name or k)

                if distance < 2.0 and IsControlJustReleased(0, 38) then
                    HideAttackPrompt()
                    TriggerServerEvent("revendication:startAttack", k)
                    Citizen.Wait(1000)
                end

                Citizen.Wait(0)
            else
                HideAttackPrompt()
                Citizen.Wait(100)
            end
        else
            HideAttackPrompt()
            Citizen.Wait(500)
        end
    end
end)


local RevBlips = {}

local function ClearRevBlips(revId)
    local b = RevBlips[revId]
    if not b then return end
    if b.area and DoesBlipExist(b.area) then RemoveBlip(b.area) end
    if b.point and DoesBlipExist(b.point) then RemoveBlip(b.point) end
    RevBlips[revId] = nil
end

local DefenderDeadlines = {}
local IsDefenderView    = {}


local WaitingZones = {} -- [revId] = { center=vector3, radius=number, notified=bool }

RegisterNetEvent("revendication:createZoneV2")
AddEventHandler("revendication:createZoneV2", function(revId, data)
    local center = data.center
    local radius = data.radius or (Config.Rev and Config.Rev.DefaultZoneRadius or Config.Rev.DefaultRadius or 60.0)
    TriggerServerEvent('InteractSound_SV:PlayOnSource', 'attack', 1.0)
    local blip = AddBlipForRadius(center.x, center.y, center.z, radius)
    SetBlipHighDetail(blip, true)
    SetBlipColour(blip, 1)
    SetBlipAlpha(blip, 128)

    local point = AddBlipForCoord(center.x, center.y, center.z)
    SetBlipSprite(point, 305)
    SetBlipDisplay(point, 4)
    SetBlipScale(point, 1.1)
    SetBlipColour(point, 1)
    SetBlipAsShortRange(point, false)
    BeginTextCommandSetBlipName("STRING")
    AddTextComponentString("⚔️ Revendication: " .. (data.pointName or ""))
    EndTextCommandSetBlipName(point)

    ClearRevBlips(revId)
    RevBlips[revId] = { area = blip, point = point }

    DefenderDeadlines[revId] = GetGameTimer() + (tonumber(data.joinEndsInSec or 0) or 0) * 1000

    local centerVec = vector3(center.x + 0.0, center.y + 0.0, center.z + 0.0)
    -- Le suivi (WaitingZones/IsDefenderView) doit démarrer AVANT ShowBigMessage,
    -- car ShowBigMessage bloque pendant ~35s : si on le mettait après, la limite
    -- de déplacement des attaquants ne s'activerait qu'après ce délai.
    WaitingZones[revId] = {
        center = centerVec,
        radius = radius,
        notified = false,
    }

    if data.isAttacker then
        IsDefenderView[revId] = false
        ShowBigMessage("Attaque de zone (" .. data.pointName .. ")",
            "Vous êtes en pleine attaque, préparez-vous à une défense")
    else
        IsDefenderView[revId] = true
        local title = "Attaque de zone (" .. data.pointName .. ")"
        local msg = data.pointName .. " est attaquée ! Vous avez 20 minutes pour la défendre"
        ShowBigMessage(title, msg)
    end
end)

Citizen.CreateThread(function()
    while true do
        local hasWaiting = false
        for revId, wz in pairs(WaitingZones) do
            hasWaiting = true
            if ActiveGF[revId] then
                WaitingZones[revId] = nil
                attackerWarnedAt[revId] = nil
                goto continueWZ
            end

            local ped = PlayerPedId()
            local myCoords = GetEntityCoords(ped)
            local dist = #(myCoords - wz.center)
            local inside = dist <= wz.radius

            if inside and not wz.notified then
                wz.notified = true
                TriggerServerEvent("revendication:playerInZone", revId)
            elseif not inside then
                wz.notified = false
            end

            if inside then
                TriggerServerEvent("revendication:playerInZone", revId)
            end

            ::continueWZ::
        end

        if hasWaiting then
            Citizen.Wait(3000)
        else
            Citizen.Wait(1000)
        end
    end
end)


RegisterNetEvent("revendication:removeZone")
AddEventHandler("revendication:removeZone", function(revId, reason)
    StopGFZone(revId)
    ClearRevBlips(revId)
    DefenderDeadlines[revId] = nil
    IsDefenderView[revId]    = nil
    WaitingZones[revId]      = nil
end)

RegisterNetEvent("revendication:youEliminated")
AddEventHandler("revendication:youEliminated", function(revId, reason)
    GFEliminated[revId] = true
    PlayGFSound("LOSER", "HUD_AWARDS")
    StopGFZone(revId)
    ClearRevBlips(revId)
    DefenderDeadlines[revId] = nil
    IsDefenderView[revId]    = nil
    WaitingZones[revId]      = nil
end)


local function vec3_from_any(c)
    if type(c) == "vector3" then return c end
    return vector3(c.x + 0.0, c.y + 0.0, c.z + 0.0)
end

local function StartGFZone(revId, center, radius)
    ActiveGF[revId] = {
        center = center,
        radius = radius or (Config.Rev and Config.Rev.DefaultRadius or 60.0),
        outSince = nil,
        originalRadius =
            radius or (Config.Rev and Config.Rev.DefaultRadius or 60.0)
    }
end


function ShowBigMessage(title, subtitle)
    ClearPrints()
    ClearBrief()
    ClearAllHelpMessages()

    local displayTime = GetGameTimer() + 35000

    local subtitleClean = subtitle
    local r, g, b = HUD.text[1], HUD.text[2], HUD.text[3]
    if subtitle:find("~g~") then
        subtitleClean = subtitle:gsub("~g~", "")
        r, g, b = HUD.safe[1], HUD.safe[2], HUD.safe[3]
    elseif subtitle:find("~r~") then
        subtitleClean = subtitle:gsub("~r~", "")
        r, g, b = HUD.accent[1], HUD.accent[2], HUD.accent[3]
    elseif subtitle:find("~b~") then
        subtitleClean = subtitle:gsub("~b~", "")
        r, g, b = 90, 160, 255
    end

    local isDefense = subtitle:find("défendre") ~= nil
    local titleTxt = string.upper((title:gsub("~%a~", "")))
    local subTxt = string.upper(subtitleClean)

    while GetGameTimer() < displayTime do
        Wait(0)
        DrawCompactBar({
            { text = isDefense and "DÉFENSE" or "ATTAQUE", color = COLORS.white, pill = isDefense and COLORS.navy or COLORS.red },
            { text = titleTxt, color = COLORS.white },
            "sep",
            { text = subTxt, color = { r, g, b } },
        }, 0.14, 0.42)
    end
end

Citizen.CreateThread(function()
    local outGrace = 25.0
    while true do
        local has = false
        for revId, gf in pairs(ActiveGF) do
            has = true

            local ped = PlayerPedId()
            if not IsEntityVisible(ped) then
                goto skipGF
            end

            local center = vec3_from_any(gf.center)

            local currentRadius = gf.radius
            if GFShrinkStart[revId] and GFShrinkDuration[revId] then
                local elapsed = (GetGameTimer() - GFShrinkStart[revId]) / 1000.0
                local progress = math.min(elapsed / GFShrinkDuration[revId], 1.0)
                local minRadius = (gf.originalRadius or gf.radius) * 0.4
                currentRadius = gf.radius - (gf.radius - minRadius) * progress
                gf._currentRadius = currentRadius
            end

            DrawMarker(
                28,
                center.x, center.y, center.z,
                0.0, 0.0, 0.0,
                0.0, 0.0, 0.0,
                currentRadius * 2.0, currentRadius * 2.0, currentRadius * 2.0,
                255, 0, 0, 80,
                false, true, 2, false, nil, nil, false
            )

            local pC     = GetEntityCoords(ped)
            local dist   = #(pC - center)
            local inZone = dist <= currentRadius

            -- Barre de combat compacte : [COMBAT] | ATK x/y | DEF x/y | 12:34 | DANS LA ZONE
            local items = { { text = "COMBAT", color = COLORS.white, pill = COLORS.red } }

            local score = GFScore[revId]
            if score then
                -- chaque camp ne voit que son propre effectif
                local iAmDefender = IsDefenderView[revId]
                local atkLabel = tostring(score.atkJob):upper()
                local defLabel = tostring(score.defJob):upper()
                local atkVal = iAmDefender and "?" or ("%d/%d"):format(score.atkAlive or 0, score.atkTotal or 0)
                local defVal = iAmDefender and ("%d/%d"):format(score.defAlive or 0, score.defTotal or 0) or "?"
                items[#items + 1] = "sep"
                items[#items + 1] = { text = atkVal, color = COLORS.red }
                items[#items + 1] = { text = atkLabel, color = COLORS.white }
                items[#items + 1] = "sep"
                items[#items + 1] = { text = defVal, color = COLORS.blue }
                items[#items + 1] = { text = defLabel, color = COLORS.white }
            end

            local endT = GFEndTimer[revId]
            if endT then
                local remaining = (endT - GetGameTimer()) / 1000.0
                if remaining < 0 then remaining = 0 end
                local tCol = remaining <= 120 and COLORS.red or (remaining <= 300 and COLORS.amber or COLORS.white)
                items[#items + 1] = "sep"
                items[#items + 1] = { text = FormatTimer(remaining), color = tCol }
                if GFShrinkStart[revId] then
                    items[#items + 1] = { text = "ZONE SE RÉDUIT", color = COLORS.amber }
                end
            end

            items[#items + 1] = "sep"
            if inZone then
                items[#items + 1] = { text = "DANS LA ZONE", color = COLORS.green }
            else
                items[#items + 1] = { text = ("HORS ZONE %.0fM"):format(dist - currentRadius), color = COLORS.red }
            end

            DrawCompactBar(items)

            if not inZone and gf.outSince then
                local outFor = (GetGameTimer() - gf.outSince) / 1000.0
                DrawCompactBar({
                    { text = "!", color = COLORS.white, pill = COLORS.red },
                    { text = ("RETOURNE DANS LA ZONE : %.0fS"):format(math.max(0, outGrace - outFor)), color = COLORS.white },
                }, BAR.y + BAR.h + 0.008)
            end

            if inZone then
                gf.outSince = nil
            else
                if not gf.outSince then gf.outSince = GetGameTimer() end
                local outFor = (GetGameTimer() - gf.outSince) / 1000.0
                if outFor >= outGrace and not GFEliminated[revId] then
                    TriggerServerEvent("revendication:leaveZone", revId)
                    GFEliminated[revId] = true
                    StopGFZone(revId)
                    ClearRevBlips(revId)
                end
            end

            local isDead = Config.CheckIfPlayerDie(GetPlayerServerId(PlayerId()))
            if isDead and not GFEliminated[revId] then
                TriggerServerEvent("revendication:setAliveState", revId, false)
                GFEliminated[revId] = true
                StopGFZone(revId)
                ClearRevBlips(revId)
                Citizen.Wait(1000)
            end

            ::skipGF::
        end
        Citizen.Wait(has and 0 or 300)
    end
end)

-- ===================== Limite de déplacement pour les attaquants =====================
-- Pendant la fenêtre d'attente (le temps que les défenseurs arrivent dans la
-- zone, juste après le lancement de l'attaque), les attaquants ne peuvent pas
-- s'éloigner de plus de 10m du centre de la zone (empêche de prendre des
-- positions à distance avant même que le combat ne commence).
-- Une fois le combat (GF) lancé, cette limite ne s'applique plus.
-- Les défenseurs ne sont pas concernés.
--
-- On fige le joueur (au lieu de le téléporter en arrière) pour un rendu net,
-- sans à-coups. Le freeze est bref et relâché aussitôt : s'il continue à
-- pousser vers l'avant, ça se redéclenche immédiatement (effet "mur solide"),
-- et s'il recule, il repart librement.
--
-- On affiche aussi, pour les attaquants uniquement, le compte à rebours avant
-- que la revendication ne leur soit automatiquement attribuée si aucun
-- défenseur ne se présente à temps (Config.Rev.JoinMinutes).
local ATTACKER_MAX_DIST = 10.0
local ATTACKER_FREEZE_MS = 150

-- ParislifeRP : la limite ne s'applique qu'aux attaquants DÉJÀ arrivés au centre
-- de la zone. Avant, tout le groupe attaquant (même à l'autre bout de la carte)
-- était replacé à 10 m du centre au lancement de l'attaque = téléporté sur la zone.
local attackerArrived = {} -- [revId] = true une fois le joueur entré dans les 10 m

Citizen.CreateThread(function()
    while true do
        local hasAttacker = false

        for revId, wz in pairs(WaitingZones) do
            if IsDefenderView[revId] == false then
                hasAttacker = true

                local ped = PlayerPedId()
                local center = wz.center
                local pCoords = GetEntityCoords(ped)
                -- Distance horizontale uniquement (X/Y) : on ignore l'altitude pour
                -- éviter tout souci sur les points en hauteur (toits, mapping custom).
                local dx, dy = pCoords.x - center.x, pCoords.y - center.y
                local dist = math.sqrt(dx * dx + dy * dy)

                -- Compte à rebours : temps restant avant attribution automatique
                local deadline = DefenderDeadlines[revId]
                if deadline and deadline > 0 then
                    local remaining = math.floor((deadline - GetGameTimer()) / 1000)
                    if remaining > 0 then
                        DrawCompactBar({
                            { text = "ATTAQUE", color = COLORS.white, pill = COLORS.red },
                            { text = "AUCUN DÉFENSEUR", color = COLORS.white },
                            "sep",
                            { text = "ZONE À VOUS DANS", color = COLORS.white },
                            { text = FormatTimer(remaining), color = COLORS.amber },
                        })
                    end
                end

                if dist <= ATTACKER_MAX_DIST then
                    attackerArrived[revId] = true
                end

                if dist > ATTACKER_MAX_DIST and attackerArrived[revId] then
                    local now = GetGameTimer()
                    if not attackerWarnedAt[revId] or (now - attackerWarnedAt[revId]) > 3000 then
                        attackerWarnedAt[revId] = now
                        IllegalNotify("~r~Attaquant : impossible de s'éloigner de plus de 10m en attendant les défenseurs !")
                    end

                    -- Ramène pile à la limite en horizontal seulement (jamais plus
                    -- loin, donc pas de dérive possible). On recalcule la hauteur
                    -- réelle du sol/toit à la nouvelle position (au lieu de garder
                    -- l'ancienne Z), pour éviter d'incruster le joueur dans une
                    -- pente/un toit et déclencher une correction physique brutale
                    -- vers le haut.
                    local nx, ny = dx / dist, dy / dist
                    local clampedX = center.x + nx * ATTACKER_MAX_DIST
                    local clampedY = center.y + ny * ATTACKER_MAX_DIST

                    local groundZ = pCoords.z
                    local found, gz = GetGroundZFor_3dCoord(clampedX, clampedY, pCoords.z + 5.0, false)
                    if found then
                        groundZ = gz + 0.05
                    end

                    SetEntityCoords(ped, clampedX, clampedY, groundZ, false, false, false, false)

                    FreezeEntityPosition(ped, true)
                    Citizen.Wait(ATTACKER_FREEZE_MS)
                    FreezeEntityPosition(ped, false)
                end
            end
        end

        Citizen.Wait(hasAttacker and 0 or 500)
    end
end)

-- ===================== GF Start Event =====================

RegisterNetEvent("revendication:startGF")
AddEventHandler("revendication:startGF", function(revId, data)
    if not data or not data.center then return end
    WaitingZones[revId] = nil -- Stop waiting phase tracking, GF is starting
    attackerWarnedAt[revId] = nil
    attackerArrived[revId] = nil
    StartGFZone(revId, data.center, data.radius)

    -- Initialize score from GF start data
    if data.gfRemaining then
        GFEndTimer[revId] = GetGameTimer() + (data.gfRemaining * 1000)
        GFScore[revId] = {
            atkJob    = data.atkJob or "ATK",
            defJob    = data.defJob or "DEF",
            atkAlive  = data.atkTotal or 0,
            defAlive  = data.defTotal or 0,
            atkTotal  = data.atkTotal or 0,
            defTotal  = data.defTotal or 0,
            shrinking = false,
        }
    end

    -- GF start sound
    PlayGFSound("MP_5_SECOND_TIMER", "HUD_FRONTEND_DEFAULT_SOUNDSET")
    Citizen.Wait(500)
    PlayGFSound("FLIGHT_SCHOOL_LESSON_PASSED", "HUD_AWARDS")
end)

-- ===================== Score Update Event =====================

RegisterNetEvent("revendication:gfScoreUpdate")
AddEventHandler("revendication:gfScoreUpdate", function(revId, scoreData)
    if scoreData.gfRemaining then
        GFEndTimer[revId] = GetGameTimer() + (scoreData.gfRemaining * 1000)
        scoreData.gfRemaining = nil
    end
    GFScore[revId] = scoreData
end)

-- ===================== Zone Shrink Event =====================

RegisterNetEvent("revendication:gfZoneShrink")
AddEventHandler("revendication:gfZoneShrink", function(revId, durationSec)
    GFShrinkStart[revId] = GetGameTimer()
    GFShrinkDuration[revId] = durationSec or 120
    PlayGFSound("TIMER_STOP", "HUD_MINI_GAME_SOUNDSET")
    TriggerEvent('revendication:notify', "~o~⚠ La zone de combat se réduit ! Rapprochez-vous du centre !")
end)

-- ===================== Sound Events =====================

RegisterNetEvent("revendication:gfElimSound")
AddEventHandler("revendication:gfElimSound", function(revId, playerName)
    PlayGFSound("WEAPON_PURCHASE", "HUD_AMMO_SHOP_SOUNDSET")
end)

RegisterNetEvent("revendication:gfEndSound")
AddEventHandler("revendication:gfEndSound", function(revId, result)
    if result == "win" then
        PlayGFSound("FLIGHT_SCHOOL_LESSON_PASSED", "HUD_AWARDS")
        Citizen.Wait(300)
        PlayGFSound("CHECKPOINT_PERFECT", "HUD_MINI_GAME_SOUNDSET")
    else
        PlayGFSound("LOSER", "HUD_AWARDS")
    end
end)

-- ===================== Anti-Revive =====================

RegisterNetEvent("revendication:blockRevive")
AddEventHandler("revendication:blockRevive", function()
    -- Cancel any ongoing revive action on client
    ClearPedTasks(PlayerPedId())
end)
