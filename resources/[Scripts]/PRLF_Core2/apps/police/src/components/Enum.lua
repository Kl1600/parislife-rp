local _ENV = PRLF2_Env('police') -- PRLF_Core2 : environnement isolé (ryze_police)
local enums = {
    __index = function(table, key)
        if rawget(table.enums, key) then
            return key
        end
    end
}

function RageUI.Enum(t)
    local e = { enums = t }
    return setmetatable(e, enums)
end

PRLF2_Done('police') -- PRLF_Core2 : fichier chargé jusqu'au bout
