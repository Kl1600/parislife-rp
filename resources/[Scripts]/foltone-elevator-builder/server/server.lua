ESX = exports.es_extended:getSharedObject()

ESX.RegisterServerCallback('ryze:checkIfAdmin', function(source, cb)
    local xPlayer = ESX.GetPlayerFromId(source)
    if xPlayer then
        local admin = xPlayer.getGroup()
        if admin == "admin" then
            cb(true)
        else
            cb(false)
        end
    end
end)