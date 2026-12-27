-----------------For support, scripts, and more----------------
--------------- https://discord.gg/wasabiscripts  -------------
---------------------------------------------------------------
Config = {}
------------------------------------------------------------------------------
-- Text UI's, notifications, frameworks, and other integrations can be made --
-- via dependency "wasabi_bridge" in the "customize" directory!             --
------------------------------------------------------------------------------

--------------- General Settings  -------------
Config.menuPosition = 'top-right'

-- These resources can trigger "wasabi_crutch:giveCrutch" and "wasabi_crutch:giveChair"
Config.AllowedResources = {
    'wasabi_ambulance',
    --'qb-core',
}


--------------- Injury Assignments  -------------
Config.jobRequirement = { -- Job requirement settings
    enabled = true,       -- Require someone to have job to give tools / if false anyone can use(maybe bad idea)
    jobs = {              -- Add or remove as many jobs as you would like
        'ambulance',      -- ParislifeRP : béquilles / fauteuil réservés au CHU (pompiers retirés)
    }
}

-- ParislifeRP : le CHU ne peut retirer béquilles / fauteuil que si le patient
-- se trouve dans une salle précise de l'hôpital.
-- Tant que coords vaut vector3(0.0, 0.0, 0.0), la restriction est désactivée.
Config.removalRoom = {
    enabled = true,
    label = 'salle A1',
    coords = vector3(-1874.910034, -332.017273, 54.695141), -- salle A1 (mx_ocean_room12_details)
    radius = 10.0,                    -- rayon de la salle en mètres vec3(-1874.910034, -332.017273, 54.695141)
    requireLying = true,             -- béquilles : le patient doit être allongé sur une table de la salle (PRLF_Core, module lits)
                                     -- fauteuil : être dans la salle suffit (impossible de s'allonger en fauteuil)
}

Config.maxAssignTime = { -- Max time someone can be assigned - set false if undesired(In minutes)
    crutch = 10,         -- Crutch / default: 10 minutes(set false if not desired a limit)
    wheelchair = 10      -- Wheelchair / default: 10 minutes(set false if not desired a limit)
}


-- ParislifeRP : avec des béquilles ou en fauteuil roulant, impossible de conduire (passager autorisé)
Config.blockDriving = true

Config.disableOnDeath = { -- On death settings
    crutch = false,       -- Set to false if you want them to have crutches for time even if they die.
    wheelchair = true,    -- Set to true if you want them to lose wheelchair if they die.
}

Config.usableCrutchItem = { -- Usable item settings
    enabled = true,         -- Enable usable crutch item
    maxAssignTime = 60,     -- Max time someone can be assigned crutches - set false if undesired(In minutes)
    item = 'crutch'         -- Item to be in your items table
}

Config.usableWheelchairItem = { -- Usable item settings
    enabled = true,             -- Enable usable wheelchair item
    maxAssignTime = 60,         -- Max time someone can be assigned wheelchair - set false if undesired(In minutes)
    item = 'wheelchair'         -- Item to be in your items table
}

Config.CustomCarKeyScript = false -- Set to true if using wasabi_carlock or qb-vehiclekeys (Customize in wasabi_bridge/customize/cl_customize.lua)
