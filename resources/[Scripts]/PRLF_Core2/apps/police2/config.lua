local _ENV = PRLF2_Env('police2') -- PRLF_Core2 : environnement isolé (PRLF_Police2)
Config = {}
Config.Debug = false
Config.AccessToMenu = { "police", "gn", "municipale", "douane" }

Config.Interactions = {
	enable = true,

	handcuffs = false,
	search = true,
	escort = false,
	put_out_vehicle = true,
	fines = true,
	prison = false,
	jobs = { "police", "gn", "municipale", "douane" },
}
PRLF2_Done('police2') -- PRLF_Core2 : fichier chargé jusqu'au bout
