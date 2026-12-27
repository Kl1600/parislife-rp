if not PRLF_Core.IsEnabled("event") then return end

-- Camion blindé : logique commune dans client_manager.lua (CreateLootEventHandler)
RegisterEventHandler("truck", CreateLootEventHandler({
    type         = "truck",
    zoneLabel    = "Camion — Zone de recherche",
    lootLabel    = "Camion — Butin",
    timerTitle   = "CAMION BLINDÉ",
    damagePrompt = "Tirez sur le camion pour l'endommager",
    guardsPrompt = "Éliminez les gardes avant de pouvoir piller le camion",
    endMessage   = "L'événement du camion est terminé.",
}))
