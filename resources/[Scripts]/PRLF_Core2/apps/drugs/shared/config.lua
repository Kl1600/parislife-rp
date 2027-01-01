local _ENV = PRLF2_Env('drugs') -- PRLF_Core2 : environnement isolé (PRLF_Drugs)
Config = {
    limit = {
        ["weed"] = 300,
        ["meth"] = 300,
        ["coke"] = 300,
        ["crack"] = 300,
    },
    log = true,
    --[[

        RewardType:
        0 : Argent propre
        1 : Argent sale

    ]]
    rewardType = 1,
    delayBetweenActions = 3000, -- 3 seconde
    allowedLicense = {
        ["license:71c02a485915c8b6669fe0f48f99cfbbe4396167"] = true, -- Iro
        ["license:2d1f158fd287cc5ec1d6783451ac122c36252e40"] = true, -- Ilyas
        ["license:6ae355ee2bdb5209a87ab51e3365cbf60e9b1dbd"] = true, -- ajoutée le 01/01
    },

    messages = {
        harvest = {
            enable = true,
            message = "Vous récolter actuellement 1 x ~p~%s ~s~!☠️"
        },

        transform = {
            onNoEnough = "~s~Vous n'avez pas assez de ~b~%s ~s~pour faire la transformation ! Requis: ~y~x%i %s",
            onDone = "~s~Vous avez transformé ~y~x%i %s ~s~en ~b~x%i %s"
        },

        sell = {
            onNoEnough = "~s~Vous n'avez pas assez de ~b~%s ~s~pour faire vendre ! Requis: ~y~x%i %s",
            onDone = "~s~Vous avez vendu ~y~x%i %s ~s~pour ~g~%i€"
        }
    }
}
PRLF2_Done('drugs') -- PRLF_Core2 : fichier chargé jusqu'au bout
