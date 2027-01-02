local T = Config.Tablette or {}
local SEC = T.security or {}
local RET = T.retention or {}
local JX = PV.JX
local register, fail = JX.register, JX.fail
local now, oneLine = PV.now, PV.oneLine
local canSee = PV.canSeeConsults

register('t_secConsults', function(ctx, p)
    if not canSee(ctx) then return fail('Accès refusé.') end
    local q = oneLine(p.q, 60)
    local kind = oneLine(p.kind, 20)
    local sql, args = 'SELECT * FROM `shado_pv_consult` WHERE 1=1', {}
    if kind ~= '' then sql = sql .. ' AND `kind` = ?' args[#args + 1] = kind end
    if q ~= '' then sql = sql .. ' AND (`name` LIKE ? OR `target` LIKE ?)' args[#args + 1] = '%' .. q .. '%' args[#args + 1] = '%' .. q .. '%' end
    sql = sql .. ' ORDER BY `id` DESC LIMIT ' .. (tonumber(SEC.consultListLimit) or 200)
    local list = {}
    for _, r in ipairs(MySQL.query.await(sql, args) or {}) do
        list[#list + 1] = { id = r.id, name = r.name, org = r.org, kind = r.kind, target = r.target, at = r.at }
    end
    return { list = list, keepDays = tonumber(RET.consultDays) or 90 }
end)

local function purge(table_, col, days, extra)
    days = tonumber(days)
    if not days or days <= 0 then return end
    pcall(function()
        MySQL.update.await(('DELETE FROM `%s` WHERE `%s` < ?%s'):format(table_, col, extra or ''), { now() - days * 86400 })
    end)
end
CreateThread(function()
    Wait(60000)
    while true do
        purge('shado_pv_consult', 'at', RET.consultDays or 90)
        purge('shado_pv_notifs', 'created_at', RET.notifDays or 30, ' AND `read_at` IS NOT NULL')
        purge('shado_pv_acc_log', 'at', RET.loginDays or 90)
        purge('shado_pv_siv_log', 'at', RET.sivDays or 90)
        purge('shado_pv_cic_log', 'at', RET.cicJournalDays or 60)
        Wait(6 * 3600 * 1000)
    end
end)
