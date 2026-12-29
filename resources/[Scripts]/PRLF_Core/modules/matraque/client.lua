if not PRLF_Core.IsEnabled("matraque") then return end
local _ENV = PRLF_Core.Env("matraque") -- environnement isolé du module

-- =====================================================================
--  MATRAQUE : la victime tombe assommée, sans perdre de vie, avec un
--  effet visuel comme un coup de taser. Réglages : config/matraque.lua
-- =====================================================================

local WEAPONS = MatraqueConfig.Weapons or { MatraqueConfig.Weapon or `WEAPON_NIGHTSTICK` }
local IS_STUN_WEAPON = {}
for _, w in ipairs(WEAPONS) do IS_STUN_WEAPON[w] = true end
local stunnedUntil = 0

local function dbg(...)
    if MatraqueConfig.Debug then print('^3[matraque]^7', ...) end
end
dbg('module chargé, armes =', json.encode(WEAPONS))

-- Dégâts quasi nuls avec la matraque (pas 0 : sinon le jeu ne détecte plus le coup).
-- La petite perte de vie est de toute façon remise juste après.
CreateThread(function()
    while true do
        for _, w in ipairs(WEAPONS) do SetWeaponDamageModifier(w, 0.01) end
        Wait(5000)
    end
end)

local function PlayTaserEffect()
    if not MatraqueConfig.ScreenEffect then return end
    CreateThread(function()
        SetTimecycleModifier("dont_tazeme_bro")
        SetTimecycleModifierStrength(1.0)
        ShakeGameplayCam("FAMILY5_DRUG_TRIP_SHAKE", 1.0)
        Wait(MatraqueConfig.EffectTime or 8000)
        StopGameplayCamShaking(false)
        ClearTimecycleModifier()
    end)
end

local function Stun(ped)
    local time = MatraqueConfig.StunTime or 6000
    stunnedUntil = GetGameTimer() + time + (MatraqueConfig.Cooldown or 1500)
    PlayTaserEffect()

    CreateThread(function()
        local endAt = GetGameTimer() + time
        while GetGameTimer() < endAt do
            local p = PlayerPedId()
            if IsEntityDead(p) then break end
            -- le perso reste au sol et « tremble » comme sous un taser
            SetPedToRagdoll(p, 1000, 1000, 0, false, false, false)
            DisableControlAction(0, 21, true) -- sprint
            DisableControlAction(0, 22, true) -- saut
            DisableControlAction(0, 24, true) -- attaque
            DisableControlAction(0, 25, true) -- viser
            Wait(0)
        end
    end)
end

local lastHealth = GetEntityHealth(PlayerPedId())

local function OnHit(ped)
    dbg('coup de matraque détecté -> assommé')
    -- aucun dégât : on remet la vie d'avant le coup
    if not IsEntityDead(ped) and GetEntityHealth(ped) < lastHealth then
        SetEntityHealth(ped, lastHealth)
    end
    if GetGameTimer() > stunnedUntil and not IsEntityDead(ped) and not IsPedInAnyVehicle(ped, false) then
        Stun(ped)
    end
end

-- Détection n°1 : événement de dégâts du jeu
AddEventHandler('gameEventTriggered', function(name, args)
    if name ~= 'CEventNetworkEntityDamage' then return end
    local ped = PlayerPedId()
    if args[1] ~= ped then return end
    dbg(('dégât reçu : attaquant=%s arme=%s (reconnue=%s) arme en main de l attaquant=%s'):format(tostring(args[2]), tostring(args[7]), tostring(IS_STUN_WEAPON[args[7]] == true), tostring(GetSelectedPedWeapon(args[2] or 0))))
    if IS_STUN_WEAPON[args[7]] or IS_STUN_WEAPON[GetSelectedPedWeapon(args[2] or 0)] then
        OnHit(ped)
    end
end)

-- Détection n°2 : dernière arme qui a touché le joueur
CreateThread(function()

    while true do
        local ped = PlayerPedId()

        for _, w in ipairs(WEAPONS) do
            if HasPedBeenDamagedByWeapon(ped, w, 0) then
                ClearPedLastWeaponDamage(ped)
                ClearEntityLastDamageEntity(ped)
                OnHit(ped)
                break
            end
        end

        lastHealth = GetEntityHealth(ped)
        Wait(200)
    end
end)

-- Test : /testmatraque assomme ton propre perso (pour vérifier l'effet)
RegisterCommand('testmatraque', function()
    dbg('test manuel')
    Stun(PlayerPedId())
end, false)
