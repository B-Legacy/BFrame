BFRCore = BFRCore or {}

math.randomseed(os.time())

local function isWhitelisted(source)
    local identifiers = GetPlayerIdentifiers(source) or {}

    for _, identifier in ipairs(identifiers) do
        if BFRCore.Shared.TableContains(Config.Server.WhitelistedIdentifiers, identifier) then
            return true
        end
    end

    return false
end

local function playerHasItem(Player, itemName, amount)
    return Player.Functions.HasItem(itemName, amount)
end

AddEventHandler('playerConnecting', function(_, _, deferrals)
    local source = source
    deferrals.defer()

    CreateThread(function()
        Wait(0)

        if Config.Server.Closed and not isWhitelisted(source) then
            deferrals.done(_L('core.server_closed', Config.Server.ClosedReason or _L('core.closed_reason')))
            return
        end

        local license = BFRCore.Functions.GetIdentifier(source, Config.Server.IdentifierType)

        if not license then
            deferrals.done(_L('core.missing_identifier'))
            return
        end

        local ban = BFRCore.Database.FetchBan(license)

        if ban then
            deferrals.done(_L('core.banned', ban.reason or _L('core.no_reason')))
            return
        end

        deferrals.done()
    end)
end)

AddEventHandler('playerJoining', function()
    local source = source

    if not Config.Server.AutoLogin then
        return
    end

    SetTimeout(1000, function()
        if GetPlayerName(source) and not BFRCore.Functions.GetPlayer(source) then
            BFRCore.Player.Login(source)
        end
    end)
end)

AddEventHandler('playerDropped', function(reason)
    local source = source
    local Player = BFRCore.Functions.GetPlayer(source)

    if not Player then
        return
    end

    BFRCore.Players[source] = nil

    CreateThread(function()
        Player.Functions.Save()
        TriggerEvent('BFRCore:Server:OnPlayerDropped', source, Player, reason)

        if BFRCore.Functions.UnloadPlayerPermissions then
            BFRCore.Functions.UnloadPlayerPermissions(source)
        end
    end)
end)

AddEventHandler('onResourceStart', function(resource)
    if resource ~= GetCurrentResourceName() then
        return
    end

    print(('[bfr_core] %s'):format(_L('core.started')))

    if Config.Server.AutoLogin then
        SetTimeout(1000, function()
            for _, source in ipairs(BFRCore.Functions.GetPlayers()) do
                if not BFRCore.Functions.GetPlayer(source) then
                    BFRCore.Player.Login(source)
                end
            end
        end)
    end
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then
        return
    end

    BFRCore.Functions.SavePlayers()
end)

CreateThread(function()
    while true do
        Wait((Config.Server.SaveInterval or 10) * 60000)
        BFRCore.Functions.SavePlayers()
    end
end)

BFRCore.Functions.CreateCallback('BFRCore:Server:GetPlayerData', function(source, callback)
    local Player = BFRCore.Functions.GetPlayer(source)
    callback(Player and Player.PlayerData or nil)
end)

BFRCore.Functions.CreateCallback('BFRCore:Server:HasItem', function(source, callback, itemName, amount)
    local Player = BFRCore.Functions.GetPlayer(source)
    callback(Player and playerHasItem(Player, itemName, amount) or false)
end)

exports('GetCoreObject', function()
    return BFRCore
end)

AddEventHandler('BFRCore:GetObject', function(callback)
    callback(BFRCore)
end)

AddEventHandler('BFRCore:GetCoreObject', function(callback)
    callback(BFRCore)
end)
