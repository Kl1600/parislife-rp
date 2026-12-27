local _ENV = PRLF2_Env('ryzedrugs') -- PRLF_Core2 : environnement isolé (ryze_drugs)
Keys = {};

function Keys.Register(Controls, ControlName, Description, Action)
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
PRLF2_Done('ryzedrugs') -- PRLF_Core2 : fichier chargé jusqu'au bout
