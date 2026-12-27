-- =====================================================================
--  PRLF_AntiProps : configuration
-- =====================================================================
AntiProps = {}

-- Objets interdits : bloqués avant même d'apparaître (noms ou hashs)
AntiProps.Blacklist = {
    -- tubes de course « Cunning Stunts » (spam de cheaters)
    'stt_prop_stunt_tube_xxs', 'stt_prop_stunt_tube_xs', 'stt_prop_stunt_tube_s',
    'stt_prop_stunt_tube_m', 'stt_prop_stunt_tube_l',
    'stt_prop_stunt_tube_crn', 'stt_prop_stunt_tube_crn2', 'stt_prop_stunt_tube_crn_5d',
    'stt_prop_stunt_tube_crn_15d', 'stt_prop_stunt_tube_crn_30d',
    'stt_prop_stunt_tube_cross', 'stt_prop_stunt_tube_fork', 'stt_prop_stunt_tube_end',
    'stt_prop_stunt_tube_ent', 'stt_prop_stunt_tube_jmp', 'stt_prop_stunt_tube_jmp2',
    'stt_prop_stunt_tube_hg', 'stt_prop_stunt_tube_qg', 'stt_prop_stunt_tube_gap_01',
    'stt_prop_stunt_tube_gap_02', 'stt_prop_stunt_tube_gap_03',
    'stt_prop_stunt_tube_speed', 'stt_prop_stunt_tube_speeda', 'stt_prop_stunt_tube_speedb',
    'stt_prop_stunt_tube_fn_01', 'stt_prop_stunt_tube_fn_02', 'stt_prop_stunt_tube_fn_03',
    'stt_prop_stunt_tube_fn_04', 'stt_prop_stunt_tube_fn_05',
    -- ajoute ici le hash donné par /quelobjet si un objet passe encore, ex. : -1234567890,
}

-- Anti-spam : au-delà de ce nombre d'objets créés par un même joueur en peu de temps,
-- les suivants sont bloqués (protège aussi contre les objets qu'on ne connaît pas encore)
AntiProps.SpamMax     = 25   -- objets
AntiProps.SpamSeconds = 10   -- en 10 secondes

-- Expulser automatiquement le joueur qui fait apparaître un objet interdit ?
AntiProps.KickOnBlacklist = true
AntiProps.KickMessage = 'Objets interdits détectés. Contactez le staff sur Discord.'

-- Toutes les X ms, chaque joueur supprime les objets interdits apparus chez lui
AntiProps.ClientCleanEvery = 3000

-- Permission ACE pour /trouverprop (identifier l'objet visé et son créateur)
AntiProps.FindAce = 'group.admin'

-- Permission ACE pour /nettoyerprops (supprime tous les objets interdits encore présents)
AntiProps.CleanAce = 'group.admin'

-- Webhook Discord des alertes : à mettre dans le server.cfg (jamais ici, ce fichier est envoyé aux joueurs)
--   set prlf_antiprops_webhook "https://discord.com/api/webhooks/..."
