-- =====================================================================
--  PRLF_Arrivee : un nouveau joueur ne peut ni frapper ni tirer pendant ses 30 premières minutes
-- =====================================================================
local cfg = GuideConfig.NoFight or {}
local protectedUntil = 0 -- GetGameTimer() de fin
local lastWarn = 0

-- coups (poings / armes blanches) et tirs (à pied, en véhicule, en vol)
local BLOCKED = { 24, 257, 140, 141, 142, 263, 264, 69, 70, 92, 114, 331 }

local function Left()
    return math.max(0, protectedUntil - GetGameTimer())
end

RegisterNetEvent('prlf_arrivee:noFight', function(seconds)
    seconds = tonumber(seconds) or 0
    local wasProtected = Left() > 0
    protectedUntil = GetGameTimer() + seconds * 1000
    if seconds <= 0 and wasProtected then
        SotekNotify(cfg.Messages and cfg.Messages.ended or "Tu peux maintenant te défendre.")
    end
end)

-- démarre à la fin de la création du personnage (sans notification)
AddEventHandler('sotekCharCreator:creationFinished', function()
    if not cfg.Enabled then return end
    TriggerServerEvent('prlf_arrivee:startNoFight')
end)

-- au (re)démarrage de la ressource ou à la reconnexion
CreateThread(function()
    Wait(5000)
    TriggerServerEvent('prlf_arrivee:requestNoFight')
end)

CreateThread(function()
    while true do
        if Left() > 0 then
            DisablePlayerFiring(PlayerId(), true)
            for _, c in ipairs(BLOCKED) do DisableControlAction(0, c, true) end

            -- on ne regarde que les touches d'attaque qui ont un sens selon la situation
            -- (sinon ESPACE, qui sert aussi à tirer en avion, déclenchait le message en sautant)
            local ped = PlayerPedId()
            local check
            if IsPedInAnyVehicle(ped, false) then
                check = { 69, 70, 92 }
                if IsPedInAnyPlane(ped) or IsPedInAnyHeli(ped) then
                    check = { 69, 70, 92, 114, 331 }
                end
            elseif IsPedArmed(ped, 4) then
                check = { 24, 257 }                       -- arme à feu : clic gauche (R = recharger)
            else
                check = { 24, 257, 140, 141, 142, 263, 264 } -- poings / arme blanche
            end

            local tried = false
            for _, c in ipairs(check) do
                if IsDisabledControlJustPressed(0, c) then tried = true break end
            end
            if tried and GetGameTimer() - lastWarn > 4000 then
                lastWarn = GetGameTimer()
                local msg = cfg.Messages and cfg.Messages.blocked or "Tu ne peux pas frapper ni tirer pour le moment."
                SotekNotify(msg:format(math.ceil(Left() / 60000)))
            end
            Wait(0)
        else
            Wait(1000)
        end
    end
end)
