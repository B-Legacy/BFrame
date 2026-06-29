BFRCore = BFRCore or {}
BFRCore.Functions = BFRCore.Functions or {}
BFRCore.PlayerData = BFRCore.PlayerData or {}
BFRCore.PlayerLoaded = BFRCore.PlayerLoaded or false

local function toVector3(coords)
    if type(coords) == 'vector3' then
        return coords
    end

    return vector3(coords.x, coords.y, coords.z)
end

function BFRCore.Functions.GetPlayerData(callback)
    if callback then
        callback(BFRCore.PlayerData)
    end

    return BFRCore.PlayerData
end

function BFRCore.Functions.Notify(text, notifyType, length)
    local message = text

    if type(message) == 'table' then
        message = message.text or message.caption or json.encode(message)
    end

    notifyType = notifyType or 'primary'
    local prefix = ''

    if notifyType == 'success' then
        prefix = '~g~[ÉXITO] ~s~'
    elseif notifyType == 'error' then
        prefix = '~r~[ERROR] ~s~'
    elseif notifyType == 'warning' then
        prefix = '~y~[AVISO] ~s~'
    elseif notifyType == 'primary' then
        prefix = '~b~[INFO] ~s~'
    end

    message = prefix .. tostring(message)

    BeginTextCommandThefeedPost('STRING')
    for i = 1, #message, 99 do
        AddTextComponentSubstringPlayerName(message:sub(i, i + 98))
    end
    EndTextCommandThefeedPostTicker(false, true)

    if length then
        Wait(0)
    end
end

function BFRCore.Functions.GetCoords(entity)
    entity = entity or PlayerPedId()

    local coords = GetEntityCoords(entity)

    return {
        x = coords.x,
        y = coords.y,
        z = coords.z,
        w = GetEntityHeading(entity)
    }
end

function BFRCore.Functions.DrawText3D(coords, text)
    SetDrawOrigin(coords.x, coords.y, coords.z, 0)
    SetTextScale(0.35, 0.35)
    SetTextFont(4)
    SetTextProportional(1)
    SetTextColour(255, 255, 255, 215)
    SetTextCentre(true)
    BeginTextCommandDisplayText('STRING')
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayText(0.0, 0.0)
    ClearDrawOrigin()
end

function BFRCore.Functions.GetPlayersFromCoords(coords, distance)
    coords = coords and toVector3(coords) or GetEntityCoords(PlayerPedId())
    distance = distance or 5.0

    local players = {}

    for _, player in ipairs(GetActivePlayers()) do
        local ped = GetPlayerPed(player)
        local targetCoords = GetEntityCoords(ped)

        if #(targetCoords - coords) <= distance then
            players[#players + 1] = player
        end
    end

    return players
end

function BFRCore.Functions.GetClosestPlayer(coords)
    coords = coords and toVector3(coords) or GetEntityCoords(PlayerPedId())

    local closestPlayer = -1
    local closestDistance = -1

    for _, player in ipairs(GetActivePlayers()) do
        if player ~= PlayerId() then
            local ped = GetPlayerPed(player)
            local distance = #(GetEntityCoords(ped) - coords)

            if closestDistance == -1 or distance < closestDistance then
                closestPlayer = player
                closestDistance = distance
            end
        end
    end

    return closestPlayer, closestDistance
end

function BFRCore.Functions.LoadModel(model)
    local modelHash = type(model) == 'number' and model or GetHashKey(model)

    if not IsModelInCdimage(modelHash) then
        return false
    end

    RequestModel(modelHash)

    local timeout = GetGameTimer() + 5000

    while not HasModelLoaded(modelHash) do
        Wait(10)

        if GetGameTimer() > timeout then
            return false
        end
    end

    return modelHash
end

function BFRCore.Functions.LoadAnimDict(dict)
    RequestAnimDict(dict)

    local timeout = GetGameTimer() + 5000

    while not HasAnimDictLoaded(dict) do
        Wait(10)

        if GetGameTimer() > timeout then
            return false
        end
    end

    return true
end

function BFRCore.Functions.RequestControl(entity)
    if not DoesEntityExist(entity) then
        return false
    end

    local timeout = GetGameTimer() + 2000
    NetworkRequestControlOfEntity(entity)

    while not NetworkHasControlOfEntity(entity) do
        Wait(10)
        NetworkRequestControlOfEntity(entity)

        if GetGameTimer() > timeout then
            return false
        end
    end

    return true
end

function BFRCore.Functions.SpawnVehicle(model, callback, coords, isNetworked)
    local modelHash = BFRCore.Functions.LoadModel(model)

    if not modelHash then
        return nil
    end

    coords = coords or BFRCore.Functions.GetCoords(PlayerPedId())
    isNetworked = isNetworked ~= false

    local vehicle = CreateVehicle(modelHash, coords.x, coords.y, coords.z, coords.w or 0.0, isNetworked, false)

    SetVehicleHasBeenOwnedByPlayer(vehicle, true)
    SetEntityAsMissionEntity(vehicle, true, true)
    SetModelAsNoLongerNeeded(modelHash)

    if isNetworked then
        local netId = NetworkGetNetworkIdFromEntity(vehicle)
        SetNetworkIdCanMigrate(netId, true)
    end

    if callback then
        callback(vehicle)
    end

    return vehicle
end

function BFRCore.Functions.DeleteVehicle(vehicle)
    if not DoesEntityExist(vehicle) then
        return false
    end

    BFRCore.Functions.RequestControl(vehicle)
    SetEntityAsMissionEntity(vehicle, true, true)
    DeleteVehicle(vehicle)

    return not DoesEntityExist(vehicle)
end

function BFRCore.Functions.GetPlate(vehicle)
    if not DoesEntityExist(vehicle) then
        return nil
    end

    return BFRCore.Shared.Trim(GetVehicleNumberPlateText(vehicle))
end

function BFRCore.Functions.GetVehicleProperties(vehicle)
    if not DoesEntityExist(vehicle) then
        return nil
    end

    local color1, color2 = GetVehicleColours(vehicle)
    local pearlescentColor, wheelColor = GetVehicleExtraColours(vehicle)
    local neonR, neonG, neonB = GetVehicleNeonLightsColour(vehicle)
    local smokeR, smokeG, smokeB = GetVehicleTyreSmokeColor(vehicle)
    local extras = {}

    for id = 0, 14 do
        if DoesExtraExist(vehicle, id) then
            local enabled = IsVehicleExtraTurnedOn(vehicle, id)
            extras[tostring(id)] = enabled == true or enabled == 1
        end
    end

    return {
        model = GetEntityModel(vehicle),
        plate = BFRCore.Functions.GetPlate(vehicle),
        plateIndex = GetVehicleNumberPlateTextIndex(vehicle),
        bodyHealth = BFRCore.Shared.Round(GetVehicleBodyHealth(vehicle), 1),
        engineHealth = BFRCore.Shared.Round(GetVehicleEngineHealth(vehicle), 1),
        tankHealth = BFRCore.Shared.Round(GetVehiclePetrolTankHealth(vehicle), 1),
        fuelLevel = BFRCore.Shared.Round(GetVehicleFuelLevel(vehicle), 1),
        dirtLevel = BFRCore.Shared.Round(GetVehicleDirtLevel(vehicle), 1),
        color1 = color1,
        color2 = color2,
        pearlescentColor = pearlescentColor,
        wheelColor = wheelColor,
        wheels = GetVehicleWheelType(vehicle),
        windowTint = GetVehicleWindowTint(vehicle),
        neonEnabled = {
            IsVehicleNeonLightEnabled(vehicle, 0),
            IsVehicleNeonLightEnabled(vehicle, 1),
            IsVehicleNeonLightEnabled(vehicle, 2),
            IsVehicleNeonLightEnabled(vehicle, 3)
        },
        neonColor = { neonR, neonG, neonB },
        tyreSmokeColor = { smokeR, smokeG, smokeB },
        extras = extras,
        modEngine = GetVehicleMod(vehicle, 11),
        modBrakes = GetVehicleMod(vehicle, 12),
        modTransmission = GetVehicleMod(vehicle, 13),
        modSuspension = GetVehicleMod(vehicle, 15),
        modArmor = GetVehicleMod(vehicle, 16),
        modTurbo = IsToggleModOn(vehicle, 18),
        modXenon = IsToggleModOn(vehicle, 22)
    }
end

function BFRCore.Functions.SetVehicleProperties(vehicle, props)
    if not DoesEntityExist(vehicle) or type(props) ~= 'table' then
        return false
    end

    SetVehicleModKit(vehicle, 0)

    if props.plate then
        SetVehicleNumberPlateText(vehicle, props.plate)
    end

    if props.plateIndex then
        SetVehicleNumberPlateTextIndex(vehicle, props.plateIndex)
    end

    if props.bodyHealth then
        SetVehicleBodyHealth(vehicle, props.bodyHealth + 0.0)
    end

    if props.engineHealth then
        SetVehicleEngineHealth(vehicle, props.engineHealth + 0.0)
    end

    if props.tankHealth then
        SetVehiclePetrolTankHealth(vehicle, props.tankHealth + 0.0)
    end

    if props.fuelLevel then
        SetVehicleFuelLevel(vehicle, props.fuelLevel + 0.0)
    end

    if props.dirtLevel then
        SetVehicleDirtLevel(vehicle, props.dirtLevel + 0.0)
    end

    if props.color1 or props.color2 then
        local currentColor1, currentColor2 = GetVehicleColours(vehicle)
        SetVehicleColours(vehicle, props.color1 or currentColor1, props.color2 or currentColor2)
    end

    if props.pearlescentColor or props.wheelColor then
        local currentPearl, currentWheel = GetVehicleExtraColours(vehicle)
        SetVehicleExtraColours(vehicle, props.pearlescentColor or currentPearl, props.wheelColor or currentWheel)
    end

    if props.wheels then
        SetVehicleWheelType(vehicle, props.wheels)
    end

    if props.windowTint then
        SetVehicleWindowTint(vehicle, props.windowTint)
    end

    if props.neonEnabled then
        for index = 1, 4 do
            SetVehicleNeonLightEnabled(vehicle, index - 1, props.neonEnabled[index] == true)
        end
    end

    if props.neonColor then
        SetVehicleNeonLightsColour(vehicle, props.neonColor[1] or 255, props.neonColor[2] or 255, props.neonColor[3] or 255)
    end

    if props.tyreSmokeColor then
        SetVehicleTyreSmokeColor(vehicle, props.tyreSmokeColor[1] or 255, props.tyreSmokeColor[2] or 255, props.tyreSmokeColor[3] or 255)
    end

    if props.extras then
        for id, enabled in pairs(props.extras) do
            if DoesExtraExist(vehicle, tonumber(id)) then
                SetVehicleExtra(vehicle, tonumber(id), enabled and 0 or 1)
            end
        end
    end

    if props.modEngine then
        SetVehicleMod(vehicle, 11, props.modEngine, false)
    end

    if props.modBrakes then
        SetVehicleMod(vehicle, 12, props.modBrakes, false)
    end

    if props.modTransmission then
        SetVehicleMod(vehicle, 13, props.modTransmission, false)
    end

    if props.modSuspension then
        SetVehicleMod(vehicle, 15, props.modSuspension, false)
    end

    if props.modArmor then
        SetVehicleMod(vehicle, 16, props.modArmor, false)
    end

    if props.modTurbo ~= nil then
        ToggleVehicleMod(vehicle, 18, props.modTurbo == true)
    end

    if props.modXenon ~= nil then
        ToggleVehicleMod(vehicle, 22, props.modXenon == true)
    end

    return true
end

function BFRCore.Functions.HasItem(itemName, callback, amount)
    if callback then
        BFRCore.Functions.TriggerCallback('BFRCore:Server:HasItem', callback, itemName, amount)
        return
    end

    local promise = promise.new()

    BFRCore.Functions.TriggerCallback('BFRCore:Server:HasItem', function(result)
        promise:resolve(result)
    end, itemName, amount)

    return Citizen.Await(promise)
end
