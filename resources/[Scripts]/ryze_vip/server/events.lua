AddEventHandler("esx:playerLoaded", function(source)
    local fivemID = GetFiveId(source)
    local xPlayer = ESX.GetPlayerFromId(source)

    MySQL.query('SELECT * FROM `ryze_vip` WHERE `fivem` = ?', {fivemID}, function(result)
        if result and result[1] and result[1].expiration >= os.time() then
            local vipData = result[1]
            
            TriggerClientEvent("ryze:setVIP", source, vipData)
            
            TriggerClientEvent("ryze_vip:notify", source, 
                "Bienvenue sur Parislife. \n\nVotre abonnement ".. 
                vipData.type .." expire dans "..
                SexyTime(vipData.expiration - os.time())
            )

            if MoneyRecompense[vipData.type] and tonumber(vipData.haveRecomp) == 0 then
                xPlayer.addAccountMoney('bank', MoneyRecompense[vipData.type])
                
                TriggerClientEvent("ryze_vip:notify", source, 
                    "~g~Vous avez recu l'argent de votre Abonnement Diamants ! ✅"
                )
                
                SetVIPRecomp(vipData.fivem, true)
                VIP[vipData.fivem].haveRecomp = true
            end
        else
            DeleteVIPId(fivemID)
        end
    end)
end)

print("[Ryze VIP] - Load Events File")