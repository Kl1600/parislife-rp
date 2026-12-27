if not PRLF_Core.IsEnabled("jump") then return end
local _ENV = PRLF_Core.Env("jump") -- environnement isolé du module

-- =====================================================================
--  ANTI SAUT EN CHAÎNE : au 2e saut rapproché, le joueur tombe (ragdoll)
--  Réglages : config/jump.lua
-- =====================================================================

local lastJump = 0

local function IsJobIgnored()
    local jobs = JumpConfig.IgnoreJobs
    if not jobs or #jobs == 0 then return false end
    local ok, job = pcall(function() return ESX.GetPlayerData().job.name end)
    if not ok or not job then return false end
    for _, name in ipairs(jobs) do
        if name == job then return true end
    end
    return false
end

CreateThread(function()
    local wasJumping = false

    while true do
        local ped = PlayerPedId()
        local jumping = IsPedJumping(ped)

        if jumping and not wasJumping then
            local now = GetGameTimer()

            if now - lastJump < (JumpConfig.Window or 2500)
                and not IsPedInAnyVehicle(ped, false)
                and not IsPedSwimming(ped)
                and not IsPedRagdoll(ped)
                and GetPedParachuteState(ped) == -1
                and math.random(1, 100) <= (JumpConfig.Chance or 100)
                and not IsJobIgnored() then

                lastJump = 0 -- le saut suivant repart de zéro
                Wait(JumpConfig.FallDelay or 250)
                ped = PlayerPedId()
                local time = JumpConfig.RagdollTime or 2500
                SetPedToRagdoll(ped, time, time, 0, false, false, false)
            else
                lastJump = now
            end
        end

        wasJumping = jumping
        Wait(jumping and 0 or 50)
    end
end)
