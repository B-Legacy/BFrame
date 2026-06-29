BFRCore = BFRCore or {}
BFRCore.UsableItems = BFRCore.UsableItems or {}

function BFRCore.Functions.CreateUseableItem(item, callback)
    BFRCore.UsableItems[item] = callback
end

function BFRCore.Functions.CreateUsableItem(item, callback)
    BFRCore.Functions.CreateUseableItem(item, callback)
end

function BFRCore.Functions.CanUseItem(item)
    return BFRCore.UsableItems[item] ~= nil
end

function BFRCore.Functions.UseItem(source, item)
    local itemName = type(item) == 'table' and item.name or item
    local callback = BFRCore.UsableItems[itemName]

    if not callback then
        return false
    end

    local Player = BFRCore.Functions.GetPlayer(source)
    if not Player or not Player.Functions.HasItem(itemName, 1) then
        return false
    end

    callback(source, item)

    return true
end

RegisterNetEvent('BFRCore:Server:UseItem', function(item)
    local source = source

    if not BFRCore.Functions.UseItem(source, item) then
        BFRCore.Functions.Notify(source, _L('core.item_not_usable'), 'error')
    end
end)

BFRCore.Functions.CreateUseableItem('water_bottle', function(source)
    local Player = BFRCore.Functions.GetPlayer(source)

    if not Player then
        return
    end

    if Player.Functions.RemoveItem('water_bottle', 1) then
        local thirst = math.min((tonumber(Player.Functions.GetMetaData('thirst')) or 0) + 25, 100)
        Player.Functions.SetMetaData('thirst', thirst)
    end
end)

BFRCore.Functions.CreateUseableItem('sandwich', function(source)
    local Player = BFRCore.Functions.GetPlayer(source)

    if not Player then
        return
    end

    if Player.Functions.RemoveItem('sandwich', 1) then
        local hunger = math.min((tonumber(Player.Functions.GetMetaData('hunger')) or 0) + 25, 100)
        Player.Functions.SetMetaData('hunger', hunger)
    end
end)

BFRCore.Functions.CreateUseableItem('bandage', function(source)
    local Player = BFRCore.Functions.GetPlayer(source)

    if not Player or Player.Functions.GetMetaData('isdead') then
        return
    end

    if Player.Functions.RemoveItem('bandage', 1) then
        TriggerClientEvent('BFRCore:Client:UseBandage', source)
    end
end)
