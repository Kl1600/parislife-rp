if ac.esx then
	if ac.newESX then
		ESX = exports[ac.es_extended_name]:getSharedObject()
	else 
		Citizen.CreateThread(function()
			while ESX == nil do
				TriggerEvent('esx:getSharedObject', function(obj) ESX = obj end)
				Citizen.Wait(10)
			end
			while ESX.GetPlayerData().job == nil do
				Citizen.Wait(10)
			end
			if ESX.IsPlayerLoaded() then
				ESX.PlayerData = ESX.GetPlayerData()
			end
		end)
	end		

	
RegisterNetEvent('esx:setJob', function(job)
	ESX.PlayerData.job = job
end)
RegisterNetEvent('esx:playerLoaded', function(xPlayer)
	ESX.PlayerData = xPlayer
	ESX.PlayerLoaded = true
	rec = {}
        for k, v in ipairs(ac.RestrictedChannels) do
            if v.type == 'job' and lib.table.contains(v.name, ESX.PlayerData.job.name) then
                rec[#rec+1] = k
            end
        end
end)
end

local function customNotify(type, text, duration, icon)

	exports.ox_lib:notify({
		type = type,
		description = text,
		duration = duration,
		icon = icon
	})

end
function table_contains(tbl, x)
    found = false
    for _, v in pairs(tbl) do
        if v == x then 
            found = true 
        end
    end
    return found
end
function CanJoinRadio(channel)
	local connectChannel = math.floor(channel)
    if ac.RestrictedChannels[connectChannel] then
        local type = ac.RestrictedChannels[connectChannel].type
        local name = ac.RestrictedChannels[connectChannel].name
		if table_contains(name, ESX.PlayerData.job.name) then
            can_join = true
			return can_join
        else
            can_join = false
			return can_join
        end
    else
        can_join = true
		return can_join
    end
end

---@param type string
---@param text string
local function defaultNotify(type, text)
	BeginTextCommandThefeedPost('STRING')
	AddTextComponentSubstringPlayerName(text)
	--ThefeedSetNextPostBackgroundColor(140)
	EndTextCommandThefeedPostTicker(false, true)
end

---@param type string inform / success / error
---@param text string Notification text
---@param duration? number (optional) Duration in miliseconds
---@param icon? string (optional) FontAwesome 6 icon name (ie. 'circle-info')
function notify(type, text, duration, icon)
	if ac.useCustomNotify then
		customNotify(type, text, duration, icon)
	else
		defaultNotify(type, text)
	end
end

local focused = false
---@param state boolean
function setNuiFocus(state)
	SetNuiFocus(state, state)
	SetNuiFocusKeepInput(state)
	focused = state

	if focused then
		CreateThread(function()
			while focused do
				Wait(5)
				DisableAllControlActions(0)
				EnableControlAction(0, 21, true) -- INPUT_SPRINT
				EnableControlAction(0, 22, true) -- INPUT_JUMP
				EnableControlAction(0, 30, true) -- INPUT_MOVE_LR
				EnableControlAction(0, 31, true) -- INPUT_MOVE_UD
				EnableControlAction(0, 59, true) -- INPUT_VEH_MOVE_LR
				EnableControlAction(0, 71, true) -- INPUT_VEH_ACCELERATE
				EnableControlAction(0, 72, true) -- INPUT_VEH_BRAKE
			end
		end)
	end
end

---@param ped number
---@return string dict
function getRadioDict(ped)
	return IsPedInAnyVehicle(ped, false) and 'cellphone@in_car@ds' or 'cellphone@'
end

---@param model number
function requestModel(model)
	if HasModelLoaded(model) then return end
	RequestModel(model)
	while not HasModelLoaded(model) do
		Wait(0)
	end
end

---@param dict string
function requestAnimDict(dict)
	if HasAnimDictLoaded(dict) then return end
	RequestAnimDict(dict)
	while not HasAnimDictLoaded(dict) do
		Wait(0)
	end
end

-- Send setup data to NUI
RegisterNUICallback('loaded', function()
	local uiLocales = {}
	for k,v in pairs(locales) do
		if k:find('ui_') then
			uiLocales[k] = v
		end
	end

	SendNUIMessage({
		action = 'setup',
		config = {
			max = ac.maximumFrequencies,
			step = ac.frequencyStep,
			locales = uiLocales
		}
	})
end)

---@param num number
---@param decimal number
function round(num, decimal)
	local mult = 10^(decimal or 0)
	return math.floor(num * mult + 0.5) / mult
end

do
	local step = tostring(ac.frequencyStep)
	local pos = step:find('%.')
	ac.decimalStep = pos and #step:sub(pos + 1) or 0
end


-- =====================================================================
--  ParislifeRP : nom radio = [TAG] Prénom Nom RP (si la commande est côté client)
--  utils.lua est chargé avant le script chiffré : on enveloppe la commande.
-- =====================================================================
do
    local CMD = (ac and ac.ChangeNameCommand) or 'modifiernom'
    local KEY, TAG_MAX = 'prlf_radiotag', 10
    local _RegisterCommand = RegisterCommand
    local clientHandler = nil

    local function rpName()
        local pd = (ESX and ESX.GetPlayerData and ESX.GetPlayerData()) or {}
        local fn, ln = pd.firstName or pd.firstname, pd.lastName or pd.lastname
        if fn and ln then return fn .. ' ' .. ln end
        if type(pd.name) == 'string' and pd.name ~= '' then return pd.name end
        return GetPlayerName(PlayerId())
    end
    local function cleanTag(txt)
        txt = tostring(txt or ''):gsub('[%[%]]', ''):gsub('^%s+', ''):gsub('%s+$', ''):gsub('%s+', ' ')
        if #txt > TAG_MAX then txt = txt:sub(1, TAG_MAX) end
        return txt
    end
    local function callWith(cb, tag, ...)
        local full = rpName()
        if tag ~= '' then full = ('[%s] %s'):format(tag, full) end
        local args = {}
        for w in full:gmatch('%S+') do args[#args + 1] = w end
        return cb(0, args, CMD .. ' ' .. full, ...)
    end

    RegisterCommand = function(name, cb, restricted, ...)
        if name == CMD and type(cb) == 'function' then
            clientHandler = cb
            return _RegisterCommand(name, function(source, args, raw, ...)
                local tag = cleanTag(table.concat(args or {}, ' '))
                if tag ~= '' then SetResourceKvp(KEY, tag) else DeleteResourceKvp(KEY) end
                return callWith(cb, tag, ...)
            end, restricted, ...)
        end
        return _RegisterCommand(name, cb, restricted, ...)
    end

    local function restore()
        if not clientHandler then return end
        local tag = GetResourceKvpString(KEY)
        if not tag or tag == '' then return end
        pcall(callWith, clientHandler, tag)
    end
    RegisterNetEvent('esx:playerLoaded', function()
        for _, delay in ipairs({ 0, 300, 1200 }) do SetTimeout(delay, restore) end
    end)
    CreateThread(function() Wait(1000); if NetworkIsSessionStarted() then restore() end end)
end

-- ParislifeRP : liste des patrons (grade boss) pour colorer leur nom en rouge dans la liste radio
RegisterNetEvent('prlf_radio:bossList', function(ids)
    SendNUIMessage({ prlfBossList = ids or {} })
end)
