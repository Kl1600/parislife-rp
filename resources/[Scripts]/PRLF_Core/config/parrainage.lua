-- ============================================================
--  PRLF_Core — Parrainage
--  Le nouveau joueur entre le CODE BOUTIQUE de son parrain (ID boutique visible dans F3)
--  dans la case « Parrain » de la création de personnage.
-- ============================================================
ConfigParrainage = {
    -- récompense du parrain quand son filleul atteint X heures de jeu
    RewardHours   = 10,
    RewardMoney   = 50000,
    RewardAccount = 'bank',      -- 'bank' ou 'money'

    -- commission : le parrain reçoit X % des GoldCoins dépensés par son filleul dans la boutique F3
    CommissionPercent = 20,

    -- /parrain <code> : rattrapage si le joueur a oublié de remplir la case à la création
    LateLinkMaxHours = 2,        -- seulement pendant ses 2 premières heures de jeu

    CheckEveryMinutes = 5,

    Texts = {
        linked        = "Ton parrain ~b~%s~s~ est enregistré. Il sera récompensé quand tu auras %d h de jeu.",
        linkedParrain = "~g~%s~s~ t'a choisi comme parrain ! Tu recevras ~g~%s~s~ quand il aura %d h de jeu, et ~y~%d %%~s~ de ses achats boutique.",
        badCode       = "~r~Code parrain introuvable.~s~ C'est l'ID boutique (F3) de ton parrain.",
        selfCode      = "~r~Tu ne peux pas être ton propre parrain.",
        already       = "~r~Tu as déjà un parrain.",
        tooLate       = "~r~Trop tard :~s~ le parrain s'ajoute pendant tes %d premières heures de jeu.",
        reward        = "🎉 Ton filleul ~b~%s~s~ a atteint %d h de jeu : ~g~%s~s~ versés sur ton compte !",
        commission    = "Ton filleul ~b~%s~s~ a fait un achat boutique : ~y~+%d GoldCoins~s~ pour toi !",
    },

    -- message privé Discord au parrain (envoyé par le module « retour »)
    Discord = {
        Reward = {
            Title = '🎉 Ton filleul a atteint {hours} h sur {server} !',
            Lines = {
                'Bravo **{name}** ! Ton filleul **{filleul}** vient de passer **{hours} heures** en ville.',
                'Merci de faire grandir {server} : **{money}** ont été versés sur ton compte en jeu. 💙',
            },
        },
    },
}
