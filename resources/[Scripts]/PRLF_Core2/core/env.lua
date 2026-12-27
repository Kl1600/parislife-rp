-- =====================================================================
--  PRLF_Core2 : un environnement isolé par app (ancienne ressource)
--  Chaque fichier d'une app commence par :  local _ENV = PRLF2_Env('<app>')
--  * ses variables globales (RageUI, Config, ESX...) restent dans son environnement
--  * les natives et les librairies (ox_lib, ESX) restent accessibles normalement
--  * les fichiers de l'app (LoadResourceFile, GetResourcePath) pointent vers apps/<app>/
--  * l'interface de l'app (SendNUIMessage, NUI callbacks, focus) passe par html/index.html
-- =====================================================================
local RES = GetCurrentResourceName()
local IS_SERVER = IsDuplicityVersion()
local envs = {}

-- suivi du chargement : fichiers commencés / terminés par app (récapitulatif au démarrage)
PRLF2_Started, PRLF2_Finished = {}, {}
function PRLF2_Done(app)
    PRLF2_Finished[app] = (PRLF2_Finished[app] or 0) + 1
end

function PRLF2_Env(app)
    PRLF2_Started[app] = (PRLF2_Started[app] or 0) + 1
    local env = envs[app]
    if env then return env end
    env = setmetatable({}, { __index = _G })
    local base = 'apps/' .. app

    env.GetResourcePath = function(res)
        local p = _G.GetResourcePath(res)
        if res == RES and p then p = p .. '/' .. base end
        return p
    end
    env.LoadResourceFile = function(res, file)
        if res == RES then file = base .. '/' .. tostring(file):gsub('^/', '') end
        return _G.LoadResourceFile(res, file)
    end
    env.SaveResourceFile = function(res, file, data, len)
        if res == RES then file = base .. '/' .. tostring(file):gsub('^/', '') end
        return _G.SaveResourceFile(res, file, data, len)
    end

    if not IS_SERVER then
        -- messages de l'app : envoyés à son cadre dans html/index.html
        env.SendNUIMessage = function(data)
            return _G.SendNUIMessage({ __app = app, __data = data })
        end
        env.SendNuiMessage = function(json)
            return _G.SendNuiMessage(('{"__app":"%s","__data":%s}'):format(app, json))
        end
        -- callbacks préfixés : deux apps peuvent avoir un callback « close » sans conflit
        env.RegisterNUICallback = function(name, cb)
            return _G.RegisterNUICallback(app .. '__' .. name, cb)
        end
        env.RegisterNuiCallbackType = function(name)
            return _G.RegisterNuiCallbackType(app .. '__' .. name)
        end
        -- focus : le cadre de l'app reçoit la souris et le clavier
        env.SetNuiFocus = function(focus, cursor)
            _G.SendNUIMessage({ __focus = app, on = focus and true or false })
            return _G.SetNuiFocus(focus, cursor)
        end
    end

    envs[app] = env
    return env
end
