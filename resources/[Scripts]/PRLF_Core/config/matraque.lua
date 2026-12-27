-- =====================================================================
--  MATRAQUE : un coup de matraque assomme sans faire de dégâts (effet taser)
-- =====================================================================
MatraqueConfig = {
    Weapons = { `WEAPON_NIGHTSTICK`, `WEAPON_STUNGUN`, `WEAPON_STUNGUN_MP` }, -- armes qui assomment
    StunTime = 20000,         -- (ms) temps au sol (20 s)
    ScreenEffect = true,      -- écran « taser » (flou + tremblement)
    EffectTime = 8000,        -- (ms) durée de l'effet visuel
    Cooldown = 1500,          -- (ms) après s'être relevé, avant de pouvoir être ré-assommé
    Debug = false,            -- true = messages [matraque] dans la console F8 (pour tester)
}
