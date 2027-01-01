Jobs = {
    ["bahama"] = {
        title = "Bahamas",
        blips = {title="Bahamas", colour=27, id=121 , x = -1384.99, y = -592.25, z = 30.32},
        comptoir = {
            vector3(-1380.532471, -594.686462, 30.216480)
        },
        frigo = {
            {item = "vinblancbar", label = "Vin Blanc", prix = 100},
            {item = "biereblonde", label = "Biere Blonde", prix = 80},
            {item = "mojito", label = "Mojito", prix = 50},
            {item = "cola", label = "Cola", prix = 20},
            {item = "bolchips", label = "Bol de chips", prix = 20},
            {item = "saucisson", label = "Saucisson", prix = 20},
        },

        icon = "CHAR_BAHAMAS",
        color = 1,
        announces = {
            open = {
                title = "🍹 BAHAMAS 🍹",
                subtitle = "~g~Annonce BAHAMAS 🚨",
                message = "Le Bahamas est ouvert !"
            },
            close = {
                title = "🍹 BAHAMAS 🍹",
                subtitle = "~g~Annonce BAHAMAS 🚨",
                message = "Le Bahamas est fermé !"
            },
            custom = {
                title = "🍹 BAHAMAS 🍹",
                subtitle = "~g~Annonce BAHAMAS 🚨"
            }
        }
    },

    ["paradise"] = {
        title = "Paradise",
        blips = {title="Paradise Club", colour=2, id=121 , x = -2098.659180, y = -621.065430, z = 5.430617},
        comptoir = {
            vector3(-2098.690430, -621.072083, 5.430617)
        },
        frigo = {
            {item = "vinblancbar", label = "Vin Blanc", prix = 100},
            {item = "biereblonde", label = "Biere Blonde", prix = 80},
            {item = "mojito", label = "Mojito", prix = 50},
            {item = "cola", label = "Cola", prix = 20},
            {item = "bolchips", label = "Bol de chips", prix = 20},
            {item = "saucisson", label = "Saucisson", prix = 20},
        },

        icon = "CHAR_PARADISE",
        color = 1,
        announces = {
            open = {
                title = "🍹 Paradise 🍹",
                subtitle = "~g~Annonce Paradise 🚨",
                message = "Le Paradise est ouvert !"
            },
            close = {
                title = "🍹 Paradise 🍹",
                subtitle = "~g~Annonce Paradise 🚨",
                message = "Le Paradise est fermé !"
            },
            custom = {
                title = "🍹 Paradise 🍹",
                subtitle = "~g~Annonce Paradise 🚨"
            }
        }
        
    }
}


Translation = {
    ['fr'] = {
        ['DJ_interact'] = 'Apuyer sur ~g~E~s~ Pour acceder à la platine',
        ['title_does_not_exist'] = "~r~Ce titre n'existe pas",
    },

    ['en'] = {
        ['DJ_interact'] = 'Press ~g~E~s~ to access the DJ desk',
        ['title_does_not_exist'] = '~r~This title does not exist!',
    }
}

Locale = 'fr'

DJPositions = {
    {
        name = 'bahama',
        pos = vector3(-1389.544, -605.6903, 31.5184),
        requiredJob = 'bahama', 
        range = 20.0, 
        volume = 1.0 --[[ Ne pas toucher le volume! --]]
    },
    {
        name = 'paradise',
        pos = vector3(-2006.633789, -584.896240, 9.534971),
        requiredJob = 'paradise', 
        range = 60.0, -- ParislifeRP : portée du son doublée (avant 30.0)
        volume = 1.0 --[[ Ne pas toucher le volume! --]]
    }

}

