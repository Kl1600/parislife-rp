--[[
    dNotif - Fichier de test client
    Ce fichier contient tous les tests pour les différentes fonctionnalités de dNotif
    Utilisez ces commandes pour tester les notifications et interfaces
]]

-- ========================================
-- SECTION 1: TESTS DES CHOIX ET CONFIRMATIONS
-- ========================================

-- Test de confirmation simple (Oui/Non)
RegisterCommand("testchoice", function()
    exports['dNotif']:ShowChoiceInput({
        action = "Êtes vous sûr de vouloir débannir cette personne?"
    }, function(result)
        if result then
            print("✅ Action confirmée")
        else
            print("❌ Action annulée")
        end
    end)
end)

-- Test de sélection de méthode de paiement
RegisterCommand("testpaiement", function()
    exports['dNotif']:ShowChoicePaiement({
        title = "Par quelle méthode souhaitez-vous effectuer le paiement ?"
    }, function(result)
        if result == "banque" then
            print("💳 Paiement par banque sélectionné")
        elseif result == "liquide" then
            print("💵 Paiement en liquide sélectionné")
        else
            print("❌ Paiement annulé")
        end
    end)
end)

-- ========================================
-- SECTION 2: TESTS DES NOTIFICATIONS D'AIDE
-- ========================================

-- Afficher une notification d'aide
RegisterCommand('testhelpNotifshow', function()
    exports['dNotif']:ShowHelpNotification('Appuyer sur ~INPUT_CONTEXT~ pour ouvrir le menu', 0)
end)

-- Masquer la notification d'aide
RegisterCommand('testhelpNotifhide', function()
    exports['dNotif']:HideHelpNotification()
end)

-- ========================================
-- SECTION 3: TESTS DES BOUTONS INSTRUCTIONNELS
-- ========================================

-- Afficher les boutons instructionnels
RegisterCommand("showinstructional", function()
    local buttons = {
        ["E"] = "Utiliser",
        ["F"] = "Entrer", 
        ["G"] = "Ouvrir",
        ["X"] = "Annuler"
    }
    ShowInstructionalButtons(buttons)
end, false)

-- Masquer les boutons instructionnels
RegisterCommand("hideinstructional", function()
    HideInstructionalButtons()
end, false)

-- ========================================
-- SECTION 4: TESTS DES SAISIES CLAVIER
-- ========================================

-- Test de saisie de texte
RegisterCommand("testinput", function()
    exports['dNotif']:ShowKeyboardInput({
        title = "Nom du personnage",
        inputValue = "",
        defaultValue = "",
        placeholder = "Entrez le nom...",
    }, function(result)
        if result then
            print("📝 Valeur entrée: " .. result)
        else
            print("❌ Saisie annulée")
        end
    end)
end)

-- ========================================
-- SECTION 5: TESTS DES NOTIFICATIONS
-- ========================================

-- Test notification basique
RegisterCommand("testnotif1", function()
    exports['dNotif']:SendBasicNotif("TESTING", 5000, "VERT")
end)

-- Test notification avec icône
RegisterCommand("testnotif2", function()
    exports['dNotif']:SendIconNotif("TESTING", "check.png", 5000, "VIOLET")
end)

-- Test notification d'annonce
RegisterCommand("testnotif3", function()
    exports['dNotif']:SendAnnouncementNotif("TESTING", "bennys.png", "ANNOUNCEMENT", "test", 7000, "ORANGE", "VERT")
end)

-- Test notification Weazel
RegisterCommand("testnotif4", function()
    exports['dNotif']:SendWeazelNotif("TESTING", "affiche.png", 10000, "ORANGE")
end)

-- ========================================
-- SECTION 6: TESTS DES BARRES DE PROGRESSION
-- ========================================

-- Test barre de progression
RegisterCommand("testprogress", function()
    exports['dNotif']:ShowProgressBar({
        text = "Chargement...",
        time = 5
    }, function(success)
        if success then
            print("✅ Action terminée avec succès")
        else
            print("❌ Action interrompue")
        end
    end)
end)