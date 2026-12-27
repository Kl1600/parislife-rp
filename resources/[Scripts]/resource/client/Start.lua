CreateThread(function()
    while not ESX do
        Wait(100)
        ESX = exports['es_extended']:getSharedObject()
    end
 --[[    local target = 1
    TriggerServerEvent("revendication:requestOpportunity", target, "coke") ]]
end)

RegisterNetEvent("ryze:askOpportunity")
AddEventHandler("ryze:askOpportunity", function(item, target)
    local target = target
    if target == nil then
        target = GetClosestPlayer()
    end
    TriggerServerEvent("revendication:requestOpportunity", target, item)
end)