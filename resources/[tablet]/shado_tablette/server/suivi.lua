local function now() return os.time() end

local function fees()
    local rows = MySQL.query.await('SELECT `id`,`number`,`lawyer_id`,`fee` FROM `shado_pv_cabinet` WHERE `fee` LIKE ?', { '%"billId"%' }) or {}
    for _, r in ipairs(rows) do
        local fee = PV.decode(r.fee, {})
        if fee.billId and not MySQL.scalar.await('SELECT 1 FROM `billing` WHERE `id` = ?', { fee.billId }) then
            fee.paid, fee.billId = true, nil
            local n = MySQL.update.await('UPDATE `shado_pv_cabinet` SET `fee` = ?, `updated_at` = ? WHERE `id` = ? AND `fee` = ?', { json.encode(fee), now(), r.id, r.fee })
            local x = n == 1 and ESX.GetPlayerFromIdentifier(r.lawyer_id)
            if x then PV.toast(x.source, ('Honoraires réglés : %s'):format(r.number), 'success', 'Cabinet') end
        end
    end
end

local function reminders()
    local days = ConfigUrssaf.RappelAutoJours or 3
    local every = (ConfigUrssaf.RappelToutesLesHeures or 24) * 3600
    MySQL.query.await('INSERT IGNORE INTO `shado_bill_follow` (`bill_id`,`seen_at`,`reminded_at`) SELECT `id`, ?, 0 FROM `billing`', { now() })
    MySQL.query.await('DELETE f FROM `shado_bill_follow` f LEFT JOIN `billing` b ON b.`id` = f.`bill_id` WHERE b.`id` IS NULL')
    local rows = MySQL.query.await('SELECT b.`id`, b.`identifier`, b.`amount` FROM `billing` b JOIN `shado_bill_follow` f ON f.`bill_id` = b.`id` WHERE f.`seen_at` <= ? AND f.`reminded_at` <= ?',
        { now() - math.floor(days * 86400), now() - every }) or {}
    local due = {}
    for _, r in ipairs(rows) do
        local d = due[r.identifier] or { total = 0, ids = {} }
        d.total = d.total + r.amount
        d.ids[#d.ids + 1] = r.id
        due[r.identifier] = d
    end
    for identifier, d in pairs(due) do
        local job = identifier:match('^job:(.+)$')
        local targets = {}
        if job then
            for _, x in ipairs(ESX.GetExtendedPlayers('job', job)) do
                if x.job.grade_name == 'boss' then targets[#targets + 1] = x end
            end
        else
            targets[1] = ESX.GetPlayerFromIdentifier(identifier)
        end
        local text = job and ('Votre entreprise a %d facture(s) impayée(s) : %d €.'):format(#d.ids, d.total)
            or ('Vous avez %d facture(s) impayée(s) : %d €. Pensez à les régler.'):format(#d.ids, d.total)
        for _, x in ipairs(targets) do PV.toast(x.source, text, 'warn', 'Facture impayée') end
        if #targets > 0 then
            for _, id in ipairs(d.ids) do MySQL.update.await('UPDATE `shado_bill_follow` SET `reminded_at` = ? WHERE `bill_id` = ?', { now(), id }) end
        end
    end
end

MySQL.ready(function()
    MySQL.query.await('CREATE TABLE IF NOT EXISTS `shado_bill_follow` (`bill_id` INT UNSIGNED NOT NULL, `seen_at` INT UNSIGNED NOT NULL, `reminded_at` INT UNSIGNED NOT NULL, PRIMARY KEY (`bill_id`)) ENGINE=InnoDB')
    CreateThread(function()
        local tick = 0
        while true do
            Wait(60000)
            for _, job in ipairs(tick % 5 == 0 and { fees, reminders } or { fees }) do
                local done, err = pcall(job)
                if not done then print('^1[suivi] ' .. tostring(err) .. '^7') end
            end
            tick = tick + 1
        end
    end)
end)
