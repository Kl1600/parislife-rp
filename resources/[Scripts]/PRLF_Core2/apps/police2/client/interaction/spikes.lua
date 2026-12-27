local _ENV = PRLF2_Env('police2') -- PRLF_Core2 : environnement isolé (PRLF_Police2)
exports.ox_target:addModel('p_ld_stinger_s', {
    {
        icon = 'fa-solid fa-lock',
        label = "Ramasser la herse",
        onSelect = function(data)
            if lib.progressBar({
                    duration = 1500,
                    label = "Ramassage de la herse...",
                    useWhileDead = false,
                    canCancel = true,
                    disable = {
                        car = true,
                        move = true,
                    },
                    anim = {
                        dict = 'amb@prop_human_bum_bin@idle_b',
                        clip = 'idle_d'
                    },
                }) then
                TriggerServerEvent('Ryze_Police:retrieveSpikestrip', ObjToNet(data.entity))
            end
        end
    },
})

exports('deploySpikestrip', function()
    if cache.vehicle then
        lib.notify({ title = "Impossible de poser une herse en véhicule", type = 'error' })
        return
    end

    local count = exports.ox_inventory:Search('count', 'stopstick')
    local options = {}
    local size

    if count < 1 then
        return
    elseif count > 1 then
        for i = 1, count do
            options[i] = {
                value = tostring(i),
                label = tostring(i)
            }

            if i == 4 then break end
        end

        size = PRLF_InputDialog("Poser des herses", {
            { type = 'select', label = 'Nombre de herses', options = options }
        })

        if not size then return end

        size = tonumber(size[1])
    else
        size = 1
    end

    if lib.progressBar({
            duration = 1000 * size,
            label = "Pose de la herse...",
            useWhileDead = false,
            canCancel = true,
            disable = {
                car = true,
                combat = true,
            },
            anim = {
                dict = 'amb@prop_human_bum_bin@idle_b',
                clip = 'idle_d'
            },
        }) then
        local ped = cache.ped
        local startCoords = GetOffsetFromEntityInWorldCoords(ped, 0.0, 1.2, 0.0)
        local endCoords = GetOffsetFromEntityInWorldCoords(ped, 0.0, 1.2 + (3.2 * size), 0.0)

        for i, coord in ipairs({ startCoords, endCoords }) do
            local found, groundZ = GetGroundZFor_3dCoord_2(coord.x, coord.y, coord.z, false, true)
            if found then
                if i == 1 then
                    startCoords = vector3(coord.x, coord.y, groundZ)
                else
                    endCoords = vector3(coord.x, coord.y, groundZ)
                end
            end
        end

        TriggerServerEvent('Ryze_Police:deploySpikestrip', {
            segment = { startCoords, endCoords },
            size = size
        })
    end
end)

local wheelBones = {
    standard = {
        [0] = 'wheel_lf',
        'wheel_rf',
        'wheel_lm1',
        'wheel_rm1',
        'wheel_lr',
        'wheel_rr',
        [547] = 'wheel_lm2',
        [549] = 'wheel_rm2',
    },
    halftrack = {
        [0] = 'wheel_lf',
        'wheel_rf',
    },
}

local flags = tonumber('11111000100001111111', 2)

AddStateBagChangeHandler('inScope', '', function(bagName, key, value, reserved, replicated)
    if value then
        local entity = GetEntityFromStateBagName(bagName)

        if GetEntityModel(entity) ~= `p_ld_stinger_s` then
            return
        end

        local coords = GetEntityCoords(entity)

        lib.requestAnimDict("p_ld_stinger_s")
        PlayEntityAnim(entity, "P_Stinger_S_Deploy", "p_ld_stinger_s", 1000.0, false, true, false, 0.0, 0)

        while DoesEntityExist(entity) do
            local sleep = 500
            local vehicle = GetClosestVehicle(coords.x, coords.y, coords.z, 10.0, 0, flags)

            if vehicle ~= 0 then
                sleep = 0
                local model = GetEntityModel(vehicle)

                if model ~= `monster4` and (GetVehicleNumberOfWheels(vehicle) < 10 or model == `halftrack`) then
                    if IsEntityTouchingEntity(entity, vehicle) then
                        local bones = model == `halftrack` and wheelBones.halftrack or wheelBones.standard

                        for k, v in pairs(bones) do
                            local boneIndex = GetEntityBoneIndexByName(vehicle, v)
                            if boneIndex ~= -1 then
                                if not IsVehicleTyreBurst(vehicle, k, false) then
                                    local bonePos = GetEntityBonePosition_2(vehicle, boneIndex)
                                    if #(coords - bonePos) < 2.5 then
                                        if math.random(10) > 4 then
                                            SetVehicleTyreBurst(vehicle, k, false, 500.0)
                                        end
                                        break
                                    end
                                end
                            end
                        end
                    end
                end
            end

            Wait(sleep)
        end
    end
end)

PRLF2_Done('police2') -- PRLF_Core2 : fichier chargé jusqu'au bout
