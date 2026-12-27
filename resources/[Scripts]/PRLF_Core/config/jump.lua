-- =====================================================================
--  ANTI SAUT EN CHAÎNE (bunny hop) : au 2e saut trop rapproché, le joueur chute
-- =====================================================================
JumpConfig = {
    Window = 2500,        -- (ms) si le 2e saut arrive moins de X ms après le 1er -> chute
    RagdollTime = 2500,   -- (ms) durée de la chute au sol
    FallDelay = 250,      -- (ms) le joueur chute un court instant après avoir décollé
    Chance = 100,         -- (%) probabilité de chuter au 2e saut (100 = toujours)
    IgnoreJobs = {},      -- ex : { 'police' } pour exclure des métiers
}
