Vip = false

RegisterNetEvent('ryze:refreshDataVIP')
AddEventHandler('ryze:refreshDataVIP',function(rVip)
    if rVip then
        if rVip.type then
            Vip = rVip.type
        else
            Vip = false
            print("[PL-VIP] - No VIP type provided")
        end
    end
end)

print("[PL-VIP] - Script loaded, registering GetVip export")
exports("GetVIP", function()
    return Vip or false
end)


RegisterNetEvent("ryze:setVIP", function(data)
    if data then
        if data.type then
            Vip = data.type
        else
            Vip = false
            print("[PL-VIP] - No VIP type provided")
        end
    end
end)


-- =====================================================================
--  ParislifeRP : notifications VIP en dNotif (au lieu des notifications GTA)
-- =====================================================================
RegisterNetEvent("ryze_vip:notify", function(msg)
    msg = tostring(msg or ""):gsub("~%a~", "")
    if msg == "" then return end
    if GetResourceState("dNotif") == "started" then
        exports["dNotif"]:SendIconNotif(msg, "Char_Parislife.png", 6000, "BLEU")
    else
        BeginTextCommandThefeedPost("STRING")
        AddTextComponentSubstringPlayerName(msg)
        EndTextCommandThefeedPostTicker(false, true)
    end
end)
