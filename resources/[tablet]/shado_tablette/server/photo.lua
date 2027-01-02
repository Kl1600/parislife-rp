local JX = PV.JX
local register, fail = JX.register, JX.fail

MySQL.ready(function()
    MySQL.query.await([[CREATE TABLE IF NOT EXISTS `shado_pv_photos` (
        `identifier` VARCHAR(100) NOT NULL, `data` MEDIUMTEXT NOT NULL, `by_name` VARCHAR(100) NOT NULL, `at` INT UNSIGNED NOT NULL,
        PRIMARY KEY (`identifier`)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4]])
end)

function PV.photoOf(identifier)
    local ok, r = pcall(MySQL.single.await, 'SELECT `data`, `by_name`, `at` FROM `shado_pv_photos` WHERE `identifier` = ?', { identifier })
    return ok and r and { data = r.data, by = r.by_name, at = r.at } or nil
end

local function allowed(ctx) return not ctx.readOnly and PV.tabletteRights(ctx).fiche end

register('t_photoSave', function(ctx, p)
    if not allowed(ctx) then return fail('Accès refusé.') end
    local data, ref = p.data, tostring(p.ref or '')
    if ref == '' or type(data) ~= 'string' or #data > 250000 or data:sub(1, 23) ~= 'data:image/jpeg;base64,' then return fail('Photo invalide.') end
    if not PV.rate('photo:' .. ctx.identifier, 5, 60) then return fail('Trop de photos : patientez une minute.') end
    MySQL.query.await('INSERT INTO `shado_pv_photos` (`identifier`, `data`, `by_name`, `at`) VALUES (?, ?, ?, ?) ON DUPLICATE KEY UPDATE `data` = VALUES(`data`), `by_name` = VALUES(`by_name`), `at` = VALUES(`at`)',
        { ref, data, ctx.name, PV.now() })
    return { ok = true }
end)

register('t_photoDelete', function(ctx, p)
    if not allowed(ctx) then return fail('Accès refusé.') end
    MySQL.update.await('DELETE FROM `shado_pv_photos` WHERE `identifier` = ?', { tostring(p.ref or '') })
    return { ok = true }
end)

MySQL.ready(function()
    MySQL.query.await([[CREATE TABLE IF NOT EXISTS `shado_pv_profiles` (
        `identifier` VARCHAR(100) NOT NULL, `photo` MEDIUMTEXT NULL, `phone` VARCHAR(20) NOT NULL DEFAULT '',
        `email` VARCHAR(80) NOT NULL DEFAULT '', `address` VARCHAR(120) NOT NULL DEFAULT '', `bio` VARCHAR(300) NOT NULL DEFAULT '',
        PRIMARY KEY (`identifier`)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4]])
end)

function PV.profileGet(identifier)
    local ok, r = pcall(MySQL.single.await, 'SELECT `photo`, `phone`, `email`, `address`, `bio` FROM `shado_pv_profiles` WHERE `identifier` = ?', { identifier })
    r = ok and r or {}
    local phone = LBP.number(identifier)
    if (Config.LbPhone or {}).numbers == false then phone = r.phone end
    return { photo = r.photo or '', phone = phone or '', email = r.email or '', address = r.address or '', bio = r.bio or '' }
end

function PV.profileSave(identifier, p)
    local function clean(v, max) return (tostring(v or ''):gsub('[%c]', ' '):gsub('^%s+', ''):gsub('%s+$', '')):sub(1, max) end
    local photo = tostring(p.photo or '')
    -- Le numéro vient de phone_phones : il n'est plus saisi à la main.
    local phone, email = (Config.LbPhone or {}).numbers == false and clean(p.phone, 20) or '', clean(p.email, 80)
    local data = photo:sub(1, 23) == 'data:image/jpeg;base64,' and #photo <= 250000
    local link = #photo <= 400 and photo:match('^https://[^%s"\'<>@]+$') ~= nil
    if photo ~= '' and not data and not link then return nil, 'Photo invalide : utilisez un lien https ou la photo en jeu.' end
    if phone ~= '' and not phone:match('^[%d%s%+%.%-]+$') then return nil, 'Numéro de téléphone invalide.' end
    if email ~= '' and not email:match('^[^%s@]+@[^%s@]+%.[^%s@]+$') then return nil, 'Adresse mail invalide.' end
    local row = { identifier, photo, phone, email, clean(p.address, 120), clean(p.bio, 300) }
    MySQL.query.await('INSERT INTO `shado_pv_profiles` (`identifier`, `photo`, `phone`, `email`, `address`, `bio`) VALUES (?, ?, ?, ?, ?, ?) ON DUPLICATE KEY UPDATE `photo` = VALUES(`photo`), `phone` = VALUES(`phone`), `email` = VALUES(`email`), `address` = VALUES(`address`), `bio` = VALUES(`bio`)', row)
    return PV.profileGet(identifier)
end

register('t_profileSave', function(ctx, p)
    if not PV.rate('profile:' .. ctx.identifier, 6, 60) then return fail('Trop de modifications : patientez une minute.') end
    local profile, err = PV.profileSave(ctx.identifier, p)
    if not profile then return fail(err) end
    return { ok = true, profile = profile }
end)
