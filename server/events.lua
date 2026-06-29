BFRCore = BFRCore or {}

local function cleanPosition(position)
    if type(position) ~= 'table' then
        return nil
    end

    local x = tonumber(position.x)
    local y = tonumber(position.y)
    local z = tonumber(position.z)

    if not x or not y or not z then
        return nil
    end

    return {
        x = x,
        y = y,
        z = z,
        w = tonumber(position.w or position.heading) or 0.0
    }
end

RegisterNetEvent('BFRCore:Server:RequestPlayerData', function()
    local source = source
    local Player = BFRCore.Functions.GetPlayer(source)

    if not Player and Config.Server.AutoLogin then
        BFRCore.Player.Login(source)
        Player = BFRCore.Functions.GetPlayer(source)
    end

    if Player then
        TriggerClientEvent('BFRCore:Client:OnPlayerLoaded', source, Player.PlayerData)
        TriggerClientEvent('BFRCore:Player:SetPlayerData', source, Player.PlayerData)
        BFRCore.Commands.Refresh(source)
    end
end)

RegisterNetEvent('BFRCore:Server:UpdatePlayerPosition', function(position)
    local Player = BFRCore.Functions.GetPlayer(source)

    if not Player then
        return
    end

    position = cleanPosition(position)

    if position then
        Player.Functions.SetPosition(position, false)
    end
end)

RegisterNetEvent('BFRCore:Server:SetMetaData', function(key, value)
    local Player = BFRCore.Functions.GetPlayer(source)

    if not Player then
        return
    end

    if not Config.Player.ClientWritableMetadata[key] then
        BFRCore.Functions.Notify(source, _L('core.invalid_metadata'), 'error')
        return
    end

    Player.Functions.SetMetaData(key, value)
end)

RegisterNetEvent('BFRCore:Server:SavePlayer', function()
    local Player = BFRCore.Functions.GetPlayer(source)

    if not Player then
        return
    end

    Player.Functions.Save()
    BFRCore.Functions.Notify(source, _L('core.saved'), 'success')
end)
