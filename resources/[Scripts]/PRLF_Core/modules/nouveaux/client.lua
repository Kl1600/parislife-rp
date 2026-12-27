local _ENV = PRLF_Core.Env("nouveaux") -- environnement isolé du module (évite les conflits de variables)
if not PRLF_Core.IsEnabled("nouveaux") then return end

-- =====================================================================
--  PRLF_Core : « Nouveau Parisien » (client)
--  - bulle « NEW Nouveau Parisien » au-dessus des nouveaux joueurs (pas au-dessus de soi)
--  - message quand on croise un nouveau, pour l'accueillir
-- =====================================================================
local Config = ConfigNouveaux
local N = Config.Notify or {}
local ESX = exports['es_extended']:getSharedObject()
local lastNotif, lastNotifFor = 0, {}

local function myJobIsReal()
    local data = ESX and ESX.GetPlayerData and ESX.GetPlayerData() or {}
    local job = data.job and data.job.name
    if not job then return false end
    for _, j in ipairs(N.UnemployedJobs or {}) do if job == j then return false end end
    return true
end

CreateThread(function()
    while true do
        local me = PlayerId()
        local myPed = PlayerPedId()
        local myPos = GetEntityCoords(myPed)
        local amNewbie = LocalPlayer.state.prlfNewbie ~= nil
        local drew = false
        for _, pid in ipairs(GetActivePlayers()) do
            if pid ~= me then
                local sid = GetPlayerServerId(pid)
                local st = Player(sid).state.prlfNewbie
                if st then
                    local ped = GetPlayerPed(pid)
                    if DoesEntityExist(ped) then
                        local pos = GetEntityCoords(ped)
                        local dist = #(pos - myPos)
                        local inVeh = IsPedInAnyVehicle(ped, false)
                        -- bulle (visible de près, cachée en véhicule)
                        if dist <= (Config.ShowDistance or 15.0) and not (Config.HideInVehicle and inVeh)
                            and HasEntityClearLosToEntity(myPed, ped, 17) then
                            PRLF_Core.DrawPill(pos + vector3(0.0, 0.0, Config.Height or 1.2), 'NEW', 'Nouveau Parisien')
                            drew = true
                        end
                        -- message d'accueil (pas entre deux nouveaux)
                        if N.Enabled and not amNewbie and dist <= (N.Distance or 8.0) then
                            local now = GetGameTimer()
                            if now - lastNotif >= (N.MinGapSeconds or 90) * 1000
                                and now - (lastNotifFor[sid] or -1e9) >= (N.CooldownMinutes or 15) * 60000 then
                                lastNotif, lastNotifFor[sid] = now, now
                                PRLF_Core.Notify(myJobIsReal() and N.WithJob or N.Default, N.Title or 'Nouveau Parisien', 9000)
                            end
                        end
                    end
                end
            end
        end
        Wait(drew and 0 or 300)
    end
end)
