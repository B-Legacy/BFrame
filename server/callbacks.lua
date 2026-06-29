BFRCore = BFRCore or {}
BFRCore.ServerCallbacks = BFRCore.ServerCallbacks or {}
BFRCore.ClientCallbacks = BFRCore.ClientCallbacks or {}

local currentRequestId = 0

function BFRCore.Functions.CreateCallback(name, callback)
    BFRCore.ServerCallbacks[name] = callback
end

function BFRCore.Functions.TriggerClientCallback(source, name, callback, ...)
    currentRequestId = (currentRequestId + 1) % 65535
    BFRCore.ClientCallbacks[currentRequestId] = callback

    TriggerClientEvent('BFRCore:Client:TriggerClientCallback', source, name, currentRequestId, ...)
end

RegisterNetEvent('BFRCore:Server:TriggerCallback', function(name, requestId, ...)
    local source = source
    local callback = BFRCore.ServerCallbacks[name]

    if not callback then
        BFRCore.Debug(('Missing server callback: %s'):format(name))
        TriggerClientEvent('BFRCore:Client:TriggerCallback', source, requestId, nil)
        return
    end

    callback(source, function(...)
        TriggerClientEvent('BFRCore:Client:TriggerCallback', source, requestId, ...)
    end, ...)
end)

RegisterNetEvent('BFRCore:Server:TriggerClientCallback', function(requestId, ...)
    local callback = BFRCore.ClientCallbacks[requestId]

    if not callback then
        return
    end

    BFRCore.ClientCallbacks[requestId] = nil
    callback(...)
end)
