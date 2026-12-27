GAV = {    
    JobAllowed = {
        "police",
        "gn",
        "municipale",
        "douane",
    }, 
    MaxMinuteGardeAvue = 180,
    OfflineExpireHours = 48, -- ParislifeRP : GAV d'un joueur absent depuis plus de 48 h supprimée
    DefaultMinutes = 10,                       -- durée affichée à l'ouverture du menu
    Presets = { 10, 15, 20, 25, 30, 60 },      -- durées rapides (Code Pénal)
    MenuDistance = 1.5,                        -- distance pour ouvrir le menu (E)
    PromptDistance = 8.0,                      -- distance d'affichage de la bulle « E »
    TargetDistance = 10.0,                     -- distance max policier / cible

    -- nom affiché en haut du menu pour chaque poste
    StationLabels = {
        ["police"] = "Commissariat",
        ["gn"] = "Gendarmerie",
        ["municipale"] = "Police municipale",
        ["douane"] = "Douane",
    },
    GardeVuePosition = {  
        ["police"] = {
            position = vector3(467.3976, -1001.0662, 22.8469),
            GardeVue = { 
                {label = "Garde à vue 1", position = {x = 436.6717, y = -1000.0381, z = 22.8469}},
                {label = "Garde à vue 2", position = {x = 436.1972, y = -1004.0652, z = 22.8469}},
                {label = "Garde à vue 2", position = {x = 436.0685, y = -1008.1659, z = 22.8436}},
                {label = "Garde à vue 4", position = {x = 436.8132, y = -1011.6032, z = 22.8465}},
                {label = "Garde à vue 5", position = {x = 431.8326, y = -1015.8098, z = 22.8469}},
                {label = "Garde à vue 5 (2)", position = {x = 428.6303, y = -1015.7936, z = 22.8465}},
                {label = "Garde à vue 6", position = {x = 425.2165, y = -1016.0032, z = 22.8452}},
                {label = "Garde à vue 6 (2)", position = {x = 421.6350, y = -1015.7007, z = 22.8445}},
                {label = "Garde à vue 7", position = {x = 417.5890, y = -1011.5344, z = 22.8469}},
                {label = "Garde à vue 8", position = {x = 417.3832, y = -1007.6857, z = 22.8469}},
                {label = "Garde à vue A9", position = {x = 417.3245, y = -1003.5243, z = 22.8469}},
                {label = "Garde à vue 10", position = {x = 418.0272, y = -999.5970, z = 22.8469}},
            }
        },  
        ["gn"] = {
          position = vector3(-481.299957, 6030.292969, 34.371513),
          GardeVue = { 
              {label = "Cellule N°1", position = {x = -476.648315, y = 6034.819336, z = 34.371563}},
              {label = "Cellule N°2", position = {x = -473.251770, y = 6038.533691, z = 34.371567}},  
              {label = "Cellule N°3", position = {x = -469.206451, y = 6042.259766, z = 34.371567}}, 
              {label = "Cellule N°4", position = {x = -465.706543, y = 6045.975098, z = 34.371563}}, 
              {label = "Cellule N°5", position = {x = -457.975525, y = 6037.811523, z = 34.371563}},
              {label = "Cellule N°6", position = {x = -461.537384, y = 6034.208008, z = 34.371563}},  
              {label = "Cellule N°7", position = {x = -465.241333, y = 6030.556641, z = 34.371559}}, 
              {label = "Cellule N°8", position = {x = -469.012054, y = 6026.772461, z = 34.371559}}, 
              {label = "Cellule N°9", position = {x = -465.581482, y = 6046.104980, z = 37.918625}},  
              {label = "Cellule N°10", position = {x = -469.479736, y = 6042.516113, z = 37.918633}},   
              {label = "Cellule N°11", position = {x = -473.072235, y = 6038.592285, z = 37.918633}},
              {label = "Cellule N°12", position = {x = -476.850250, y = 6034.828613, z = 37.918594}}, 
              {label = "Cellule N°13", position = {x = -469.092621, y = 6026.657715, z = 37.918625}}, 
              {label = "Cellule N°14", position = {x = -465.279083, y = 6030.541992, z = 37.918633}},
              {label = "Cellule N°15", position = {x = -461.719727, y = 6034.063965, z = 37.918644}},
              {label = "Cellule N°16", position = {x = -457.935364, y = 6037.811523, z = 37.918591}},
          } 
        },
        ["municipale"] = {
          position = vec3(71.6083, -378.0392, 41.0033),
          GardeVue = { 
              {label = "Cellule N°1", position = {x = 41.3822, y = -368.8177, z = 41.0083}},
              {label = "Cellule N°2", position = {x = 41.3391, y = -372.1072, z = 41.0032}},     
              {label = "Cellule N°3", position = {x = 39.9038, y = -374.8368, z = 41.0000}},   
              {label = "Cellule N°4", position = {x = 39.0909, y = -377.8468, z = 40.9985}},  
              {label = "Cellule N°5", position = {x = 38.7181, y = -380.8563, z = 41.0029}},   
              {label = "Cellule N°6", position = {x = 37.7887, y = -384.1387, z = 40.9875}},  
              {label = "Cellule N°7", position = {x = 37.1404, y = -387.0225, z = 40.9826}},   
              {label = "Cellule N°8", position = {x = 47.2042, y = -377.0182, z = 40.9952}},      
              {label = "Cellule N°9", position = {x = 46.1879, y = -382.5457, z = 41.0019}},    
          },
        },
        ["douane"] = {
            position = vector3(1563.6909, 827.8982, 78.1276),
            GardeVue = { 
                {label = "Cellule N°1", position = {x = 1570.2612, y = 842.0398, z = 78.127}},
                {label = "Cellule N°2", position = {x = 1571.5839, y = 845.6203, z = 78.1276}},    
                {label = "Cellule N°3", position = {x = 1573.2391, y = 848.7379, z = 78.1277}},  
                {label = "Cellule N°4", position = {x = 1567.2413, y = 852.2200, z = 78.1275}}, 
                {label = "Cellule N°5", position = {x = 1565.6334, y = 849.3504, z = 78.1275}},
            }
        }
    },
    GardeFini = vector3(-344.2728, -876.8867, 31.07143),
}