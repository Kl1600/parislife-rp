local _ENV = PRLF2_Env('police') -- PRLF_Core2 : environnement isolé (ryze_police)
-- =====================================================================
--  Code Pénal Parislife : amendes du menu F6 (Mettre une amende)
--  price   = montant de l'amende (€)
--  unit    = texte de l'unité : le policier entre la quantité (montant = price × quantité)
--  seizure = true : montant libre (saisie de l'argent), le policier entre le montant
--  gav     = information affichée au policier (la GAV reste à faire en RP)
-- =====================================================================
CodePenal = {
    MaxAmount = 1000000, -- montant maximum d'une amende du code pénal (quantités comprises)
    MaxDistance = 5.0,   -- distance max entre le policier et la personne
    -- anti-abus : nombre maximum de chefs d'inculpation (amendes) sur une même personne,
    -- tous policiers / gendarmes confondus, pendant ChargeWindow minutes
    MaxCharges = 3,
    ChargeWindow = 30,
    Categories = {
        {
            label = "Infractions routières", icon = "🚗",
            items = {
                { label = "Abus de klaxon en centre-ville", price = 200, gav = "Pas de GAV" },
                { label = "Conduite sans casque", price = 300, gav = "Pas de GAV" },
                { label = "Conduite dangereuse", price = 500, gav = "Pas de GAV" },
                { label = "Conduite sans permis", price = 2000, gav = "Pas de GAV (mise en fourrière)" },
                { label = "Conduite sans assurance", price = 2500, gav = "Pas de GAV (mise en fourrière)" },
                { label = "Refus d'obtempérer", price = 2500, gav = "10 min de GAV" },
                { label = "GO FAST", price = 8000, gav = "10 min de GAV" },
                { label = "Délit de fuite", price = 2000, gav = "10 min de GAV" },
                { label = "Vitesse excessive", price = 1000, gav = "Pas de GAV" },
            },
        },
        {
            label = "Atteintes aux biens", icon = "🏦",
            items = {
                { label = "Acte de vandalisme", price = 5000, gav = "10 min de GAV" },
                { label = "Braquage ATM / Carrefour", price = 3000, gav = "10 min de GAV" },
                { label = "Braquage de Brinks", price = 30000, gav = "10 min de GAV" },
                { label = "Braquage de Bijouterie ou Banque", price = 150000, gav = "25 min de GAV" },
                { label = "Cambriolage / Vol de conteneur", price = 4000, gav = "10 min de GAV" },
                { label = "Intrusion dans un bâtiment public", price = 5000, gav = "10 min de GAV" },
                { label = "Possession de kit de crochetage", price = 1500, unit = "kit", gav = "10 min de GAV" },
                { label = "Possession de boîtier ATM", price = 1500, unit = "boîtier", gav = "10 min de GAV" },
                { label = "Port du masque en ville", price = 1000, gav = "Pas de GAV" },
                { label = "Possession d'argent en espèce (+10 000€)", seizure = true, gav = "10 min de GAV" },
                { label = "Possession d'argent sale", seizure = true, gav = "10 min de GAV" },
                { label = "Possession de bijoux", price = 500, unit = "bijou", gav = "10 min de GAV" },
                { label = "Vol de véhicule", price = 5000, gav = "10 min de GAV" },
            },
        },
        {
            label = "Atteintes aux personnes", icon = "👤",
            items = {
                { label = "Complicité d'émeute", price = 5000, gav = "10 min de GAV" },
                { label = "Canular téléphonique", price = 5000, gav = "10 min de GAV" },
                { label = "Enlèvement ou prise d'otage", price = 15000, gav = "10 min de GAV" },
                { label = "Escroquerie ou arnaque", price = 5000, gav = "10 min de GAV" },
                { label = "Évasion", price = 20000, gav = "20 min de GAV" },
                { label = "Manifestation non déclarée", price = 50000, gav = "10 min de GAV" },
                { label = "Menace de mort", price = 15000, gav = "10 min de GAV" },
                { label = "Menace de mort sur agent", price = 20000, gav = "25 min de GAV" },
                { label = "Meurtre / tentative", price = 50000, gav = "25 min de GAV" },
                { label = "Meurtre / tentative sur agent", price = 50000, gav = "25 min de GAV" },
                { label = "Outrage à agent", price = 10000, gav = "25 min de GAV" },
                { label = "Propos / injures racistes", price = 20000, gav = "10 min de GAV" },
                { label = "Rébellion", price = 15000, gav = "10 min de GAV" },
                { label = "Refus de procédure", price = 15000, gav = "25 min de GAV" },
                { label = "Trouble à l'ordre public", price = 20000, gav = "10 min de GAV" },
                { label = "Tentative de corruption", price = 20000, gav = "10 min de GAV" },
                { label = "Usurpation d'identité", price = 20000, gav = "10 min de GAV" },
                { label = "Violence simple", price = 3000, gav = "10 min de GAV" },
                { label = "Violence sur agent", price = 10000, gav = "25 min de GAV" },
                { label = "Kidnapping", price = 3000, gav = "15 min de GAV" },
            },
        },
        {
            label = "Possession d'armes illégales", icon = "🔫",
            items = {
                { label = "Flare / Fumigène / Mortier", price = 250, unit = "unité", gav = "15 min de GAV (30 min si usage)" },
                { label = "Deux armes blanches (batte / couteau)", price = 9500, gav = "15 min de GAV (saisie)" },
                { label = "Mousquet", price = 30000, gav = "25 min de GAV (saisie, 60 min si usage)" },
                { label = "Pistolet", price = 50000, gav = "25 min de GAV (saisie, 60 min si usage)" },
                { label = "Mini SMG", price = 50000, gav = "25 min de GAV (saisie, 60 min si usage)" },
                { label = "MP5", price = 100000, gav = "25 min de GAV (saisie, 60 min si usage)" },
                { label = "M4", price = 150000, gav = "25 min de GAV (saisie, 60 min si usage)" },
                { label = "Munitions", price = 200, unit = "munition", gav = "25 min de GAV (saisie, 60 min si usage)" },
                { label = "Cocktail Molotov / Pierres", price = 300, unit = "unité", gav = "25 min de GAV (saisie, 60 min si usage)" },
                { label = "Mortier 8 coups", price = 1500, gav = "15 min de GAV" },
                { label = "Mortier 3000 coups", price = 3000, gav = "15 min de GAV" },
            },
        },
        {
            label = "Stupéfiants", icon = "💊",
            items = {
                { label = "Matières premières (Weed, Meth, Cocaïne)", price = 150, unit = "unité", gav = "25 min de GAV (saisie)" },
                { label = "Pochons de Weed, Meth, Cocaïne", price = 400, unit = "pochon", gav = "20 min de GAV (saisie)" },
                { label = "Vente de drogues", price = 5000, gav = "20 min de GAV" },
            },
        },
    },
}

-- montant final d'une infraction (vérifié aussi côté serveur)
function CodePenalAmount(cat, idx, qty)
    local c = CodePenal.Categories[tonumber(cat) or 0]
    local it = c and c.items[tonumber(idx) or 0]
    if not it then return nil end
    qty = math.floor(tonumber(qty) or 1)
    if it.seizure then
        if qty <= 0 then return nil end
        return math.min(qty, CodePenal.MaxAmount), it
    end
    if it.unit then
        if qty < 1 or qty > 10000 then return nil end
        return math.min(it.price * qty, CodePenal.MaxAmount), it
    end
    return it.price, it
end

PRLF2_Done('police') -- PRLF_Core2 : fichier chargé jusqu'au bout
