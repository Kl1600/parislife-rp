Config = {}

--If you dont use esx nor use qbus set UseESX to false and UseQBUS to false
--You can then use the identifier whitelist or the role whitelist

--If you use esx enable this
Config.UseESX = true

--If you use qbus enable this
Config.UseQBUS = false

--Required Job To Use The FireHose
Config.JobName = "pompier"

--Standalone identifier whitelist
--Set UseWhitelist To True To Use The Whitelist
Config.UseWhitelist = false
Config.Identifiers = {
    "license:71c02a485915c8b6669fe0f48f99cfbbe4396167", -- Iro
    "license:2d1f158fd287cc5ec1d6783451ac122c36252e40", -- Ilyas
    "license:6ae355ee2bdb5209a87ab51e3365cbf60e9b1dbd", -- ajoutée le 01/01
}
