--esx, esx1.9, qbcore, standalone
Fleeca.Framework = "esx1.9"

-- Choose the way to receive money
-- Fleeca.MoneyUse = "money"
-- Fleeca.MoneyUse = 'item_name'
Fleeca.MoneyUse = "black_money"

Fleeca.PoliceNeeded = 10 --Number of police needed to start

Fleeca.PoliceJob = "police"


--item 'hack_phone', hack_laptop
Fleeca.NeedItem = true -- set true if you want the items to hold up
Fleeca.Item = "cartebanque"

Fleeca.Props = {
    laptop = "hei_prop_hst_laptop",
    phone = "prop_phone_ing_03"
}
--nil for deactivate
Fleeca.DrawText = "Appuyez sur ~b~E~s~ pour desactiver le terminal."

--Choose when you want to call police
-- Fleeca.CallPolice = "electrical" -- When the electricity has been switched off
Fleeca.WhenCallPolice = "firstdoor" -- When the first door is opened
-- Fleeca.CallPolice = "seconddoor" -- When the second door is opened

Fleeca.Money = 1500      --Money earned per bundle

Fleeca.TimeRestart = 360 --6h en minutes

Fleeca.PoliceMessage = "Un Braquage de banque est actuellement en cours !"

Fleeca.Language = {
    ["hackBigDoor"] = "Appuyez sur ~INPUT_CONTEXT~ pour pirater la porte",
    ["recoverMoney"] = "Appuyez sur ~INPUT_CONTEXT~ pour récupérer l'argent",
    ["hack"] = "Appuyez sur ~INPUT_CONTEXT~ pour pirater la porte",
    ["electricalComplete"] = "Terminal électrique désactivé, les caméras sont éteintes",
    ["stopElectrical"] = "Appuyez sur ~INPUT_VEH_DUCK~ pour quitter le processus",
    ["electricalFail"] = "Vous avez abandonné, vous êtes nul !",
    ["takeCall"] = "Appuyez sur ~g~E~s~ pour répondre à l'appel\nAppuyez sur ~r~N~s~ pour l'ignorer",
    ["accept"] = "Vous avez répondu à l'appel",
    ["ignore"] = "Vous avez ignoré l'appel",
    ["reject"] = "Vous avez refusé l'appel",
}

Fleeca.Webhook = {
    ["start"] = {
        Color = 65280,
        Title = "Braquage Banque",
        Description = "Un braquage vient de commencer",
        Footer = "Braquage Banque"
    },
    ["done"] = {
        Color = 65280,
        Title = "Braquage Banque",
        Description = "Un braquage vient de se terminer",
        Footer = "Braquage Banque"
    }
}
