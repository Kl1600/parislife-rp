-- Justice : suivi des amendes (relance, prélèvement, échéancier).
local JX = PV.JX
local register, fail = JX.register, JX.fail

local function roles(ctx)
    local j = ctx.jrole
    local view = j == 'parquet' or j == 'siege' or j == 'greffier'
    return view, j == 'parquet' or j == 'siege'
end

register('j_amendes', function(ctx)
    local view, act = roles(ctx)
    if not view then return fail('Accès refusé.') end
    local u = (Config.Casier or {}).users
    local list = MySQL.query.await(([[SELECT a.`id`, a.`motif`, a.`by_name`, a.`at`, b.`amount` AS due, a.`amount`,
        CONCAT(u.`%s`, ' ', u.`%s`) AS name,
        (SELECT p.`id` FROM `shado_urssaf_plans` p WHERE p.`bill_id` = a.`bill_id` AND p.`state` IN ('actif','suspendu') LIMIT 1) AS plan,
        (SELECT p.`total` FROM `shado_urssaf_plans` p WHERE p.`bill_id` = a.`bill_id` AND p.`state` IN ('actif','suspendu') LIMIT 1) AS planTotal,
        (SELECT p.`remaining` FROM `shado_urssaf_plans` p WHERE p.`bill_id` = a.`bill_id` AND p.`state` IN ('actif','suspendu') LIMIT 1) AS planLeft
        FROM `shado_pv_amendes` a
        LEFT JOIN `billing` b ON b.`id` = a.`bill_id`
        LEFT JOIN `%s` u ON u.`%s` = a.`identifier`
        ORDER BY b.`id` IS NULL, a.`id` DESC LIMIT 150]]):format(u.first, u.last, u.table, u.identifier)) or {}
    return { list = list, canAct = act, maxParts = ConfigUrssaf.MaxEcheances }
end)

register('j_amendeAct', function(ctx, p)
    local view, act = roles(ctx)
    if not view or (p.act ~= 'remind' and not act) then return fail('Accès refusé.') end
    local a = MySQL.single.await('SELECT `identifier`, `bill_id` FROM `shado_pv_amendes` WHERE `id` = ?', { tonumber(p.id) })
    if not a then return fail('Amende introuvable.') end
    local u = { id = ctx.identifier, name = ctx.name, title = 'Justice' }
    local res
    if p.act == 'remind' then
        res = PV.prefAction('remind', u, { id = a.identifier })
    elseif p.act == 'levy' then
        res = PV.prefAction('levy', u, { bill = a.bill_id })
    elseif p.act == 'plan' then
        res = PV.prefAction('planCreate', u, { bill = a.bill_id, parts = p.parts, hours = p.hours })
    elseif p.act == 'cancelPlan' then
        local plan = MySQL.scalar.await("SELECT `id` FROM `shado_urssaf_plans` WHERE `bill_id` = ? AND `state` IN ('actif','suspendu') LIMIT 1", { a.bill_id })
        if not plan then return fail('Aucun échéancier en cours.') end
        res = PV.prefAction('planAct', u, { id = plan, act = 'cancel' })
    end
    return res or fail('Action inconnue.')
end)
