CreateThread(function()
    if Config.Framework.type == 1 then
        local ESX = Citizen.Await(GetSharedObject())
        
        function GetIdentifier(source)
            local xPlayer = ESX.GetPlayerFromId(source)

            return xPlayer.identifier
        end

        function GetName(identifier)
            local xPlayer = ESX.GetPlayerFromIdentifier(identifier)

            if xPlayer then
                return xPlayer.get('firstName') and (xPlayer.get('firstName') .. ' ' .. xPlayer.get('lastName')) or GetPlayerName(xPlayer.source)
            end

            return nil
        end
    end
end)