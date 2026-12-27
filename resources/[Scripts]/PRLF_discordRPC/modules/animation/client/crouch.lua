Core.RegisterModule("animation", "client")

local State = {
    crouched = false,
    forced = false,
    aimed = false,
    cooldown = false,
    ped = PlayerPedId(),
    playerID = GetPlayerIndex(),
    nextCheck = GetGameTimer() + 1500
}

local COOLDOWN_TIME = 500
local CROUCH_ANIM = 'move_ped_crouched'

local function updatePlayerInfo()
    local now = GetGameTimer()
    if now >= State.nextCheck then
        State.ped = PlayerPedId()
        State.playerID = GetPlayerIndex()
        State.nextCheck = now + 1500
    end
end

local function canCrouch()
    local ped = State.ped
    return IsPedOnFoot(ped)
        and not IsPedInAnyVehicle(ped, false)
        and not IsPedJumping(ped)
        and not IsPedFalling(ped)
        and not IsPedDeadOrDying(ped)
end

local function isFreeAiming()
    return IsPlayerFreeAiming(State.playerID)
        or IsAimCamActive()
        or IsAimCamThirdPersonActive()
end

local function normalWalk()
    local ped = State.ped
    SetPedMaxMoveBlendRatio(ped, 1.0)
    ResetPedMovementClipset(ped, 0.55)
    ResetPedStrafeClipset(ped)
    SetPedCanPlayAmbientAnims(ped, true)
    SetPedCanPlayAmbientBaseAnims(ped, true)
    ResetPedWeaponMovementClipset(ped)
    State.crouched = false
    State.aimed = false
end

local function setupCrouch()
    while not HasAnimSetLoaded(CROUCH_ANIM) do
        RequestAnimSet(CROUCH_ANIM)
        Citizen.Wait(5)
    end
end

local function applyCrouch()
    local ped = State.ped
    SetPedUsingActionMode(ped, false, -1, "DEFAULT_ACTION")
    SetPedMovementClipset(ped, CROUCH_ANIM, 0.55)
    SetPedStrafeClipset(ped, 'move_ped_crouched_strafing')
    SetWeaponAnimationOverride(ped, "Ballistic")
    State.crouched = true
    State.aimed = false
end

local function applyAimSpeed()
    SetPedMaxMoveBlendRatio(State.ped, 0.2)
    State.aimed = true
end

local function crouchLoop()
    setupCrouch()

    while State.forced do
        DisableFirstPersonCamThisFrame()
        updatePlayerInfo()

        if canCrouch() then
            if State.crouched and isFreeAiming() then
                applyAimSpeed()
            elseif not State.crouched or State.aimed then
                applyCrouch()
            end
        elseif State.crouched then
            State.forced = false
            normalWalk()
        end

        Citizen.Wait(5)
    end

    normalWalk()
    RemoveAnimDict(CROUCH_ANIM)
end

RegisterCommand('crouch', function()
    DisableControlAction(0, 36, true)

    if State.cooldown then return end

    State.forced = not State.forced
    if State.forced then
        CreateThread(crouchLoop)
    end

    State.cooldown = true
    SetTimeout(COOLDOWN_TIME, function()
        State.cooldown = false
    end)
end, false)

RegisterKeyMapping('crouch', 'Accroupir', 'keyboard', 'LCONTROL')