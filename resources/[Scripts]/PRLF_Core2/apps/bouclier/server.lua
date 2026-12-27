local _ENV = PRLF2_Env('bouclier') -- PRLF_Core2 : environnement isolé (PRLF_Bouclier)
RegisterCommand("gn", function(source, args, raw)
    local src = source
   TriggerClientEvent("shield:gendarmerie", source)
end)

RegisterCommand("brav", function(source, args, raw)
    local src = source
    TriggerClientEvent("shield:bravm", src)
end)

RegisterCommand("policefdo", function(source, args, raw)
    local src = source
    TriggerClientEvent("shield:police", src)
end)
PRLF2_Done('bouclier') -- PRLF_Core2 : fichier chargé jusqu'au bout
