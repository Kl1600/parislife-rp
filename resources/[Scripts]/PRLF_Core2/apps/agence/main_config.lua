local _ENV = PRLF2_Env('agence') -- PRLF_Core2 : environnement isolé (PRLF_Agence)
Cfg_Property = {
    Prefix = "vOrpijob",
    ActualityProperty = {},
    pInProperty = {},
    main_Menu = {
        totalCount = 0,
        menuIsOpen = false,
        viewMenuIsOpen = false,
        manageIndex = 1,
        trIndex = 1,
        trItemsIndex = 1,
        intIndex = 1,
        gIndex = 1,
        stockIndex = 1,
        pIndex = 1,
        pDressingIndex = 1,
        createdProperty = {
            pNumber = 1,
            gPlaces = 2,
            stockCapacity = 200,
            activeGarage = false,
        },
        markersPreview = {},
        pDressing = {},
        playersInProperty = {},
        capacityList = { 200, 250 },
        garagePlacesList = { 4 },
        propertyList = {
            {
                price = 1000,
                label = "Petite maison",
                interiorEntry = { pos = vector3(151.30, -1007.70, -98.99), heading = 357.0 },
                interiorExit = { pos = vector3(151.30, -1007.70, -98.99), colorsMarker = { r = 0, g = 255, b = 0 } },
                pStock = { pos = vector3(151.8233, -1001.056, -98.99998), colorsMarker = { r = 255, g = 0, b = 0 } },
                pDressing = { pos = vector3(151.3306, -1003.132, -98.99995), colorsMarker = { r = 255, g = 0, b = 0 } },
                viewMarkers = {
                    { pos = vector3(151.30, -1007.70, -98.99), colorsMarker = { r = 0, g = 255, b = 0 }, helpMessage = "~b~TYPE D'INTÉRACTION~s~\n- Point de sortie de la propriété" },
                }
            },
            {
                price = 2000,
                label = "Petite maison 2",
                interiorEntry = { pos = vector3(266.05, -1007.20, -101.00), heading = 16.52 },
                interiorExit = { pos = vector3(266.05, -1007.20, -101.00), colorsMarker = { r = 0, g = 255, b = 0 } },
                pStock = { pos = vector3(259.6676, -1003.984, -99.00859), colorsMarker = { r = 255, g = 0, b = 0 } },
                pDressing = { pos = vector3(261.3669, -1002.563, -99.00859), colorsMarker = { r = 255, g = 0, b = 0 } },
                viewMarkers = {
                    { pos = vector3(266.05, -1007.20, -101.00), colorsMarker = { r = 0, g = 255, b = 0 }, helpMessage = "~b~TYPE D'INTÉRACTION~s~\n- Point de sortie de la propriété" },
                }
            },
            {
                price = 4000,
                label = "Petite maison 3",
                interiorEntry = { pos = vector3(346.52, -1012.61, -99.19), heading = 0.7 },
                interiorExit = { pos = vector3(346.52, -1012.61, -99.19), colorsMarker = { r = 0, g = 255, b = 0 } },
                pStock = { pos = vector3(351.2698, -999.2122, -99.19618), colorsMarker = { r = 255, g = 0, b = 0 } },
                pCamera = { pos = vector3(344.861542, -995.050537, -99.199951), colorsMarker = { r = 255, g = 0, b = 0 } },
                pDressing = { pos = vector3(350.8228, -993.5939, -99.19618), colorsMarker = { r = 255, g = 0, b = 0 } },
                viewMarkers = {
                    { pos = vector3(346.52, -1012.61, -99.19), colorsMarker = { r = 0, g = 255, b = 0 }, helpMessage = "~b~TYPE D'INTÉRACTION~s~\n- Point de sortie de la propriété" },
                }
            },
            {
                price = 8000,
                label = "Maison luxe",
                interiorEntry = { pos = vector3(-18.53, -591.68, 90.11), heading = 347.98 },
                interiorExit = { pos = vector3(-18.53, -591.68, 90.11), colorsMarker = { r = 0, g = 255, b = 0 } },
                pStock = { pos = vector3(-26.63897, -587.4516, 90.1235), colorsMarker = { r = 255, g = 0, b = 0 } },
                pDressing = { pos = vector3(-28.4853, -591.0581, 90.1177), colorsMarker = { r = 255, g = 0, b = 0 } },
                viewMarkers = {
                    { pos = vector3(-18.53, -591.68, 90.11), colorsMarker = { r = 0, g = 255, b = 0 }, helpMessage = "~b~TYPE D'INTÉRACTION~s~\n- Point de sortie de la propriété" },
                }
            },
            {
                price = 15000,
                label = "Maison luxe 2",
                interiorEntry = { pos = vector3(-859.85, 691.153, 152.86), heading = 207.98 },
                interiorExit = { pos = vector3(-859.85, 691.153, 152.86), colorsMarker = { r = 0, g = 255, b = 0 } },
                pStock = { pos = vector3(-858.2318, 697.5743, 145.253), colorsMarker = { r = 255, g = 0, b = 0 } },
                pDressing = { pos = vector3(-857.3516, 701.2546, 145.253), colorsMarker = { r = 255, g = 0, b = 0 } },
                viewMarkers = {
                    { pos = vector3(-859.85, 691.153, 152.86), colorsMarker = { r = 0, g = 255, b = 0 }, helpMessage = "~b~TYPE D'INTÉRACTION~s~\n- Point de sortie de la propriété" },
                }
            },
            {
                price = 10000, -- ParislifeRP : prix provisoire (en attente du fichier économie), sans prix la création échouait
                label = "Entrepot (Grand)",
                interiorEntry = { pos = vector3(1026.5056, -3099.8320, -38.99), heading = 101.65 },
                interiorExit = { pos = vector3(1026.5056, -3099.8320, -38.99), colorsMarker = { r = 0, g = 255, b = 0 } },
                pStock = { pos = vector3(994.18, -3100.30, -38.99), colorsMarker = { r = 255, g = 0, b = 0 } },
                pDressing = { pos = vector3(992.85, -3095.80, -38.99), colorsMarker = { r = 255, g = 0, b = 0 } },
                viewMarkers = {
                    { pos = vector3(1026.5056, -3099.8320, -38.99), colorsMarker = { r = 0, g = 255, b = 0 }, helpMessage = "~b~TYPE D'INTÉRACTION~s~\n- Point de sortie de la propriété" },
                }
            },
            {
                price = 5000,
                label = "Entrepot (Petit)",
                interiorEntry = { pos = vector3(1088.1834, -3099.3547, -38.9999), heading = 101.65 },
                interiorExit = { pos = vector3(1088.1834, -3099.3547, -38.9999), colorsMarker = { r = 0, g = 255, b = 0 } },
                pStock = { pos = vector3(1088.44, -3101.53, -38.99), colorsMarker = { r = 255, g = 0, b = 0 } },
                pDressing = { pos = vector3(1088.44, -3101.53, -38.99), colorsMarker = { r = 255, g = 0, b = 0 } },
                viewMarkers = {
                    { pos = vector3(1088.1834, -3099.3547, -38.9999), colorsMarker = { r = 0, g = 255, b = 0 }, helpMessage = "~b~TYPE D'INTÉRACTION~s~\n- Point de sortie de la propriété" },
                }
            },
        }
    },
    garageInteriorsInfos = {
        [2] = {
            tpPos = vector3(178.69, -1006.31, -99.0),
            tpExit = vector3(178.69, -1006.31, -99.0),
            vehiculeSpawner = {
                { pos = vector3(175.22, -1003.46, -99.0), heading = 183.32 },
                { pos = vector3(171.07, -1003.78, -99.),  heading = 180.28 }
            },
        },
        [4] = {
            tpPos = vector3(206.88, -1018.4, -99.0),
            tpExit = vector3(206.88, -1018.4, -99.0),
            vehiculeSpawner = {
                { pos = vector3(194.50, -1016.14, -99.0), heading = 180.13 },
                { pos = vector3(194.57, -1022.32, -99.0), heading = 180.13 },
                { pos = vector3(202.21, -1020.14, -99.0), heading = 90.13 },
                { pos = vector3(202.21, -1023.32, -99.0), heading = 90.13 }
            }
        },
        [6] = {
            tpPos = vector3(206.79, -999.08, -99.0),
            tpExit = vector3(206.79, -999.08, -99.0),
            vehiculeSpawner = {
                { pos = vector3(203.82, -1004.63, -99.0), heading = 88.05 },
                { pos = vector3(194.16, -1004.63, -99.0), heading = 266.42 },
                { pos = vector3(193.83, -1000.63, -99.0), heading = 266.42 },
                { pos = vector3(202.62, -1000.63, -99.0), heading = 88.05 },
                { pos = vector3(193.83, -997.01, -99.0),  heading = 266.42 },
                { pos = vector3(202.62, -997.01, -99.0),  heading = 88.05 },
            },
        },
        [10] = {
            tpPos = vector3(240.71, -1004.96, -99.0),
            tpExit = vector3(240.71, -1004.96, -99.0),
            vehiculeSpawner = {
                { pos = vector3(233.47, -982.57, -99.0),  heading = 90.1 },
                { pos = vector3(233.47, -987.57, -99.0),  heading = 90.1 },
                { pos = vector3(233.47, -992.57, -99.0),  heading = 90.1 },
                { pos = vector3(233.47, -997.57, -99.0),  heading = 90.1 },
                { pos = vector3(233.47, -1002.57, -99.0), heading = 90.1 },
                { pos = vector3(223.55, -982.57, -99.0),  heading = 266.36 },
                { pos = vector3(223.55, -987.57, -99.0),  heading = 266.36 },
                { pos = vector3(223.55, -992.57, -99.0),  heading = 266.36 },
                { pos = vector3(223.55, -997.57, -99.0),  heading = 266.36 },
                { pos = vector3(223.55, -1002.57, -99.0), heading = 266.36 },
            },
        },
        [19] = {
            tpPos = vector3(-91.56, -821.11, 221.0),
            tpExit = vector3(-91.56, -821.11, 221.0),
            vehiculeSpawner = {
                { pos = vector3(-68.224518, -825.543274, 221.406281), heading = 108.41 },
                { pos = vector3(-71.026946, -821.806641, 221.508163), heading = 139.52 },
                { pos = vector3(-75.358902, -819.733276, 221.497177), heading = 169.68 },
                { pos = vector3(-80.601181, -818.75647, 221.913025),  heading = 175.71 },
                { pos = vector3(-70.150597, -835.635193, 221.914963), heading = 46.0 },
                { pos = vector3(-67.643822, -830.637146, 221.343704), heading = 81.77 },
                { pos = vector3(-68.225082, -825.542664, 226.891388), heading = 111.73 },
                { pos = vector3(-71.024559, -821.80481, 227.046005),  heading = 140.98 },
                { pos = vector3(-75.358917, -819.732361, 226.853409), heading = 160.14 },
                { pos = vector3(-80.600929, -818.756042, 226.842514), heading = 160.14 },
                { pos = vector3(-85.163536, -817.908081, 227.258423), heading = 188.21 },
                { pos = vector3(-70.151001, -835.635498, 226.890625), heading = 43.37 },
                { pos = vector3(-67.639793, -830.638672, 227.045715), heading = 81.21 },
                { pos = vector3(-70.12, -835.57, 232.199112),         heading = 51.41 },
                { pos = vector3(-67.15, -830.66, 232.39183),          heading = 72.89 },
                { pos = vector3(-68.71, -824.33, 232.237),            heading = 118.8 },
                { pos = vector3(-74.15, -820.24, 232.258423),         heading = 159.37 },
                { pos = vector3(-80.83, -819.46, 232.034805),         heading = 199.22 },
                { pos = vector3(-85.18, -820.65, 232.604095),         heading = 217.44 },
            },
        },
    },
}

PRLF2_Done('agence') -- PRLF_Core2 : fichier chargé jusqu'au bout
