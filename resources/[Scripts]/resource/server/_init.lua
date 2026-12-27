Groups = {}

local function PrintLogo()
    print([[
^1 ____                   ____  _
|  _ \ _   _ _______ ___/ ___|| |_ ___  _ __ ___
| |_) | | | |_  / _ \_  \___ \| __/ _ \| '__/ _ \
|  _ <| |_| |/ /  __// / ___) | || (_) | | |  __/
|_| \_\\__, /___\___/___|____/ \__\___/|_|  \___|
       |___/
^0]])
end

local function CheckTables()
    local requiredTables = {
        "territories",
        "territory_logs",
        "group_stats"
    }

    local missingTables = {}
    for _, table in ipairs(requiredTables) do
        local exists = MySQL.scalar.await([[
            SELECT COUNT(*)
            FROM information_schema.tables
            WHERE table_schema = DATABASE()
            AND table_name = ?
        ]], { table })

        if exists == 0 then
            table.insert(missingTables, table)
        end
    end

    return missingTables
end

local function InitCooldownTable()
    MySQL.query.await([[
        CREATE TABLE IF NOT EXISTS territory_cooldowns (
            point_id VARCHAR(64) PRIMARY KEY,
            cooldown_until BIGINT NOT NULL,
            updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
        )
    ]])
    print("^2[RyzeStore] Table territory_cooldowns initialisée^0")
end

local function LoadCooldownsFromDB()
    local rows = MySQL.query.await([[SELECT point_id, cooldown_until FROM territory_cooldowns]]) or {}
    local count = 0
    for _, row in ipairs(rows) do
        count = count + 1
    end
    print(("^2[RyzeStore] %d cooldowns chargés depuis la BDD^0"):format(count))
end

local function ValidateBlanchimentPoint()
    if not Config.BlanchimentPoint then
        return false, "Point de blanchiment manquant dans la config"
    end

    -- Vérifie que les coordonnées sont valides
    if type(Config.BlanchimentPoint) ~= "vector3" then
        return false, "Point de blanchiment invalide (doit être un vector3)"
    end

    -- Vérifie le radius
    if not Config.BlanchimentRadius or Config.BlanchimentRadius <= 0 then
        return false, "Radius de blanchiment invalide"
    end

    return true
end

local function ValidateConfig()
    local errors = {}

    local requiredFields = {
        "Locale",
        "CommandeName",
        "SelectedJob",
        "TableJobs",
        "TableJobsGrade",
        "SetJobTrigger",
        "BlacklistJob2"
    }

    for _, field in ipairs(requiredFields) do
        if not Config[field] then
            table.insert(errors, ("Config.%s manquant"):format(field))
        end
    end

    -- Vérification spécifique pour BlacklistJob2
    if Config.BlacklistJob2 and type(Config.BlacklistJob2) ~= "table" then
        table.insert(errors, "Config.BlacklistJob2 doit être une table")
    end

    -- Vérification de la langue
    if not Config.Lang or not Config.Lang[Config.Locale] then
        table.insert(errors, ("Langue '%s' non configurée"):format(Config.Locale or "nil"))
    end

    return errors
end

local function InitializeSystem()
    PrintLogo()
    print("^2[RyzeStore] Démarrage de l'initialisation...^0")

    -- Vérification des tables SQL
    local missingTables = CheckTables()
    if #missingTables > 0 then
        print("^1[RyzeStore] ERREUR: Tables manquantes:^0")
        for _, table in ipairs(missingTables) do
            print("^1- " .. table .. "^0")
        end
        return false
    end

    -- Vérification du point de blanchiment
    local blanchimentOk, blanchimentError = ValidateBlanchimentPoint()
    if not blanchimentOk then
        print(("^1[RyzeStore] ERREUR: %s^0"):format(blanchimentError))
        return false
    end

    local configErrors = ValidateConfig()
    if #configErrors > 0 then
        print("^1[RyzeStore] ERREUR: Configuration invalide:^0")
        for _, err in ipairs(configErrors) do
            print("^1- " .. err .. "^0")
        end
        return false
    end

    InitGroups()

    loadTerritories()
    local territoryCount = 0
    for _ in pairs(Territories) do territoryCount = territoryCount + 1 end

    CleanupOrphanGroups()
    InitCooldownTable()
    LoadCooldownsFromDB()

    print([[^2
        [RyzeStore] Initialisation terminée avec succès:
        - Tables SQL: OK
        - Point de blanchiment: OK (%.2f, %.2f, %.2f | Radius: %.1f)
        - Configuration: OK
        - Territoires chargés: %d
        ^0]],
        Config.BlanchimentPoint.x,
        Config.BlanchimentPoint.y,
        Config.BlanchimentPoint.z,
        Config.BlanchimentRadius,
        territoryCount
    )

    return true
end

AddEventHandler('onResourceStart', function(resourceName)
    if resourceName == GetCurrentResourceName() then
        if not InitializeSystem() then
            print("^1[RyzeStore] ERREUR CRITIQUE: Le système n'a pas pu être initialisé correctement^0")
        end
    end
end)
