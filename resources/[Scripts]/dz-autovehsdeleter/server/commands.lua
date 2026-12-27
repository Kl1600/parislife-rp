
RegisterCommand('clearallvehs', function(source, args)
	DeleteAllEmptyVehs()
end, true)

RegisterCommand('startclearallvehstimer', function(source, args)
	local Timer = tonumber(args[1])
	if (Timer ~= nil) and (math.floor(Timer) > 0) then
		StartClearAllVehiclesTimer(math.floor(Timer))
	end
end, true)

RegisterCommand('stopclearallvehstimer', function(source, args)
	StopClearAllVehiclesTimer()
end, true)

-- Custom command to delete empty vehicles manualy without waiting for the timer
-- This command currently work only with 'command' Ace Permission
-- You can change the command to be compatible to your framework