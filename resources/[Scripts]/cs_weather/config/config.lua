CodeStudio = {}
CodeStudio.AutoSQL = true

CodeStudio.TimeScale = 4000 -- How many milliseconds per minute in GTA time (2000ms is normal for a 48 minute day)
CodeStudio.StartUpTime = {   --Default Time
    hour = 12,
    minute = 0
}

CodeStudio.FreezeTime       = false  
CodeStudio.RealTimeSync     = false 

CodeStudio.DefaultWeather = 'EXTRASUNNY' -- Default weather

CodeStudio.WeatherTypes = {
    { title = "Claire", image = "clear.svg", type = "CLEAR" },
    { title = "Nuages", image = "clouds.svg", type = "CLOUDS" },
    { title = "Très ensoleillé", image = "extrasunny.svg", type = "EXTRASUNNY" },
    { title = "Couvert", image = "overcast.svg", type = "OVERCAST" },
    { title = "Clairière", image = "clearing.svg", type = "CLEARING" },
    { title = "Pluie", image = "rain.svg", type = "RAIN" },
    { title = "Tonnerre", image = "thunder.svg", type = "THUNDER" },
    { title = "Neutre", image = "neutral.svg", type = "NEUTRAL" },
    { title = "Légère neige", image = "lightsnow.svg", type = "SNOWLIGHT" },
    { title = "Neige", image = "snow.svg", type = "SNOW" },
    { title = "Blizzard", image = "blizzard.svg", type = "BLIZZARD" },
    { title = "Noël", image = "christmas.svg", type = "XMAS" },
    { title = "Brouillard", image = "fog.svg", type = "FOGGY" },
    { title = "Smog", image = "smog.svg", type = "SMOG" },
    { title = "Halloween", image = "halloween.svg", type = "HALLOWEEN" },
    { title = "Aléatoire", image = "shuffle.svg", type = "RANDOM" }
}


CodeStudio.Authorized = {   --Restict Access To Weather Panel
    --group/steam/discord/any other identifier
    'license:71c02a485915c8b6669fe0f48f99cfbbe4396167', -- Iro
    'license:2d1f158fd287cc5ec1d6783451ac122c36252e40', -- Ilyas
    'license:6ae355ee2bdb5209a87ab51e3365cbf60e9b1dbd'  -- ajoutée le 01/01

}

