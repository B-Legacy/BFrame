BFRCore = BFRCore or {}
BFRCore.Config = Config
BFRCore.Shared = BFRCore.Shared or {}
BFRCore.Shared.Items = BFRItems or {}
BFRCore.Shared.Jobs = BFRJobs or {}
BFRCore.Shared.Gangs = BFRGangs or {}
BFRCore.Shared.Locales = Locales or {}

local letters = {}
local numbers = {}

for i = 65, 90 do
    letters[#letters + 1] = string.char(i)
end

for i = 48, 57 do
    numbers[#numbers + 1] = string.char(i)
end

function BFRCore.Shared.Trim(value)
    if type(value) ~= 'string' then
        return value
    end

    return value:match('^%s*(.-)%s*$')
end

function BFRCore.Shared.Split(value, separator)
    separator = separator or '%s'
    local result = {}

    for part in string.gmatch(value, '([^' .. separator .. ']+)') do
        result[#result + 1] = part
    end

    return result
end

function BFRCore.Shared.Round(value, decimals)
    local multiplier = 10 ^ (decimals or 0)

    return math.floor((tonumber(value) or 0) * multiplier + 0.5) / multiplier
end

function BFRCore.Shared.RandomStr(length)
    local output = ''

    for _ = 1, length or 1 do
        output = output .. letters[math.random(1, #letters)]
    end

    return output
end

function BFRCore.Shared.RandomInt(length)
    local output = ''

    for _ = 1, length or 1 do
        output = output .. numbers[math.random(1, #numbers)]
    end

    return output
end

function BFRCore.Shared.DeepCopy(value)
    if type(value) ~= 'table' then
        return value
    end

    local copy = {}

    for key, innerValue in pairs(value) do
        copy[BFRCore.Shared.DeepCopy(key)] = BFRCore.Shared.DeepCopy(innerValue)
    end

    return setmetatable(copy, getmetatable(value))
end

local function mergeInto(target, source)
    for key, value in pairs(source or {}) do
        if type(value) == 'table' and type(target[key]) == 'table' then
            mergeInto(target[key], value)
        else
            target[key] = BFRCore.Shared.DeepCopy(value)
        end
    end

    return target
end

function BFRCore.Shared.MergeWithDefaults(defaults, data)
    return mergeInto(BFRCore.Shared.DeepCopy(defaults or {}), data or {})
end

function BFRCore.Shared.TableContains(tableValue, searchedValue)
    for _, value in pairs(tableValue or {}) do
        if value == searchedValue then
            return true
        end
    end

    return false
end

function BFRCore.Shared.GeneratePhoneNumber()
    return ('6%s'):format(BFRCore.Shared.RandomInt(8))
end

function BFRCore.Shared.GenerateAccountNumber()
    return ('ES%s'):format(BFRCore.Shared.RandomInt(18))
end

function BFRCore.Shared.BuildJob(name, gradeLevel)
    name = name or 'unemployed'
    gradeLevel = tostring(gradeLevel or 0)

    local job = BFRCore.Shared.Jobs[name]

    if not job then
        return nil
    end

    local grade = job.grades and (job.grades[gradeLevel] or job.grades['0']) or {}

    return {
        name = job.name or name,
        label = job.label or name,
        type = job.type or 'none',
        onduty = job.defaultDuty or false,
        isboss = grade.isboss or false,
        payment = grade.payment or 0,
        grade = {
            name = grade.name or _L('player.default_grade'),
            level = tonumber(gradeLevel) or 0
        }
    }
end

function BFRCore.Shared.BuildGang(name, gradeLevel)
    name = name or 'none'
    gradeLevel = tostring(gradeLevel or 0)

    local gang = BFRCore.Shared.Gangs[name]

    if not gang then
        return nil
    end

    local grade = gang.grades and (gang.grades[gradeLevel] or gang.grades['0']) or {}

    return {
        name = gang.name or name,
        label = gang.label or name,
        isboss = grade.isboss or false,
        grade = {
            name = grade.name or _L('player.default_grade'),
            level = tonumber(gradeLevel) or 0
        }
    }
end

function BFRCore.Shared.GetDefaultPlayerData(source, overrides)
    local charinfo = BFRCore.Shared.DeepCopy(Config.Player.CharacterDefaults)
    charinfo.firstname = charinfo.firstname or _L('player.default_firstname')
    charinfo.lastname = charinfo.lastname or _L('player.default_lastname')
    charinfo.nationality = charinfo.nationality or _L('player.default_nationality')
    charinfo.phone = charinfo.phone or BFRCore.Shared.GeneratePhoneNumber()
    charinfo.account = charinfo.account or BFRCore.Shared.GenerateAccountNumber()

    local defaults = {
        source = source or 0,
        citizenid = nil,
        cid = 1,
        license = nil,
        name = _L('player.unknown_name'),
        money = BFRCore.Shared.DeepCopy(Config.Player.StartingMoney),
        charinfo = charinfo,
        job = BFRCore.Shared.BuildJob('unemployed', 0),
        gang = BFRCore.Shared.BuildGang('none', 0),
        position = BFRCore.Shared.DeepCopy(Config.Player.DefaultSpawn),
        metadata = BFRCore.Shared.DeepCopy(Config.Player.MetadataDefaults),
        items = {},
        last_updated = os and os.time and os.time() or 0
    }

    return BFRCore.Shared.MergeWithDefaults(defaults, overrides or {})
end
