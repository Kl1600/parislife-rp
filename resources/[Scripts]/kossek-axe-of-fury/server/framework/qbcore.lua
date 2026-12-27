CreateThread(function()
    if Config.Framework.type == 2 then
        local QBCore = Citizen.Await(GetSharedObject())

        function GetIdentifier(source)
            local xPlayer = QBCore.Functions.GetPlayer(source)

            return xPlayer.PlayerData.citizenid
        end

        function GetName(identifier)
            local xPlayer = QBCore.Functions.GetPlayerByCitizenId(identifier)
            
            return xPlayer.PlayerData.charinfo.firstname .. ' ' .. xPlayer.PlayerData.charinfo.lastname
        end
    end
end)