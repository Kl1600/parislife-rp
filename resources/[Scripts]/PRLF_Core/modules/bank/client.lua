local _ENV = PRLF_Core.Env("bank") -- environnement isolé du module (évite les conflits de variables)
if not PRLF_Core.IsEnabled("bank") then return end

-- =====================================================================
--  BANQUE — client (interface dans html/bank, design de la banque de la base)
--  Les messages envoyés à l'interface commencent par « bank » : le cadre
--  (iframe) html/bank les reçoit via html/script.js.
-- =====================================================================
ESX = exports["es_extended"]:getSharedObject()

local hasAccount = false
local uiOpen = false
local notepad = nil

local function Notify(msg) PRLF_Core.Notify(msg, Bank.NotifySubtitle) end

local function TriggerCallback(name, data)
    local p, done = promise.new(), false
    ESX.TriggerServerCallback(name, function(result)
        if done then return end
        done = true
        p:resolve(result)
    end, data)
    SetTimeout(5000, function()
        if done then return end
        done = true
        p:resolve(nil)
    end)
    return Citizen.Await(p)
end

local function Decode(v)
    if type(v) == 'string' then return json.decode(v) or {} end
    return v or {}
end

-- ---------------------------------------------------------------------
--  Ouverture / fermeture de l'interface
-- ---------------------------------------------------------------------
local function Focus()
    uiOpen = true
    SetNuiFocus(true, true)
end

local function ClearNotepad()
    local ped = PlayerPedId()
    if notepad and DoesEntityExist(notepad) then DeleteObject(notepad) end
    notepad = nil
    ClearPedTasks(ped)
end

local function CloseBank()
    if not uiOpen then return end
    uiOpen = false
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'bankClose' })
    ClearNotepad()
end

local function RefreshAccountStatus()
    hasAccount = TriggerCallback('ryze-bank:CheckAccountExistens') == true
    return hasAccount
end

local function OpenBank()
    local data = TriggerCallback('ryze-bank:GetPlayerData')
    if type(data) ~= 'table' then return Notify("~r~Impossible d'ouvrir votre compte, réessayez.") end
    SendNUIMessage({
        action = 'bankOpen',
        PlayerInformation = data.PlayerInformation,
        Transactions = Decode(data.Transactions),
        Invoices = Decode(data.Invoices),
    })
    Focus()
end

RegisterNetEvent('ryze-bank:OpenBank', function() OpenBank() end)
RegisterNetEvent('ryze-bank:CloseUI', function() CloseBank() end)

RegisterNetEvent('ryze-bank:UpdateAccountStatus', function(status)
    hasAccount = status and true or false
end)

RegisterNetEvent('ryze-bank:client:CreateAccount', function(data)
    SendNUIMessage({ action = 'bankCreate', data = data })
    Focus()

    -- petite animation de signature du contrat
    local ped = PlayerPedId()
    local dict = "amb@world_human_clipboard@male@base"
    RequestAnimDict(dict)
    local t = GetGameTimer() + 2000
    while not HasAnimDictLoaded(dict) and GetGameTimer() < t do Wait(0) end
    notepad = CreateObject(`prop_notepad_01`, 0.0, 0.0, 0.0, true, true, true)
    AttachEntityToEntity(notepad, ped, GetPedBoneIndex(ped, 18905), 0.1, 0.02, 0.08, 10.0, 0.0, 0.0, true, true, false, true, 1, true)
    TaskPlayAnim(ped, dict, "base", 8.0, -8.0, -1, 49, 0, false, false, false)
end)

RegisterNetEvent('ryze-bank:OpenPlayerATM', function(data)
    SendNUIMessage({ action = 'bankAtm', data = data })
    Focus()
end)

RegisterNetEvent('ryze-bank:OpenATMWithoutAccount', function(data)
    if not Bank.AllowOtherAccounts then
        return Notify("~r~Vous devez créer un compte bancaire avant d'utiliser un distributeur.")
    end
    SendNUIMessage({ action = 'bankAtm', data = data })
    Focus()
end)

-- Mises à jour envoyées par le serveur
RegisterNetEvent('ryze-bank:ReceiveUpdatedData', function(data)
    if type(data) ~= 'table' then return end
    SendNUIMessage({
        action = 'bankUpdate',
        PlayerInformation = data.PlayerInformation,
        Transactions = Decode(data.Transactions),
        Invoices = Decode(data.Invoices),
    })
end)

RegisterNetEvent('ryze-bank:UpdateUITransactions', function(list)
    SendNUIMessage({ action = 'bankTransactions', data = list })
end)

RegisterNetEvent('ryze-bank:UpdateUINotifications', function(list)
    SendNUIMessage({ action = 'bankNotifications', data = list })
end)

RegisterNetEvent('ryze-bank:UpdateAccountUsedInUI', function(data)
    SendNUIMessage({ action = 'bankAccountUsed', data = data })
end)

-- Compatibilité avec les scripts qui appelaient ryze_banking
RegisterNetEvent('ryze-bank:SendUINotify', function(_, description, kind)
    Notify((kind == 'error' and '~r~' or '') .. tostring(description or ''))
end)
RegisterNetEvent('ryze-bank:SendUpdatedData', function()
    TriggerServerEvent('ryze-bank:SendUpdatedData')
end)

-- ---------------------------------------------------------------------
--  Callbacks de l'interface (préfixe bank_)
-- ---------------------------------------------------------------------
local function cbOk(cb) cb('ok') end

RegisterNUICallback('bank_close', function(_, cb) CloseBank() cbOk(cb) end)
RegisterNUICallback('bank_notify', function(data, cb)
    if type(data) == 'table' then
        Notify(((data.type or 'error') == 'error' and '~r~' or '') .. tostring(data.message or ''))
    end
    cbOk(cb)
end)

RegisterNUICallback('bank_register', function(data, cb)
    TriggerServerEvent('ryze-bank:RegisterAccount', tonumber(data))
    cbOk(cb)
end)

RegisterNUICallback('bank_deposit', function(data, cb) TriggerServerEvent('ryze-bank:DepositMoney', tonumber(data)) cbOk(cb) end)
RegisterNUICallback('bank_withdraw', function(data, cb) TriggerServerEvent('ryze-bank:WithdrawMoney', tonumber(data)) cbOk(cb) end)
RegisterNUICallback('bank_transfer_iban', function(data, cb) TriggerServerEvent('ryze-bank:TransferMoneyByIBAN', data) cbOk(cb) end)
RegisterNUICallback('bank_transfer_id', function(data, cb) TriggerServerEvent('ryze-bank:TransferMoneyByID', data) cbOk(cb) end)
RegisterNUICallback('bank_request_iban', function(data, cb) TriggerServerEvent('ryze-bank:RequestMoneyByIBAN', data) cbOk(cb) end)
RegisterNUICallback('bank_request_id', function(data, cb) TriggerServerEvent('ryze-bank:RequestMoneyByID', data) cbOk(cb) end)
RegisterNUICallback('bank_pay_invoice', function(data, cb) TriggerServerEvent('ryze-bank:payBill', data) cbOk(cb) end)
RegisterNUICallback('bank_change_password', function(data, cb) TriggerServerEvent('ryze-bank:changePassword', tonumber(data)) cbOk(cb) end)
RegisterNUICallback('bank_clear_notifications', function(_, cb) TriggerServerEvent('ryze-bank:clearNotifications') cbOk(cb) end)
RegisterNUICallback('bank_clear_transactions', function(_, cb) TriggerServerEvent('ryze-bank:clearTransactions') cbOk(cb) end)
RegisterNUICallback('bank_accept', function(data, cb) TriggerServerEvent('ryze-bank:acceptRequest', data) cbOk(cb) end)
RegisterNUICallback('bank_reject', function(data, cb) TriggerServerEvent('ryze-bank:rejectRequest', data) cbOk(cb) end)

-- Distributeur : son compte avec le code PIN
RegisterNUICallback('bank_atm_login', function(data, cb)
    cbOk(cb)
    CreateThread(function()
        local pin = type(data) == 'table' and data.password or data
        if TriggerCallback('ryze-bank:CheckOwnPassword', pin) then
            OpenBank()
        else
            SendNUIMessage({ action = 'bankLoginFailed' })
            Notify("~r~Code PIN incorrect.")
        end
    end)
end)

-- Distributeur : compte d'un autre joueur (désactivé par défaut)
RegisterNUICallback('bank_atm_other', function(data, cb)
    cbOk(cb)
    if not Bank.AllowOtherAccounts then return SendNUIMessage({ action = 'bankLoginFailed' }) end
    CreateThread(function()
        local res = TriggerCallback('ryze-bank:GetTargetAccountData', data)
        if type(res) ~= 'table' then
            SendNUIMessage({ action = 'bankLoginFailed' })
            if res == 'own' then Notify("~r~C'est votre propre compte : choisissez « Compte courant ».")
            elseif res == 'account_used' then Notify("~r~Ce compte a été consulté trop de fois.")
            else Notify("~r~IBAN ou code PIN incorrect.") end
            return
        end
        SendNUIMessage({
            action = 'bankOpen',
            PlayerInformation = res.PlayerInformation,
            Transactions = Decode(res.Transactions),
            Invoices = {},
        })
    end)
end)

-- ---------------------------------------------------------------------
--  Bulle « E Banque » au-dessus du guichet (même design que le coiffeur)
-- ---------------------------------------------------------------------
local promptVisible = false

local function HidePrompt()
    if promptVisible then
        SendNUIMessage({ action = 'bankHidePrompt' })
        promptVisible = false
    end
end

local function ShowPrompt(pos, label)
    local p = pos + vector3(0.0, 0.0, 1.0)
    local onScreen, x, y = GetScreenCoordFromWorldCoord(p.x, p.y, p.z)
    if not onScreen then return HidePrompt() end
    SendNUIMessage({ action = 'bankShowPrompt', x = x, y = y, key = 'E', label = label })
    promptVisible = true
end

CreateThread(function()
    while true do
        local wait = 500
        local pos = GetEntityCoords(PlayerPedId())
        local nearest, dist = nil, 9999.0
        for _, c in ipairs(Bank.Locations) do
            local d = #(pos - c)
            if d < dist then nearest, dist = c, d end
        end

        if nearest and dist <= (Bank.PromptDistance or 8.0) and not uiOpen then
            wait = 0
            DrawMarker(22, nearest.x, nearest.y, nearest.z, 0.0, 0.0, 0.0, 0, 0.0, 0.0, 0.45, 0.45, 0.45, 15, 36, 99, 180, false, true, 2, false, false, false, false)
            ShowPrompt(nearest, hasAccount and 'Banque' or 'Ouvrir un compte')
            if dist <= (Bank.OpenDistance or 1.5) and IsControlJustReleased(0, 38) then
                HidePrompt()
                if hasAccount then OpenBank() else TriggerServerEvent('ryze-bank:server:CreateAccount') end
            end
        else
            HidePrompt()
        end
        Wait(wait)
    end
end)

-- ---------------------------------------------------------------------
--  Blips, distributeurs (ox_target), état du compte
-- ---------------------------------------------------------------------
CreateThread(function()
    for _, c in ipairs(Bank.Locations) do
        local blip = AddBlipForCoord(c.x, c.y, c.z)
        SetBlipSprite(blip, Bank.Blip.Sprite)
        SetBlipDisplay(blip, 4)
        SetBlipScale(blip, Bank.Blip.Scale)
        SetBlipColour(blip, Bank.Blip.Color)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName("STRING")
        AddTextComponentString(Bank.Blip.Name)
        EndTextCommandSetBlipName(blip)
    end
end)

CreateThread(function()
    while GetResourceState('ox_target') ~= 'started' do Wait(1000) end
    exports.ox_target:addModel(Bank.ATMs, {
        {
            name = 'prlf_bank_atm',
            icon = 'fa-solid fa-credit-card',
            label = 'Distributeur',
            distance = 1.5,
            onSelect = function()
                if not hasAccount and not RefreshAccountStatus() then
                    return Notify("~r~Vous devez créer un compte bancaire avant d'utiliser un distributeur.")
                end
                TriggerServerEvent('ryze-bank:OpenATM')
            end,
        },
    })
end)

-- ---------------------------------------------------------------------
--  Menu contextuel (Alt + clic droit) : « Distributeur » directement sur un ATM
-- ---------------------------------------------------------------------
local atmHash = {}
for _, m in ipairs(Bank.ATMs) do atmHash[type(m) == 'number' and m or GetHashKey(m)] = true end

local function UseATM()
    if not hasAccount and not RefreshAccountStatus() then
        return Notify("~r~Vous devez créer un compte bancaire avant d'utiliser un distributeur.")
    end
    TriggerServerEvent('ryze-bank:OpenATM')
end

-- ATM visé (ou, si le jeu ne renvoie pas l'objet, ATM juste à l'endroit cliqué)
local function FindATM(hit, worldPos)
    if hit and hit ~= 0 and DoesEntityExist(hit) and atmHash[GetEntityModel(hit)] then return hit end
    if not worldPos then return nil end
    for h in pairs(atmHash) do
        local obj = GetClosestObjectOfType(worldPos.x, worldPos.y, worldPos.z, 1.0, h, false, false, false)
        if obj ~= 0 then return obj end
    end
end

local function FindCtx()
    if GetResourceState('PRLF_Core2') == 'started' then return 'PRLF_Core2' end
    if GetResourceState('ContextMenuV6') == 'started' then return 'ContextMenuV6' end
end

local ctxRegistered = false
local function RegisterATMContext()
    if ctxRegistered then return end
    ctxRegistered = true
    local res, tries = FindCtx(), 0
    while not res and tries < 60 do Wait(1000) tries = tries + 1 res = FindCtx() end
    if not res then ctxRegistered = false return end
    Wait(1500)
    local ECM = exports[res]
    ECM:Register(function(_, _, worldPos, hit)
        local ped = PlayerPedId()
        if IsPedInAnyVehicle(ped, false) or IsEntityDead(ped) then return end
        local atm = FindATM(hit, worldPos)
        if not atm or #(GetEntityCoords(ped) - GetEntityCoords(atm)) > 2.0 then return end
        local id = ECM:AddItem(0, 'Distributeur')
        ECM:LeftIcon(id, 'fa-solid fa-credit-card')
        ECM:CloseOnActivate(id, true)
        ECM:OnActivate(id, function() CreateThread(UseATM) end)
    end)
end
CreateThread(RegisterATMContext)
AddEventHandler('onClientResourceStop', function(name)
    if name == 'PRLF_Core2' or name == 'ContextMenuV6' then ctxRegistered = false end
end)
AddEventHandler('onClientResourceStart', function(name)
    if name == 'PRLF_Core2' or name == 'ContextMenuV6' then CreateThread(RegisterATMContext) end
end)

CreateThread(function()
    Wait(1500)
    SendNUIMessage({ action = 'bankSetup', loginLimit = Bank.LoginLimit, allowOtherAccounts = Bank.AllowOtherAccounts == true })
    for _ = 1, 6 do
        if RefreshAccountStatus() then break end
        Wait(2000)
    end
end)

RegisterNetEvent('esx:playerLoaded', function()
    Wait(1000)
    RefreshAccountStatus()
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    if uiOpen then SetNuiFocus(false, false) end
    if notepad and DoesEntityExist(notepad) then DeleteObject(notepad) end
    if GetResourceState('ox_target') == 'started' then
        exports.ox_target:removeModel(Bank.ATMs, 'prlf_bank_atm')
    end
end)
