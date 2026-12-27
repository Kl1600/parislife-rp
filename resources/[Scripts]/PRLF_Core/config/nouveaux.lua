-- =====================================================================
--  PRLF_Core : « Nouveau Parisien » (module « nouveaux »)
--  Pendant sa 1re heure de jeu, une bulle « Nouveau Parisien » s'affiche au-dessus d'un nouveau joueur.
--  Lui ne la voit pas ; les autres joueurs la voient, et reçoivent un petit message quand ils le croisent.
-- =====================================================================
ConfigNouveaux = {
    Minutes = 60,                -- durée du statut, en temps de jeu (pas en temps réel)
    ShowDistance = 15.0,         -- la bulle se voit jusqu'à 15 m
    HideInVehicle = true,        -- bulle cachée quand le nouveau est en véhicule
    Height = 1.2,                -- hauteur de la bulle au-dessus du joueur

    -- message aux joueurs qui croisent un nouveau
    Notify = {
        Enabled = true,
        Distance = 8.0,          -- quand on passe à moins de 8 m d'un nouveau
        CooldownMinutes = 15,    -- pas plus d'un message toutes les 15 min pour le même nouveau
        MinGapSeconds = 90,      -- et pas plus d'un message toutes les 90 s, tous nouveaux confondus
        Title = 'Nouveau Parisien',
        -- texte pour un joueur qui a un métier (il peut recruter)
        WithJob = "Vous croisez un ~b~nouveau Parisien~s~ qui vient d'arriver en ville !\nSoyez accueillant et respectueux.\nVotre entreprise recrute ? ~g~Proposez-lui un job !~s~",
        -- texte pour un joueur sans métier
        Default = "Vous croisez un ~b~nouveau Parisien~s~ qui vient d'arriver en ville !\nSoyez accueillant et respectueux,\n~g~aidez-le à trouver ses repères~s~ 💙",
        UnemployedJobs = { 'unemployed', 'chomeur' },
    },
}
