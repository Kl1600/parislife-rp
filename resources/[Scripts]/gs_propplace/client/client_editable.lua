RegisterNetEvent('gs_proplace:notify', function(msg, type, time)
    local src = source
    Notify(msg, type, time)
end)

function Notify(msg, type, time)
    if Config.lib == "ox" then
        lib.notify({ title = 'Prop Place', description = msg, type = type, duration = time })
        --exports['okokNotify']:Alert('Prop Place', msg, time, type, true)
    else 
        TriggerEvent('es_extended:ShowAdvancedNotifcation', "Prop Place", msg)
    end
end