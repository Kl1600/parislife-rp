-- =====================================================================
--  BANQUE — module « bank » de PRLF_Core
--  (reprend ryze_banking : mêmes comptes, même table ryze_banking_data)
-- =====================================================================
Bank = {}

Bank.NotifySubtitle = "Banque"     -- sous-titre des notifs dNotif

-- Un seul compte par personnage. false = impossible de se connecter
-- au compte d'un autre joueur (IBAN + code PIN) au distributeur.
Bank.AllowOtherAccounts = false
Bank.LoginLimit = 3                -- connexions externes autorisées (si activé)

-- Factures : 'esxdefault' (table billing) ou 'none'
Bank.BillingScript = 'esxdefault'

-- Bulle « E Banque »
Bank.PromptDistance = 8.0          -- distance d'affichage de la bulle
Bank.OpenDistance = 1.5            -- distance pour appuyer sur E

Bank.Blip = { Sprite = 108, Color = 2, Scale = 0.55, Name = "Banque" }

Bank.Locations = {
    vector3(149.9, -1040.46, 29.37),
    vector3(314.23, -278.83, 54.17),
    vector3(-350.8, -49.57, 49.04),
    vector3(-1213.0, -330.39, 37.79),
    vector3(-2962.71, 483.0, 15.7),
    vector3(1175.07, 2706.41, 38.09),
    vector3(242.23, 225.06, 106.29),
    vector3(-113.22, 6470.03, 31.63),
}

-- Distributeurs (ox_target)
Bank.ATMs = {
    "prop_atm_01",
    "prop_atm_02",
    "prop_atm_03",
    "prop_fleeca_atm",
}
