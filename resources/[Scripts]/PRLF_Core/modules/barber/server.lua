local _ENV = PRLF_Core.Env("barber") -- environnement isolé du module (évite les conflits de variables)
if not PRLF_Core.IsEnabled("barber") then return end

ESX = exports["es_extended"]:getSharedObject()

local served = {} -- [client] = { employee = src, job = "barber" } : client pris en charge

-- ---------------------------------------------------------------------
--  Mode métier
-- ---------------------------------------------------------------------
local function CountEmployees(job)
    local n = 0
    for _, id in ipairs(ESX.GetPlayers()) do
        local x = ESX.GetPlayerFromId(id)
        if x and x.job and x.job.name == job then n = n + 1 end
    end
    return n
end

local function GetState(src)
    local jm = Barber.JobMode or {}
    if not jm.Enabled then return { mode = "self" } end
    local xPlayer = ESX.GetPlayerFromId(src)
    if xPlayer and xPlayer.job and xPlayer.job.name == jm.Job then return { mode = "service" } end
    if jm.AllowSelfServiceWhenNoEmployees ~= false and CountEmployees(jm.Job) == 0 then return { mode = "self" } end
    return { mode = "locked", message = jm.LockedMessage }
end

ESX.RegisterServerCallback('wBarber:State', function(src, cb)
    cb(GetState(src))
end)

RegisterNetEvent('wBarber:StartService', function(target)
    local src = source
    target = tonumber(target)
    if GetState(src).mode ~= "service" or not target or not GetPlayerName(target) then return end
    local dist = #(GetEntityCoords(GetPlayerPed(src)) - GetEntityCoords(GetPlayerPed(target)))
    if dist > ((Barber.JobMode.ServiceDistance or 3.0) + 2.0) then
        return TriggerClientEvent('wBarber:Notify', src, "~r~Le client est trop loin.")
    end
    served[target] = { employee = src, job = Barber.JobMode.Job }
    TriggerClientEvent('wBarber:Notify', src, ("Tu prends en charge ~b~%s~s~."):format(GetPlayerName(target)))
    TriggerClientEvent('wBarber:ServiceOpen', target, GetPlayerName(src))
end)

RegisterNetEvent('wBarber:EndService', function()
    served[source] = nil
end)

AddEventHandler('playerDropped', function()
    served[source] = nil
end)

-- ---------------------------------------------------------------------
--  Paiement (banque uniquement) + dégradé enregistré avec les tatouages
-- ---------------------------------------------------------------------
RegisterNetEvent('wBarber:Buy')
AddEventHandler('wBarber:Buy', function(fade)
    local _src = source
    local xPlayer = ESX.GetPlayerFromId(_src)
    if not xPlayer then return end

    -- Mode métier : un client ne paie pas en libre-service si c'est interdit
    local state = GetState(_src)
    if state.mode == "locked" and not served[_src] then
        TriggerClientEvent('wBarber:Notify', _src, "~r~" .. (Barber.JobMode.LockedMessage or "Un coiffeur doit vous prendre en charge."))
        return TriggerClientEvent('wBarber:Failed', _src)
    end

    local bank = xPlayer.getAccount('bank')
    if not bank or bank.money < Barber.Price then
        TriggerClientEvent('wBarber:Notify', _src, ('~r~Paiement refusé~s~ : solde bancaire insuffisant (%s € requis).'):format(Barber.Price))
        return TriggerClientEvent('wBarber:Failed', _src)
    end
    xPlayer.removeAccountMoney('bank', Barber.Price)

    -- Part versée à l'entreprise du coiffeur qui a pris le client en charge
    local s = served[_src]
    if s and (Barber.JobMode.SocietyShare or 0) > 0 then
        local amount = math.floor(Barber.Price * Barber.JobMode.SocietyShare)
        TriggerEvent('esx_addonaccount:getSharedAccount', 'society_' .. s.job, function(account)
            if account then account.addMoney(amount) end
        end)
        TriggerClientEvent('wBarber:Notify', s.employee, ("~g~%s €~s~ versés à l'entreprise."):format(amount))
    end
    served[_src] = nil

    -- Dégradé : nil = inchangé, false = retiré, sinon le hash choisi
    if fade ~= nil then
        TriggerEvent('PRLF:tattoo:setFade', _src, fade or nil)
    end

    TriggerClientEvent('wBarber:Notify', _src, ('~g~Nouvelle coupe validée~s~ (%s € débités de ton compte), merci à vous !'):format(Barber.Price))
    TriggerClientEvent('wBarber:Save', _src)
end)
