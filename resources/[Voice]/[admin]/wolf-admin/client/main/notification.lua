RegisterNetEvent('WolfShield:showAdvancedNotification')
AddEventHandler('WolfShield:showAdvancedNotification', function(title, subject, msg, icon, iconType)
	ShowAdvancedNotification(title, subject, msg, icon, iconType)
end)
