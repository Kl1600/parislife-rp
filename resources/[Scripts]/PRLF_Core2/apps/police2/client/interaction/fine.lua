local _ENV = PRLF2_Env('police2') -- PRLF_Core2 : environnement isolé (PRLF_Police2)
if not Config.Interactions.enable or not Config.Interactions.fines then PRLF2_Done('police2') return end

local GetPlayerServerId            = GetPlayerServerId
local NetworkGetPlayerIndexFromPed = NetworkGetPlayerIndexFromPed
local TriggerServerEvent           = TriggerServerEvent

local tabletProp = nil

function startTabletAnimation()
    RequestAnimDict("amb@world_human_tourist_map@male@base")
    while not HasAnimDictLoaded("amb@world_human_tourist_map@male@base") do
        Citizen.Wait(0)
    end
    TaskPlayAnim(PlayerPedId(), "amb@world_human_tourist_map@male@base", "base", 8.0, -8.0, -1, 49, 0, false, false, false)
    local prop = CreateObject(GetHashKey("prop_cs_tablet"), 0, 0, 0, true, true, true)
    AttachEntityToEntity(prop, PlayerPedId(), GetPedBoneIndex(PlayerPedId(), 28422), 0.0, -0.03, 0.0, 20.0, -90.0, 0.0, true, true, false, true, 1, true)
    return prop
end

function stopTabletAnimation(prop)
    ClearPedTasks(PlayerPedId())
    if prop then
        DeleteObject(prop)
    end
end


function player.finePlayer(target)
    local targetServerId = GetPlayerServerId(NetworkGetPlayerIndexFromPed(target))

    tabletProp = startTabletAnimation()

    local input = PRLF_InputDialog("Menu des amendes", {
        {
            type = 'number',
            label = "Montant de l'amende ($)",
            icon = 'hashtag',
            required = true
        },
        {
            type = 'input',
            label = "Raison de l'amende",
            icon = 'pencil',
            min = 4,
            required = true,
        }
    })

    if not input then
        stopTabletAnimation(tabletProp)
        return
    end

    stopTabletAnimation(tabletProp)
    local amount = input[1]
    local reason = input[2]

    TriggerServerEvent('ars_policejob:finePlayer', targetServerId, amount, reason)
end

PRLF2_Done('police2') -- PRLF_Core2 : fichier chargé jusqu'au bout
