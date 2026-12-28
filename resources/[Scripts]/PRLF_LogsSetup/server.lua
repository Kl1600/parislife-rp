-- =====================================================================
--  PRLF_LogsSetup  (TEMPORAIRE - à supprimer une fois utilisé)
--
--  Crée sur le Discord de logs :
--    - dans la catégorie existante « LOGS SERVEUR » (convar prlf_logs_category),
--    - tous les salons de PRLF_Logs, synchronisés avec la catégorie,
--    - un webhook « ParisLife Logs » dans chaque salon.
--  Puis écrit les lignes à coller dans server.cfg dans le fichier
--    resources/[Scripts]/PRLF_LogsSetup/server_cfg_logs.txt
--
--  Utilisation (console txAdmin) :  creerlogs <ID du serveur Discord de logs>
--  Le bot (token prlf_discord_bot_token) doit être sur ce serveur Discord
--  avec les permissions « Gérer les salons » et « Gérer les webhooks ».
--  Les salons qui existent déjà (même nom dans la catégorie) sont réutilisés :
--  on peut relancer la commande sans créer de doublons.
-- =====================================================================

local API = 'https://discord.com/api/v10'
local WEBHOOK_NAME = 'ParisLife Logs'
local running = false

local function request(token, method, path, body)
    for _ = 1, 6 do
        local p = promise.new()
        PerformHttpRequest(API .. path, function(status, resp, headers)
            p:resolve({ status = status, body = resp, headers = headers })
        end, method, body and json.encode(body) or '', {
            ['Authorization'] = 'Bot ' .. token,
            ['Content-Type'] = 'application/json',
            ['X-Audit-Log-Reason'] = 'PRLF_LogsSetup',
        })
        local r = Citizen.Await(p)
        if r.status == 429 then
            local ok, d = pcall(json.decode, r.body or '')
            local waitMs = math.floor(((ok and d and d.retry_after) or 2) * 1000) + 300
            print(('[PRLF_LogsSetup] Discord demande d\'attendre %.1f s...'):format(waitMs / 1000))
            Wait(waitMs)
        else
            local ok, data = pcall(json.decode, r.body or '')
            return r.status, ok and data or nil
        end
    end
    return 429, nil
end

local CATEGORY_NAME = GetConvar('prlf_logs_category', 'LOGS SERVEUR')

-- compare les noms sans tenir compte des majuscules, emojis, espaces et séparateurs
local function normalize(name)
    return (tostring(name or ''):lower():gsub('[^%w]', ''))
end

local function hasOurWebhook(token, channelId)
    local st, hooks = request(token, 'GET', '/channels/' .. channelId .. '/webhooks')
    if st ~= 200 or type(hooks) ~= 'table' then return false end
    for _, h in ipairs(hooks) do
        if h.name == WEBHOOK_NAME then return true end
    end
    return false
end

local function same(a, b)
    return tostring(a or ''):lower() == tostring(b or ''):lower()
end

RegisterCommand('creerlogs', function(source, args)
    if source ~= 0 then return end
    if running then return print('[PRLF_LogsSetup] Déjà en cours, patiente.') end

    local guild = args[1] or GetConvar('prlf_logs_guild', '')
    local token = GetConvar('prlf_discord_bot_token', '')
    if guild == '' then return print('^1[PRLF_LogsSetup] Utilisation : creerlogs <ID du serveur Discord de logs>^0') end
    if token == '' then return print('^1[PRLF_LogsSetup] Token du bot introuvable (set prlf_discord_bot_token dans server.cfg).^0') end

    running = true
    CreateThread(function()
        local ok, err = pcall(function()
            print('[PRLF_LogsSetup] Lecture des salons du serveur Discord...')
            local status, channels = request(token, 'GET', '/guilds/' .. guild .. '/channels')
            if status == 403 or status == 401 then
                error("le bot n'a pas accès à ce serveur Discord (invite-le avec les permissions Gérer les salons + Gérer les webhooks)")
            elseif status ~= 200 or type(channels) ~= 'table' then
                -- diagnostic : quel bot, et sur quels serveurs il est
                local st1, me = request(token, 'GET', '/users/@me')
                if st1 ~= 200 or not me then
                    error('token du bot refusé par Discord (code ' .. tostring(st1) .. ') : vérifie prlf_discord_bot_token')
                end
                print(('[PRLF_LogsSetup] Bot utilisé : %s (ID %s)'):format(tostring(me.username), tostring(me.id)))
                local st2, guilds = request(token, 'GET', '/users/@me/guilds')
                if st2 == 200 and type(guilds) == 'table' then
                    print('[PRLF_LogsSetup] Serveurs Discord où ce bot est présent :')
                    for _, g in ipairs(guilds) do
                        print(('    - %s  ->  ID %s'):format(tostring(g.name), tostring(g.id)))
                    end
                end
                error('serveur ' .. guild .. ' introuvable pour ce bot (code ' .. tostring(status) .. ') : invite ce bot sur le Discord de logs ou utilise un des ID ci-dessus')
            end

            -- catégorie cible : nom exact (par défaut « LOGS SERVEUR »), jamais créée automatiquement
            local wantedCat = normalize(CATEGORY_NAME)
            local category
            for _, c in ipairs(channels) do
                if c.type == 4 and normalize(c.name) == wantedCat then category = c break end
            end
            if not category then
                print('[PRLF_LogsSetup] Catégories présentes sur ce serveur :')
                for _, c in ipairs(channels) do
                    if c.type == 4 then print('    - ' .. tostring(c.name)) end
                end
                error('catégorie « ' .. CATEGORY_NAME .. ' » introuvable')
            end
            print('[PRLF_LogsSetup] Catégorie utilisée : ' .. category.name)
            local overwrites = category.permission_overwrites or {}

            local lines, wantedList = {}, exports.PRLF_Logs:GetChannels()
            local wypeUrl
            for i, want in ipairs(wantedList) do
                -- salon : réutilisé s'il existe déjà dans la catégorie, sinon créé (permissions = celles de la catégorie)
                local chan
                for _, c in ipairs(channels) do
                    if c.type == 0 and c.parent_id == category.id and same(c.name, want.name) then chan = c break end
                end
                if not chan then
                    -- salon déjà créé par ce bot dans une autre catégorie (repéré par son webhook) : on le déplace
                    for _, c in ipairs(channels) do
                        if c.type == 0 and c.parent_id ~= category.id and same(c.name, want.name) and hasOurWebhook(token, c.id) then
                            local st, moved = request(token, 'PATCH', '/channels/' .. c.id, { parent_id = category.id, lock_permissions = true })
                            if (st == 200) and moved then
                                print(('[PRLF_LogsSetup] %s déplacé dans %s'):format(want.name, category.name))
                                c.parent_id = category.id
                                chan = c
                                Wait(700)
                            end
                            break
                        end
                    end
                end
                if not chan then
                    status, chan = request(token, 'POST', '/guilds/' .. guild .. '/channels', {
                        name = want.name, type = 0, parent_id = category.id, permission_overwrites = overwrites,
                    })
                    if (status ~= 201 and status ~= 200) or not chan then
                        print(('^1[PRLF_LogsSetup] Salon %s : création impossible (code %s)^0'):format(want.name, tostring(status)))
                        goto continue
                    end
                    channels[#channels + 1] = chan
                    Wait(700)
                end

                -- webhook : réutilisé s'il existe, sinon créé
                do
                    local hook
                    local st, hooks = request(token, 'GET', '/channels/' .. chan.id .. '/webhooks')
                    if st == 200 and type(hooks) == 'table' then
                        for _, h in ipairs(hooks) do
                            if h.name == WEBHOOK_NAME and h.token then hook = h break end
                        end
                    end
                    if not hook then
                        st, hook = request(token, 'POST', '/channels/' .. chan.id .. '/webhooks', { name = WEBHOOK_NAME })
                        if (st ~= 200 and st ~= 201) or not hook or not hook.token then
                            print(('^1[PRLF_LogsSetup] Salon %s : webhook impossible (code %s)^0'):format(want.name, tostring(st)))
                            goto continue
                        end
                        Wait(700)
                    end
                    local url = ('https://discord.com/api/webhooks/%s/%s'):format(hook.id, hook.token)
                    lines[#lines + 1] = ('set prlf_logs_%s "%s"'):format(want.key, url)
                    if want.key == 'wype' then wypeUrl = url end
                    print(('[PRLF_LogsSetup] %d/%d  %s  OK'):format(i, #wantedList, want.name))
                end
                ::continue::
            end

            if wypeUrl then lines[#lines + 1] = ('set prlf_wype_webhook "%s"'):format(wypeUrl) end

            local text = '# Discord de logs - lignes à coller dans server.cfg (avant les ensure)\n' .. table.concat(lines, '\n') .. '\n'
            SaveResourceFile(GetCurrentResourceName(), 'server_cfg_logs.txt', text, -1)
            print('^2[PRLF_LogsSetup] Terminé : ' .. #lines .. ' ligne(s) écrites dans resources/[Scripts]/PRLF_LogsSetup/server_cfg_logs.txt^0')
            print('^2[PRLF_LogsSetup] Copie-les dans server.cfg, redémarre, puis SUPPRIME le dossier PRLF_LogsSetup.^0')
        end)
        if not ok then print('^1[PRLF_LogsSetup] Arrêt : ' .. tostring(err) .. '^0') end
        running = false
    end)
end, true)

print('^3[PRLF_LogsSetup] Prêt. Tape dans la console : creerlogs <ID du serveur Discord de logs>^0')
