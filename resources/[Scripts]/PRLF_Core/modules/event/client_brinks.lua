if not PRLF_Core.IsEnabled("event") then return end

-- Fourgon blindé : logique commune dans client_manager.lua (CreateLootEventHandler)
RegisterEventHandler("brinks", CreateLootEventHandler({
    type         = "brinks",
    zoneLabel    = "Fourgon blindé — Zone de recherche",
    lootLabel    = "Brinks - Butin",
    timerTitle   = "FOURGON BLINDÉ",
    damagePrompt = "Endommagez le véhicule pour ouvrir le coffre",
    guardsPrompt = "Éliminez les gardes avant de pouvoir piller le fourgon",
    endMessage   = "L'événement Brinks est terminé.",
}))
