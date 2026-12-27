local _ENV = PRLF_Core.Env("ammu") -- environnement isolé du module

-- Remplace @es_extended/locale.lua pour ce module uniquement
Locales = {}

function _U(str, ...)
    local lang = Locales[Config.Locale] or Locales["fr"] or {}
    local text = lang[str]
    if text == nil then
        return ("Traduction [%s][%s] introuvable"):format(tostring(Config.Locale), tostring(str))
    end
    if select("#", ...) > 0 then
        return text:format(...)
    end
    return text
end
