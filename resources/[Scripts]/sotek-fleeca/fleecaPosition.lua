Fleeca = {}



Fleeca.Main = {
    {
        name = "place of the cubes",
        doorProps = GetHashKey("v_ilev_gb_vauldr"),
        HackStarted = false,
        anim = {
            firstDoor = {
                vector3(147.26536560059, -1046.2558886719, 29.57057522583), ---Insertion de la cle
                vector3(147.26536560059, -1046.2558886719, 29.77057522583), ---Ordinateur
                vector3(147.26536560059, -1046.2558886719, 29.57057522583)  ---Recup de la clé
            },
            secondDoor = {
                vector3(148.49018554688, -1046.6288720703, 29.57057522583), ---Insertion de la cle
                vector3(148.49018554688, -1046.6288720703, 29.77057522583), ---Insertion de la cle
                vector3(148.49018554688, -1046.6288720703, 29.57057522583), ---Insertion de la cle
            },
            heading = 249.8461914065                                        --just for the first door because the heading of the second is managed automatically
        },
        cam = {
            firstDoor = {
                {
                    pos = vector3(147.18467712402, -1045.0372314453, 29.758567810059),
                    lookAt = vector3(146.69505310059, -1046.2652587891, 29.642761230469),
                    fov = 50.0
                }, ---First Anim
                {
                    pos = vector3(147.18467712402, -1045.0875244141, 28.965033721924),
                    lookAt = vector3(146.92584228516, -1046.2879638672, 28.965033721924),
                    fov = 50.0
                }, ---second Anim
                {
                    pos = vector3(147.18467712402, -1045.0372314453, 29.758567810059),
                    lookAt = vector3(146.69505310059, -1046.2652587891, 29.642761230469),
                    fov = 50.0
                }, ---thirst Anim
            },
            secondDoor = {
                {
                    pos = vector3(149.4574432373, -1046.6770019531, 29.842115402222),
                    lookAt = vector3(148.62425231934, -1046.5686035156, 29.610569000244),
                    fov = 50.0
                }, ---First Anim
                {
                    pos = vector3(149.4574432373, -1046.6770019531, 28.842115402222),
                    lookAt = vector3(148.49206542969, -1046.5007324219, 28.708656311035),
                    fov = 50.0
                }, ---second Anim
                {
                    pos = vector3(149.4574432373, -1046.6770019531, 29.842115402222),
                    lookAt = vector3(148.62425231934, -1046.5686035156, 29.610569000244),
                    fov = 50.0
                }, ---thirst Anim
            },
            trolley = {
                {
                    pos = vector3(148.23928833008, -1047.1193847656, 29.765605926514),
                    lookAt = vector3(147.59962463379, -1047.9284667969, 29.368001937866),
                    fov = 50.0
                }, ---First trolley
                {
                    pos = vector3(147.1163482666, -1050.0354003906, 29.61043548584),
                    lookAt = vector3(148.08172607422, -1050.4571533203, 29.368001937866),
                    fov = 50.0
                }, ---second trolley
                {
                    pos = vector3(151.57299804688, -1046.3245849609, 29.697360992432),
                    lookAt = vector3(150.23, -1045.40, 29.35),
                    fov = 50.0
                }, ---thirst trolley
            }
        },
        trolley = {
            {
                pos = vector4(147.59962463379, -1047.9284667969, 28.368001937866, -108),
                money = vector3(147.59962463379, -1047.9284667969, 28.368001937866),
                loot = false
            },
            {
                pos = vector4(148.08172607422, -1050.4571533203, 28.368001937866, -15),
                money = vector3(148.08172607422, -1050.4571533203, 29.368001937866),
                loot = false
            },
            { pos = vector4(150.23, -1045.40, 28.35, 160.0), money = vector3(150.23, -1045.40, 28.35), loot = false },
        },
        electrical = {
            pos = vector3(138.36145019531, -1027.6472167969, 29.353296279907),
            done = false,
            started = false
        },
        done = false,
        ipFinished = false,
        HackSuccess = false
    },
    ---SECOND FLEECA
    {
        name = "Alta Fleeca",
        doorProps = GetHashKey("v_ilev_gb_vauldr"),
        HackStarted = false,
        anim = {
            firstDoor = {
                vector3(311.60857788086, -284.62084716797, 54.363806365967), ---Insertion de la cle
                vector3(311.60857788086, -284.62084716797, 54.584806365967), ---Ordinateur
                vector3(311.60857788086, -284.62084716797, 54.363806365967)  ---Recup de la clé
            },
            secondDoor = {
                vector3(312.78587158203, -285.0248449707, 54.363806365967), ---Insertion de la cle
                vector3(312.78587158203, -285.0248449707, 54.584806365967), ---Insertion de la cle
                vector3(312.78587158203, -285.0248449707, 54.363806365967), ---Insertion de la cle
            },
            heading = 249.86596679688
        },
        cam = {
            firstDoor = {
                {
                    pos = vector3(311.7668762207, -283.32943725586, 54.430992126465),
                    lookAt = vector3(310.89956665039, -285.30108642578, 54.486488342285),
                    fov = 40.0
                }, ---First Anim
                {
                    pos = vector3(311.7668762207, -283.32943725586, 53.573505401611),
                    lookAt = vector3(311.17907714844, -284.97842407227, 53.398147583008),
                    fov = 40.0
                }, ---second Anim
                {
                    pos = vector3(311.7668762207, -283.32943725586, 54.430992126465),
                    lookAt = vector3(310.89956665039, -285.30108642578, 54.486488342285),
                    fov = 40.0
                }, ---thirst Anim
            },
            secondDoor = {
                {
                    pos = vector3(313.92199707031, -285.10540771484, 54.407836914063),
                    lookAt = vector3(311.55157470703, -284.11151123047, 54.274326324463),
                    fov = 50.0
                }, ---First Anim
                {
                    pos = vector3(313.99765014648, -285.115234375, 53.727119445801),
                    lookAt = vector3(311.50537109375, -284.15368652344, 53.619331359863),
                    fov = 50.0
                }, ---second Anim
                {
                    pos = vector3(313.92199707031, -285.10540771484, 54.407836914063),
                    lookAt = vector3(311.55157470703, -284.11151123047, 54.274326324463),
                    fov = 50.0
                }, ---thirst Anim
            },
            trolley = {
                {
                    pos = vector3(314.47741699219, -285.84747314453, 54.487758636475),
                    lookAt = vector3(316.03744506836, -284.16180419922, 54.131824493408),
                    fov = 50.0
                }, ---First trolley
                {
                    pos = vector3(311.99783325195, -285.99603271484, 54.464561462402),
                    lookAt = vector3(310.2041015625, -288.16708374023, 54.108692169189),
                    fov = 50.0
                }, ---second trolley
                {
                    pos = vector3(311.60723876953, -288.26327514648, 54.434535980225),
                    lookAt = vector3(1314.0524597168, -290.25930786133, 54.050559997559),
                    fov = 50.0
                }, ---thirst trolley
            }
        },
        trolley = {
            {
                pos = vector4(315.46725463867, -284.87725830078, 53.143009185791, 247.5080871582 - 180),
                money = vector3(315.46725463867, -284.87725830078, 53.143009185791),
                loot = false
            },
            {
                pos = vector4(311.32971191406, -286.94372558594, 53.143047332764, 71.038619995117 + 180),
                money = vector3(311.32971191406, -286.94372558594, 53.143047332764),
                loot = false
            },
            {
                pos = vector4(312.62054443359, -289.11196899414, 53.143051147461, 159.74504089355 + 180),
                money = vector3(312.62054443359, -289.11196899414, 53.143051147461),
                loot = false
            },
        },
        electrical = {
            pos = vector3(310.22161865234, -239.42834472656, 54.12361907959),
            done = false,
            started = false
        },
        done = false,
        ipFinished = false,
        HackSuccess = false
    },
    --third
    {
        { hash = -63539571, pos = vector4(-2958.5385742188, 482.27056884766, 15.83594417572, 357.54205322266) },
        name = "Great Ocean Highway, Banham Canyon, Los Santos County.",
        doorProps = GetHashKey("hei_prop_heist_sec_door"),
        HackStarted = false,
        anim = {
            firstDoor = {
                vector3(-2956.507890625, 482.13563720703, 15.897081565857), ---Insertion de la cle
                vector3(-2956.507890625, 482.13563720703, 16.10081565857),  ---Ordinateur
                vector3(-2956.507890625, 482.13563720703, 15.897081565857)  ---Recup de la clé
            },
            secondDoor = {
                vector3(-2956.4856835938, 483.37133789063, 15.897081565857), ---Insertion de la cle
                vector3(-2956.4856835938, 483.37133789063, 16.10081565857),  ---Ordinateur
                vector3(-2956.4856835938, 483.37133789063, 15.897081565857), ---Insertion de la cle
            },
            heading = 357.54205322266
        },
        cam = {
            firstDoor = {
                {
                    pos = vector3(-2957.8083496094, 481.91912841797, 15.994967460632),
                    lookAt = vector3(-2956.28125, 481.84823608398, 15.924174308777),
                    fov = 40.0
                }, ---First Anim
                {
                    pos = vector3(-2957.8083496094, 481.91912841797, 15.116698265076),
                    lookAt = vector3(-2956.4733886719, 481.8759765625, 14.917367935181),
                    fov = 40.0
                }, ---second Anim
                {
                    pos = vector3(-2957.8083496094, 481.91912841797, 15.994967460632),
                    lookAt = vector3(-2956.28125, 481.84823608398, 15.924174308777),
                    fov = 40.0
                }, ---thirst Anim
            },
            secondDoor = {
                {
                    pos = vector3(-2956.8835449219, 484.77841186523, 16.182685852051),
                    lookAt = vector3(-2956.7590332031, 480.99835205078, 15.983954429626),
                    fov = 50.0
                }, ---First Anim
                {
                    pos = vector3(-2956.8835449219, 484.77841186523, 15.104135513306),
                    lookAt = vector3(-2956.8254394531, 482.23892211914, 14.878699302673),
                    fov = 50.0
                }, ---second Anim
                {
                    pos = vector3(-2956.8835449219, 484.77841186523, 16.182685852051),
                    lookAt = vector3(311.55157470703, -284.11151123047, 54.274326324463),
                    fov = 50.0
                }, ---thirst Anim
            },
            trolley = {
                {
                    pos = vector3(-2956.1201171875, 484.88269042969, 15.927244186401),
                    lookAt = vector3(-2958.2570800781, 486.44692993164, 15.594212532043),
                    fov = 50.0
                }, ---First trolley
                {
                    pos = vector3(-2955.9196777344, 483.20294189453, 15.930806159973),
                    lookAt = vector3(-2950.4909667969, 481.03256225586, 15.49372959137),
                    fov = 50.0
                }, ---second trolley
                {
                    pos = vector3(-2953.0375976563, 483.13027954102, 16.000566482544),
                    lookAt = vector3(-2951.4787597656, 487.73522949219, 15.498522758484),
                    fov = 50.0
                }, ---thirst trolley
            }
        },
        trolley = {
            {
                pos = vector4(-2957.2807617188, 485.88397216797, 14.675331115723, 354.28509521484 - 180),
                money = vector3(-2957.2807617188, 485.88397216797, 14.675331115723),
                loot = false
            },
            {
                pos = vector4(-2954.716796875, 482.68374633789, 14.675291061401, 171.45483398438 + 180),
                money = vector3(-2954.716796875, 482.68374633789, 14.675291061401),
                loot = false
            },
            {
                pos = vector4(-2952.5546875, 484.611328125, 14.675385475159, 267.15576171875 + 180),
                money = vector3(-2952.5546875, 484.611328125, 14.675385475159),
                loot = false
            },
        },
        electrical = {
            pos = vector3(-2970.5817871094, 518.78680419922, 15.873302459717),
            done = false,
            started = false
        },
        done = false,
        ipFinished = false,
        HackSuccess = false
    },

    ---FOur
    {
        name = "Boulevard Del Perro, Rockford Hills.",
        doorProps = GetHashKey("v_ilev_gb_vauldr"),
        HackStarted = false,
        anim = {
            firstDoor = {
                vector3(-1210.4036132813, -336.40237548828, 37.98108215332), ---Insertion de la cle
                vector3(-1210.4036132813, -336.40237548828, 38.18108215332), ---Ordinateur
                vector3(-1210.4036132813, -336.40237548828, 37.98108215332)  ---Recup de la clé
            },
            secondDoor = {
                vector3(-1209.2696533203, -335.79701538086, 37.98108215332), ---Insertion de la cle
                vector3(-1209.2696533203, -335.79701538086, 38.18108215332), ---Ordinateur
                vector3(-1209.2696533203, -335.79701538086, 37.98108215332), ---Insertion de la cle
            },
            heading = 296.86373901367
        },
        cam = {
            firstDoor = {
                {
                    pos = vector3(-1211.2514648438, -335.38821411133, 38.049816131592),
                    lookAt = vector3(-1210.3344726563, -337.04431152344, 37.993179321289),
                    fov = 40.0
                }, ---First Anim
                {
                    pos = vector3(-1211.2514648438, -335.38821411133, 37.20866394043),
                    lookAt = vector3(-1210.3474121094, -336.80578613281, 37.114459991455),
                    fov = 40.0
                }, ---second Anim
                {
                    pos = vector3(-1211.2514648438, -335.38821411133, 38.049816131592),
                    lookAt = vector3(-1210.3344726563, -337.04431152344, 37.993179321289),
                    fov = 40.0
                }, ---thirst Anim
            },
            secondDoor = {
                {
                    pos = vector3(-1208.2552490234, -334.97082519531, 38.03218460083),
                    lookAt = vector3(-1210.7041015625, -336.02648925781, 37.939373016357),
                    fov = 50.0
                }, ---First Anim
                {
                    pos = vector3(-1208.2552490234, -334.97082519531, 37.306495666504),
                    lookAt = vector3(-1210.904296875, -336.26641845703, 37.065956115723),
                    fov = 50.0
                }, ---second Anim
                {
                    pos = vector3(-1208.2552490234, -334.97082519531, 37.359764099121),
                    lookAt = vector3(-1210.7041015625, -336.02648925781, 37.939373016357),
                    fov = 50.0
                }, ---thirst Anim
            },
            trolley = {
                {
                    pos = vector3(-1207.6413574219, -335.27612304688, 38.068447113037),
                    lookAt = vector3(-1207.6053466797, -332.93228149414, 37.573040008545),
                    fov = 50.0
                }, ---First trolley
                {
                    pos = vector3(-1209.2106933594, -336.35330200195, 38.008140563965),
                    lookAt = vector3(-1208.7689208984, -339.48922729492, 37.583896636963),
                    fov = 50.0
                }, ---second trolley
                {
                    pos = vector3(-1207.8883056641, -339.16156005859, 38.020389556885),
                    lookAt = vector3(-1204.6756591797, -338.23852539063, 37.601497650146),
                    fov = 50.0
                }, ---thirst trolley
            }
        },
        trolley = {
            {
                pos = vector4(-1207.6466064453, -333.92483520508, 36.759262084961, 297.63800048828 - 180),
                money = vector3(-1207.6466064453, -333.92483520508, 36.759262084961),
                loot = false
            },
            {
                pos = vector4(-1209.0443115234, -337.71197509766, 36.759273529053, 114.51328277588 + 180),
                money = vector3(-1209.0443115234, -337.71197509766, 36.759273529053),
                loot = false
            },
            {
                pos = vector4(-1206.6857910156, -338.8786315918, 36.759311676025, 209.30085754395 - 180),
                money = vector3(-1206.6857910156, -338.8786315918, 36.759311676025),
                loot = false
            },
        },
        electrical = {
            pos = vector3(-1231.32421875, -327.41372680664, 37.399700164795),
            done = false,
            started = false
        },
        done = false,
        ipFinished = false,
        HackSuccess = false
    },
    ---fifth
    {
        name = "Hawick Avenue, Burton.",
        doorProps = GetHashKey("v_ilev_gb_vauldr"),
        HackStarted = false,
        anim = {
            firstDoor = {
                vector3(-353.45500976563, -55.474974365234, 49.239627868652), ---Insertion de la cle
                vector3(-353.45500976563, -55.474974365234, 49.439627868652), ---Ordinateur
                vector3(-353.45500976563, -55.474974365234, 49.239627868652)  ---Recup de la clé
            },
            secondDoor = {
                vector3(-352.25971679688, -55.862599029541, 49.239627868652), ---Insertion de la cle
                vector3(-352.25971679688, -55.862599029541, 49.439627868652), ---Ordinateur
                vector3(-352.25971679688, -55.862599029541, 49.239627868652), ---Insertion de la cle
            },
            heading = 250.85983276367
        },
        cam = {
            firstDoor = {
                {
                    pos = vector3(-353.25234985352, -53.979164123535, 49.300285339355),
                    lookAt = vector3(-353.95626831055, -55.695987701416, 49.153961181641),
                    fov = 40.0
                }, ---First Anim
                {
                    pos = vector3(-353.31958007813, -54.1389503479, 48.396148681641),
                    lookAt = vector3(-353.83358764648, -55.925369262695, 48.289611816406),
                    fov = 40.0
                }, ---second Anim
                {
                    pos = vector3(-353.25234985352, -53.979164123535, 49.300285339355),
                    lookAt = vector3(-353.95626831055, -55.695987701416, 49.153961181641),
                    fov = 40.0
                }, ---thirst Anim
            },
            secondDoor = {
                {
                    pos = vector3(-350.84774780273, -56.1015625, 49.296669006348),
                    lookAt = vector3(-353.43023681641, -55.044624328613, 49.114845275879),
                    fov = 50.0
                }, ---First Anim
                {
                    pos = vector3(-350.84774780273, -56.1015625, 48.45792388916),
                    lookAt = vector3(-353.49215698242, -55.166034698486, 48.316013336182),
                    fov = 50.0
                }, ---second Anim
                {
                    pos = vector3(-350.84774780273, -56.1015625, 49.296669006348),
                    lookAt = vector3(-353.43023681641, -55.044624328613, 49.114845275879),
                    fov = 50.0
                }, ---thirst Anim
            },
            trolley = {
                {
                    pos = vector3(-350.8381652832, -56.636859893799, 49.301578521729),
                    lookAt = vector3(-349.20059204102, -54.97057723999, 48.843948364258),
                    fov = 50.0
                }, ---First trolley
                {
                    pos = vector3(-352.44436645508, -56.334224700928, 49.414573669434),
                    lookAt = vector3(-354.06475830078, -57.695209503174, 48.827716827393),
                    fov = 50.0
                }, ---second trolley
                {
                    pos = vector3(-353.5403137207, -59.074855804443, 49.341255187988),
                    lookAt = vector3(-352.44296264648, -60.012634277344, 48.93773651123),
                    fov = 50.0
                }, ---thirst trolley
            }
        },
        trolley = {
            {
                pos = vector4(-349.88473510742, -55.618858337402, 48.014797210693, 249.39086914063 - 180),
                money = vector3(-349.88473510742, -55.618858337402, 48.014797210693),
                loot = false
            },
            {
                pos = vector4(-353.55285644531, -57.227642059326, 48.01481628418, 70.998878479004 + 180),
                money = vector3(-353.55285644531, -57.227642059326, 48.01481628418),
                loot = false
            },
            {
                pos = vector4(-352.53921508789, -59.87992477417, 48.014865875244, 164.1492767334 + 180),
                money = vector3(-352.53921508789, -59.87992477417, 48.014865875244),
                loot = false
            },
        },
        electrical = {
            pos = vector3(-356.40469360352, -50.011859893799, 54.423168182373),
            done = false,
            started = false
        },
        done = false,
        ipFinished = false,
        HackSuccess = false
    },
    ---Six
    {
        name = "Route 68, Harmony, Blaine County.",
        doorProps = GetHashKey("v_ilev_gb_vauldr"),
        HackStarted = false,
        anim = {
            firstDoor = {
                vector3(1175.6014892578, 2712.9074707031, 38.289722442627), ---Insertion de la cle
                vector3(1175.6014892578, 2712.9074707031, 38.489722442627), ---Ordinateur
                vector3(1175.6014892578, 2712.9074707031, 38.289722442627)  ---Recup de la clé
            },
            secondDoor = {
                vector3(1174.3533935547, 2712.8331054688, 38.289722442627), ---Insertion de la cle
                vector3(1174.3533935547, 2712.8331054688, 38.489722442627), ---Ordinateur
                vector3(1174.3533935547, 2712.8331054688, 38.289722442627), ---Insertion de la cle
            },
            heading = 90.0
        },
        cam = {
            firstDoor = {
                {
                    pos = vector3(1175.9111328125, 2711.4377441406, 38.411750793457),
                    lookAt = vector3(1175.8659667969, 2713.138671875, 38.240859985352),
                    fov = 40.0
                }, ---First Anim
                {
                    pos = vector3(1175.8715820313, 2711.5185546875, 37.547180175781),
                    lookAt = vector3(1175.7307128906, 2713.1271972656, 37.27071762085),
                    fov = 40.0
                }, ---second Anim
                {
                    pos = vector3(1175.9111328125, 2711.4377441406, 38.411750793457),
                    lookAt = vector3(1175.8659667969, 2713.138671875, 38.240859985352),
                    fov = 40.0
                }, ---thirst Anim
            },
            secondDoor = {
                {
                    pos = vector3(1172.9774169922, 2712.5966796875, 38.284049987793),
                    lookAt = vector3(1175.1136474609, 2712.5961914063, 38.210861206055),
                    fov = 50.0
                }, ---First Anim
                {
                    pos = vector3(1173.2952880859, 2712.5974121094, 37.485725402832),
                    lookAt = vector3(1175.2028808594, 2712.6608886719, 37.37523651123),
                    fov = 50.0
                }, ---second Anim
                {
                    pos = vector3(1172.9774169922, 2712.5966796875, 38.284049987793),
                    lookAt = vector3(1175.1136474609, 2712.5961914063, 38.210861206055),
                    fov = 50.0
                }, ---thirst Anim
            },
            trolley = {
                {
                    pos = vector3(1172.5391845703, 2713.0407714844, 38.43962097168),
                    lookAt = vector3(1171.5985107422, 2711.5847167969, 37.917350769043),
                    fov = 50.0
                }, ---First trolley
                {
                    pos = vector3(1174.4045410156, 2713.3955078125, 38.351921081543),
                    lookAt = vector3(1175.4776611328, 2716.376953125, 37.755458831787),
                    fov = 50.0
                }, ---second trolley
                {
                    pos = vector3(1174.7373046875, 2716.1906738281, 38.396781921387),
                    lookAt = vector3(1172.0251464844, 2717.0854492188, 37.814353942871),
                    fov = 50.0
                }, ---thirst trolley
            }
        },
        trolley = {
            {
                pos = vector4(1171.93359375, 2711.9912109375, 37.066257476807, 92.0615234375 + 180),
                money = vector3(1171.93359375, 2711.9912109375, 37.066257476807),
                loot = false
            },
            {
                pos = vector4(1174.9420166016, 2714.7209472656, 37.066265106201, 269.9416809082 - 180),
                money = vector3(1174.9420166016, 2714.7209472656, 37.066265106201),
                loot = false
            },
            {
                pos = vector4(1173.2003173828, 2716.7387207031, 37.066318511963, 357.67288208008 - 180),
                money = vector3(1173.2003173828, 2716.4387207031, 37.066318511963),
                loot = false
            },
            1172.287109375, 2716.7514648438, 38.066329956055
        },
        electrical = {
            pos = vector3(1157.5074462891, 2708.9313964844, 37.975994110107),
            done = false,
            started = false
        },
        done = false,
        ipFinished = false,
        HackSuccess = false
    },
}

local test
local test2
local tes3
RegisterCommand("trolley", function()
    test = CreateObject(GetHashKey("hei_prop_hei_cash_trolly_01"), Fleeca.Main[6].trolley[1].pos.x,
        Fleeca.Main[6].trolley[1].pos.y, Fleeca.Main[6].trolley[1].pos.z, 1, 1
        , 0)
    test2 = CreateObject(GetHashKey("hei_prop_hei_cash_trolly_01"), Fleeca.Main[6].trolley[2].pos.x,
        Fleeca.Main[6].trolley[2].pos.y, Fleeca.Main[6].trolley[2].pos.z, 1, 1
        , 0)
    tes3 = CreateObject(GetHashKey("hei_prop_hei_cash_trolly_01"), Fleeca.Main[6].trolley[3].pos.x,
        Fleeca.Main[6].trolley[3].pos.y, Fleeca.Main[6].trolley[3].pos.z, 1, 1
        , 0)


    SetEntityHeading(test, Fleeca.Main[6].trolley[1].pos.w)
    SetEntityHeading(test2, Fleeca.Main[6].trolley[2].pos.w)
    SetEntityHeading(tes3, Fleeca.Main[6].trolley[3].pos.w)
end, false)
