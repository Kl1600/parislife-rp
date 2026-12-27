local _ENV = PRLF2_Env('justice') -- PRLF_Core2 : environnement isolé (PRLF_Justice)
Keys = {}
Keys.Register = function(Controls, ControlName, Description, Action)
    local _Keys = {
        CONTROLS = Controls
    }
    RegisterKeyMapping(string.format('rageui-%s', ControlName), Description, "keyboard", Controls)
    RegisterCommand(string.format('rageui-%s', ControlName), function(source, args)
        if (Action ~= nil) then
            Action();
        end
    end, false)
    return setmetatable(_Keys, Keys)
end

function Keys:Exists(Controls)
    return self.CONTROLS == Controls and true or false
end

PRLF2_Done('justice') -- PRLF_Core2 : fichier chargé jusqu'au bout
