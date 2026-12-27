FreeCam = {}

FreeCam.MaxDistance = 10.0
FreeCam.MouseSensitivity = 10.0
FreeCam.warningDistance = 2.0

FreeCam.Fovs = {
    MinFov = 1.0,
    MaxFov = 100.0,
    ZoomSpeed = 5.0,
    ZoomSmoothness = 0.1,
    TargetFov = 90.0
}

FreeCam.InstructionsButtons = {
    { button = "~INPUT_FRONTEND_RRIGHT~",   text = "Quitter" },
    { button = "~INPUT_MOVE_UP_ONLY~",      text = "Avancer" },
    { button = "~INPUT_COVER~",             text = "Reculer" },
    { button = "~INPUT_JUMP~",              text = "Monter" },
    { button = "~INPUT_MOVE_DOWN_ONLY~",    text = "Descendre" },
    { button = "~INPUT_SPRINT~",            text = "Accélérer (Shift)" },
    { button = "~INPUT_WEAPON_WHEEL_PREV~", text = "Zoom avant" },
    { button = "~INPUT_WEAPON_WHEEL_NEXT~", text = "Zoom arrière" },
    { button = "~INPUT_DETONATE~",          text = "Fixer la caméra sur le perso" }
}


FreeCam.Groups = {
    _dev = true,
    admin = true,
    superadmin = true,
    user = true
}

FreeCam.Command = {
    active = true,
    name = "freecam"
}

FreeCam.Speed = 0.1
FreeCam.SpeedMultiplier = 3.0


FreeCamConfig = {}

FreeCamConfig.FreecamKey = "F9"
