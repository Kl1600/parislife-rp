-- =====================================================================
--  PRLF_Core : Discord des MÉTIERS (police, CHU, BSPP, entreprises…)
--  Comme pour les organisations illégales (config/server/illegal_discord.lua) :
--   • appel des absents (bouton « 📩 Appeler les absents » dans TAZE ou appel automatique
--     quand personne du métier n'est en service) → message aussi sur le Discord du métier
--   • membre absent depuis 2 jours (« Ton entreprise a besoin de toi ») → copie avec sa mention
--  ⚠️ Fichier côté serveur uniquement : les URL des webhooks sont secrètes.
--
--  Clé = nom technique du métier (job), visible en petit sous le nom dans TAZE > Analyse > Métiers
--  webhook = URL du webhook du salon (Paramètres du salon > Intégrations > Webhooks)
--  ping    = 'everyone', 'here', l'ID d'un rôle (ex. '123456789012345678'), ou false = pas de mention
-- =====================================================================
ConfigJobDiscord = {
    Enabled = true,
    MaxIdlePerDay = 5,      -- copies « membre absent » au maximum par jour et par métier
    Jobs = {
        ['cardealer'] = { -- AY Luxury (concession), salon 1561077019456831629
            webhook = 'https://discord.com/api/webhooks/1566889970340335736/Be3A-6k6updMQO6Wft0t_dIQqQQW9m2au0Lckzg8qAk-Qu2swMji66dtJbt7ag7JftFD',
            ping    = 'everyone',
        },
        ['cergymeca'] = { -- salon 1475382532693299363
            webhook = 'https://discord.com/api/webhooks/1566889613388284065/iK_2s5QZ7B0IRcVfzw-3QJw7pld6HIXSXqIyj7gcrrIBBnZ5GH5UjwZxzA1GDKP83nZp',
            ping    = 'everyone',
        },
        ['parismeca'] = { -- salon 1505716070982619236
            webhook = 'https://discord.com/api/webhooks/1566889534027726920/vLVsndlzqCCgd6iPAVRTmhqmjJIzfSo937NYK__LWQmfxbZdP0XKdmwF0-jXzWCRYUCk',
            ping    = 'everyone',
        },
        ['pariscustom'] = { -- salon 1456399163360284784
            webhook = 'https://discord.com/api/webhooks/1566889450745888818/Ey7P_4kBS_0qD5Cph9qYCkx1vXoZJKHWpf4WnTpz8RuqOF4Gjrf6pW6YUwmbFCUasyad',
            ping    = 'everyone',
        },
        ['taxi'] = { -- salon 1562546733907579000
            webhook = 'https://discord.com/api/webhooks/1566889083534577664/wNiRxTKeRYPq43W2iPwE5AuDBLOAA5qny_wKW7lgm_yNsR_iLRr1vOOn8oOsbSF61-oj',
            ping    = 'everyone',
        },
        -- Bahamas, salon 1228173463529979904 (« bahama » et « bahamas » : les deux sont mis)
        ['bahama'] = {
            webhook = 'https://discord.com/api/webhooks/1566889001145864202/WWCcAbWq8UzzPoWCLQAKjM0vr9ic8mZiPtVQ6GMlAkmJWYs55HPJ7PJv-uQT_gnDpchR',
            ping    = 'everyone',
        },
        ['bahamas'] = {
            webhook = 'https://discord.com/api/webhooks/1566889001145864202/WWCcAbWq8UzzPoWCLQAKjM0vr9ic8mZiPtVQ6GMlAkmJWYs55HPJ7PJv-uQT_gnDpchR',
            ping    = 'everyone',
        },
        -- Gruppe 6, salon 1507803698573873377 (« gruppe » et « gruppe6 » : les deux sont mis)
        ['gruppe'] = {
            webhook = 'https://discord.com/api/webhooks/1566888862280843395/5hXYCJn6b3GVZeko8Dw7-YKl47WpvLl_vw8IjzbgArHST-p95wqMWnpojMlF26GaZqX9',
            ping    = 'everyone',
        },
        ['gruppe6'] = {
            webhook = 'https://discord.com/api/webhooks/1566888862280843395/5hXYCJn6b3GVZeko8Dw7-YKl47WpvLl_vw8IjzbgArHST-p95wqMWnpojMlF26GaZqX9',
            ping    = 'everyone',
        },
        -- Vigneron, salon 1547288940539678730 (le garage utilise « vigne », TAZE « vigneron » : les deux sont mis)
        ['vigne'] = {
            webhook = 'https://discord.com/api/webhooks/1566888734908092487/lbIJKjlMSRHkiFj6NmfUuDqG4WlNK4_3BnuGSVvdBBPaZmX595Leqx-dj7tvW2X22Fcu',
            ping    = 'everyone',
        },
        ['vigneron'] = {
            webhook = 'https://discord.com/api/webhooks/1566888734908092487/lbIJKjlMSRHkiFj6NmfUuDqG4WlNK4_3BnuGSVvdBBPaZmX595Leqx-dj7tvW2X22Fcu',
            ping    = 'everyone',
        },
        ['metaux'] = { -- salon 1457705833814294693
            webhook = 'https://discord.com/api/webhooks/1566888609305596054/Ym9hze_4revs-BhDl4Js331OMhJy-H6CzJD6o0mChgl5kHknxRZojSETJDph2zicnKrh',
            ping    = 'everyone',
        },
        ['fruitik'] = { -- salon 1457704039318818887
            webhook = 'https://discord.com/api/webhooks/1566888498571649024/obuMP-V3TOSkUQ4HDdefGVqOJhudOfNDnGg8SVNOEUzLlbKgtYH49D94bWTkAD9Zm0Es',
            ping    = 'everyone',
        },
        ['tabac'] = { -- salon 1505951457722105966
            webhook = 'https://discord.com/api/webhooks/1566888399741128807/YTQYKp2IKO2_iCqmi7QzYtyuN_JC5oKxhxf3M6Rh4oklK45xZMyY3CCLvMBjgKa50MEW',
            ping    = 'everyone',
        },
        ['kebab'] = { -- salon 1530885883853672478
            webhook = 'https://discord.com/api/webhooks/1566888185550872669/s0pdiwB1AwM1imKAz6xYTP1wFqKbEAilkWvmctQ-VxyIAMeyPkocxgpFooMMXoMNcIA5',
            ping    = 'everyone',
        },
        ['burgershot'] = { -- salon 1524773783645323367
            webhook = 'https://discord.com/api/webhooks/1566888073827192943/liRyxPYIfPL2pJ1ZtXgblGLPTsKmkO4KYYPCzIPx_QNHLCDIal0beIBGdUM8AN20i2Th',
            ping    = 'everyone',
        },
        ['pizza'] = { -- salon 1532358130456068117
            webhook = 'https://discord.com/api/webhooks/1566887937277296865/hfNkOAQHKfumTxmfCpFpLUfeaHOvg4SyGtKq3UZIFzrdX3-AISyb2xTnMUZIm2N4Z-uU',
            ping    = 'everyone',
        },
        ['pompier'] = { -- BSPP, salon 1444451444802715780
            webhook = 'https://discord.com/api/webhooks/1566887785216876624/3epv5cYOt284IrT4OYeCXFG3GbvnYnJbsE0WGWtntBzM8_HqWoV_bUR7q1MqJzxQzjTy',
            ping    = 'everyone',
        },
        ['ambulance'] = { -- CHU, salon 1490913263096037576
            webhook = 'https://discord.com/api/webhooks/1566887610490814504/E8PcolhOEDiKXCYiCs5QK9JJ5ecjkPU2dbClvvrJQQT1QI1ZGkGkcegzducyvDgz3y08',
            ping    = 'everyone',
        },
        ['ltdsud'] = { -- LTD Sud, salon 1543680824443019395
            webhook = 'https://discord.com/api/webhooks/1566887417934520371/B1Tm4z1B9F4oVtMY-uS5BYhWHJ8JYj4Q_gpOU_kdk8NEP_Qp18x5XtmmDmZRBgbplnWt',
            ping    = 'everyone',
        },
        ['ltd'] = { -- LTD Centre, salon 1528102988038803637
            webhook = 'https://discord.com/api/webhooks/1566887267627303062/URzaTmNl5mA-k-pnYgWXUzAwYMrjBwy2XrAVqUGKHECObd3u7bQYL5ReeBGXawG1uYcV',
            ping    = 'everyone',
        },
        ['ltdnord'] = { -- salon 1475377576229994547
            webhook = 'https://discord.com/api/webhooks/1566887035619516517/WOneC1gnB6v_OKip3WorO9n0ywYq7F7vE7FEGb7BZIix7sNT5b5hDKWNNN54DjRWD0ha',
            ping    = 'everyone',
        },
        -- ['police'] = {
        --     webhook = 'https://discord.com/api/webhooks/...',
        --     ping    = 'here',
        -- },
    },
}

-- =====================================================================
--  Messages des appels sur le Discord de chaque métier (appel automatique,
--  ou appel depuis TAZE sans texte personnalisé). Un des messages est choisi
--  au hasard à chaque appel pour que ce ne soit jamais le même.
--  {job} = nom du métier. Mise en forme Discord : **gras**, emojis.
-- =====================================================================
local M = {}

M.ambulance = {
    { title = '🚑 Le CHU a besoin de toi !',
      text = "Les appels tombent et **personne n'est en blouse**… Des blessés attendent quelque part dans Paris.\nEnfile ta tenue, saute dans l'ambulance : ce soir, **c'est toi qui sauves des vies**. 🩺" },
    { title = '🩺 Code rouge au CHU',
      text = "Accidents, fusillades, malaises : Paris ne s'arrête jamais, mais **le service est vide**.\nViens prendre ta garde avec l'équipe, chaque intervention compte ! 💙" },
}
M.pompier = {
    { title = '🚒 La caserne est vide…',
      text = "Incendies, accidents, secours à personne : **Paris compte sur la BSPP** et il n'y a personne pour décaler.\nEnfile ton casque, la sirène n'attend que toi ! 🔥" },
    { title = '🔥 Le prochain appel peut tomber à tout moment',
      text = "Et ce soir, **aucun sapeur-pompier en service**.\nRejoins la caserne, prends le camion et vis des interventions que tu n'oublieras pas. 🚒" },
}
local ltd = {
    { title = '🛒 Le rideau du {job} est baissé…',
      text = "Les clients repartent **les mains vides** ! Viens ouvrir le magasin, remplir les rayons et encaisser.\nChaque vente, c'est **de l'argent pour toi et ton équipe**. 💶" },
    { title = '🏪 Les clients attendent au {job}',
      text = "Une boisson, un snack, un téléphone… **toute la ville passe par chez vous**.\nConnecte-toi et fais tourner la boutique ce soir ! 💪" },
}
M.ltd, M.ltdnord, M.ltdsud = ltd, ltd, ltd
M.pizza = {
    { title = '🍕 Les fours sont froids ce soir…',
      text = "**Personne en cuisine** et les commandes s'accumulent ! Viens enfourner, livrer et régaler Paris.\nUne soirée pizza avec l'équipe, ça ne se rate pas ! 🔥" },
    { title = '🛵 Les livraisons n\'attendent que toi',
      text = "Paris a faim et **la pizzeria est fermée**… Prends le scooter, sers les clients et fais monter la caisse ! 🍕" },
}
M.burgershot = {
    { title = '🍔 Rush au Burgershot… sans personne derrière le comptoir !',
      text = "Les clients font la queue et **la friteuse est éteinte**.\nEnfile ton tablier, lance la plancha et fais tourner le resto avec ton équipe ! 🍟" },
    { title = '🍟 Le drive est fermé…',
      text = "Et tout Paris a envie d'un burger ce soir ! **Viens rouvrir le Burgershot** et faire chauffer la caisse. 🍔" },
}
M.kebab = {
    { title = '🥙 La broche tourne… mais personne au comptoir !',
      text = "Les clients passent devant **une boutique vide**. Viens servir les meilleurs kebabs de Paris et faire tourner le restaurant ! 🔥" },
    { title = '🌯 Paris a faim ce soir',
      text = "Un grec-frites, une sauce blanche… **les commandes n'attendent que toi**. Connecte-toi et ouvre le kebab avec ton équipe ! 🥙" },
}
M.tabac = {
    { title = '🍂 Les champs de tabac t\'attendent',
      text = "Récolte, transformation, vente : **toute la chaîne est à l'arrêt** !\nViens faire tourner l'entreprise avec ton équipe et remplir les caisses. 💰" },
    { title = '🚜 Grosse récolte en vue au Tabac',
      text = "Les feuilles sont prêtes et **personne pour les ramasser**… Plus vous êtes, plus ça rapporte : viens bosser avec l'équipe ce soir ! 💪" },
}
M.fruitik = {
    { title = '🍓 Les vergers débordent chez Fruitik !',
      text = "Les fruits sont mûrs et **personne pour la récolte**… Viens cueillir, transformer et livrer avec ton équipe.\nÇa rapporte, et c'est encore mieux à plusieurs ! 🍊" },
    { title = '🧃 Les commandes s\'empilent chez Fruitik',
      text = "Les clients attendent leurs jus et **l'usine tourne au ralenti**. Connecte-toi et fais tourner la boîte ce soir ! 🍏" },
}
M.metaux = {
    { title = '⚙️ La fonderie tourne au ralenti…',
      text = "Les camions attendent, **les métaux s'entassent** ! Viens récolter, fondre et vendre avec ton équipe.\nLe chantier n'attend que toi ! 🏗️" },
    { title = '🏭 Gros arrivage chez Métaux',
      text = "Il y a du boulot pour tout le monde et **personne au poste**… Connecte-toi et viens faire grimper le chiffre de l'entreprise ! 💰" },
}
local vigne = {
    { title = '🍇 Les vendanges n\'attendent pas !',
      text = "Le raisin est prêt et **les cuves sont vides**… Viens récolter, presser et vendre ton vin avec ton équipe.\nSanté ! 🍷" },
    { title = '🍷 Le domaine a besoin de bras',
      text = "Les vignes sont pleines et **personne pour la récolte**. Connecte-toi et fais tourner le domaine ce soir ! 🍇" },
}
M.vigne, M.vigneron = vigne, vigne
local gruppe = {
    { title = '💼 Convois sans escorte…',
      text = "Les fourgons doivent rouler et **l'équipe est à court d'agents**.\nViens sécuriser les transports de fonds de Paris avec Gruppe 6 ! 🛡️" },
    { title = '🛡️ Gruppe 6 recrute ce soir… et c\'est toi qu\'on attend',
      text = "Sans agents, **l'argent ne circule plus** dans Paris. Enfile ton gilet, prends le fourgon et assure la mission ! 💰" },
}
M.gruppe, M.gruppe6 = gruppe, gruppe
local bahamas = {
    { title = '🍸 La soirée commence au Bahamas !',
      text = "La musique est prête, **le bar est vide**… Viens servir les cocktails, mettre l'ambiance et faire du Bahamas **l'endroit où il faut être ce soir**. 🎶" },
    { title = '🎉 Le Bahamas attend sa clientèle',
      text = "Les fêtards arrivent et **personne derrière le bar** ! Connecte-toi et lance la soirée avec ton équipe. 🍹" },
}
M.bahama, M.bahamas = bahamas, bahamas
M.taxi = {
    { title = '🚕 Les clients lèvent la main…',
      text = "Et **aucun taxi en service** dans Paris ! Prends ton volant, fais tourner le compteur et découvre la ville au fil des courses. 🌃" },
    { title = '🌃 Paris by night a besoin de chauffeurs',
      text = "Sorties de soirée, retours à la maison… **les courses n'attendent que toi**. Connecte-toi et prends le volant ! 🚖" },
}
M.pariscustom = {
    { title = '🔧 Les voitures attendent à l\'atelier !',
      text = "Peinture, kits, préparations : les clients veulent leur bolide et **l'atelier est vide**.\nViens customiser les plus belles caisses de Paris ! 🏎️" },
    { title = '🎨 Paris Custom ouvre ses portes ce soir ?',
      text = "Seulement si tu viens ! **Les commandes s'accumulent** et les clients attendent leurs modifs. Connecte-toi et fais briller les voitures ! ✨" },
}
local meca = {
    { title = '🛠️ Pannes en série dans Paris !',
      text = "Les dépanneuses doivent rouler et **l'atelier est fermé**… Viens réparer, remorquer et sauver la soirée des automobilistes ! 🚗" },
    { title = '🚧 Des véhicules en rade partout',
      text = "Les appels de dépannage tombent et **aucun mécano en service**. Prends ta caisse à outils et rejoins l'équipe ce soir ! 🔧" },
}
M.parismeca, M.cergymeca = meca, meca
M.cardealer = {
    { title = '🏎️ Les clients veulent leur nouvelle voiture !',
      text = "Le showroom AY Luxury est **fermé** et les acheteurs attendent… Viens conseiller, vendre et livrer les plus belles voitures de Paris ! 🔑" },
    { title = '🔑 Des ventes à faire ce soir chez AY Luxury',
      text = "Les clients passent au showroom et **personne pour les accueillir**. Connecte-toi et fais exploser le chiffre ! 💰" },
}

ConfigJobDiscord.Messages = M
