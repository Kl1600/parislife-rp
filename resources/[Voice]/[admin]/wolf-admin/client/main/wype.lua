RegisterNetEvent('prlf_wype:notify', function(msg)
    msg = tostring(msg or ''):gsub('~%a~', '')
    if GetResourceState('dNotif') == 'started' then
        exports['dNotif']:SendIconNotif(msg, 'Char_Parislife.png', 10000, 'ROUGE')
    else
        BeginTextCommandThefeedPost('STRING')
        AddTextComponentSubstringPlayerName(msg)
        EndTextCommandThefeedPostTicker(false, true)
    end
end)
