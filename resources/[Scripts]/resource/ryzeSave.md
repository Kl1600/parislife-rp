RegisterCommand('athena_claim', function(source, args)
  local territoryId = args[1]
  if not territoryId or not availableTerritories[territoryId] then
    ESX.ShowNotification("Usage: /athena_claim <territory_id> (ex: funfair_drugs)")
    return
  end

  if not groupsData then
    ESX.ShowNotification("Données groupes indisponibles.")
    return
  end

  local athenaGroupId = nil
  for _, g in pairs(groupsData) do
    if (g.name and string.find(string.lower(g.name), 'athena', 1, true)) then
      athenaGroupId = g.id
      break
    end
  end

  if not athenaGroupId then
    ESX.ShowNotification("Groupe athena introuvable.")
    return
  end

  lib.callback('territories:assign', false, function(res)
    if res and res.ok then
      ESX.ShowNotification(("Territoire ~b~%s~s~ attribué à la Police."):format(territoryId))
    else
      ESX.ShowNotification(("Échec: %s"):format(res and res.message or "inconnu"))
    end
  end, athenaGroupId, territoryId, 'client:/athena_claim')

end, false)
