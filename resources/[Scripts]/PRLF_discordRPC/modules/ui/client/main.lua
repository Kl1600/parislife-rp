Core.RegisterModule("ui", "client")

-- ParislifeRP : police PNJ / dispatch / niveau de recherche gérés par la ressource prlf_population

Citizen.CreateThread(function()
    AddTextEntry('PM_SCR_MAP', 'Carte de Paris')
    AddTextEntry('PM_SCR_GAM', 'Prendre l\'avion')
    AddTextEntry('PM_SCR_INF', 'Logs')
    AddTextEntry('PM_SCR_SET', 'Configuration')
    AddTextEntry('PM_SCR_STA', 'Statistiques')
    AddTextEntry('PM_SCR_GAL', 'Galerie')
    AddTextEntry('PM_SCR_RPL', 'Éditeur ∑')
    AddTextEntry('PM_PANE_CFX', '~b~Parislife')
    AddTextEntry('FE_THDR_GTAO', "~b~Parislife ~s~| [discord.gg/~b~parislife] ~s~| ~b~ID : ~w~".. GetPlayerServerId(PlayerId()) .."")
    AddTextEntry('PM_PANE_LEAVE', 'Quitter la ville')
    AddTextEntry('PM_PANE_QUIT', 'Fermer la ville')
end)

Citizen.CreateThread(function()
    ReplaceHudColour(116, 6)
end)
