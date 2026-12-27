config = {}


config.service = false
config.annonceCooldown = 120 -- Cooldown en secondes entre chaque annonce (par job)

config.StockPos = {
    ["parismeca"] = vector3(-2227.330078, -402.927124, 19.663950),
    ["pariscustom"] = vector3(-319.770233, -112.471237, 39.009686),
    ["cergymeca"] = vector3(160.004898, 6660.823730, 35.676949),
}

config.stock = {
    ["parismeca"] = {
        { label = "Kit de Réparation", name = "kit_meca", price = 300, max = 200, inStock = 0 },
    },
    ["pariscustom"] = {
        { label = "Kit de Réparation", name = "kit_meca", price = 300, max = 200, inStock = 0 },
    },
    ["cergymeca"] = {
        { label = "Kit de Réparation", name = "kit_meca", price = 300, max = 200, inStock = 0 },
    },
}

config.vehicle = {

}


config.Bureau = {
    Materiel = {


        -- {society = "mosley", label = "Chalumeaux", name = "blowpipe", price = 1},
        -- {society = "mosley", label = "Kit réparation", name = "fixkit", price = 1},
        -- {society = "mosley", label = "Kit carosserie", name = "carokit", price = 1},
    },
}

config.Use_vGarageSoc = false
config.haveESXVehicleLock = false

config.AllMecano = {
    ["parismeca"] = {
        label = "Paris Meca",
        society = "parismeca",
        blip_type = 446,
        blip_color = 47,

        Garage = {
            PosPed = vector3(0, 0, 0),
            HedPed = 96.14454,
            PosSpawn = vector3(0, 0, 0),
            HedSpawn = 1.221579,
        },

        ActionBoss = vector3(0, 0, 0),
        Coffre = vector3(0, 0, 0.9),
        Bar = vector3(0, 0, 0),

        Notification = {
            Titre = "🔧 Paris Méca",
            Subject = "~b~Annonce",
            Char = "CHAR_PARISMECA",

            Billing = {
                facture = "Facture traité : ",
                SendBilling = "Vous avez envoyé une facture de : ~b~%s €",
            },

            Opened = {
                Titre = "🔧 Paris Meca",
                Subject = "~b~Annonce",
                Message = "Paris Meca est actuellement ouvert. ✅\n\n🙋‍♂️ Nos mécaniciens vous attendent ! 🔧",
                Char = "CHAR_PARISMECA",
            },

            Closed = {
                Titre = "🔧 Paris Meca",
                Subject = "~b~Annonce",
                Message =
                "Paris Meca est actuellement fermer. ❌\n\n🙋‍♂️ Notre équipe sera de retour dans quelques instants ! 🔧",
                Char = "CHAR_PARISMECA",
            },
        }
    },

    ["pariscustom"] = {
        label = "Paris Custom",
        society = "pariscustom",
        blip_type = 446,
        blip_color = 1,

        Garage = {
            PosPed = vector3(0, 0, 0),
            HedPed = 96.14454,
            PosSpawn = vector3(0, 0, 0),
            HedSpawn = 1.221579,
        },

        ActionBoss = vector3(0, 0, 0 - 0.9),
        Coffre = vector3(0, 0, 0 - 0.9),
        Bar = vector3(0, 0, 0),

        Notification = {
            Titre = "🛠️ Paris Custom",
            Subject = "~b~Annonce",
            Char = "CHAR_PARISCUSTOM",

            Opened = {
                Titre = "🛠️ Paris Custom",
                Subject = "~b~Annonce",
                Message = "Paris Custom est actuellement ouvert. ✅\n\n🙋‍♂️ Nos mécaniciens vous attendent ! 🔧",
                Char = "CHAR_PARISCUSTOM",
            },

            Closed = {
                Titre = "🛠️ Paris Custom",
                Subject = "~b~Annonce",
                Message =
                "Paris Custom est actuellement fermer. ❌\n\n🙋‍♂️ Nos mécaniciens seront de retour dans quelques instants ! 🔧",
                Char = "CHAR_PARISCUSTOM",
            },
        }
    },

    ["cergymeca"] = {
        label = "Cergy Meca",
        society = "cergymeca",
        blip_type = 446,
        blip_color = 1,

        Garage = {
            PosPed = vector3(0, 0, 0),
            HedPed = 96.14454,
            PosSpawn = vector3(0, 0, 0),
            HedSpawn = 1.221579,
        },

        ActionBoss = vector3(0, 0, 0 - 0.9),
        Coffre = vector3(0, 0, 0 - 0.9),
        Bar = vector3(0, 0, 0),

        Notification = {
            Titre = "🔧 Cergy Meca",
            Subject = "~b~Annonce",
            Char = "CHAR_CERGYMECA",

            Opened = {
                Titre = "🔧 Cergy Meca",
                Subject = "~b~Annonce",
                Message = "Cergy Meca est actuellement ouvert. ✅\n\n🙋♂️ Nos mécaniciens vous attendent ! 🔧",
                Char = "CHAR_CERGYMECA",
            },

            Closed = {
                Titre = "🔧 Cergy Meca",
                Subject = "~b~Annonce",
                Message =
                "Cergy Meca est actuellement fermer. ❌\n\n🙋♂️ Nos mécaniciens seront de retour dans quelques instants ! 🔧",
                Char = "CHAR_CERGYMECA",
            },
        }
    }
}

config.actionZone = {
    ["parismeca"] = vector3(-2206.968262, -396.306519, 13.662423),
    ["pariscustom"] = vector3(-329.848, -139.4026, 39.01468),    -- Change la zone ici ! vec3(58.525497,  6516.819824, 31.912861) vec3(-204.868149, -1294.993652, 31.296572) -329.848, -139.4026, 39.01468
    ["cergymeca"] = vector3(160.086426, 6647.318848, 31.894567), -- vec3(160.086426, 6647.318848, 31.894567)
}

------------------------------------------------------------------------------------------------
-- NE PAS TOUCHER
------------------------------------------------------------------------------------------------

config.offsets = { -- when adding add-on cars simply use their spawn name
    { model = 'FLATBED',     offset = { x = 0.0, y = -9.0, z = -1.25 } },
    { model = 'flatbedm2',   offset = { x = 0.0, y = -9.0, z = 0 } },
    { model = 'BENSON',      offset = { x = 0.0, y = 0.0, z = -1.25 } },
    { model = 'WASTLNDR',    offset = { x = 0.0, y = -7.2, z = -0.9 } },
    { model = 'MULE',        offset = { x = 0.0, y = -7.0, z = -1.75 } },
    { model = 'MULE2',       offset = { x = 0.0, y = -7.0, z = -1.75 } },
    { model = 'MULE3',       offset = { x = 0.0, y = -7.0, z = -1.75 } },
    { model = 'MULE4',       offset = { x = 0.0, y = -7.0, z = -1.75 } },
    { model = 'TRAILER',     offset = { x = 0.0, y = -9.0, z = -1.25 } },
    { model = 'ARMYTRAILER', offset = { x = 0.0, y = -9.5, z = -3.0 } },
}

RampHash = 'imp_prop_flatbed_ramp'

config.facture = {
    {
        label = "Nettoyage",
        price = 250,
    },
    {
        label = "Reparation",
        price = 400,
    },
    {
        label = "Kit de Réparation",
        price = 600,
    },
    {
        label = "Remorquage",
        price = 600,
    },
}
