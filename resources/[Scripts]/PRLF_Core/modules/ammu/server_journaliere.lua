local _ENV = PRLF_Core.Env("ammu") -- environnement isolé du module (évite les conflits de variables)
if not PRLF_Core.IsEnabled("ammu") then return end

Journalier = {}


ESX.RegisterServerCallback('ryze:getJournalier', function(source, cb)
  local xPlayer = ESX.GetPlayerFromId(source)

  cb(Journalier[xPlayer.identifier])
end)


RegisterNetEvent("ryze:buyjournalier")
AddEventHandler("ryze:buyjournalier", function(textBox, index)
  local _source = source

  local ok, err = pcall(function()
    print(("[ryze_ammu] [Journalier] >> Achat demandé | source: %d | index: %s | quantité: %s"):format(_source, tostring(index), tostring(textBox)))

    -- Validations de base avant tout traitement
    if type(textBox) ~= "number" or type(index) ~= "number" then
      print(("[ryze_ammu] [Journalier] >> REFUS: textBox ou index invalide (textBox=%s, index=%s)"):format(tostring(textBox), tostring(index)))
      return
    end

    local xPlayer = ESX.GetPlayerFromId(_source)
    if not xPlayer then
      print(("[ryze_ammu] [Journalier] >> REFUS: xPlayer introuvable pour source %d"):format(_source))
      return
    end

    local vip = exports.ryze_vip:GetVip(_source)
    local playerMoney = xPlayer.getAccount('bank').money
    local dataWeapon = Config.Weapon[index] or {}
    local weaponName = dataWeapon.Name or nil
    local maxDailyPurchase = dataWeapon.Journalier or 0

    print(("[ryze_ammu] [Journalier] >> Joueur: %s | Arme: %s | Max/jour: %d | Argent banque: %d"):format(xPlayer.identifier, tostring(weaponName), maxDailyPurchase, playerMoney))

    if not weaponName or maxDailyPurchase == 0 then
      print(("[ryze_ammu] [Journalier] >> REFUS: weaponName nil ou pas de limite journalière définie"):format())
      return
    end

    local isInZone = false
    local ped = GetPlayerPed(_source)
    if not ped or ped == 0 or not DoesEntityExist(ped) then
      print(("[ryze_ammu] [Journalier] >> REFUS: ped invalide pour source %d"):format(_source))
      return
    end
    local playerCoords = GetEntityCoords(ped)

    for _, v in pairs(Config.Pos) do
      if #(playerCoords - v.Coords) <= 10.0 then
        isInZone = true
        break
      end
    end

    if not isInZone then
      print(("[ryze_ammu] [Journalier] >> REFUS: joueur %s hors zone"):format(xPlayer.identifier))
      return
    end

    if textBox > maxDailyPurchase then
      print(("[ryze_ammu] [Journalier] >> REFUS: quantité demandée (%d) > max/jour (%d)"):format(textBox, maxDailyPurchase))
      return
    end

    Journalier[xPlayer.identifier] = Journalier[xPlayer.identifier] or {}
    Journalier[xPlayer.identifier][weaponName] = Journalier[xPlayer.identifier][weaponName] or 0

    local dejaAchete = Journalier[xPlayer.identifier][weaponName]
    print(("[ryze_ammu] [Journalier] >> Déjà acheté aujourd'hui: %d | Demande: %d | Limite: %d"):format(dejaAchete, textBox, maxDailyPurchase))

    if dejaAchete + textBox > maxDailyPurchase then
      print(("[ryze_ammu] [Journalier] >> REFUS: limite journalière atteinte (%d/%d)"):format(dejaAchete, maxDailyPurchase))
      return
    end

    local hasVIP = true
    if dataWeapon.VIP then
      hasVIP = false
      for _, vipType in pairs(dataWeapon.VIP) do
        if vip and type(vip) == "table" and vipType == vip.type then
          hasVIP = true
          break
        end
      end
    end

    if not hasVIP then
      print(("[ryze_ammu] [Journalier] >> REFUS: VIP insuffisant pour %s (VIP actuel: %s)"):format(xPlayer.identifier, vip and vip.type or "aucun"))
      TriggerClientEvent('prlf_core:ammu:notify', _source, "~r~Vous n'avez pas le VIP requis pour acheter cet objet !")
      return
    end

    local totalCost = dataWeapon.Price * textBox
    print(("[ryze_ammu] [Journalier] >> Coût total: %d€ | Argent dispo: %d€"):format(totalCost, playerMoney))

    if playerMoney < totalCost then
      print(("[ryze_ammu] [Journalier] >> REFUS: pas assez d'argent (%d€ requis, %d€ dispo)"):format(totalCost, playerMoney))
      TriggerClientEvent('prlf_core:ammu:notify', _source, _U("NoMoney"))
      return
    end

    if xPlayer.canCarryItem(weaponName, textBox) then
      print(("[ryze_ammu] [Journalier] >> PAIEMENT: retrait de %d€ pour %dx %s"):format(totalCost, textBox, weaponName))
      if Config.itemWeapon then
        xPlayer.addInventoryItem(weaponName, textBox)
      else
        xPlayer.addWeapon(weaponName, textBox)
      end
      xPlayer.removeAccountMoney('bank', totalCost)
      Journalier[xPlayer.identifier][weaponName] = Journalier[xPlayer.identifier][weaponName] + textBox
      print(("[ryze_ammu] [Journalier] >> SUCCÈS: %s a acheté %dx %s pour %d€ (total jour: %d/%d)"):format(xPlayer.identifier, textBox, weaponName, totalCost, Journalier[xPlayer.identifier][weaponName], maxDailyPurchase))
      TriggerClientEvent("ryze:refreshJour", _source)
    else
      print(("[ryze_ammu] [Journalier] >> REFUS: inventaire plein pour %s"):format(xPlayer.identifier))
      TriggerClientEvent('prlf_core:ammu:notify', _source, "~r~Vous n'avez pas assez de place dans votre inventaire !")
    end
  end)

  if not ok then
    print("[ryze_ammu] ERREUR dans ryze:buyjournalier (source: " .. tostring(_source) .. ") : " .. tostring(err))
  end
end)
