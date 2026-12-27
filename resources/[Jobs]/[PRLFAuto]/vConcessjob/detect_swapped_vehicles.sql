-- ============================================================================
-- 🔍 DÉTECTION DES VÉHICULES SWAPPÉS (Exploit Plaque)
-- ============================================================================
-- 
-- Structure réelle des tables :
--
-- owned_vehicles : owner, plate, vehicle (JSON), name, inventory, type, job,
--                  stored, gotKey, alarm, carseller, fourriere, glovebox, trunk, state
--   → PAS de colonne "model" ! Le modèle est dans le JSON "vehicle" → clé "model" (hash int)
--
-- vehicle_sold : client, model (nom string), plate, soldby, date
--
-- ⚠️ IMPORTANT : GetHashKey() n'existe PAS en SQL.
-- Pour comparer les modèles, il faut le faire côté Lua (voir detect_swap.lua).
-- Les requêtes ci-dessous extraient les données pour vérification MANUELLE.
-- ============================================================================


-- ============================================================================
-- REQUÊTE 1 : Liste TOUS les véhicules vendus avec leur modèle actuel
-- ============================================================================
-- Affiche le modèle vendu (nom) et le hash du modèle actuel (depuis le JSON).
-- Tu devras manuellement vérifier si le hash correspond au modèle vendu.
-- Exemple : "faggio" a un hash de 55628562, "zentorno" a un hash de -1403128555
-- ============================================================================

SELECT
    vs.plate                                                    AS plaque,
    vs.model                                                    AS modele_vendu_nom,
    vs.client                                                   AS acheteur,
    vs.soldby                                                   AS vendeur,
    vs.date                                                     AS date_vente,

    ov.owner                                                    AS identifier_proprietaire,
    ov.name                                                     AS nom_vehicule_bdd,
    ov.type                                                     AS type_vehicule,
    ov.stored                                                   AS est_gare,

    -- Extraire le hash du modèle depuis le JSON vehicle
    JSON_UNQUOTE(JSON_EXTRACT(ov.vehicle, '$.model'))           AS hash_modele_actuel,
    
    -- Extraire la plaque depuis le JSON (doit correspondre au plate de la ligne)
    JSON_UNQUOTE(JSON_EXTRACT(ov.vehicle, '$.plate'))           AS plaque_dans_json

FROM vehicle_sold vs
INNER JOIN owned_vehicles ov ON ov.plate = vs.plate

ORDER BY vs.date DESC;


-- ============================================================================
-- REQUÊTE 2 : Véhicules vendus dont la plaque n'existe PLUS dans owned_vehicles
-- ============================================================================
-- Peut indiquer suppression admin, ou manipulation de plaque
-- ============================================================================

SELECT
    vs.plate                                                    AS plaque,
    vs.model                                                    AS modele_vendu,
    vs.client                                                   AS acheteur,
    vs.soldby                                                   AS vendeur,
    vs.date                                                     AS date_vente

FROM vehicle_sold vs
LEFT JOIN owned_vehicles ov ON ov.plate = vs.plate

WHERE ov.plate IS NULL

ORDER BY vs.date DESC;


-- ============================================================================
-- REQUÊTE 3 : Véhicules dans owned_vehicles qui n'ont PAS de vente associée
-- ============================================================================
-- Si un véhicule existe dans owned_vehicles mais n'a AUCUN enregistrement
-- dans vehicle_sold, il a peut-être été injecté directement en BDD
-- ou donné via une commande admin (/GiveCarKey, casino, etc.)
-- ============================================================================

SELECT
    ov.plate                                                    AS plaque,
    ov.owner                                                    AS identifier,
    ov.name                                                     AS nom_vehicule,
    ov.type                                                     AS type_vehicule,
    JSON_UNQUOTE(JSON_EXTRACT(ov.vehicle, '$.model'))           AS hash_modele

FROM owned_vehicles ov
LEFT JOIN vehicle_sold vs ON vs.plate = ov.plate

WHERE vs.plate IS NULL

ORDER BY ov.owner;
