local T = Config.Tablette or {}
local F = T.fiche or {}
local JX = PV.JX
local register, fail = JX.register, JX.fail
local now, oneLine = PV.now, PV.oneLine
local CC = Config.Casier or {}
local U = CC.users or { table = 'users', identifier = 'identifier', first = 'firstname', last = 'lastname', birth = 'dateofbirth' }

local function norm(s) return PV.norm(s) end

local function Q(sql, args)
    local ok, rows = pcall(function() return MySQL.query.await(sql, args) end)
    if not ok then print(('^1[shado_pv] fiche : %s^7'):format(tostring(rows))) return {} end
    return rows or {}
end

register('t_fiche', function(ctx, p)
    local r = PV.tabletteRights(ctx)
    if not r.fiche then return fail('Accès refusé.') end
    if not PV.rate('fiche:' .. ctx.identifier, F.rateMax or 30, 60) then return fail('Trop de recherches : patientez une minute.') end
    local refId = oneLine(p.ref, 100)
    local nom, prenom = norm(p.nom), norm(p.prenom)
    if refId == '' and #nom < 2 then return fail('Saisissez au moins 2 lettres du nom.') end
    pcall(PV.logConsult, ctx, 'fiche', ('%s %s'):format(oneLine(p.nom, 60), oneLine(p.prenom, 60)))
    local likeN, likeP = nom .. '%', prenom ~= '' and (prenom .. '%') or '%'
    local rawN, rawP = oneLine(p.nom, 60):gsub('[%%_]', ''):lower() .. '%', oneLine(p.prenom, 60):gsub('[%%_]', ''):lower()
    rawP = rawP ~= '' and (rawP .. '%') or '%'
    local limit = F.limit or 15

    local people = {}
    if refId ~= '' then
        pcall(function()
            local u = MySQL.single.await(('SELECT `%s` AS id, `%s` AS first, `%s` AS last, `%s` AS birth FROM `%s` WHERE `%s` = ?'):format(U.identifier, U.first, U.last, U.birth, U.table, U.identifier), { refId })
            if u then
                people[1] = { id = u.id, nom = (u.last or ''):upper(), prenom = u.first or '', naissance = u.birth or '' }
                nom, prenom = norm(u.last), norm(u.first)
                likeN, likeP = nom .. '%', prenom .. '%'
            end
        end)
    end
    if #people == 0 and #nom >= 2 then pcall(function()
        local rows = MySQL.query.await(('SELECT `%s` AS id, `%s` AS first, `%s` AS last, `%s` AS birth FROM `%s` WHERE LOWER(`%s`) LIKE ? AND LOWER(`%s`) LIKE ? LIMIT 8')
            :format(U.identifier, U.first, U.last, U.birth, U.table, U.last, U.first), { rawN, rawP }) or {}
        for _, u in ipairs(rows) do people[#people + 1] = { id = u.id, nom = (u.last or ''):upper(), prenom = u.first or '', naissance = u.birth or '' } end
    end) end
    local one = #people == 1 and people[1] or nil

    local out = { people = people, casier = {}, dossiers = {}, plaintes = {}, vehicles = {}, permis = nil, fpr = {} }
    for _, c in ipairs(Q('SELECT `dossier_no`, `infraction`, `verdict`, `juridiction`, `decided_at` FROM `shado_pv_casier` WHERE `nom_k` LIKE ? AND `prenom_k` LIKE ? ORDER BY `decided_at` DESC LIMIT ' .. limit, { likeN, likeP }) or {}) do
        out.casier[#out.casier + 1] = { number = c.dossier_no, infraction = c.infraction, verdict = c.verdict, juridiction = c.juridiction, at = c.decided_at }
    end
    local scopeOrg = ctx.org
    for _, d in ipairs(Q('SELECT `number`, `title`, `status`, `infractions`, `org`, `created_at` FROM `shado_pv_dossiers` WHERE `suspect_nom` LIKE ? AND `suspect_prenom` LIKE ? ORDER BY `id` DESC LIMIT ' .. limit, { likeN, likeP }) or {}) do
        if ctx.jrole or d.org == scopeOrg or ctx.boss then
            out.dossiers[#out.dossiers + 1] = { number = d.number, title = d.title, status = d.status, infractions = d.infractions, at = d.created_at }
        end
    end
    for _, c in ipairs(Q('SELECT `number`, `kind`, `status`, `infraction`, `org`, `created_at` FROM `shado_pv_plaintes` WHERE `nom_k` LIKE ? ORDER BY `id` DESC LIMIT ' .. limit, { likeN }) or {}) do
        if ctx.jrole or c.org == scopeOrg or ctx.boss then
            out.plaintes[#out.plaintes + 1] = { number = c.number, kind = c.kind, status = c.status, infraction = c.infraction, at = c.created_at }
        end
    end
    if one then
        if r.permis and PV.permisView then
            local okp, view = pcall(PV.permisView, one.id, { last = one.nom, first = one.prenom, birth = one.naissance })
            if okp then out.permisView = view; out.permis = { points = view.points, max = (T.permis or {}).startPoints or 12 } end
        elseif PV.pointsOf then
            pcall(function() out.permis = { points = PV.pointsOf(one.id), max = (T.permis or {}).startPoints or 12 } end)
        end
        out.ref = one.id
        out.canFine = r.sivFine and true or false
        -- Une amende est réglée quand sa facture a disparu de `billing`.
        out.amendes = Q([[SELECT a.`amount`, a.`motif`, a.`by_name`, a.`at`, b.`id` IS NULL AS paid FROM `shado_pv_amendes` a
            LEFT JOIN `billing` b ON b.`id` = a.`bill_id` WHERE a.`identifier` = ? ORDER BY a.`id` DESC LIMIT 15]], { one.id })
        if out.canFine then
            out.natinf = {}
            for _, n in ipairs(Config.Natinf or {}) do out.natinf[#out.natinf + 1] = { code = n.code, label = n.label, prix = n.prix } end
        end
        out.phone = LBP.number(one.id) or (PV.profileGet and PV.profileGet(one.id).phone) or ''
        out.prefecture = {
            controles = Q("SELECT `id`, `motif`, `state`, `agent`, `at` FROM `shado_urssaf_controls` WHERE `kind` = 'personne' AND `target` = ? ORDER BY `id` DESC LIMIT 10", { one.id }),
            notes = Q("SELECT `text`, `agent`, `at` FROM `shado_urssaf_notes` WHERE `scope` = 'pref' AND `ref` = ? ORDER BY `id` DESC LIMIT 10", { one.id }),
        }
        out.photo = PV.photoOf and PV.photoOf(one.id) or nil
        local _, _, canAdd = JX.casierRights(ctx)
        out.canCasierAdd = canAdd
        local V = (T.siv or {}).vehicles
        if V then
            pcall(function()
                local cols = ('`%s` AS plate'):format(V.plate) .. (V.props and (', `' .. V.props .. '` AS props') or '')
                for _, v in ipairs(MySQL.query.await(('SELECT %s FROM `%s` WHERE `%s` = ? LIMIT 30'):format(cols, V.table, V.owner or 'owner'), { one.id }) or {}) do
                    local props = PV.decode(v.props, {})
                    local ins = PV.insuranceOf and PV.insuranceOf(v.plate) or nil
                    out.vehicles[#out.vehicles + 1] = { plate = v.plate, model = props.modelName or props.model, insured = ins and ins.insured or nil, days = ins and ins.days or nil }
                end
            end)
        end
    end
    if PV.fprMatch then
        local pk = prenom
        local okf, res = pcall(function()
            if one then return PV.fprMatch(one.nom, one.prenom, one.id) end
            if #nom >= 2 and #pk >= 2 then return PV.fprMatch(nom, pk) end
            return {}
        end)
        out.fpr = okf and res or {}
        if #out.fpr > 0 then pcall(PV.fprConsulted, ctx, out.fpr, 'fiche personne') end
    end
    return out
end)

-- Amende à un civil depuis sa fiche : facture esx_billing.
register('t_civilFine', function(ctx, p)
    local r = PV.tabletteRights(ctx)
    if not r.fiche or not r.sivFine then return fail('Accès refusé.') end
    if not PV.rate('amende:' .. ctx.identifier, 10, 60) then return fail('Trop d\'amendes : patientez une minute.') end
    local who = oneLine(p.ref, 100)
    if who == ctx.identifier then return fail('Vous ne pouvez pas vous verbaliser vous-même.') end
    if not MySQL.scalar.await(('SELECT 1 FROM `%s` WHERE `%s` = ?'):format(U.table, U.identifier), { who }) then return fail('Personne introuvable.') end

    local code
    for _, n in ipairs(Config.Natinf or {}) do
        if n.code == p.code then code = n end
    end
    local amount = math.floor(tonumber(p.amount) or 0)
    if amount == 0 and code then amount = math.floor(tonumber(code.prix) or 0) end
    local max = math.max((Config.Facturation or {}).montantMax or 5000, code and tonumber(code.prix) or 0)
    if amount < 1 or amount > max then return fail(('Montant de 1 à %d €.'):format(max)) end

    local motif, detail = oneLine(p.nom, 90), oneLine(p.txt, 200)
    if motif == '' and code then motif = code.label end
    if detail ~= '' then motif = motif ~= '' and (motif .. ' : ' .. detail) or detail end
    if #motif < 3 then return fail('Indiquez le motif.') end

    local billId, why = PV.billing.send(who, ctx, 'Amende : ' .. motif, amount)
    if not billId then return fail('Facture non envoyée : ' .. why .. '.') end
    PV.logWebhook('Amende', ('%d € — %s\nPar **%s**'):format(amount, motif, ctx.name))
    return { ok = true }
end)
