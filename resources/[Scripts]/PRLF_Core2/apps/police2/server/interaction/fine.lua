local _ENV = PRLF2_Env('police2') -- PRLF_Core2 : environnement isolé (PRLF_Police2)
RegisterNetEvent('ars_policejob:finePlayer', function(target, amount, reason)
    local src = source
    if not src or src < 1 or not hasJob(src, Config.Interactions.jobs) then return end
    -- ParislifeRP : montant et cible vérifiés (un montant négatif donnait de l'argent)
    target = tonumber(target)
    amount = math.floor(tonumber(amount) or 0)
    if not target or not GetPlayerName(target) or amount <= 0 or amount >= 300000 then return end
    if #(GetEntityCoords(GetPlayerPed(src)) - GetEntityCoords(GetPlayerPed(target))) > 5.0 then return end
    reason = tostring(reason or ''):sub(1, 120)
    -- ParislifeRP : même limite de chefs d'inculpation que le menu F6
    if _G.PRLF_FineCanCharge then
        local ok, _, waitMin = _G.PRLF_FineCanCharge(target)
        if not ok then
            TriggerClientEvent('ars_policejob:showNotification', src,
                ("Limite atteinte : 3 chefs d'inculpation maximum sur cette personne. Réessayez dans %d min."):format(waitMin or 0))
            return
        end
    end

    removeAccountMoney(target, 'bank', amount)
    if _G.PRLF_FineAddCharge then _G.PRLF_FineAddCharge(target) end
    TriggerClientEvent('ars_policejob:showNotification', target, ("Vous avez été condamné à une amende de %s€ pour %s"):format(amount, reason))
end)

PRLF2_Done('police2') -- PRLF_Core2 : fichier chargé jusqu'au bout
