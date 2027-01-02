-- Fichier côté serveur uniquement : les joueurs ne peuvent pas lire les webhooks.
ConfigDiscord = {
    webhook = '',                  -- général : reçoit TOUT (laisse vide pour ne pas l'utiliser)

    services = {                   -- chaque service ne reçoit que ses logs (vide = désactivé)
        police       = '',
        gendarmerie  = '',
        municipale   = '',
        secours      = '',         -- SAMU / ambulance / pompiers
        justice      = '',         -- justice et avocats
        prefecture   = '',         -- préfecture, URSSAF, journal civil
    },

    nom = 'Tablette - Logs',
    couleur = 3447003,
}
