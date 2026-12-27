table.insert(Cfg.voiceModes, {35.0, 'Megaphone'})

exports('setMegaphone', function(val)
    -- Handle various input types safely to prevent 'mode' corruption
    if type(val) == 'number' then
        mode = val
        -- Ensure the number is within valid bounds
        if not Cfg.voiceModes[mode] then
            print("[pma-voice] Warning: setMegaphone received invalid mode index: " .. tostring(mode) .. ". Defaulting to Normal (2).")
            mode = 2
        end
        setProximityState(Cfg.voiceModes[mode][1], false)
    elseif val == true then
        -- Enable Megaphone
        mode = #Cfg.voiceModes
        setProximityState(Cfg.voiceModes[#Cfg.voiceModes][1], true)
    elseif val == false then
        -- Disable Megaphone (restore to Normal if no previous mode tracking)
        mode = 2
        setProximityState(Cfg.voiceModes[mode][1], false)
    elseif not val then
        -- nil -> Enable Megaphone (Legacy support)
        mode = #Cfg.voiceModes
        setProximityState(Cfg.voiceModes[#Cfg.voiceModes][1], true)
    end
end)

exports('getMegaphone', function()
    return mode
end)

RegisterCommand('cycleproximity', function()
    if GetConvarInt('voice_enableProximityCycle', 1) ~= 1 or disableProximityCycle then return end
    
    local newMode = mode + 1
    if newMode <= #Cfg.voiceModes and newMode ~= #Cfg.voiceModes - 1 then
    	mode = newMode
    else
    	mode = 1
    end
    
    setProximityState(Cfg.voiceModes[mode][1], false)
    TriggerEvent('pma-voice:setTalkingMode', mode)
    if PRLF_ShowVoiceRange then PRLF_ShowVoiceRange(Cfg.voiceModes[mode][1]) end -- ParislifeRP : cercle de portée
end, false)

if gameVersion == 'fivem' then
    RegisterKeyMapping('cycleproximity', 'Cycle Proximity', 'keyboard', GetConvar('voice_defaultCycle', 'F11'))
end