-- =====================================================================
--  Liste des employés pour le patron (onglet « Employés » de la tablette F6)
--  + suivi de ce que chaque mécano rapporte (customs payées, factures envoyées)
--  Table créée automatiquement : meca_stats
-- =====================================================================
local ESX = exports["es_extended"]:getSharedObject()

MySQL.ready(function()
	MySQL.Async.execute([[
		CREATE TABLE IF NOT EXISTS `meca_stats` (
			`identifier`    VARCHAR(80)  NOT NULL,
			`society`       VARCHAR(50)  NOT NULL,
			`customs_count` INT          NOT NULL DEFAULT 0,
			`customs_total` BIGINT       NOT NULL DEFAULT 0,
			`profit_total`  BIGINT       NOT NULL DEFAULT 0,
			`bills_count`   INT          NOT NULL DEFAULT 0,
			`bills_total`   BIGINT       NOT NULL DEFAULT 0,
			PRIMARY KEY (`identifier`, `society`)
		)
	]], {})
	MySQL.Async.execute([[
		CREATE TABLE IF NOT EXISTS `meca_faces` (
			`identifier` VARCHAR(80) NOT NULL,
			`img`        MEDIUMTEXT  NOT NULL,
			`updated`    INT         NOT NULL DEFAULT 0,
			PRIMARY KEY (`identifier`)
		)
	]], {})
	MySQL.Async.execute([[
		CREATE TABLE IF NOT EXISTS `meca_actions` (
			`identifier` VARCHAR(80) NOT NULL,
			`society`    VARCHAR(50) NOT NULL,
			`action`     VARCHAR(30) NOT NULL,
			`count`      INT         NOT NULL DEFAULT 0,
			PRIMARY KEY (`identifier`, `society`, `action`)
		)
	]], {})
end)

local function AddStat(identifier, society, customs, customsTotal, profit, bills, billsTotal)
	if not identifier or not society then return end
	MySQL.Async.execute([[
		INSERT INTO meca_stats (identifier, society, customs_count, customs_total, profit_total, bills_count, bills_total)
		VALUES (@id, @soc, @c, @ct, @p, @b, @bt)
		ON DUPLICATE KEY UPDATE
			customs_count = customs_count + @c, customs_total = customs_total + @ct,
			profit_total = profit_total + @p, bills_count = bills_count + @b, bills_total = bills_total + @bt
	]], { ['@id'] = identifier, ['@soc'] = society, ['@c'] = customs, ['@ct'] = customsTotal,
	      ['@p'] = profit, ['@b'] = bills, ['@bt'] = billsTotal })
end

local function MecaSocietyOf(xPlayer)
	local job = xPlayer.getJob()
	if config.AllMecano[job.name] then return job end
	local job2 = xPlayer.getJob2 and xPlayer.getJob2()
	if job2 and config.AllMecano[job2.name] then return job2 end
	return nil
end

-- Custom payée par un client (appelé par lscustom côté serveur, jamais par un client)
AddEventHandler('vMecano:addCustomStat', function(mechanicSrc, amount, profit)
	local xPlayer = ESX.GetPlayerFromId(mechanicSrc)
	if not xPlayer then return end
	local job = MecaSocietyOf(xPlayer)
	if not job then return end
	AddStat(xPlayer.identifier, job.name, 1, math.floor(tonumber(amount) or 0), math.floor(tonumber(profit) or 0), 0, 0)
end)

-- Facture envoyée depuis la tablette / le menu contextuel (le montant vient de la config, pas du client)
local lastBill = {}
RegisterNetEvent('vMecano:billSent', function(index)
	local src = source
	local xPlayer = ESX.GetPlayerFromId(src)
	local f = config.facture[tonumber(index) or 0]
	if not xPlayer or not f then return end
	local job = MecaSocietyOf(xPlayer)
	if not job then return end
	local now = os.time()
	if lastBill[src] and now - lastBill[src] < 2 then return end -- anti-spam
	lastBill[src] = now
	AddStat(xPlayer.identifier, job.name, 0, 0, 0, 1, f.price)
end)

-- Photo du visage RP (prise par le jeu du mécano lui-même), renouvelée une fois par semaine
local FACE_EVERY = 7 * 24 * 3600
local faceDate = {} -- identifier -> date de la dernière photo (cache)
local lastFace = {}

local function FaceDate(identifier)
	if faceDate[identifier] == nil then
		local r = MySQL.Sync.fetchScalar('SELECT updated FROM meca_faces WHERE identifier = @id', { ['@id'] = identifier })
		faceDate[identifier] = tonumber(r) or 0
	end
	return faceDate[identifier]
end

ESX.RegisterServerCallback('vMecano:needFace', function(source, cb)
	local xPlayer = ESX.GetPlayerFromId(source)
	if not xPlayer or not MecaSocietyOf(xPlayer) then return cb(false) end
	cb(os.time() - FaceDate(xPlayer.identifier) >= FACE_EVERY)
end)
RegisterNetEvent('vMecano:saveFace', function(img)
	local src = source
	if type(img) ~= 'string' or img:sub(1, 15) ~= 'data:image/jpeg' or #img > 60000 then return end
	local xPlayer = ESX.GetPlayerFromId(src)
	if not xPlayer or not MecaSocietyOf(xPlayer) then return end
	local now = os.time()
	if lastFace[src] and now - lastFace[src] < 60 then return end
	if now - FaceDate(xPlayer.identifier) < FACE_EVERY then return end -- déjà une photo de moins d'une semaine
	lastFace[src] = now
	faceDate[xPlayer.identifier] = now
	MySQL.Async.execute([[
		INSERT INTO meca_faces (identifier, img, updated) VALUES (@id, @img, @t)
		ON DUPLICATE KEY UPDATE img = @img, updated = @t
	]], { ['@id'] = xPlayer.identifier, ['@img'] = img, ['@t'] = now })
end)

-- Réparations, nettoyages, fourrières faits depuis la tablette / le menu contextuel
local ACTIONS = { repair = true, clean = true, impound = true }
local lastAction = {}
RegisterNetEvent('vMecano:actionDone', function(action)
	local src = source
	if not ACTIONS[action] then return end
	local xPlayer = ESX.GetPlayerFromId(src)
	if not xPlayer then return end
	local job = MecaSocietyOf(xPlayer)
	if not job then return end
	local key, now = src .. action, os.time()
	if lastAction[key] and now - lastAction[key] < 5 then return end -- une action prend au moins 7 s en jeu
	lastAction[key] = now
	MySQL.Async.execute([[
		INSERT INTO meca_actions (identifier, society, action, count) VALUES (@id, @soc, @a, 1)
		ON DUPLICATE KEY UPDATE count = count + 1
	]], { ['@id'] = xPlayer.identifier, ['@soc'] = job.name, ['@a'] = action })
end)

AddEventHandler('playerDropped', function()
	lastBill[source] = nil
	lastFace[source] = nil
	for k in pairs(lastAction) do if k:find('^' .. source .. '%a') then lastAction[k] = nil end end
end)

-- Liste complète des employés (patron uniquement)
-- petites requêtes séparées (pas de JOIN : évite les erreurs d'interclassement entre tables)
local function Query(sql, params)
	local p, done = promise.new(), false
	local function finish(v) if not done then done = true p:resolve(v) end end
	local ok, err = pcall(function()
		MySQL.Async.fetchAll(sql, params or {}, function(rows) finish(rows or {}) end)
	end)
	if not ok then print('^1[vMecano]^7 ' .. tostring(err)) return {} end
	SetTimeout(5000, function() finish(nil) end) -- jamais bloqué si la requête échoue
	return Citizen.Await(p)
end

ESX.RegisterServerCallback('vMecano:getEmployees', function(source, cb)
	local xPlayer = ESX.GetPlayerFromId(source)
	if not xPlayer then return cb({ error = 'Joueur introuvable.' }) end
	local job = MecaSocietyOf(xPlayer)
	if not job or job.grade_name ~= 'boss' then return cb({ error = 'Réservé au patron.' }) end
	local society = job.name

	local grades = Query('SELECT grade, label FROM job_grades WHERE job_name = @job', { ['@job'] = society }) or {}
	local gradeLabel = {}
	for _, g in ipairs(grades) do gradeLabel[tonumber(g.grade)] = g.label end

	local dbRows = Query('SELECT identifier, firstname, lastname, job_grade FROM users WHERE job = @job ORDER BY job_grade DESC, lastname ASC', { ['@job'] = society })
	if not dbRows then return cb({ error = 'Impossible de lire la liste des employés (voir la console serveur).' }) end

	-- ESX n'enregistre le métier en base qu'à la sauvegarde du joueur : une recrue (ou un licencié)
	-- encore connecté n'y est pas à jour. On prend donc les joueurs connectés en priorité.
	local rows, seen = {}, {}
	for _, xTarget in pairs(ESX.GetExtendedPlayers()) do
		local j = xTarget.getJob()
		local j2 = xTarget.getJob2 and xTarget.getJob2()
		local mj = (j and j.name == society) and j or ((j2 and j2.name == society) and j2 or nil)
		seen[xTarget.identifier] = true
		if mj then
			local first, last = xTarget.get and xTarget.get('firstName'), xTarget.get and xTarget.get('lastName')
			local full = xTarget.getName and xTarget.getName() or ''
			rows[#rows + 1] = {
				identifier = xTarget.identifier,
				firstname = first or full, lastname = first and last or '',
				job_grade = tonumber(mj.grade) or 0, gradeLabel = mj.grade_label,
				isJob2 = mj ~= j,
			}
		end
	end
	for _, r in ipairs(dbRows) do
		if not seen[r.identifier] then rows[#rows + 1] = r end -- hors ligne : la base est à jour
	end
	table.sort(rows, function(a, b)
		local ga, gb = tonumber(a.job_grade) or 0, tonumber(b.job_grade) or 0
		if ga ~= gb then return ga > gb end
		return tostring(a.lastname or '') < tostring(b.lastname or '')
	end)

	local stats = {}
	for _, r in ipairs(Query('SELECT * FROM meca_stats WHERE society = @job', { ['@job'] = society }) or {}) do stats[r.identifier] = r end
	local acts = {}
	for _, r in ipairs(Query('SELECT identifier, action, count FROM meca_actions WHERE society = @job', { ['@job'] = society }) or {}) do
		acts[r.identifier] = acts[r.identifier] or {}
		acts[r.identifier][r.action] = tonumber(r.count) or 0
	end

	local faces = {}
	local ids = {}
	for _, r in ipairs(rows) do ids[#ids + 1] = r.identifier end
	if #ids > 0 then
		local marks = string.rep('?,', #ids):sub(1, -2)
		for _, r in ipairs(Query('SELECT identifier, img FROM meca_faces WHERE identifier IN (' .. marks .. ')', ids) or {}) do
			faces[r.identifier] = r.img
		end
	end

	local inService = (service or {})[society] or {}
	local list = {}
	for _, r in ipairs(rows) do
		local xTarget = ESX.GetPlayerFromIdentifier(r.identifier)
		local status = 'Hors ligne'
		if xTarget then
			status = (inService[xTarget.source] and inService[xTarget.source][1]) and 'En service' or 'Connecté'
		end
		local name = ((r.firstname or '') .. ' ' .. (r.lastname or '')):gsub('^%s+', ''):gsub('%s+$', '')
		local st, a = stats[r.identifier] or {}, acts[r.identifier] or {}
		list[#list + 1] = {
			name = name ~= '' and name or 'Inconnu',
			grade = r.gradeLabel or gradeLabel[tonumber(r.job_grade)] or ('Grade ' .. tostring(r.job_grade)),
			identifier = r.identifier,
			canFire = r.identifier ~= xPlayer.identifier and (tonumber(r.job_grade) or 0) < (tonumber(job.grade) or 0),
			status = status,
			customs = tonumber(st.customs_count) or 0, customsTotal = tonumber(st.customs_total) or 0,
			profit = tonumber(st.profit_total) or 0,
			bills = tonumber(st.bills_count) or 0, billsTotal = tonumber(st.bills_total) or 0,
			repairs = a.repair or 0, cleans = a.clean or 0, impounds = a.impound or 0,
			src = xTarget and xTarget.source or nil,
			face = faces[r.identifier],
		}
	end
	cb(list)
end)

-- =====================================================================
--  Licencier un employé (patron uniquement, depuis l'onglet « Employés »)
--  Impossible de se licencier soi-même ou de licencier un grade égal ou supérieur.
-- =====================================================================
local UNEMPLOYED, UNEMPLOYED2 = 'unemployed', 'unemployed2'
local lastFire = {}

local function FireNotify(src, msg)
	TriggerClientEvent('vMecano:notify', src, msg, 'Entreprise') -- dNotif Parislife
end

ESX.RegisterServerCallback('vMecano:fireEmployee', function(source, cb, identifier)
	local xPlayer = ESX.GetPlayerFromId(source)
	if not xPlayer or type(identifier) ~= 'string' then return cb({ ok = false, msg = 'Action impossible.' }) end
	local job = MecaSocietyOf(xPlayer)
	if not job or job.grade_name ~= 'boss' then return cb({ ok = false, msg = 'Réservé au patron.' }) end
	if identifier == xPlayer.identifier then return cb({ ok = false, msg = 'Tu ne peux pas te licencier toi-même.' }) end
	local now = os.time()
	if lastFire[source] and now - lastFire[source] < 2 then return cb({ ok = false, msg = 'Patiente un instant.' }) end
	lastFire[source] = now
	local society, myGrade = job.name, tonumber(job.grade) or 0

	local xTarget = ESX.GetPlayerFromIdentifier(identifier)
	if xTarget then
		local j = xTarget.getJob()
		local j2 = xTarget.getJob2 and xTarget.getJob2()
		local name = xTarget.getName and xTarget.getName() or 'Employé'
		if j and j.name == society then
			if (tonumber(j.grade) or 0) >= myGrade then return cb({ ok = false, msg = 'Tu ne peux pas licencier ce grade.' }) end
			xTarget.setJob(UNEMPLOYED, 0)
		elseif j2 and j2.name == society and xTarget.setJob2 then
			if (tonumber(j2.grade) or 0) >= myGrade then return cb({ ok = false, msg = 'Tu ne peux pas licencier ce grade.' }) end
			xTarget.setJob2(UNEMPLOYED2, 0)
		else
			return cb({ ok = false, msg = "Cette personne ne fait plus partie de l'entreprise." })
		end
		FireNotify(xTarget.source, ('Tu as été licencié de ~r~%s~s~.'):format(job.label or society))
		print(('[vMecano] %s (%s) a licencié %s (%s) de %s'):format(xPlayer.getName(), xPlayer.identifier, name, identifier, society))
		return cb({ ok = true, msg = ('~g~%s~s~ a été licencié.'):format(name) })
	end

	-- hors ligne : directement en base
	local row = Query('SELECT firstname, lastname, job_grade FROM users WHERE identifier = @id AND job = @job', { ['@id'] = identifier, ['@job'] = society })
	row = row and row[1]
	if not row then return cb({ ok = false, msg = "Cette personne ne fait plus partie de l'entreprise." }) end
	if (tonumber(row.job_grade) or 0) >= myGrade then return cb({ ok = false, msg = 'Tu ne peux pas licencier ce grade.' }) end
	MySQL.Async.execute('UPDATE users SET job = @u, job_grade = 0 WHERE identifier = @id AND job = @job',
		{ ['@u'] = UNEMPLOYED, ['@id'] = identifier, ['@job'] = society })
	local name = ((row.firstname or '') .. ' ' .. (row.lastname or '')):gsub('^%s+', ''):gsub('%s+$', '')
	print(('[vMecano] %s (%s) a licencié %s (%s, hors ligne) de %s'):format(xPlayer.getName(), xPlayer.identifier, name, identifier, society))
	cb({ ok = true, msg = ('~g~%s~s~ a été licencié.'):format(name ~= '' and name or 'Employé') })
end)

AddEventHandler('playerDropped', function() lastFire[source] = nil end)
