Core.RegisterModule("i18n", "shared")

Core._locale = 'fr'
Core._strings = {}

function Core.RegisterLocale(lang, strings)
    if not Core._strings[lang] then
        Core._strings[lang] = {}
    end
    for key, value in pairs(strings) do
        Core._strings[lang][key] = value
    end
end

function Core.SetLocale(lang)
    Core._locale = lang
end

function L(key, ...)
    local strings = Core._strings[Core._locale]
    if not strings or not strings[key] then
        return key
    end

    local str = strings[key]
    if select('#', ...) > 0 then
        return string.format(str, ...)
    end

    return str
end
