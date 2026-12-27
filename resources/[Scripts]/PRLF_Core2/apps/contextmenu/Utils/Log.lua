local _ENV = PRLF2_Env('contextmenu') -- PRLF_Core2 : environnement isolé (ContextMenuV6)

function Log(msg)
	if (LOG.INFO) then
		print(string.format("[INFO] %s^0", msg))
	end
end

function LogDebug(msg)
	if (LOG.DEBUG) then
		print(string.format("[DEBUG] %s^0", msg))
	end
end

function LogWarning(msg)
	if (LOG.WARNING) then
		print(string.format("^3[WARNING] %s^0", msg))
	end
end

function LogError(msg)
	if (LOG.ERROR) then
		print(string.format("^1[ERROR] %s^0", msg))
	end
end

PRLF2_Done('contextmenu') -- PRLF_Core2 : fichier chargé jusqu'au bout
