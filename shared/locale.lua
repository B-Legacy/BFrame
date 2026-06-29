Locales = Locales or {}

local function readPath(data, key)
    local value = data

    for part in string.gmatch(key, '[^%.]+') do
        if type(value) ~= 'table' then
            return nil
        end

        value = value[part]
    end

    return value
end

function _L(key, ...)
    local locale = Config and Config.Locale or 'en'
    local phrase = readPath(Locales[locale] or {}, key) or readPath(Locales.en or {}, key) or key

    if select('#', ...) > 0 then
        local ok, result = pcall(string.format, phrase, ...)

        if ok then
            return result
        end
    end

    return phrase
end
