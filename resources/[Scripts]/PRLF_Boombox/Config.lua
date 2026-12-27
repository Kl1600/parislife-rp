Config = Config or {}
Config.framework = 'esx' --(qbcore/esx/custom)
Config.useItem = true
Config.fixSpeakersCommand = "fixSpeakers" --If speakers dont load use this command to reload all the speakers
Config.itemName = 'boombox' --You need to had this item created in your config or database
Config.timeZone = "Europe/Madrid" --IMPORTANT to set what time zone is your server in
Config.KeyAccessUi = 38
Config.KeyDeleteSpeaker = 194
Config.KeyToMove = 311
Config.KeyToPlaceSpeaker = 191
Config.KeyToChangeAnim = 311

Config.Translations = {
    notEnoughDistance = 'Vous devez réserver un peu plus de distance par rapport à l’autre enceinte à proximité.',
    helpNotify = '~INPUT_CONTEXT~ - accéder à la BoomBox\n~INPUT_FRONTEND_RRIGHT~ - pour le supprimer\n~INPUT_REPLAY_SHOWHOTKEY~ - porter la BoomBox',
    libraryLabel = 'Votre bibliothèque',
    newPlaylistLabel = 'Créer une nouvelle liste de lecture',
    importPlaylistLabel = 'Importer une playlist existante',
    newPlaylist = 'Nouvelle liste de lecture',
    playlistName = 'Nom de la liste de lecture',
    addSong = 'Ajouter une chanson',
    deletePlaylist = 'Supprimer la liste de lecture',
    unkown = 'Inconnu',
    titleFirstMessage = "Vous n'avez pas encore de playlist ?",
    secondFirstMessage = "Créer une liste de lecture",
    holdingBoombox = '~INPUT_FRONTEND_RDOWN~ - pour placer la BoomBox\n~INPUT_REPLAY_SHOWHOTKEY~ - changer d\'animation'
}