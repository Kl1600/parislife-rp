local _ENV = PRLF2_Env('bouclier') -- PRLF_Core2 : environnement isolé (PRLF_Bouclier)
-- Variable globale pour stocker l'état actuel du bouclier (un seul bouclier actif à la fois)
local shieldData = nil

-- Fonction générique pour activer le bouclier et activer la protection contre le feu
local function ToggleShield(propName, boneIndex, posOffset, rotOffset, dict, anim)
    local ped = PlayerPedId()
    local prop = GetHashKey(propName)
    local coords = GetEntityCoords(ped)

    -- Chargement de l'animation
    while not HasAnimDictLoaded(dict) do
        Citizen.Wait(10)
        RequestAnimDict(dict)
    end

    -- Chargement du modèle du bouclier
    RequestModel(prop)
    while not HasModelLoaded(prop) do
        Citizen.Wait(100)
    end

    -- Création de l'objet bouclier et conversion en NetID
    local obj = CreateObject(prop, coords, true, false, false)
    local netid = ObjToNet(obj)

    -- Lancement de l'animation
    TaskPlayAnim(ped, dict, anim, 1.0, 4.0, -1, 49, 0, false, false, false)

    -- Attachement du bouclier au bon os avec les offsets définis
    AttachEntityToEntity(obj, ped, boneIndex,
        posOffset[1], posOffset[2], posOffset[3],
        rotOffset[1], rotOffset[2], rotOffset[3],
        false, false, false, true, 2, true)

    -- Active la protection contre le feu (cela rend le joueur fireproof)
    SetEntityProofs(ped, false, true, false, false, false, false, false, false)

    return { shield = true, shield_net = netid, attachProps = obj }
end

-- Fonction générique pour retirer le bouclier et désactiver la protection contre le feu
local function RemoveShield(propName, shieldData)
    local ped = PlayerPedId()
    local prop = GetHashKey(propName)
    ClearPedSecondaryTask(ped)
    -- Désactive la protection contre le feu en réactivant les dégâts normaux
    SetEntityProofs(ped, false, false, false, false, false, false, false, false)
    SetModelAsNoLongerNeeded(prop)
    SetEntityAsMissionEntity(shieldData.attachProps, true, false)
    DetachEntity(NetToObj(shieldData.shield_net), 1, 1)
    DeleteEntity(NetToObj(shieldData.shield_net))
end

-----------------------------------------------------------
-- Événement pour le bouclier 
-----------------------------------------------------------
RegisterNetEvent("shield:gendarmerie")
AddEventHandler("shield:gendarmerie", function()
    Citizen.CreateThread(function()
        local ped = PlayerPedId()
        if not shieldData then
            local bone = GetPedBoneIndex(ped, 18905)
            shieldData = ToggleShield("Prop_jsheriff_Shield", bone,
                {-0.04, -0.06, 0.0},   -- Offsets de position (PropPlacement)
                {4.04, 108.17, -17.48}, -- Offsets de rotation (PropPlacement)
                "beachanims@molly", "beachanim_surf_clip")
        else
            RemoveShield("Prop_jsheriff_Shield", shieldData)
            shieldData = nil
        end
    end)
end)

-----------------------------------------------------------
-- Événement pour le bouclier 
-----------------------------------------------------------
RegisterNetEvent("shield:bravm")
AddEventHandler("shield:bravm", function()
    Citizen.CreateThread(function()
        local ped = PlayerPedId()
        if not shieldData then
            -- Pour "bravm", on utilise "vs_bouclier_bravm"
            local bone = GetPedBoneIndex(ped, 57005)
            shieldData = ToggleShield("vs_bouclier_bravm", bone,
                {0.21, 0.01, 0.11},    -- Position offset identique à ToggleNooseShield
                {-72.0, 85.0, 80.0},    -- Rotation offset identique à ToggleNooseShield
                "weapons@first_person@aim_rng@generic@light_machine_gun@combat_mg@", "wall_block_low")
        else
            RemoveShield("vs_bouclier_bravm", shieldData)
            shieldData = nil
        end
    end)
end)

-----------------------------------------------------------
-- Événement pour le bouclier "police"
-----------------------------------------------------------
RegisterNetEvent("shield:police")
AddEventHandler("shield:police", function()
    Citizen.CreateThread(function()
        local ped = PlayerPedId()
        if not shieldData then
            -- Pour la police, on utilise "prop_riot_shield" et le même bone/configuration
            local bone = GetPedBoneIndex(ped, 18905)
            shieldData = ToggleShield("prop_riot_shield", bone,
                {-0.04, -0.06, 0.0},
                {4.04, 108.17, -17.48},
                "beachanims@molly", "beachanim_surf_clip")
        else
            RemoveShield("prop_riot_shield", shieldData)
            shieldData = nil
        end
    end)
end)

PRLF2_Done('bouclier') -- PRLF_Core2 : fichier chargé jusqu'au bout
