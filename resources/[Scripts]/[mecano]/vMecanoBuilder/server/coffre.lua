

RegisterServerEvent("ryze:coffre")
AddEventHandler("ryze:coffre", function(bool)
    if bool == false then
        DropPlayer(source, "Vous avez été kick pour avoir ouvert le coffre")
        return false
    end

    local xPlayer = ESX.GetPlayerFromId(source)

    if config.AllMecano[xPlayer.getJob().name] then
        exports.ox_inventory:RegisterStash("coffre_mecano", "Coffre mécanicien", 100, 10000) -- Slots [100] - Weight [10000]
        TriggerClientEvent("ox_inventory:openInventory", source, "stash", "coffre_mecano")
    else
        DropPlayer(source, "Vous n'avez pas le droit d'ouvrir le coffre")
    end
end)


