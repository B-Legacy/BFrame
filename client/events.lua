BFRCore = BFRCore or {}

RegisterNetEvent('BFRCore:Notify', function(text, notifyType, length)
    BFRCore.Functions.Notify(text, notifyType, length)
end)

RegisterNetEvent('BFRCore:Client:OnPlayerLoaded', function(playerData)
    BFRCore.PlayerData = playerData or {}
    BFRCore.PlayerLoaded = true
    TriggerEvent('BFRCore:Client:PlayerLoaded', BFRCore.PlayerData)
end)

RegisterNetEvent('BFRCore:Client:OnPlayerUnload', function()
    BFRCore.PlayerData = {}
    BFRCore.PlayerLoaded = false
    TriggerEvent('BFRCore:Client:PlayerUnloaded')
end)

RegisterNetEvent('BFRCore:Player:SetPlayerData', function(key, value)
    if type(key) == 'table' then
        BFRCore.PlayerData = key
    elseif key then
        BFRCore.PlayerData[key] = value
    end
end)

RegisterNetEvent('BFRCore:Client:UseBandage', function()
    local ped = PlayerPedId()

    if IsEntityDead(ped) then
        return
    end

    local maxHealth = GetEntityMaxHealth(ped)
    local health = GetEntityHealth(ped)

    SetEntityHealth(ped, math.min(health + 15, maxHealth))
end)

CreateThread(function()
    while true do
        Wait((Config.Player.PositionUpdateInterval or 30) * 1000)

        if BFRCore.PlayerLoaded then
            TriggerServerEvent('BFRCore:Server:UpdatePlayerPosition', BFRCore.Functions.GetCoords(PlayerPedId()))
        end
    end
end)

AddEventHandler('onClientResourceStart', function(resource)
    if resource ~= GetCurrentResourceName() then
        return
    end

    TriggerServerEvent('BFRCore:Server:RequestPlayerData')
end)
