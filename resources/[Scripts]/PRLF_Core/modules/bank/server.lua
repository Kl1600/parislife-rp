local _ENV = PRLF_Core.Env("bank") -- environnement isolé du module (évite les conflits de variables)
if not PRLF_Core.IsEnabled("bank") then return end

-- =====================================================================
--  BANQUE — serveur (repris de ryze_banking, requêtes SQL paramétrées)
--  Même table `ryze_banking_data` : les comptes existants sont conservés.
-- =====================================================================
ESX = exports["es_extended"]:getSharedObject()

local function Notify(src, kind, msg)
    PRLF_Core.NotifyPlayer(src, (kind == 'error' and '~r~' or '') .. tostring(msg), Bank.NotifySubtitle)
end

local function Euro(amount) return tostring(amount) .. ' €' end

-- Montant valide : entier strictement positif, sinon nil
local function CleanAmount(v)
    local n = tonumber(v)
    if not n or n ~= n or n == math.huge then return nil end
    n = math.floor(n)
    if n <= 0 then return nil end
    return n
end

local function CleanText(s)
    s = tostring(s or ''):gsub('[%c<>]', '')
    if #s > 120 then s = s:sub(1, 120) end
    return s
end

local function Decode(v, default)
    if not v or v == '' then return default end
    local ok, res = pcall(json.decode, v)
    if ok and res ~= nil then return res end
    return default
end

local function DefaultUsed() return { loginlimit = Bank.LoginLimit, withdrawlimit = 0 } end
local function Today() return os.date("%d.%m.%Y") end

-- ---------------------------------------------------------------------
--  Base de données
-- ---------------------------------------------------------------------
local function Sql(query, params)
    return MySQL.query.await(query, params or {})
end

local function GetRow(identifier, columns)
    if not identifier then return nil end
    local r = Sql("SELECT " .. (columns or "*") .. " FROM `ryze_banking_data` WHERE `uuid` = ? LIMIT 1", { identifier })
    return r and r[1]
end

local function GetRowByIban(iban, columns)
    local r = Sql("SELECT " .. (columns or "*") .. " FROM `ryze_banking_data` WHERE `iban` = ? LIMIT 1", { tostring(iban or '') })
    return r and r[1]
end

-- Crée la table si elle n'existe pas encore (serveur sans ryze_banking)
CreateThread(function()
    Sql([[
        CREATE TABLE IF NOT EXISTS `ryze_banking_data` (
            `id` INT NOT NULL AUTO_INCREMENT,
            `uuid` VARCHAR(80) NOT NULL,
            `info` LONGTEXT NULL,
            `transactions` LONGTEXT NULL,
            `savings_balance` INT NOT NULL DEFAULT 0,
            `requests` LONGTEXT NULL,
            `notifications` LONGTEXT NULL,
            `iban` VARCHAR(20) NOT NULL,
            `password` VARCHAR(20) NOT NULL,
            `account_used` LONGTEXT NULL,
            PRIMARY KEY (`id`),
            KEY `uuid` (`uuid`),
            KEY `iban` (`iban`)
        ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
    ]])
end)

-- ---------------------------------------------------------------------
--  Joueurs / argent (ESX + ox_inventory pour les espèces)
-- ---------------------------------------------------------------------
local function GetIdentifier(src)
    local x = ESX.GetPlayerFromId(src)
    return x and x.identifier or nil
end

local function GetName(src)
    local x = ESX.GetPlayerFromId(tonumber(src))
    return x and x.getName() or "Inconnu"
end

local function GetNameSeparately(kind, src)
    local x = ESX.GetPlayerFromId(tonumber(src))
    if not x then return "Inconnu" end
    if kind == 'firstname' then return x.get("firstName") or x.get("firstname") or "Inconnu" end
    return x.get("lastName") or x.get("lastname") or ""
end

local function GetSourceByIdentifier(identifier)
    local x = identifier and ESX.GetPlayerFromIdentifier(identifier)
    return x and x.source or 0
end

local function GetMoney(src, account)
    if account == 'bank' then
        local x = ESX.GetPlayerFromId(src)
        local acc = x and x.getAccount('bank')
        return acc and acc.money or 0
    end
    return exports.ox_inventory:Search(src, 'count', 'money') or 0
end

local function AddMoney(src, account, amount)
    if account == 'bank' then
        local x = ESX.GetPlayerFromId(src)
        if x then x.addAccountMoney('bank', amount) end
        return
    end
    exports.ox_inventory:AddItem(src, 'money', amount)
end

local function RemoveMoney(src, account, amount)
    if account == 'bank' then
        local x = ESX.GetPlayerFromId(src)
        if not x or x.getAccount('bank').money < amount then return false end
        x.removeAccountMoney('bank', amount)
        return true
    end
    if (exports.ox_inventory:Search(src, 'count', 'money') or 0) < amount then return false end
    return exports.ox_inventory:RemoveItem(src, 'money', amount)
end

local function GetBankOffline(identifier)
    local r = Sql("SELECT `accounts` FROM `users` WHERE `identifier` = ?", { identifier })
    if not r or not r[1] then return 0 end
    return (Decode(r[1].accounts, {}).bank) or 0
end

local function AddBankOffline(identifier, amount)
    local r = Sql("SELECT `accounts` FROM `users` WHERE `identifier` = ?", { identifier })
    if not r or not r[1] then return end
    local accounts = Decode(r[1].accounts, {})
    accounts.bank = (accounts.bank or 0) + amount
    Sql("UPDATE `users` SET `accounts` = ? WHERE `identifier` = ?", { json.encode(accounts), identifier })
end

-- Crédite un compte, que son titulaire soit connecté ou non
local function CreditIdentifier(identifier, amount)
    local target = GetSourceByIdentifier(identifier)
    if target ~= 0 then AddMoney(target, 'bank', amount) else AddBankOffline(identifier, amount) end
    return target
end

-- ---------------------------------------------------------------------
--  Transactions / notifications du compte
-- ---------------------------------------------------------------------
function SendTransactions(identifier, data, src)
    local row = GetRow(identifier, "`transactions`")
    if not row then return end
    local list = Decode(row.transactions, {})
    list[#list + 1] = {
        type = data.type,
        action = data.action,
        label = data.label,
        date = data.date or Today(),
        description = data.description,
        transferDescription = data.transferDescription or '',
        amount = data.amount,
        source = data.source,
    }
    Sql("UPDATE `ryze_banking_data` SET `transactions` = ? WHERE `uuid` = ?", { json.encode(list), identifier })
    if src and src ~= 0 then TriggerClientEvent('ryze-bank:UpdateUITransactions', src, list) end
end

function SendNotification(identifier, data, src)
    local row = GetRow(identifier, "`notifications`")
    if not row then return end
    local list = Decode(row.notifications, {})
    list[#list + 1] = { label = data.label, description = data.description }
    Sql("UPDATE `ryze_banking_data` SET `notifications` = ? WHERE `uuid` = ?", { json.encode(list), identifier })
    if src and src ~= 0 then TriggerClientEvent('ryze-bank:UpdateUINotifications', src, list) end
end

local function GetBills(src)
    local bills = {}
    if Bank.BillingScript ~= 'esxdefault' then return bills end
    local result = Sql("SELECT * FROM `billing` WHERE `identifier` = ?", { GetIdentifier(src) }) or {}
    for i = 1, #result do
        bills[#bills + 1] = {
            id = result[i].id,
            description = result[i].target or result[i].sender or '-',
            amount = result[i].amount or 0,
            label = result[i].label or 'Facture',
            date = result[i].time or result[i].date or '',
        }
    end
    return bills
end

local function BuildInfo(src, row)
    local info = Decode(row.info, {})
    return {
        Firstname = info.firstname or "Inconnu",
        Lastname = info.lastname or "",
        ID = src,
        IBAN = row.iban,
        Balance = GetMoney(src, 'bank'),
        Cash = GetMoney(src, 'cash'),
        Requests = Decode(row.requests, {}),
        Notification = Decode(row.notifications, {}),
        AccountUsed = Decode(row.account_used, DefaultUsed()),
        AccountOwner = true,
        AccountExist = true,
    }
end

local function SendUpdated(src)
    local row = GetRow(GetIdentifier(src))
    if not row then return end
    TriggerClientEvent('ryze-bank:ReceiveUpdatedData', src, {
        PlayerInformation = BuildInfo(src, row),
        Transactions = Decode(row.transactions, {}),
        Invoices = GetBills(src),
    })
end

-- ---------------------------------------------------------------------
--  Callbacks
-- ---------------------------------------------------------------------
ESX.RegisterServerCallback('ryze-bank:CheckAccountExistens', function(src, cb)
    local identifier = GetIdentifier(src)
    local tries = 0
    while not identifier and tries < 20 do
        Wait(250)
        tries = tries + 1
        identifier = GetIdentifier(src)
    end
    cb(GetRow(identifier, "`iban`") ~= nil)
end)

ESX.RegisterServerCallback('ryze-bank:GetPlayerData', function(src, cb)
    local row = GetRow(GetIdentifier(src))
    if not row then return cb(nil) end
    cb({
        PlayerInformation = BuildInfo(src, row),
        Transactions = Decode(row.transactions, {}),
        Invoices = GetBills(src),
    })
end)

ESX.RegisterServerCallback('ryze-bank:CheckOwnPassword', function(src, cb, password)
    local row = GetRow(GetIdentifier(src), "`password`")
    cb(row ~= nil and tonumber(row.password) ~= nil and tonumber(row.password) == tonumber(password))
end)

-- Connexion au compte d'un autre joueur (désactivée par défaut)
ESX.RegisterServerCallback('ryze-bank:GetTargetAccountData', function(src, cb, data)
    if not Bank.AllowOtherAccounts then return cb('disabled') end
    if type(data) ~= 'table' then return cb('bilgi') end

    local target = GetRowByIban(data.iban, "`uuid`, `iban`, `password`, `account_used`, `info`, `transactions`")
    if not target then return cb('bilgi') end
    local own = GetRow(GetIdentifier(src), "`iban`")
    if own and tostring(own.iban) == tostring(target.iban) then return cb('own') end
    if tonumber(target.password) == nil or tonumber(target.password) ~= tonumber(data.password) then return cb('bilgi') end

    local used = Decode(target.account_used, DefaultUsed())
    if (used.loginlimit or 0) <= 0 then return cb('account_used') end
    used.loginlimit = used.loginlimit - 1
    Sql("UPDATE `ryze_banking_data` SET `account_used` = ? WHERE `iban` = ?", { json.encode(used), tostring(target.iban) })

    local info = Decode(target.info, {})
    cb({
        PlayerInformation = {
            Firstname = info.firstname or "Inconnu",
            Lastname = info.lastname or "",
            ID = '-',
            IBAN = target.iban,
            Balance = GetBankOffline(target.uuid),
            Cash = '-',
            Requests = {},
            Notification = {},
            AccountOwner = false,
            AccountUsed = used,
        },
        Transactions = Decode(target.transactions, {}),
    })
end)

-- ---------------------------------------------------------------------
--  Ouverture de compte (un seul compte par personnage)
-- ---------------------------------------------------------------------
RegisterNetEvent('ryze-bank:server:CreateAccount', function()
    local src = source
    if GetRow(GetIdentifier(src), "`iban`") then
        return TriggerClientEvent('ryze-bank:OpenBank', src)
    end
    TriggerClientEvent('ryze-bank:client:CreateAccount', src, {
        Firstname = GetNameSeparately('firstname', src),
        Lastname = GetNameSeparately('lastname', src),
    })
end)

local creating = {}

RegisterNetEvent('ryze-bank:RegisterAccount', function(password)
    local src = source
    local identifier = GetIdentifier(src)
    password = tonumber(password)
    if not identifier or creating[src] then return end
    creating[src] = true
    SetTimeout(5000, function() creating[src] = nil end)

    if not password or password < 0 or password > 999999 then
        return Notify(src, 'error', 'Veuillez entrer un code PIN à 6 chiffres.')
    end
    if GetRow(identifier, "`iban`") then
        TriggerClientEvent('ryze-bank:CloseUI', src)
        TriggerClientEvent('ryze-bank:UpdateAccountStatus', src, true)
        return Notify(src, 'error', 'Vous possédez déjà un compte bancaire. Un seul compte est autorisé.')
    end

    local iban
    for _ = 1, 50 do
        local candidate = math.random(1000, 9999)
        if not GetRowByIban(candidate, "`iban`") then iban = candidate break end
    end
    if not iban then return Notify(src, 'error', 'La création du compte a échoué, réessayez.') end

    Sql("INSERT INTO `ryze_banking_data` (`uuid`, `info`, `transactions`, `savings_balance`, `requests`, `notifications`, `iban`, `password`, `account_used`) VALUES (?, ?, '[]', 0, '[]', '[]', ?, ?, ?)", {
        identifier,
        json.encode({ firstname = GetNameSeparately('firstname', src), lastname = GetNameSeparately('lastname', src), playerpp = '' }),
        tostring(iban), tostring(password), json.encode(DefaultUsed()),
    })
    TriggerClientEvent('ryze-bank:CloseUI', src)
    TriggerClientEvent('ryze-bank:UpdateAccountStatus', src, true)
    Notify(src, 'success', ('Compte créé avec succès. Votre IBAN : ~b~%s~s~.'):format(iban))
end)

-- ---------------------------------------------------------------------
--  Dépôt / retrait
-- ---------------------------------------------------------------------
RegisterNetEvent('ryze-bank:DepositMoney', function(amount)
    local src = source
    amount = CleanAmount(amount)
    if not amount then return Notify(src, 'error', 'Veuillez entrer un montant valide.') end
    if not GetRow(GetIdentifier(src), "`iban`") then return end

    if GetMoney(src, 'cash') < amount or not RemoveMoney(src, 'cash', amount) then
        return Notify(src, 'error', "Vous n'avez pas assez d'argent sur vous.")
    end
    AddMoney(src, 'bank', amount)
    SendTransactions(GetIdentifier(src), {
        type = 'add', action = 'deposit', label = 'Dépôt',
        description = Euro(amount) .. ' déposés.', amount = amount, source = 'deposit',
    }, src)
    Notify(src, 'success', ('~g~%s~s~ déposés sur votre compte.'):format(Euro(amount)))
    SendUpdated(src)
end)

RegisterNetEvent('ryze-bank:WithdrawMoney', function(amount)
    local src = source
    amount = CleanAmount(amount)
    if not amount then return Notify(src, 'error', 'Veuillez entrer un montant valide.') end
    if not GetRow(GetIdentifier(src), "`iban`") then return end

    if not RemoveMoney(src, 'bank', amount) then
        return Notify(src, 'error', "Vous n'avez pas assez d'argent sur votre compte bancaire.")
    end
    AddMoney(src, 'cash', amount)
    SendTransactions(GetIdentifier(src), {
        type = 'remove', action = 'withdraw', label = 'Retrait',
        description = Euro(amount) .. ' retirés.', amount = amount, source = 'withdraw',
    }, src)
    Notify(src, 'success', ('~g~%s~s~ retirés de votre compte.'):format(Euro(amount)))
    SendUpdated(src)
end)

-- ---------------------------------------------------------------------
--  Virements
-- ---------------------------------------------------------------------
local function DoTransfer(src, targetIdentifier, targetIban, targetName, amount, description)
    local own = GetRow(GetIdentifier(src), "`iban`")
    if not own then return end
    if tostring(own.iban) == tostring(targetIban) then return Notify(src, 'error', "Vous ne pouvez pas envoyer de l'argent à vous-même.") end
    if not RemoveMoney(src, 'bank', amount) then return Notify(src, 'error', "Vous n'avez pas assez d'argent sur votre compte bancaire.") end

    local target = CreditIdentifier(targetIdentifier, amount)
    SendTransactions(GetIdentifier(src), {
        type = 'remove', action = 'transfer', label = 'Virement',
        description = ('Vous avez envoyé %s à %s'):format(Euro(amount), targetName),
        transferDescription = targetName .. ' - ' .. tostring(targetIban),
        amount = amount, source = 'transfer-given',
    }, src)
    SendTransactions(targetIdentifier, {
        type = 'add', action = 'transfer', label = 'Virement',
        description = description ~= '' and description or ('Virement reçu de %s'):format(GetName(src)),
        transferDescription = GetName(src) .. ' - ' .. tostring(own.iban),
        amount = amount, source = 'transfer-income',
    }, target)
    Notify(src, 'success', ('Virement de ~g~%s~s~ envoyé à %s.'):format(Euro(amount), targetName))
    if target ~= 0 then
        Notify(target, 'success', ('Vous avez reçu un virement de ~g~%s~s~ de %s.'):format(Euro(amount), GetName(src)))
    end
    SendUpdated(src)
end

RegisterNetEvent('ryze-bank:TransferMoneyByIBAN', function(data)
    local src = source
    if type(data) ~= 'table' then return end
    local amount = CleanAmount(data.amount)
    if not amount then return Notify(src, 'error', 'Veuillez entrer un montant valide.') end
    local target = GetRowByIban(data.iban, "`uuid`, `iban`, `info`")
    if not target then return Notify(src, 'error', 'Aucun compte trouvé avec cet IBAN.') end
    local info = Decode(target.info, {})
    local name = ((info.firstname or '') .. ' ' .. (info.lastname or '')):gsub('^%s+', '')
    DoTransfer(src, target.uuid, target.iban, name, amount, CleanText(data.description))
end)

RegisterNetEvent('ryze-bank:TransferMoneyByID', function(data)
    local src = source
    if type(data) ~= 'table' then return end
    local amount = CleanAmount(data.amount)
    if not amount then return Notify(src, 'error', 'Veuillez entrer un montant valide.') end
    local id = tonumber(data.id)
    if not id or not ESX.GetPlayerFromId(id) then return Notify(src, 'error', 'Aucun joueur trouvé avec cet ID.') end
    local target = GetRow(GetIdentifier(id), "`uuid`, `iban`")
    if not target then return Notify(src, 'error', "Ce joueur n'a pas de compte bancaire.") end
    DoTransfer(src, target.uuid, target.iban, GetName(id), amount, CleanText(data.description))
end)

-- ---------------------------------------------------------------------
--  Demandes d'argent
-- ---------------------------------------------------------------------
local function AddRequest(src, targetIdentifier, targetName, amount)
    local own = GetRow(GetIdentifier(src), "`iban`")
    local target = GetRow(targetIdentifier, "`iban`, `requests`")
    if not own or not target then return Notify(src, 'error', "Ce joueur n'a pas de compte bancaire.") end
    if tostring(own.iban) == tostring(target.iban) then return Notify(src, 'error', "Vous ne pouvez pas demander de l'argent à vous-même.") end

    local list = Decode(target.requests, {})
    list[#list + 1] = { sender = own.iban, name = GetName(src), amount = amount, pfp = '' }
    Sql("UPDATE `ryze_banking_data` SET `requests` = ? WHERE `uuid` = ?", { json.encode(list), targetIdentifier })

    local tsrc = GetSourceByIdentifier(targetIdentifier)
    SendNotification(GetIdentifier(src), { label = 'Demande', description = "Vous avez envoyé une demande d'argent à : " .. targetName }, src)
    SendNotification(targetIdentifier, { label = 'Demande', description = "Vous avez reçu une demande d'argent de : " .. GetName(src) }, tsrc)
    Notify(src, 'success', "Demande d'argent envoyée.")
    if tsrc ~= 0 then Notify(tsrc, 'success', ('%s vous demande ~g~%s~s~.'):format(GetName(src), Euro(amount))) end
    SendUpdated(src)
end

RegisterNetEvent('ryze-bank:RequestMoneyByIBAN', function(data)
    local src = source
    if type(data) ~= 'table' then return end
    local amount = CleanAmount(data.amount)
    if not amount then return Notify(src, 'error', 'Veuillez entrer un montant valide.') end
    local target = GetRowByIban(data.iban, "`uuid`, `info`")
    if not target then return Notify(src, 'error', 'Aucun compte trouvé avec cet IBAN.') end
    local info = Decode(target.info, {})
    AddRequest(src, target.uuid, (info.firstname or '') .. ' ' .. (info.lastname or ''), amount)
end)

RegisterNetEvent('ryze-bank:RequestMoneyByID', function(data)
    local src = source
    if type(data) ~= 'table' then return end
    local amount = CleanAmount(data.amount)
    if not amount then return Notify(src, 'error', 'Veuillez entrer un montant valide.') end
    local id = tonumber(data.id)
    if not id or not ESX.GetPlayerFromId(id) then return Notify(src, 'error', 'Aucun joueur trouvé avec cet ID.') end
    AddRequest(src, GetIdentifier(id), GetName(id), amount)
end)

local function TakeRequest(src, index)
    local identifier = GetIdentifier(src)
    local row = GetRow(identifier, "`requests`")
    if not row then return end
    local list = Decode(row.requests, {})
    index = tonumber(index)
    if not index or index < 0 or index >= #list then return end
    index = math.floor(index) + 1
    return identifier, list, index, list[index]
end

RegisterNetEvent('ryze-bank:acceptRequest', function(data)
    local src = source
    if type(data) ~= 'table' then return end
    local identifier, list, index, req = TakeRequest(src, data.id)
    if not req then return end

    -- montant lu dans la demande enregistrée, jamais celui envoyé par l'interface
    local amount = CleanAmount(req.amount)
    local target = GetRowByIban(req.sender, "`uuid`")
    if not amount or not target then
        table.remove(list, index)
        Sql("UPDATE `ryze_banking_data` SET `requests` = ? WHERE `uuid` = ?", { json.encode(list), identifier })
        SendUpdated(src)
        return Notify(src, 'error', "Le compte qui a fait cette demande n'existe plus.")
    end
    if not RemoveMoney(src, 'bank', amount) then return Notify(src, 'error', "Vous n'avez pas assez d'argent.") end

    table.remove(list, index)
    Sql("UPDATE `ryze_banking_data` SET `requests` = ? WHERE `uuid` = ?", { json.encode(list), identifier })
    local tsrc = CreditIdentifier(target.uuid, amount)
    local own = GetRow(identifier, "`iban`")

    SendTransactions(identifier, {
        type = 'remove', action = 'transfer', label = 'Virement',
        description = ('Demande de %s acceptée'):format(req.name or '?'),
        transferDescription = (req.name or '?') .. ' - ' .. tostring(req.sender),
        amount = amount, source = 'transfer-given',
    }, src)
    SendTransactions(target.uuid, {
        type = 'add', action = 'transfer', label = 'Virement',
        description = ('Demande acceptée par %s'):format(GetName(src)),
        transferDescription = GetName(src) .. ' - ' .. tostring(own and own.iban or '?'),
        amount = amount, source = 'transfer-income',
    }, tsrc)
    SendNotification(target.uuid, { label = 'Demande acceptée', description = ('Votre demande a été acceptée, vous avez reçu %s'):format(Euro(amount)) }, tsrc)
    Notify(src, 'success', ("Demande acceptée : ~g~%s~s~ envoyés."):format(Euro(amount)))
    if tsrc ~= 0 then Notify(tsrc, 'success', ('%s a accepté votre demande de ~g~%s~s~.'):format(GetName(src), Euro(amount))) end
    SendUpdated(src)
end)

RegisterNetEvent('ryze-bank:rejectRequest', function(data)
    local src = source
    if type(data) ~= 'table' then return end
    local identifier, list, index, req = TakeRequest(src, data.id)
    if not req then return end
    table.remove(list, index)
    Sql("UPDATE `ryze_banking_data` SET `requests` = ? WHERE `uuid` = ?", { json.encode(list), identifier })

    local target = GetRowByIban(req.sender, "`uuid`")
    if target then
        SendNotification(target.uuid, { label = 'Demande refusée', description = "Votre demande d'argent a été refusée." }, GetSourceByIdentifier(target.uuid))
    end
    SendUpdated(src)
end)

-- ---------------------------------------------------------------------
--  Options
-- ---------------------------------------------------------------------
RegisterNetEvent('ryze-bank:changePassword', function(data)
    local src = source
    local identifier = GetIdentifier(src)
    local pin = tonumber(data)
    if not pin or pin < 0 or pin > 999999 then return Notify(src, 'error', 'Veuillez entrer un code PIN à 6 chiffres.') end
    local row = GetRow(identifier, "`password`")
    if not row then return end
    if tonumber(row.password) == pin then return Notify(src, 'error', "Le nouveau code PIN doit être différent de l'actuel.") end

    Sql("UPDATE `ryze_banking_data` SET `password` = ?, `account_used` = ? WHERE `uuid` = ?", { tostring(pin), json.encode(DefaultUsed()), identifier })
    Notify(src, 'success', 'Votre code PIN a été changé.')
    TriggerClientEvent('ryze-bank:UpdateAccountUsedInUI', src, DefaultUsed())
end)

RegisterNetEvent('ryze-bank:clearNotifications', function()
    local src = source
    Sql("UPDATE `ryze_banking_data` SET `notifications` = '[]' WHERE `uuid` = ?", { GetIdentifier(src) })
    Notify(src, 'success', 'Notifications effacées.')
    SendUpdated(src)
end)

RegisterNetEvent('ryze-bank:clearTransactions', function()
    local src = source
    Sql("UPDATE `ryze_banking_data` SET `transactions` = '[]' WHERE `uuid` = ?", { GetIdentifier(src) })
    Notify(src, 'success', 'Historique effacé.')
    SendUpdated(src)
end)

RegisterNetEvent('ryze-bank:SendUpdatedData', function()
    SendUpdated(source)
end)

-- ---------------------------------------------------------------------
--  Factures (montant lu en base, même logique que esx_billing)
-- ---------------------------------------------------------------------
local paying = {}

RegisterNetEvent('ryze-bank:payBill', function(billData)
    local src = source
    if Bank.BillingScript ~= 'esxdefault' or type(billData) ~= 'table' or not tonumber(billData.id) or paying[src] then return end
    paying[src] = true

    local bill = (Sql("SELECT * FROM `billing` WHERE `id` = ? AND `identifier` = ?", { tonumber(billData.id), GetIdentifier(src) }) or {})[1]
    local amount = bill and math.floor(tonumber(bill.amount) or 0) or 0
    if bill and amount > 0 then
        if RemoveMoney(src, 'bank', amount) then
            Sql("DELETE FROM `billing` WHERE `id` = ?", { bill.id })
            if bill.target_type == 'player' then
                CreditIdentifier(bill.target, amount)
            else
                TriggerEvent('esx_addonaccount:getSharedAccount', bill.target, function(account)
                    if account then account.addMoney(amount) end
                end)
                -- ParislifeRP : stats « Employés » du menu farm
                TriggerEvent('prlf_farm:billPaid', bill.target, bill.sender, amount)
                -- ParislifeRP : prévient les autres scripts (ex. concession : clés du véhicule)
                TriggerEvent('prlf:billPaid', bill.id, GetIdentifier(src))
            end
            SendTransactions(GetIdentifier(src), {
                type = 'remove', action = 'billing', label = 'Facture',
                description = ('%s payés (%s).'):format(Euro(amount), bill.label or 'facture'),
                amount = amount, source = 'otherexpenses',
            }, src)
            Notify(src, 'success', ('Facture payée : ~g~%s~s~.'):format(Euro(amount)))
            SendUpdated(src)
        else
            Notify(src, 'error', 'Solde insuffisant pour payer cette facture.')
        end
    end
    paying[src] = nil
end)

-- ---------------------------------------------------------------------
--  Distributeur
-- ---------------------------------------------------------------------
RegisterNetEvent('ryze-bank:OpenATM', function()
    local src = source
    local row = GetRow(GetIdentifier(src), "`iban`")
    if row then
        TriggerClientEvent('ryze-bank:OpenPlayerATM', src, { iban = row.iban, AccountExist = true, AccountOwner = true })
    else
        TriggerClientEvent('ryze-bank:OpenATMWithoutAccount', src, { AccountExist = false, AccountOwner = false })
    end
end)

AddEventHandler('playerDropped', function()
    creating[source] = nil
    paying[source] = nil
end)

-- ---------------------------------------------------------------------
--  Exports (mêmes noms que ryze_banking : exports.PRLF_Core:… ou exports.ryze_banking:…)
-- ---------------------------------------------------------------------
exports('GetPlayerIBAN', function(src)
    local row = GetRow(GetIdentifier(src), "`iban`")
    return row and row.iban or nil
end)

exports('GetPlayerPassword', function(iban)
    local row = GetRowByIban(iban, "`password`")
    return row and row.password or nil
end)

exports('SendBankTransaction', function(identifier, data, src)
    return SendTransactions(identifier, data, src)
end)
