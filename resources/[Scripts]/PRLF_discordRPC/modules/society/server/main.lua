Core.RegisterModule("society", "server")

local societies = {
    { name = 'cardealer',    label = 'cardealer',    account = 'society_cardealer'    },
    { name = 'cafe',         label = 'cafe',         account = 'society_cafe'         },
    { name = 'hornys',       label = 'hornys',       account = 'society_hornys'       },
    { name = 'kebab',        label = 'kebab',        account = 'society_kebab'        },
    { name = 'pizza',        label = 'pizza',        account = 'society_pizza'        },
    { name = 'burgershot',   label = 'burgershot',   account = 'society_burgershot'   },
    { name = 'ltd',          label = 'ltd',          account = 'society_ltd'          },
    { name = 'ltdsud',       label = 'ltdsud',       account = 'society_ltdsud'       },
    { name = 'ltdnord',      label = 'ltdnord',      account = 'society_ltdnord'      },
    { name = 'pariscustom',  label = 'pariscustom',  account = 'society_pariscustom'  },
    { name = 'cergymeca',    label = 'cergymeca',    account = 'society_cergymeca'    },
    { name = 'clubevryy',    label = 'clubevryy',    account = 'society_clubevryy'    },
    { name = 'bahama',       label = 'bahama',       account = 'society_bahama'       },

    { name = 'avocat',       label = 'avocat',       account = 'society_avocat'       },
    { name = 'prefecture',   label = 'prefecture',   account = 'society_prefecture'   },
    { name = 'taxi',         label = 'taxi',         account = 'society_taxi'         },
    { name = 'municipale',   label = 'municipale',   account = 'society_municipale'   },

    { name = 'pompier',      label = 'pompier',      account = 'society_pompier'      },
    { name = 'gn',           label = 'gn',           account = 'society_gn'           },
    { name = 'ambulance',    label = 'ambulance',    account = 'society_ambulance'    },
}

for _, society in ipairs(societies) do
    TriggerEvent('esx_society:registerSociety',
        society.name,
        society.label,
        society.account,
        society.account,
        society.account,
        { type = 'public' }
    )
end