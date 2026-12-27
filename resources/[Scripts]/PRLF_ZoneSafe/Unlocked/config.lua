Config = {}

Config.Framework = 'auto' -- 'auto', 'esx' or 'qbcore'

Config.Timelimit = 9999 -- AFK kick TIMER within time in seconds

Config.AdminRoles = {'mod', 'admin', 'superadmin', 'god'} --Disable AFK kick for admins, staying AFK outside the AFK Zone

Config.ZoneProperty = {
    ['policestationzone'] = {
        PauseFood = false,
        PauseWater = false,
        ReduceStress = false,
        EnableSafeZoneUI = true,
        EnableAFKZoneUI = false,
        GodMode = false,
        DisableWeapon = true,
        Speedlimit = false,
        StressRelief = 0.5,
        SpeedlimitValue = 30,
        WhitelistJobs = {'ambulance', 'police', 'gn', 'municipale', 'pompier'},
        WhitelisedWeapons = {
            [`WEAPON_PISTOL`] = true,
            [`WEAPON_SMG`] = false,
        },
    },

    ['jailzone'] = {
        PauseFood = true,
        PauseWater = true,
        ReduceStress = false,
        EnableSafeZoneUI = true,
        EnableAFKZoneUI = true,
        GodMode = true,
        DisableWeapon = true,
        Speedlimit = false,
        StressRelief = 0.5,
        SpeedlimitValue = 30,
        WhitelistJobs = false,
        WhitelisedWeapons = {
            [`WEAPON_PISTOL`] = false,
            [`WEAPON_SMG`] = false,
        },
    },

    ['parkingcentre'] = {
        PauseFood = false,
        PauseWater = false,
        ReduceStress = false,
        EnableSafeZoneUI = true,
        EnableAFKZoneUI = false,
        GodMode = false,
        DisableWeapon = true,
        Speedlimit = false,
        StressRelief = 0.5,
        SpeedlimitValue = 30,
        WhitelistJobs = {'ambulance', 'police', 'gn', 'municipale', 'pompier'},
        WhitelisedWeapons = {
            [`WEAPON_FLARE`] = true,
            [`WEAPON_SMG`] = false,
        },
    },

    ['placedescubes'] = {
        PauseFood = false,
        PauseWater = false,
        ReduceStress = false,
        EnableSafeZoneUI = true,
        EnableAFKZoneUI = false,
        GodMode = false,
        DisableWeapon = true,
        Speedlimit = false,
        StressRelief = 0.5,
        SpeedlimitValue = 30,
        WhitelistJobs = {'ambulance', 'police', 'gn', 'municipale', 'pompier'},
        WhitelisedWeapons = {
            [`WEAPON_FLARE`] = true,
            [`WEAPON_SMG`] = false,
        },
    },

    ['parking1'] = {
        PauseFood = false,
        PauseWater = false,
        ReduceStress = false,
        EnableSafeZoneUI = true,
        EnableAFKZoneUI = false,
        GodMode = false,
        DisableWeapon = true,
        Speedlimit = false,
        StressRelief = 0.5,
        SpeedlimitValue = 30,
        WhitelistJobs = {'ambulance', 'police', 'gn', 'municipale', 'pompier'},
        WhitelisedWeapons = {
            [`WEAPON_FLARE`] = true,
            [`WEAPON_SMG`] = false,
        },
    },

    ['parking2'] = {
        PauseFood = false,
        PauseWater = false,
        ReduceStress = false,
        EnableSafeZoneUI = true,
        EnableAFKZoneUI = false,
        GodMode = false,
        DisableWeapon = true,
        Speedlimit = false,
        StressRelief = 0.5,
        SpeedlimitValue = 30,
        WhitelistJobs = {'ambulance', 'police', 'gn', 'municipale', 'pompier'},
        WhitelisedWeapons = {
            [`WEAPON_FLARE`] = true,
            [`WEAPON_SMG`] = false,
        },
    },

    ['parking5'] = {
        PauseFood = false,
        PauseWater = false,
        ReduceStress = false,
        EnableSafeZoneUI = true,
        EnableAFKZoneUI = false,
        GodMode = false,
        DisableWeapon = true,
        Speedlimit = false,
        StressRelief = 0.5,
        SpeedlimitValue = 30,
        WhitelistJobs = {'ambulance', 'police', 'gn', 'municipale', 'pompier'},
        WhitelisedWeapons = {
            [`WEAPON_FLARE`] = true,
            [`WEAPON_SMG`] = false,
        },
    },

    ['chu'] = {
        PauseFood = false,
        PauseWater = false,
        ReduceStress = false,
        EnableSafeZoneUI = true,
        EnableAFKZoneUI = false,
        GodMode = false,
        DisableWeapon = true,
        Speedlimit = false,
        StressRelief = 0.5,
        SpeedlimitValue = 30,
        WhitelistJobs = {'ambulance', 'police', 'gn', 'municipale', 'pompier'},
        WhitelisedWeapons = {
            [`WEAPON_FLARE`] = true,
            [`WEAPON_SMG`] = false,
        },
    },

    ['bahamas'] = {
        PauseFood = false,
        PauseWater = false,
        ReduceStress = false,
        EnableSafeZoneUI = true,
        EnableAFKZoneUI = false,
        GodMode = false,
        DisableWeapon = true,
        Speedlimit = false,
        StressRelief = 0.5,
        SpeedlimitValue = 30,
        WhitelistJobs = {'ambulance', 'police', 'gn', 'municipale', 'pompier'},
        WhitelisedWeapons = {
            [`WEAPON_FLARE`] = true,
            [`WEAPON_SMG`] = false,
        },
    },

    ['ltdcentre'] = {
        PauseFood = false,
        PauseWater = false,
        ReduceStress = false,
        EnableSafeZoneUI = true,
        EnableAFKZoneUI = false,
        GodMode = false,
        DisableWeapon = true,
        Speedlimit = false,
        StressRelief = 0.5,
        SpeedlimitValue = 30,
        WhitelistJobs = {'ambulance', 'police', 'gn', 'municipale', 'pompier'},
        WhitelisedWeapons = {
            [`WEAPON_FLARE`] = true,
            [`WEAPON_SMG`] = false,
        },
    },

    ['ltdsud'] = {
        PauseFood = false,
        PauseWater = false,
        ReduceStress = false,
        EnableSafeZoneUI = true,
        EnableAFKZoneUI = false,
        GodMode = false,
        DisableWeapon = true,
        Speedlimit = false,
        StressRelief = 0.5,
        SpeedlimitValue = 30,
        WhitelistJobs = {'ambulance', 'police', 'gn', 'municipale', 'pompier'},
        WhitelisedWeapons = {
            [`WEAPON_FLARE`] = true,
            [`WEAPON_SMG`] = false,
        },
    },

    ['bspp'] = {
        PauseFood = false,
        PauseWater = false,
        ReduceStress = false,
        EnableSafeZoneUI = true,
        EnableAFKZoneUI = false,
        GodMode = false,
        DisableWeapon = true,
        Speedlimit = false,
        StressRelief = 0.5,
        SpeedlimitValue = 30,
        WhitelistJobs = {'ambulance', 'police', 'gn', 'municipale', 'pompier'},
        WhitelisedWeapons = {
            [`WEAPON_FLARE`] = true,
            [`WEAPON_SMG`] = false,
        },
    },

    ['parismeca'] = {
        PauseFood = false,
        PauseWater = false,
        ReduceStress = false,
        EnableSafeZoneUI = true,
        EnableAFKZoneUI = false,
        GodMode = false,
        DisableWeapon = true,
        Speedlimit = false,
        StressRelief = 0.5,
        SpeedlimitValue = 30,
        WhitelistJobs = {'ambulance', 'police', 'gn', 'municipale', 'pompier'},
        WhitelisedWeapons = {
            [`WEAPON_FLARE`] = true,
            [`WEAPON_SMG`] = false,
        },
    },

    ['pariscustom'] = {
        PauseFood = false,
        PauseWater = false,
        ReduceStress = false,
        EnableSafeZoneUI = true,
        EnableAFKZoneUI = false,
        GodMode = false,
        DisableWeapon = true,
        Speedlimit = false,
        StressRelief = 0.5,
        SpeedlimitValue = 30,
        WhitelistJobs = {'ambulance', 'police', 'gn', 'municipale', 'pompier'},
        WhitelisedWeapons = {
            [`WEAPON_FLARE`] = true,
            [`WEAPON_SMG`] = false,
        },
    },

    ['custom'] = {
        PauseFood = false,
        PauseWater = false,
        ReduceStress = false,
        EnableSafeZoneUI = true,
        EnableAFKZoneUI = false,
        GodMode = false,
        DisableWeapon = true,
        Speedlimit = false,
        StressRelief = 0.5,
        SpeedlimitValue = 30,
        WhitelistJobs = {'ambulance', 'police', 'gn', 'municipale', 'pompier'},
        WhitelisedWeapons = {
            [`WEAPON_FLARE`] = true,
            [`WEAPON_SMG`] = false,
        },
    },

    ['burgershot'] = {
        PauseFood = false,
        PauseWater = false,
        ReduceStress = false,
        EnableSafeZoneUI = true,
        EnableAFKZoneUI = false,
        GodMode = false,
        DisableWeapon = true,
        Speedlimit = false,
        StressRelief = 0.5,
        SpeedlimitValue = 30,
        WhitelistJobs = {'ambulance', 'police', 'gn', 'municipale', 'pompier'},
        WhitelisedWeapons = {
            [`WEAPON_FLARE`] = true,
            [`WEAPON_SMG`] = false,
        },
    },

    ['d'] = {
        PauseFood = false,
        PauseWater = false,
        ReduceStress = false,
        EnableSafeZoneUI = true,
        EnableAFKZoneUI = false,
        GodMode = false,
        DisableWeapon = true,
        Speedlimit = false,
        StressRelief = 0.5,
        SpeedlimitValue = 30,
        WhitelistJobs = {'ambulance', 'police', 'gn', 'municipale', 'douane', 'pompier'},
        WhitelisedWeapons = {
            [`WEAPON_FLARE`] = true,
            [`WEAPON_SMG`] = false,
        },
    },

    ['dd'] = {
        PauseFood = false,
        PauseWater = false,
        ReduceStress = false,
        EnableSafeZoneUI = true,
        EnableAFKZoneUI = false,
        GodMode = false,
        DisableWeapon = true,
        Speedlimit = false,
        StressRelief = 0.5,
        SpeedlimitValue = 30,
        WhitelistJobs = {'ambulance', 'police', 'gn', 'municipale', 'douane', 'pompier'},
        WhitelisedWeapons = {
            [`WEAPON_FLARE`] = true,
            [`WEAPON_SMG`] = false,
        },
    },

    ['ddd'] = {
        PauseFood = false,
        PauseWater = false,
        ReduceStress = false,
        EnableSafeZoneUI = true,
        EnableAFKZoneUI = false,
        GodMode = false,
        DisableWeapon = true,
        Speedlimit = false,
        StressRelief = 0.5,
        SpeedlimitValue = 30,
        WhitelistJobs = {'ambulance', 'police', 'gn', 'municipale', 'douane', 'pompier'},
        WhitelisedWeapons = {
            [`WEAPON_FLARE`] = true,
            [`WEAPON_SMG`] = false,
        },
    },
}



Config.RadiusZone = {
    ['jailzone'] = { 
        x = 1651.2063, y = 2570.0840, z = 45.5649, radius = 100.0, Debug = false
    },
}

Config.PolyZone = {
    ['policestationzone'] = { --Zone name should be from the Config.ZoneProperty Name
		Debug = false,
		Zones = {
		    {
			    Coords = {
                    vector2(407.26150512695, -961.58459472656),
                    vector2(493.48638916016, -960.46148681641),
                    vector2(494.44357299805, -1026.5689697266),
                    vector2(405.16998291016, -1032.1352539062)
				},
                minZ = 25.875925064087,
				maxZ = 32.746887207031,
			},
		},
	},
    ['parkingcentre'] = { --Zone name should be from the Config.ZoneProperty Name
		Debug = false,
		Zones = {
		    {
			    Coords = {
                    vector2(-268.26184082031, -885.16906738281),
                    vector2(-276.43865966797, -882.16082763672),
                    vector2(-283.37014770508, -879.7197265625),
                    vector2(-291.54364013672, -877.46734619141),
                    vector2(-300.04360961914, -875.66290283203),
                    vector2(-308.28894042969, -873.89672851562),
                    vector2(-327.66741943359, -870.890625),
                    vector2(-350.34436035156, -866.98608398438),
                    vector2(-364.2497253418, -862.07055664062),
                    vector2(-364.03350830078, -885.77044677734),
                    vector2(-363.95074462891, -913.61749267578),
                    vector2(-300.10784912109, -922.66717529297),
                    vector2(-283.4674987793, -924.81628417969)
                },
                minZ = 28.580350875854,
				maxZ = 35.000434875488
			},
		},
	},
    ['placedescubes'] = { --Zone name should be from the Config.ZoneProperty Name
		Debug = false,
		Zones = {
		    {
			    Coords = {
                    vector2(200.16098022461, -805.88916015625),
                    vector2(218.9794921875, -754.34973144531),
                    vector2(263.98886108398, -770.21099853516),
                    vector2(239.82615661621, -820.94610595703)
                },
                minZ = 26.5,
                maxZ = 37.5
			},
		},
	},
     ['parking1'] = { --Zone name should be from the Config.ZoneProperty Name
		Debug = false,
		Zones = {
		    {
			    Coords = {
                    vector2(590.19311523438, 82.918685913086),
                    vector2(618.38488769531, 72.663696289062),
                    vector2(639.40716552734, 130.53979492188),
                    vector2(605.48303222656, 142.94836425781)
                },
                minZ = 88.851089477539,
                maxZ = 98.678993225098
			},
		},
	},
    ['parking2'] = { --Zone name should be from the Config.ZoneProperty Name
		Debug = false,
		Zones = {
		    {
			    Coords = {
                    vector2(-954.88494873047, -2126.8508300781),
                    vector2(-975.92419433594, -2110.515625),
                    vector2(-896.92535400391, -2029.6398925781),
                    vector2(-877.82049560547, -2048.2180175781)
                },
                minZ = 4.8998823165894,
                maxZ = 27.9181661605835
			},
		},
	},
    ['parking5'] = { --Zone name should be from the Config.ZoneProperty Name
		Debug = false,
		Zones = {
		    {
			    Coords = {
                    vector2(-1973.6694335938, -498.12426757812),
                    vector2(-1981.6267089844, -487.76129150391),
                    vector2(-2056.5671386719, -425.72940063477),
                    vector2(-2080.5458984375, -454.27548217773),
                    vector2(-2079.9216308594, -460.12088012695),
                    vector2(-2082.1667480469, -456.91619873047),
                    vector2(-2082.1774902344, -455.70416259766),
                    vector2(-2081.6960449219, -454.42633056641),
                    vector2(-2077.8974609375, -462.93511962891),
                    vector2(-2053.4401855469, -483.61749267578),
                    vector2(-2127.1667480469, -554.77593994141),
                    vector2(-2104.8078613281, -628.05731201172),
                    vector2(-2091.9006347656, -628.05718994141),
                    vector2(-2049.1079101562, -642.66717529297),
                    vector2(-2015.9124755859, -623.34967041016),
                    vector2(-1970.8884277344, -553.29705810547)
                },
                minZ = -1.3625901937485,
                maxZ = 14.319050788879
			},
		},
	},

    ['chu'] = { --Zone name should be from the Config.ZoneProperty Name
		Debug = false,
		Zones = {
		    {
			    Coords = {
                    vector2(-1901.4129638672, -356.76022338867),
                    vector2(-1853.3515625, -394.80133056641),
                    vector2(-1837.265625, -404.72735595703),
                    vector2(-1795.1550292969, -349.23538208008),
                    vector2(-1790.6348876953, -344.57931518555),
                    vector2(-1830.5819091797, -303.94030761719),
                    vector2(-1866.8491210938, -266.48596191406),
                    vector2(-1893.7257080078, -269.02188110352),
                    vector2(-1915.2723388672, -295.98062133789)
                },
                minZ = 29.312480926514,
                maxZ = 92.091583251953
			},
		},
	},

    ['bahamas'] = { --Zone name should be from the Config.ZoneProperty Name
		Debug = false,
		Zones = {
		    {
			    Coords = {
                    vector2(-1381.3944091797, -577.98803710938),
                    vector2(-1453.7298583984, -619.32684326172),
                    vector2(-1433.5479736328, -650.84716796875),
                    vector2(-1420.5333251953, -648.22882080078),
                    vector2(-1390.1334228516, -643.04364013672),
                    vector2(-1386.2557373047, -645.93328857422),
                    vector2(-1374.7796630859, -638.25958251953),
                    vector2(-1362.1064453125, -610.63635253906)
                },
                minZ = 26.167327880859,
                maxZ = 41.23095703125
			},
		},
	},

    ['ltdcentre'] = { --Zone name should be from the Config.ZoneProperty Name
		Debug = false,
		Zones = {
		    {
			    Coords = {
                    vector2(-734.81213378906, -905.58978271484),
                    vector2(-717.65777587891, -905.66760253906),
                    vector2(-689.23748779297, -906.1357421875),
                    vector2(-692.10992431641, -949.25231933594),
                    vector2(-736.68621826172, -953.38262939453)
                },
                minZ = 15.463830947876,
                maxZ = 26.171901702881
			},
		},
	},

    ['ltdsud'] = { --Zone name should be from the Config.ZoneProperty Name
		Debug = false,
		Zones = {
		    {
			    Coords = {
                    vector2(17.319297790527, -1354.8244628906),
                    vector2(49.486499786377, -1355.2513427734),
                    vector2(46.741115570068, -1308.4573974609),
                    vector2(-41.738632202148, -1304.0832519531)
                },
                minZ = 26.559183120728,
                maxZ = 31.784364700317
			},
		},
	},

    ['bspp'] = { --Zone name should be from the Config.ZoneProperty Name
		Debug = false,
		Zones = {
		    {
			    Coords = {
                    vector2(426.08084106445, 284.86102294922),
                    vector2(377.70147705078, 149.44616699219),
                    vector2(549.47003173828, 86.80916595459),
                    vector2(616.29467773438, 219.26852416992)
                },
                minZ = 93.563545227051,
                maxZ = 105.49755096436
			},
		},
	},

    ['parismeca'] = { --Zone name should be from the Config.ZoneProperty Name
		Debug = false,
		Zones = {
		    {
			    Coords = {
                    vector2(-2132.4558105469, -376.25622558594),
                    vector2(-2126.9306640625, -393.36663818359),
                    vector2(-2149.8432617188, -419.71115112305),
                    vector2(-2168.2451171875, -426.34036254883),
                    vector2(-2192.3088378906, -424.34399414062),
                    vector2(-2202.1369628906, -431.66488647461),
                    vector2(-2252.7236328125, -392.7975769043),
                    vector2(-2227.59765625, -360.54458618164),
                    vector2(-2184.2216796875, -362.0026550293)
                },
                minZ = 10.358569145203,
                maxZ = 16.580655097961
			},
		},
	},

    ['pariscustom'] = { --Zone name should be from the Config.ZoneProperty Name
		Debug = false,
		Zones = {
		    {
			    Coords = {
                    vector2(-415.88143920898, -81.997955322266),
                    vector2(-358.849609375, -187.47532653809),
                    vector2(-304.85971069336, -168.15623474121),
                    vector2(-293.97982788086, -117.79804229736),
                    vector2(-288.85470581055, -99.271560668945)
                },
                minZ = 35.120491027832,
                maxZ = 49.419456481934
			},
		},
	},

    ['custom'] = { --Zone name should be from the Config.ZoneProperty Name
		Debug = false,
		Zones = {
		    {
			    Coords = {
                    vector2(-118.78829193115, 83.585334777832),
                    vector2(-54.327404022217, 49.188507080078),
                    vector2(-40.717182159424, 83.799926757812),
                    vector2(-82.779640197754, 99.835426330566),
                    vector2(-108.80048370361, 112.04058837891)
                },
                minZ = 68.641983032227,
                maxZ = 77.063903808594
			},
		},
	},

    ['burgershot'] = { --Zone name should be from the Config.ZoneProperty Name
		Debug = false,
		Zones = {
		    {
			    Coords = {
                    vector2(-1237.7807617188, -904.23413085938),
                    vector2(-1083.052734375, -786.18090820312),
                    vector2(-1007.3111572266, -826.90661621094),
                    vector2(-1026.2393798828, -857.14196777344),
                    vector2(-1057.3186035156, -883.34289550781),
                    vector2(-1196.1998291016, -962.70672607422)
                },
                minZ = 2.3108816146851,
                maxZ = 21.722078323364
			},
		},
	},

    ['d'] = { --Zone name should be from the Config.ZoneProperty Name
		Debug = false,
		Zones = {
		    {
			    Coords = {
  vector2(2200.3227539062, 5648.7529296875),
  vector2(2187.2463378906, 5663.9692382812),
  vector2(2252.3286132812, 5668.4765625),
  vector2(2227.7521972656, 5628.2075195312),
  vector2(2161.9936523438, 5611.5625),
  vector2(2183.6345214844, 5586.5478515625),
  vector2(2199.9985351562, 5583.2958984375),
  vector2(2207.8959960938, 5617.4487304688)

                },
                minZ = 5.903957366944,
                maxZ = 80.261528015136
			},
		},
	},

    ['dd'] = { --Zone name should be from the Config.ZoneProperty Name
		Debug = false,
		Zones = {
		    {
			    Coords = {
  vector2(551.03424072266, -2059.0461425782),
  vector2(552.623046875, -2060.7436523438),
  vector2(557.5093383789, -2057.3376464844),
  vector2(544.13665771484, -2047.269897461),
  vector2(551.57525634766, -2039.9559326172),
  vector2(559.25573730468, -2048.3210449218),
  vector2(559.12298583984, -2049.4672851562),
  vector2(554.9859008789, -2042.4871826172),
  vector2(557.9224243164, -2050.6948242188),
  vector2(558.92504882812, -2049.638671875),
  vector2(559.1469116211, -2049.4448242188),
  vector2(558.49139404296, -2049.5056152344),
  vector2(556.01135253906, -2044.9150390625)


                },
                minZ = 1.8966946601868,
                maxZ = 1.898300409317
			},
		},
	},

    ['ddd'] = { --Zone name should be from the Config.ZoneProperty Name
		Debug = false,
		Zones = {
		    {
			    Coords = {
  vector2(559.25512695312, -2048.3200683594),
  vector2(554.88836669922, -2052.8942871094),
  vector2(547.27911376954, -2044.7292480468),
  vector2(551.8853149414, -2040.2882080078)

                },
                minZ = 1.8966946601868,
                maxZ = 1.898300409317
			},
		},
	},
}