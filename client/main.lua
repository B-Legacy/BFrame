BFRCore = BFRCore or {}

AddEventHandler('BFRCore:GetObject', function(callback)
    callback(BFRCore)
end)

AddEventHandler('BFRCore:GetCoreObject', function(callback)
    callback(BFRCore)
end)

exports('GetCoreObject', function()
    return BFRCore
end)
