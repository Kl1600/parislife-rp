-- ============================================================
--  PRLF_Core — ParislifeRP
--  Active ou désactive chaque module ici (true / false),
--  puis redémarre la ressource : ensure PRLF_Core
-- ============================================================

PRLF_Core = PRLF_Core or {}

PRLF_Core.Modules = {
    garage      = true,   -- Garages (menu RageUI)                  -> config/garage.lua
    location    = true,   -- Location de véhicules (menu NUI)       -> config/location.lua
    event       = true,   -- Événements brinks / camion             -> config/event.lua
    peage       = true,   -- Péages autoroute                       -> config/peage.lua
    ltd         = true,   -- Job LTD (menus, stock, historique)     -> config/ltd.lua
    ammu        = true,   -- Ammunation                             -> config/ammu.lua
    farm        = true,   -- Farms / métiers de récolte             -> config/farm.lua
    pole        = true,   -- Pôle Emploi                             -> config/pole.lua
    barber      = true,   -- Coiffeur                               -> config/barber.lua
    tattoo      = true,   -- Salon de tatouage                      -> config/tattoo.lua
    bank        = true,   -- Banque (ex-ryze_banking)               -> config/bank.lua
    lits        = true,   -- S'allonger sur les lits (/ajoutlit...) -> config/lits.lua
    boutique    = true,   -- Boutique GoldCoins (F3 / /boutique)     -> config/boutique.lua
    jump        = true,   -- Chute au 2e saut rapproché (anti bunny hop) -> config/jump.lua
    matraque    = true,   -- Coup de matraque = assommé sans dégâts (effet taser) -> config/matraque.lua
    speedzones  = false,  -- Zones de vitesse limitée (/limitezone) -> config/speedzones.lua
    staffdash   = true,   -- Dashboard d'analyse du staff (/staffdash, données wolf-admin) -> config/staffdash.lua
    retour      = true,   -- Bonus de retour + message Discord « Tu nous manques » aux absents -> config/retour.lua
    nouveaux    = true,   -- Bulle « Nouveau Parisien » + message aux joueurs qui le croisent -> config/nouveaux.lua
    parrainage  = true,   -- Parrainage : 50 000 € à 10 h de jeu du filleul + 20 % de ses achats boutique -> config/parrainage.lua
    accidents   = true,   -- Accidents de la route : 3 niveaux, airbag, vitres, au 3e les roues lâchent -> config/accidents.lua
}

function PRLF_Core.IsEnabled(name)
    return PRLF_Core.Modules[name] == true
end

-- Environnement isolé par module : les variables globales d'un module
-- (Config, ESX, KeyboardInput...) ne peuvent plus écraser celles d'un autre.
-- Les natives et fonctions globales restent accessibles normalement.
local envs = {}
local G = _G

function PRLF_Core.Env(name)
    local env = envs[name]
    if not env then
        env = setmetatable({}, { __index = G })
        envs[name] = env
    end
    return env
end
