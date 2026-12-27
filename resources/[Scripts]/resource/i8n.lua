function Lang(key, ...)
    local locale = Config.Locale or "fr"
    local dict = Config.Lang[locale] or {}
    local msg = dict[key] or ("[MISSING LANG: " .. tostring(key) .. "]")
    if select("#", ...) > 0 then
        return string.format(msg, ...)
    else
        return msg
    end
end
