local _ENV = PRLF2_Env('prlfcontext') -- PRLF_Core2 : environnement isolé (PRLF_Context)
-- =====================================================================
--  PRLF_Context — configuration
-- =====================================================================
ContextCfg = {}

-- Métiers déjà passés au menu contextuel (Alt + clic).
-- Pour eux : ox_target est coupé et le menu contextuel est actif.
-- Pour tous les autres : ox_target reste comme avant et le menu contextuel est coupé.
-- → Ajoute les métiers ici au fur et à mesure (job OU job2).
ContextCfg.MigratedJobs = {
    ['parismeca']   = true,
    ['pariscustom'] = true,
    ['cergymeca']   = true,
    ['ambulance']   = true, -- EMS (réanimation, soins, brancard… dans le menu contextuel)
    ['pompier']     = true,
    ['police']      = true, -- forces de l'ordre (identité, menottes, amende, permis, fourrière… dans le menu contextuel)
    ['gn']          = true,
    ['municipale']  = true,
    ['douane']      = true,
}

-- Mettre true quand TOUT le serveur passe au menu contextuel (ox_target coupé pour tout le monde)
ContextCfg.EveryoneMigrated = true

ContextCfg.MaxDistance = 5.0   -- distance max pour agir sur un joueur / véhicule

-- Mêmes emotes que dans ox_target (config.lua d'ox_target)
ContextCfg.SelfEmotes = {
    { label = 'Abruti',           icon = 'fa-solid fa-hand',                 cmd = 'facepalm4' },
    { label = 'Salut',            icon = 'fa-solid fa-hand-paper',           cmd = 'wave'      },
    { label = 'Moi ?',            icon = 'fa-solid fa-question',             cmd = 'me'        },
    { label = "S'asseoir",        icon = 'fa-solid fa-chair',                cmd = 'sit'       },
    { label = 'Croiser les bras', icon = 'fa-solid fa-user',                 cmd = 'crossarms' },
    { label = "Doigt d'honneur",  icon = 'fa-solid fa-exclamation-triangle', cmd = 'finger'    },
    { label = "S'adosser",        icon = 'fa-solid fa-street-view',          cmd = 'lean3'     },
    { label = 'Gifler',           icon = 'fa-solid fa-hand-rock',            cmd = 'slap'      },
}

-- Alt + clic sur soi > Animations
--   cmd  = emote rpemotes (/e <cmd>)
--   dict / anim = animation GTA jouée directement (flag 49 : haut du corps, en boucle, on peut marcher)
ContextCfg.SelfAnims = {
    { label = 'Croiser les bras',       icon = 'fa-solid fa-user',         cmd  = 'crossarms' },
    -- rpemotes n'a pas d'emote « mains derrière le dos » : animation GTA lancée directement
    -- (fallback = emote utilisée si cette animation n'existe pas sur le jeu)
    { label = 'Mains derrière le dos',  icon = 'fa-solid fa-user-tie',     dict = 'anim@miss@low@fin@vagos@', anim = 'idle_ped06', flag = 49, fallback = 'wait' },
    { label = "S'asseoir",              icon = 'fa-solid fa-chair',        cmd  = 'sit' },
    { label = "S'adosser",              icon = 'fa-solid fa-street-view',  cmd  = 'lean3' },
}

ContextCfg.SharedEmotes = {
    { label = 'Porter sur le dos', icon = 'fa-solid fa-person-hiking', cmd = 'pback2'      },
    { label = 'Câlin',             icon = 'fa-solid fa-heart',         cmd = 'hug'         },
    { label = 'Check Bro',         icon = 'fa-solid fa-handshake',     cmd = 'bro'         },
    { label = 'High Five',         icon = 'fa-solid fa-hand',          cmd = 'headbutt'    },
    { label = 'Donner une claque', icon = 'fa-solid fa-hand-fist',     cmd = 'slap'        },
    { label = 'Prendre en otage',  icon = 'fa-solid fa-gun',           cmd = 'hostage'     },
    { label = 'Porter (cute)',     icon = 'fa-solid fa-face-kiss',     cmd = 'carrymecute' },
}

-- Commandes utilisées (mêmes que ox_target)
ContextCfg.Commands = {
    emote      = 'e',          -- /e <emote>
    nearby     = 'nearby',     -- /nearby <emote> (emote partagée rpemotes)
    me         = 'me',         -- /me <texte>
    reloadskin = 'reloadskin',
    revive     = 'revive',     -- /revive <id>  (le script de la commande vérifie les droits)
    heal       = 'heal',       -- /heal <id>
}

-- Permission ACE pour voir le sous-menu Admin (même que ox_target)
ContextCfg.StaffAce = 'ox_target.staff'

PRLF2_Done('prlfcontext') -- PRLF_Core2 : fichier chargé jusqu'au bout
