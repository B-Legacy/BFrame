BFRCore = BFRCore or {}
BFRCore.Functions = BFRCore.Functions or {}
BFRCore.Players = BFRCore.Players or {}

function BFRCore.Debug(message, data)
    if not Config.Debug then
        return
    end

    print(('[bfr_core] %s'):format(message))

    if data ~= nil then
        print(json.encode(data))
    end
end

function BFRCore.Functions.GetIdentifier(source, identifierType)
    identifierType = identifierType or Config.Server.IdentifierType or 'license'

    for _, identifier in pairs(GetPlayerIdentifiers(source) or {}) do
        if identifier:sub(1, #identifierType + 1) == identifierType .. ':' then
            return identifier
        end
    end

    return nil
end

function BFRCore.Functions.GetPlayer(source)
    return BFRCore.Players[tonumber(source)]
end

function BFRCore.Functions.GetBFRPlayers()
    return BFRCore.Players
end

function BFRCore.Functions.GetPlayers()
    local players = {}

    for _, source in ipairs(GetPlayers()) do
        players[#players + 1] = tonumber(source)
    end

    return players
end

function BFRCore.Functions.GetSource(identifier)
    for _, source in ipairs(BFRCore.Functions.GetPlayers()) do
        for _, playerIdentifier in pairs(GetPlayerIdentifiers(source) or {}) do
            if playerIdentifier == identifier then
                return source
            end
        end
    end

    return nil
end

function BFRCore.Functions.GetPlayerByCitizenId(citizenid)
    for _, Player in pairs(BFRCore.Players) do
        if Player.PlayerData.citizenid == citizenid then
            return Player
        end
    end

    return nil
end

function BFRCore.Functions.GetPlayerByLicense(license)
    for _, Player in pairs(BFRCore.Players) do
        if Player.PlayerData.license == license then
            return Player
        end
    end

    return nil
end

function BFRCore.Functions.GetPlayerByPhone(number)
    for _, Player in pairs(BFRCore.Players) do
        if Player.PlayerData.charinfo and Player.PlayerData.charinfo.phone == number then
            return Player
        end
    end

    return nil
end

function BFRCore.Functions.Notify(source, text, notifyType, length)
    if not source or tonumber(source) == 0 then
        print(type(text) == 'table' and json.encode(text) or tostring(text))
        return
    end

    TriggerClientEvent('BFRCore:Notify', tonumber(source), text, notifyType or Config.Notify.DefaultType, length or Config.Notify.DefaultLength)
end

function BFRCore.Functions.Kick(source, reason)
    if not source or tonumber(source) == 0 then
        return false
    end

    DropPlayer(tonumber(source), reason or _L('core.disconnected'))

    return true
end

function BFRCore.Functions.BanPlayer(source, reason, expiresAt, bannedBy)
    source = tonumber(source)

    if not source or source == 0 then
        return false
    end

    local license = BFRCore.Functions.GetIdentifier(source, Config.Server.IdentifierType)

    if not license then
        return false
    end

    BFRCore.Database.CreateBan(license, reason, expiresAt, bannedBy)
    DropPlayer(source, reason or _L('core.banned_default'))

    return true
end

function BFRCore.Functions.Unban(license)
    if not license then
        return false
    end

    BFRCore.Database.Unban(license)

    return true
end

function BFRCore.Functions.SetPlayerBucket(source, bucket)
    SetPlayerRoutingBucket(tonumber(source), tonumber(bucket) or 0)
end

function BFRCore.Functions.GetPlayerBucket(source)
    return GetPlayerRoutingBucket(tonumber(source))
end

function BFRCore.Functions.SetEntityBucket(entity, bucket)
    SetEntityRoutingBucket(entity, tonumber(bucket) or 0)
end

function BFRCore.Functions.Save(source)
    local Player = BFRCore.Functions.GetPlayer(source)

    if not Player then
        return false
    end

    Player.Functions.Save()

    return true
end

function BFRCore.Functions.SavePlayers()
    local count = 0

    for _, Player in pairs(BFRCore.Players) do
        Player.Functions.Save()
        count = count + 1
    end

    return count
end

function BFRCore.Functions.GetCoreObject()
    return BFRCore
end
