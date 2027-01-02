-- PRLF_DBTools : prlf_check
-- Vérifie en lecture seule que les dernières corrections sont bien sur le serveur.
-- Console serveur / txAdmin uniquement. Ne modifie rien (ni fichiers, ni base).
--
-- Pour ajouter une vérification : ajouter une ligne dans FILE_CHECKS ou DB_CHECKS.

local OK, KO, WARN = 0, 0, 0

local function line(state, label, detail)
    local tag = state == 'ok' and '^2[ OK ]' or (state == 'warn' and '^3[ !! ]' or '^1[ KO ]')
    print(('%s^7 %s%s'):format(tag, label, detail and (' ^8(' .. detail .. ')^7') or ''))
    if state == 'ok' then OK = OK + 1 elseif state == 'warn' then WARN = WARN + 1 else KO = KO + 1 end
end

-- ------------------------------------------------------------------ scripts démarrés
local RESOURCES = {
    'oxmysql', 'es_extended', 'esx_addonaccount', 'esx_society',
    'PRLF_Core', 'PRLF_Core2', 'PRLF_discordRPC', 'PRLF_DBTools',
    'L_bahama', 'vTaxijob', 'lscustom', 'vMecanoBuilder', 'brutal_gym', 'BarBuilder',
}

-- ------------------------------------------------------------------ contenu des fichiers déployés
-- has    : textes qui doivent être présents
-- hasNot : textes qui ne doivent plus être présents
local FILE_CHECKS = {
    -- Taxi
    { label = 'Taxi : course 80-500 EUR selon distance, 100% entreprise', res = 'vTaxijob', file = 'server/server.lua',
      has = { 'taxi:MissionPickup', 'TAXI_MAX_FARE   = 500', 'account.addMoney(gain)' }, hasNot = { "addAccountMoney('bank', gain)" } },
    { label = 'Taxi : prise en charge envoyée au serveur', res = 'vTaxijob', file = 'client/cl_menu.lua',
      has = { 'TriggerServerEvent("taxi:MissionPickup")' } },

    -- Gruppe 6
    { label = 'Gruppe 6 : sac de billets 400 EUR, 100% société', res = 'PRLF_Core', file = 'config/farm.lua',
      has = { 'price        = 400,   -- ParislifeRP : prix du sac de billets', 'Share        = { Employee = 0, Society = 100 }' } },

    -- Garages
    { label = 'Garage agence : seulement la Pagotte III (troistrois)', res = 'PRLF_Core', file = 'config/garage.lua',
      has = { '"A.Imm - Pagotte III", model = "troistrois"' }, hasNot = { 'A.Imm - Revolter', 'A.Imm - Pagotte Z' } },
    { label = 'Garage Vignerons : plus de moto (bf400)', res = 'PRLF_Core', file = 'config/garage.lua',
      hasNot = { 'Vigneron - BF' } },
    { label = 'Garage Hornys supprimé', res = 'PRLF_Core', file = 'config/garage.lua',
      hasNot = { 'job        = "hornys"' } },
    { label = 'Garages : distance du menu E à 2.5', res = 'PRLF_Core', file = 'config/garage.lua',
      has = { 'ConfigGarage.InteractDistance = 2.5' } },

    -- Hornys (fichiers)
    { label = 'Hornys : coffre supprimé', res = 'PRLF_discordRPC', file = 'addons/coffrejob/shared/config.lua',
      hasNot = { "id = 'coffre_hornys'" } },
    { label = 'Hornys : commande /horn supprimée', res = 'PRLF_discordRPC', file = 'modules/commands/server/main.lua',
      hasNot = { 'job = "hornys"' } },
    { label = 'Hornys : société retirée de la liste', res = 'PRLF_discordRPC', file = 'modules/society/server/main.lua',
      hasNot = { "'society_hornys'" } },

    -- Bahamas / Paradise
    { label = 'Bahamas/Paradise : achat sur la société du joueur, prix complet', res = 'L_bahama', file = 'server/sv_main.lua',
      has = { '"society_"..xPlayer.job.name', 'account.removeMoney(price)' }, hasNot = { 'account.removeMoney(price / 2)' } },
    { label = 'Bahamas/Paradise : facture comptoir sur la société du joueur', res = 'L_bahama', file = 'client/comptoir.lua',
      has = { "'society_'..job.name" } },
    { label = 'Paradise : portée du son 60 m', res = 'L_bahama', file = 'config.lua',
      has = { 'range = 60.0' } },

    -- Agence immo
    { label = 'Agence : suppression par le patron (propriétaire en face)', res = 'PRLF_Core2', file = 'apps/agence/server/sv_main.lua',
      has = { 'ryze:deletePropertyOwnerFront' } },
    { label = 'Agence : prix mis à jour (Maison luxe 2 à 15000, Grand entrepôt 10000)', res = 'PRLF_Core2', file = 'apps/agence/main_config.lua',
      has = { 'price = 15000', 'price = 10000' } },

    -- Police
    { label = 'Garage PM : plus de banalisées (Bana 2026, Ubermacht Bana)', res = 'PRLF_Core2', file = 'apps/police/config.lua',
      hasNot = { 'PM - Bana 2026', 'PM - Ubermacht Bana', '22.8469), 450.9582' } },
    -- Tenue staff
    { label = 'Mode staff : plus de tenue staff', res = 'wolf-admin', file = 'shared/client.lua',
      has = { 'WolfAdmin.DisableStaffOutfit = true' } },

    -- Menu illégal
    { label = 'Menu illégal : GPS missions/infos actif, revendications sans GPS', res = 'resource', file = 'client/nui.lua',
      has = { 'TriggerEvent("prlf:missions:gps"', 'GPS retiré du menu Revendications' } },
    { label = 'Menu illégal : commande prlf_positions_illegal', res = 'PRLF_discordRPC', file = 'modules/missions/server/main.lua',
      has = { "RegisterCommand('prlf_positions_illegal'" } },

    -- Divers
    { label = 'Mécano : perfs + custom pour les 3 garages', res = 'lscustom', file = 'config.lua',
      has = { 'Config.FullAccessJobs   = { "cergymeca", "pariscustom", "parismeca" }' } },
    { label = 'Menu Sport (touche W) désactivé', res = 'brutal_gym', file = 'config.lua',
      has = { 'SkillMenu = {Enabled = false' } },
    { label = 'Barber : caméra centrée', res = 'PRLF_Core', file = 'config/barber.lua',
      has = { 'Barber.CameraShift    = 0.15', 'Barber.CameraDistance = 0.75' } },
    { label = 'Outil console : prlf_hornys présent', res = 'PRLF_DBTools', file = 'server.lua',
      has = { "RegisterCommand('prlf_hornys'" } },
}

local function checkFile(c)
    local content = LoadResourceFile(c.res, c.file)
    if not content then
        line('ko', c.label, c.res .. '/' .. c.file .. ' introuvable')
        return
    end
    for _, txt in ipairs(c.has or {}) do
        if not content:find(txt, 1, true) then
            line('ko', c.label, 'ancienne version : manque « ' .. txt .. ' »')
            return
        end
    end
    for _, txt in ipairs(c.hasNot or {}) do
        if content:find(txt, 1, true) then
            line('ko', c.label, 'ancienne version : contient encore « ' .. txt .. ' »')
            return
        end
    end
    line('ok', c.label)
end

-- ------------------------------------------------------------------ base de données
local function scalar(sql, params)
    local ok, res = pcall(MySQL.scalar.await, sql, params or {})
    if ok then return res end
    return nil
end

local SOCIETY_ACCOUNTS = { 'society_bahama', 'society_paradise', 'society_taxi', 'society_gruppe' }

local function checkDatabase()
    for _, name in ipairs(SOCIETY_ACCOUNTS) do
        local shared = scalar('SELECT shared FROM addon_account WHERE name = ?', { name })
        local money = scalar('SELECT money FROM addon_account_data WHERE account_name = ?', { name })
        if shared == nil then
            line('ko', 'Compte société ' .. name, 'absent de addon_account : les achats/ventes échoueront')
        elseif tonumber(shared) ~= 1 then
            line('ko', 'Compte société ' .. name, 'existe mais shared = 0')
        else
            line('ok', 'Compte société ' .. name, 'solde ' .. tostring(money or 0) .. ' EUR')
        end
    end

    local jobs = scalar("SELECT COUNT(*) FROM jobs WHERE name = 'hornys'")
    local users = scalar("SELECT COUNT(*) FROM users WHERE job = 'hornys'")
    local bars = scalar('SELECT COUNT(*) FROM bar_builder WHERE infobar LIKE ? OR blipsinfo LIKE ? OR data LIKE ?', { '%horny%', '%horny%', '%horny%' })
    if (jobs or 0) == 0 and (users or 0) == 0 and (bars or 0) == 0 then
        line('ok', 'Hornys supprimé de la base (job, employés, bar/blip)')
    else
        line('warn', 'Hornys encore en base', ('job %s, employés %s, bar %s : lancer prlf_hornys puis prlf_hornys_supprimer OUI')
            :format(tostring(jobs), tostring(users), tostring(bars)))
    end
end

-- ------------------------------------------------------------------ commande
RegisterCommand('prlf_check', function(source)
    if source ~= 0 then
        print('^1[PRLF_DBTools] Commande refusée : console serveur uniquement.^7')
        return
    end
    CreateThread(function()
        OK, KO, WARN = 0, 0, 0
        print('^5========== PRLF CHECK : vérification des dernières corrections ==========^7')

        print('^5-- Scripts démarrés^7')
        for _, res in ipairs(RESOURCES) do
            local state = GetResourceState(res)
            if state == 'started' then line('ok', res) else line('ko', res, 'état : ' .. tostring(state)) end
        end

        print('^5-- Fichiers déployés (nouvelle version présente ?)^7')
        for _, c in ipairs(FILE_CHECKS) do checkFile(c) end

        print('^5-- Base de données^7')
        checkDatabase()

        print(('^5========== Résultat : ^2%d OK^5, ^1%d KO^5, ^3%d à faire^5 ==========^7'):format(OK, KO, WARN))
        if KO > 0 then
            print('^3KO sur un fichier = pas poussé ou pas encore déployé (git push origin main, attendre GitHub Actions).^7')
        end
        print('^3Rappel : tout OK ici mais pas en jeu = le script n\'a pas été redémarré (restart <script>).^7')
    end)
end, true)
