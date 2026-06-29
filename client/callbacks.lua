BFRCore = BFRCore or {}
BFRCore.ServerCallbacks = BFRCore.ServerCallbacks or {}
BFRCore.ClientCallbacks = BFRCore.ClientCallbacks or {}

local currentRequestId = 0

function BFRCore.Functions.TriggerCallback(name, callback, ...)
    currentRequestId = (currentRequestId + 1) % 65535
    BFRCore.ServerCallbacks[currentRequestId] = callback

    TriggerServerEvent('BFRCore:Server:TriggerCallback', name, currentRequestId, ...)
end

function BFRCore.Functions.CreateClientCallback(name, callback)
    BFRCore.ClientCallbacks[name] = callback
end

RegisterNetEvent('BFRCore:Client:TriggerCallback', function(requestId, ...)
    local callback = BFRCore.ServerCallbacks[requestId]

    if not callback then
        return
    end

    BFRCore.ServerCallbacks[requestId] = nil
    callback(...)
end)

RegisterNetEvent('BFRCore:Client:TriggerClientCallback', function(name, requestId, ...)
    local callback = BFRCore.ClientCallbacks[name]

    if not callback then
        TriggerServerEvent('BFRCore:Server:TriggerClientCallback', requestId, nil)
        return
    end

    callback(function(...)
        TriggerServerEvent('BFRCore:Server:TriggerClientCallback', requestId, ...)
    end, ...)
end)
