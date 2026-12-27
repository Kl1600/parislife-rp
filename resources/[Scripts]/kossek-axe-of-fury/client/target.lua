function AddTarget()
    exports[Config.TargetResourceName]:AddTargetModel({ GetHashKey(PROPS.MACHINE) }, {
        options = {
            {
                event = 'kossek-axe-of-fury:targetStartGame',
                icon = 'fas fa-box-circle-check',
                label = 'Play',
                num = 1
            },
            {
                event = 'kossek-axe-of-fury:targetGetScores',
                icon = 'fas fa-box-circle-check',
                label = 'Check scores',
                num = 2
            },
        },
        job = {'all'},
        distance = 2.0
    })
end

RegisterNetEvent('kossek-axe-of-fury:targetStartGame', function()
    if not AOF.inGame and AOF.dui.object then
        local data = GetClosestMachine()
        
        local length = 1.2
        local markerPos = vector3(
            data.coords.x + math.cos(math.rad(data.entity.heading - 90.0)) * length,
            data.coords.y + math.sin(math.rad(data.entity.heading - 90.0)) * length,
            data.coords.z
        )

        TriggerServerEvent('kossek-axe-of-fury:startGame', data.uid, markerPos)
    end
end)

RegisterNetEvent('kossek-axe-of-fury:targetGetScores', function()
    local data = GetClosestMachine()

    CALLBACKS.trigger('kossek-axe-of-fury:getScores', false, function(scores)
        SendNUIMessage({
            action = 'showScoreboard',
            scores = scores
        })
        SetNuiFocus(true, true)
    end, data.uid)
end)