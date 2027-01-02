-- =====================================================================
--  PRLF_ZoneTools : /tpc  (téléportation du staff à des coordonnées)
--
--  Exemples :  /tpc 224.01 -811.21 30.56
--              /tpc 224.01, -811.21, 30.56      (copié-collé avec virgules)
--              /tpc vector3(224.01, -811.21, 30.56)
--              /tpc 224.01 -811.21              (sans Z : posé au sol)
--  Réservé au staff wolf-admin (tous les grades).
-- =====================================================================

local function tpcStaffGroup(src)
    local ok, group = pcall(function() return exports['wolf-admin']:GetStaffGroup(src) end)
    if ok and type(group) == 'string' and group ~= '' and group ~= 'user' then return group end
    return nil
end

RegisterCommand('tpc', function(src, _, raw)
    if src == 0 then print('[TPC] Commande utilisable en jeu seulement.') return end

    if not tpcStaffGroup(src) then
        TriggerClientEvent('esx:showNotification', src, '~r~Commande réservée au staff.')
        return
    end

    local nums = {}
    for n in (raw or ''):gmatch('-?%d+%.?%d*') do
        nums[#nums + 1] = tonumber(n)
    end
    -- le premier nombre trouvé dans « tpc » n'existe pas, mais « vector3 » contient un 3 : on l'enlève
    if (raw or ''):lower():find('vector') then table.remove(nums, 1) end

    local x, y, z = nums[1], nums[2], nums[3]
    if not x or not y or math.abs(x) > 20000 or math.abs(y) > 20000 or (z and math.abs(z) > 3000) then
        TriggerClientEvent('esx:showNotification', src, '~o~Utilisation : /tpc x y z  (ex. /tpc 224.01 -811.21 30.56)')
        return
    end

    print(('[TPC] %s se téléporte en %.2f, %.2f, %s'):format(GetPlayerName(src), x, y, z and ('%.2f'):format(z) or 'sol'))
    TriggerClientEvent('prlf_tpc:go', src, x, y, z)
end, false)
