-- =====================================================================
--  PRLF_Core : appel des organisations illégales aussi sur leur Discord
--  Quand une cité / un groupe est appelé (bouton « 📩 Appeler les absents » dans TAZE,
--  ou appel automatique quand personne n'est en ville), un message part aussi
--  sur le Discord de l'organisation, dans le salon du webhook.
--  ⚠️ Fichier côté serveur uniquement : les URL des webhooks sont secrètes.
--
--  Clé = nom technique du job 2 (visible en petit sous le nom dans TAZE > Analyse > Illégal)
--  webhook = URL du webhook du salon (Paramètres du salon > Intégrations > Webhooks)
--  ping    = 'everyone', 'here', l'ID d'un rôle (ex. '123456789012345678'), ou false = pas de mention
-- =====================================================================
ConfigIllegalDiscord = {
    Enabled = true,
    Orgs = {
        ['clignancourt'] = {
            webhook = 'https://discord.com/api/webhooks/1566459592664289292/xgpI6bbrbU0Qp8HrLTGBuqJSnkVvAM6VX9Y0BRHej2-YhE0Fk8RqeTQeCw7a-U0a-NfL',
            ping    = 'everyone',
        },
        ['athena'] = { -- salon 1549836345126690836
            webhook = 'https://discord.com/api/webhooks/1566461340661448875/KS7dh_baO_XI42j067mcvm6f_xkYXM3nbqMWoCM3t9y3nmepF0rdY7VUN4CTvYtaiKrA',
            ping    = 'everyone',
        },
        ['sevran'] = { -- salon 1478803323095224502
            webhook = 'https://discord.com/api/webhooks/1566461599428902922/8zjyxw_RjR7U6iGGwECwVpcAr0qpE83ez43t1G0Fdyn9clb2cqqa3TC2ekn41VnterKH',
            ping    = 'everyone',
        },
        ['barbes'] = { -- salon 1488025964318294157
            webhook = 'https://discord.com/api/webhooks/1566461807697076355/03NNctRo1BST_A0Tb88l6ppPw_QVu9TNzC6_g-S9tuke4zgxyNaeu8JRMfmsSDjQDzYV',
            ping    = 'everyone',
        },
        ['belleville'] = { -- salon 1550581268612120606
            webhook = 'https://discord.com/api/webhooks/1566461946339790898/2GFYrvU4w4RmVboOnOHecDuqG5LaSPnbCT_jsALd4bCh-W22WMtO47eC9ujnZ_rKyQbq',
            ping    = 'everyone',
        },
        ['chapelle'] = { -- salon 1509836578284114040
            webhook = 'https://discord.com/api/webhooks/1566462023812911145/H8b1J7ACBfvRQJFm7zue_EHTqP_4_Ve1PW9q5T0O-g5W9ZwqTIRQcP9zOEW3PAkvwd9X',
            ping    = 'everyone',
        },
        ['favela'] = { -- salon 1515973311304040548
            webhook = 'https://discord.com/api/webhooks/1566462116582396024/p7RTUyJY9bCi6bhdDlFARK56Uk4fV_IfZOXYhJkarTqX3BQPMvNdcekejIQE_ZUSzXAN',
            ping    = 'everyone',
        },
        ['gitan'] = { -- salon 1521075799145582643
            webhook = 'https://discord.com/api/webhooks/1566462208794165449/Yf9RiengOIlLPJZbLomH2PDQYr8N4LSaSXO38Sz-CPwJqj47PnJIyz459J2UWGszpNx9',
            ping    = 'everyone',
        },
    },
}

-- =====================================================================
--  Rappel de la réunion illégale : envoyé dans le salon de CHAQUE organisation
--  ci-dessus (même webhook, même mention), une fois par semaine.
--  Day : 0 = dimanche, 1 = lundi … 6 = samedi
-- =====================================================================
ConfigIllegalDiscord.MeetingReminder = {
    Enabled = true,
    Day     = 0,      -- dimanche
    Hour    = 18,     -- 18h00
    Minute  = 0,
    Title   = '⏰ RAPPEL : RÉUNION ILLÉGALE CE SOIR',
    Lines   = {
        'Toutes les **cités & groupes** sont convoqués à la réunion illégale.',
        '',
        '> • **Lieu :** Cayo Perico, piste d\'atterrissage',
        '> • **Heure :** ce soir, **21h00**',
        '> • **Trêve totale** sur l\'île pendant la réunion.',
        '',
        '🔗 **Votre présence est obligatoire, venez nombreux avec votre équipe et armés.**',
    },
    Image   = '',     -- lien d'une image (ex. https://i.ibb.co/...png) ; vide = pas d'image
    Color   = 15158332,
}
