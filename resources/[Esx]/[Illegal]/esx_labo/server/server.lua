ESX, Labo = nil, {}

ESX = exports["es_extended"]:getSharedObject()

RegisterNetEvent("ryze_drugs:treatment")
AddEventHandler("ryze_drugs:treatment", function(type)
    local source = source
    if not source then return end
    
    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end

    local p_coords = GetEntityCoords(GetPlayerPed(source))
    if not p_coords then return end

    if not DrugsHandler.traitement[type] then
        print("[RyzeDrogue] Invalid drug type detected from player: " .. source)
        DropPlayer(source, "Detection de triche")
        return
    end

    local drugsData = DrugsHandler.traitement[type]
    local dist = #(p_coords - drugsData.position)

    if dist > 5.5 then
        xPlayer.showNotification("Conseille: rapproche toi du point !")
        return
    end

    local itemRequired = xPlayer.getInventoryItem(drugsData.item_remove)
    if not itemRequired then
        xPlayer.showNotification("La prochaine fois vient avec plus de produit !")
        return
    end

    if itemRequired.count < drugsData.requiredItem then
        xPlayer.showNotification("~r~Vous n'avez pas assez de "..ESX.GetItemLabel(drugsData.item_remove).. " pour continuer le traitement (Manque: ".. tostring(drugsData.requiredItem - itemRequired.count)..")")
        return
    end

    if xPlayer.canSwapItem(drugsData.item_remove, drugsData.requiredItem, drugsData.item_add, drugsData.itemAdding) then
        xPlayer.removeInventoryItem(drugsData.item_remove, drugsData.requiredItem)
        TriggerClientEvent("ryze_drugs:TreatmentAnimation", source, type, drugsData.heading)
        xPlayer.addInventoryItem(drugsData.item_add, drugsData.itemAdding)
    else
        xPlayer.showNotification("~r~Vous ne pouvez pas échanger les items. (Vous êtes trop lourds !)")
    end
end)

local BlanchimentBusy = {} -- [type] = true tant qu'un joueur blanchit sur ce point
local PointDismantledUntil = {} -- [type] = os.time() jusqu'auquel le point est inaccessible
local DismantleInProgress = {} -- [type] = true pendant les 5 minutes de traitement du démantèlement

-- Envoie un log dans Discord via le webhook fourni.
local function SendDiscordLog(webhookUrl, title, color, fields)
    if not webhookUrl or webhookUrl == "" then return end

    PerformHttpRequest(webhookUrl, function(err, text, headers) end, "POST",
        json.encode({
            embeds = {{
                title = title,
                color = color,
                fields = fields,
                timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
            }}
        }),
        { ["Content-Type"] = "application/json" }
    )
end

local function IsPoliceJob(jobName)
    for _, v in ipairs(Config.PoliceJobs or {}) do
        if jobName == v then return true end
    end
    return false
end

-- Compte les joueurs en ligne pour CHAQUE job de Config.PoliceJobs
-- séparément, ex: { police = 2, gn = 0, municipale = 1, douane = 1 }
local function CountOnlinePerPoliceJob()
    local counts = {}
    for _, job in ipairs(Config.PoliceJobs or {}) do
        counts[job] = 0
    end

    for _, pid in ipairs(ESX.GetPlayers()) do
        local p = ESX.GetPlayerFromId(pid)
        if p and p.job and counts[p.job.name] ~= nil then
            counts[p.job.name] = counts[p.job.name] + 1
        end
    end

    return counts
end

-- Vérifie qu'il y a bien au moins Config.MinPerPoliceJob joueur(s) en ligne
-- pour CHACUN des jobs de Config.PoliceJobs (pas juste un total cumulé).
-- Retourne true si ok, sinon false + la liste des jobs manquants.
-- Vérifie qu'il y a bien au moins Config.MinPerPoliceJob joueur(s) en ligne
-- pour CHACUN des jobs de Config.PoliceJobs (pas juste un total cumulé),
-- ET qu'il y a au moins Config.MinTotalPoliceToDismantle en tout.
-- Retourne : ok (bool), jobs manquants (liste), total actuel, counts par job.
local function HasMinimumPerPoliceJob()
    local requiredPerJob = Config.MinPerPoliceJob or 1
    local requiredTotal = Config.MinTotalPoliceToDismantle or 10
    local counts = CountOnlinePerPoliceJob()
    local missing = {}
    local total = 0

    for _, job in ipairs(Config.PoliceJobs or {}) do
        local c = counts[job] or 0
        total = total + c
        if c < requiredPerJob then
            missing[#missing + 1] = job
        end
    end

    local ok = (#missing == 0) and (total >= requiredTotal)
    return ok, missing, total, counts
end

-- Calcule l'heure actuelle à Paris (0-23), à partir de l'UTC + règles UE de
-- changement d'heure (dernier dimanche de mars -> dernier dimanche d'octobre,
-- 01h UTC). Indépendant du fuseau horaire réglé sur la machine du serveur.
local function GetParisHour()
    local utcNow = os.time()
    local utc = os.date("!*t", utcNow)

    local function lastSundayTimestamp(year, month)
        -- Dernier jour du mois, minuit UTC
        local firstOfNextMonth = os.time({ year = year, month = month + 1, day = 1, hour = 0 })
        local lastDay = firstOfNextMonth - 86400
        local wd = tonumber(os.date("!%w", lastDay)) -- 0 = dimanche
        return lastDay - (wd * 86400)
    end

    local dstStart = lastSundayTimestamp(utc.year, 3) + 3600  -- dernier dim. mars, 01h UTC
    local dstEnd   = lastSundayTimestamp(utc.year, 10) + 3600 -- dernier dim. oct., 01h UTC
    local offset = (utcNow >= dstStart and utcNow < dstEnd) and 2 or 1 -- CEST=+2 / CET=+1

    return (utc.hour + offset) % 24
end

-- Alerte tous les joueurs ayant un job2 valide (même logique que la freezone)
-- qu'un point de blanchiment vient d'être démantelé.
local function NotifyAllJob2PlayersDismantled(label)
    local msg = ("~r~⚠ Un point de blanchiment (%s) a été démantelé par les forces de l'ordre, ne te laisse pas faire !"):format(label)
    for _, pid in ipairs(ESX.GetPlayers()) do
        local p = ESX.GetPlayerFromId(pid)
        local job2 = p and p.job2
        if job2 and job2.name ~= "unemployed2" then
            TriggerClientEvent("esx:showNotification", pid, msg)
        end
    end
end

local function GetDismantleRemaining(type)
    local until_ = PointDismantledUntil[type]
    if not until_ then return 0 end
    local remaining = until_ - os.time()
    if remaining <= 0 then
        PointDismantledUntil[type] = nil
        return 0
    end
    return remaining
end

RegisterNetEvent("ryze:blanchiment:requestBalance")
AddEventHandler("ryze:blanchiment:requestBalance", function()
    local source = source
    if not source then return end

    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end

    local black_money = xPlayer.getAccount("black_money")
    TriggerClientEvent("ryze:blanchiment:receiveBalance", source, black_money and black_money.money or 0)
end)

RegisterNetEvent("ryze:blanchiment:requestPoliceCount")
AddEventHandler("ryze:blanchiment:requestPoliceCount", function()
    local source = source
    if not source then return end

    local ok, missing, total, counts = HasMinimumPerPoliceJob()
    TriggerClientEvent("ryze:blanchiment:receivePoliceCount", source, counts, Config.MinPerPoliceJob or 1, Config.PoliceJobs, total, Config.MinTotalPoliceToDismantle or 10)
end)

RegisterNetEvent("ryze:blanchissementAction") 
AddEventHandler("ryze:blanchissementAction", function(type, requestedAmount)
    local source = source
    if not source then return end

    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end

    -- Freezone : accessible à tout joueur ayant un job2 (plus besoin de
    -- contrôler un territoire précis via l'ancien menu illégal).
    local job2 = xPlayer.job2
    if not job2 or job2.name == "unemployed2" then
        TriggerClientEvent("ryze:blanchiment:result", source, false, "Vous n'avez pas accès au blanchiment !")
        return
    end

    if not DrugsHandler.Blanchissement[type] then
        print("[RyzeDrogue] Invalid blanchissement type from player: " .. source)
        DropPlayer(source, "Detection de triche")
        return
    end

    if BlanchimentBusy[type] then
        TriggerClientEvent("ryze:blanchiment:result", source, false,
            "Ce point est déjà utilisé par quelqu'un d'autre, attendez qu'il se libère.")
        return
    end

    local dismantleRemaining = GetDismantleRemaining(type)
    if dismantleRemaining > 0 then
        local hours = math.ceil(dismantleRemaining / 3600)
        TriggerClientEvent("ryze:blanchiment:result", source, false,
            "Ce point a été démantelé par les forces de l'ordre. Réessayez dans environ " .. hours .. "h.")
        return
    end

    local blanchData = DrugsHandler.Blanchissement[type]
    local p_coords = GetEntityCoords(GetPlayerPed(source))

    local dist = #(p_coords - blanchData.position)
    if dist > 5.5 then
        TriggerClientEvent("ryze:blanchiment:result", source, false, "Conseille: rapproche toi du point !")
        return
    end

    local black_money = xPlayer.getAccount("black_money")

    if black_money.money < blanchData.requiredMoney then
        local missing = blanchData.requiredMoney - black_money.money
        TriggerClientEvent("ryze:blanchiment:result", source, false,
            "Vous n'avez pas assez d'argent pour blanchir. (Argent manquant: " .. missing .. " €)")
        return
    end

    -- Le montant choisi côté NUI est reçu ici, mais toujours re-validé
    -- côté serveur (clamp entre le minimum requis et le solde réel) pour
    -- ne jamais faire confiance à une valeur envoyée par le client.
    local amount = tonumber(requestedAmount) or black_money.money
    if amount < blanchData.requiredMoney then amount = blanchData.requiredMoney end
    if amount > black_money.money then amount = black_money.money end

    -- Verrou du point : personne d'autre ne peut lancer un blanchiment ici
    -- tant que celui-ci n'est pas terminé.
    BlanchimentBusy[type] = true
    TriggerClientEvent("ryze:blanchiment:setBusy", -1, type, true)

    -- On débite l'argent sale immédiatement (verrouille la transaction,
    -- empêche de le dépenser ou de relancer un blanchiment sur la même somme
    -- pendant le délai), et on crédite l'argent propre après 2 minutes.
    xPlayer.removeAccountMoney("black_money", amount)

    local identifier = xPlayer.identifier
    SetTimeout(120000, function()
        BlanchimentBusy[type] = false
        TriggerClientEvent("ryze:blanchiment:setBusy", -1, type, false)

        local xPlayerLater = ESX.GetPlayerFromIdentifier(identifier)
        if not xPlayerLater then
            -- Le joueur s'est déconnecté pendant le blanchiment : rien à créditer
            -- ici (limite acceptée de ce système), l'argent sale reste perdu.
            return
        end

        local cleanAmount = amount * ((100 - blanchData.percent) / 100)
        xPlayerLater.addMoney(cleanAmount)
        TriggerClientEvent("ryze:blanchiment:result", xPlayerLater.source, true, cleanAmount)

        -- Log Discord : qui a blanchi, avec quel job2, son ID et sa license
        local row = MySQL.single.await("SELECT firstname, lastname FROM users WHERE identifier = ?", { identifier })
        local fullName = row and ((row.firstname or "?") .. " " .. (row.lastname or "?")) or "Inconnu"
        local job2Label = (xPlayerLater.job2 and (xPlayerLater.job2.label or xPlayerLater.job2.name)) or "Aucun"

        SendDiscordLog(Config.DiscordWebhookURL, "💵 Blanchiment d'argent effectué", 3066993, {
            { name = "Joueur (RP)", value = fullName, inline = true },
            { name = "Job2", value = job2Label, inline = true },
            { name = "ID serveur", value = tostring(xPlayerLater.source), inline = true },
            { name = "License FiveM", value = identifier, inline = false },
            { name = "Montant", value = ("%d € sale → %d € propre"):format(amount, math.floor(cleanAmount)), inline = false },
        })
    end)
end)

-- ===================== Démantèlement (police / gendarmerie) =====================
RegisterNetEvent("ryze:blanchiment:requestDismantle")
AddEventHandler("ryze:blanchiment:requestDismantle", function(type)
    local source = source
    if not source then return end

    local xPlayer = ESX.GetPlayerFromId(source)
    if not xPlayer then return end

    if not IsPoliceJob(xPlayer.job.name) then
        TriggerClientEvent("ryze:blanchiment:policeResult", source, false, "Vous n'êtes pas habilité à démanteler ce point.")
        return
    end

    local ok, missingJobs, total = HasMinimumPerPoliceJob()
    if not ok then
        local requiredTotal = Config.MinTotalPoliceToDismantle or 10
        if #missingJobs > 0 then
            TriggerClientEvent("ryze:blanchiment:policeResult", source, false,
                ("Il faut au moins %d joueur(s) en ligne pour chacun de ces métiers : manquant(s) → %s."):format(
                    Config.MinPerPoliceJob or 1, table.concat(missingJobs, ", ")))
        else
            TriggerClientEvent("ryze:blanchiment:policeResult", source, false,
                ("Il faut au moins %d forces de l'ordre en ligne au total (actuellement %d)."):format(requiredTotal, total))
        end
        return
    end

    local startHour = Config.DismantleStartHour or 20
    local parisHour = GetParisHour()
    if parisHour < startHour then
        TriggerClientEvent("ryze:blanchiment:policeResult", source, false,
            ("Le démantèlement n'est autorisé qu'à partir de %dh (heure de Paris). Il est actuellement %dh."):format(startHour, parisHour))
        return
    end

    if not DrugsHandler.Blanchissement[type] then
        print("[RyzeDrogue] Invalid blanchissement type from player: " .. source)
        DropPlayer(source, "Detection de triche")
        return
    end

    if GetDismantleRemaining(type) > 0 then
        TriggerClientEvent("ryze:blanchiment:policeResult", source, false, "Ce point est déjà démantelé.")
        return
    end

    local blanchData = DrugsHandler.Blanchissement[type]
    local p_coords = GetEntityCoords(GetPlayerPed(source))
    local dist = #(p_coords - blanchData.position)
    if dist > 5.5 then
        TriggerClientEvent("ryze:blanchiment:policeResult", source, false, "Rapprochez-vous du point pour le démanteler.")
        return
    end

    if DismantleInProgress[type] then
        TriggerClientEvent("ryze:blanchiment:policeResult", source, false, "Une opération de démantèlement est déjà en cours sur ce point.")
        return
    end

    -- Toutes les vérifications sont bonnes : on démarre le traitement réel de
    -- 5 minutes (bien trop instantané sinon pour une intervention des forces
    -- de l'ordre). Les effets (point inaccessible, notif, log Discord) ne
    -- s'appliquent qu'à la fin de ce délai.
    DismantleInProgress[type] = true
    TriggerClientEvent("ryze:blanchiment:dismantleStarted", source)

    local identifier = xPlayer.identifier
    local jobName = xPlayer.job and xPlayer.job.name or "Inconnu"
    local gradeLabel = (xPlayer.job and xPlayer.job.grade_label) or "Inconnu"

    SetTimeout(300000, function()
        DismantleInProgress[type] = false

        local durationHours = Config.DismantleDurationHours or 5
        PointDismantledUntil[type] = os.time() + (durationHours * 3600)

        TriggerClientEvent("ryze:blanchiment:setDismantled", -1, type, durationHours * 3600)
        TriggerClientEvent("ryze:blanchiment:policeResult", source, true, durationHours)
        NotifyAllJob2PlayersDismantled(blanchData.label or "Point de blanchiment")

        -- Log Discord : quel policier a démantelé, avec son métier, son ID
        -- license et son nom RP.
        local row = MySQL.single.await("SELECT firstname, lastname FROM users WHERE identifier = ?", { identifier })
        local fullName = row and ((row.firstname or "?") .. " " .. (row.lastname or "?")) or "Inconnu"

        SendDiscordLog(Config.DiscordWebhookURLDismantle, "🚨 Point de blanchiment démantelé", 15158332, {
            { name = "Métier", value = jobName, inline = true },
            { name = "Grade", value = gradeLabel, inline = true },
            { name = "ID serveur", value = tostring(source), inline = true },
            { name = "License FiveM", value = identifier, inline = false },
            { name = "Joueur (RP)", value = fullName, inline = false },
            { name = "Point", value = blanchData.label or "Point de blanchiment", inline = false },
        })
    end)

    -- Si quelqu'un était en train de blanchir sur ce point au moment du
    -- démantèlement, on ne l'interrompt pas (transaction déjà verrouillée),
    -- mais plus personne d'autre ne pourra s'en servir pendant la durée.
end)