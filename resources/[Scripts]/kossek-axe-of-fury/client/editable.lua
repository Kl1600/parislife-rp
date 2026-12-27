function ShowHelpNotification(msg, thisFrame, beep, duration)
    AddTextEntry('HelpNotification', msg)

    if thisFrame then
        DisplayHelpTextThisFrame('HelpNotification', false)
    else
        if beep == nil then
            beep = true
        end
        BeginTextCommandDisplayHelp('HelpNotification')
        EndTextCommandDisplayHelp(0, false, beep, duration or -1)
    end
end

function ShowNotification(msg)
    AddTextEntry('kossek-aof-notification', msg)
	BeginTextCommandThefeedPost('kossek-aof-notification')
	EndTextCommandThefeedPostTicker(false, false)
end