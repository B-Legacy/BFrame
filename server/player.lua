BFRCore = BFRCore or {}
BFRCore.Player = BFRCore.Player or {}

local function normalizeMoney(playerData)
    playerData.money = playerData.money or {}

    for moneyType in pairs(Config.Player.MoneyTypes) do
        playerData.money[moneyType] = tonumber(playerData.money[moneyType]) or 0
    end
end

local function normalizeJob(playerData)
    local job = playerData.job or {}
    local grade = job.grade and job.grade.level or 0
    local baseJob = BFRCore.Shared.BuildJob(job.name, grade) or BFRCore.Shared.BuildJob('unemployed', 0)

    playerData.job = BFRCore.Shared.MergeWithDefaults(baseJob, job)
end

local function normalizeGang(playerData)
    local gang = playerData.gang or {}
    local grade = gang.grade and gang.grade.level or 0
    local baseGang = BFRCore.Shared.BuildGang(gang.name, grade) or BFRCore.Shared.BuildGang('none', 0)

    playerData.gang = BFRCore.Shared.MergeWithDefaults(baseGang, gang)
end

function BFRCore.Player.CreateCitizenId()
    local citizenid = nil

    repeat
        citizenid = ('%s%s'):format(BFRCore.Shared.RandomStr(3), BFRCore.Shared.RandomInt(5))
    until not BFRCore.Database.IsCitizenIdTaken(citizenid)

    return citizenid
end

function BFRCore.Player.CreatePlayer(playerData)
    local Player = {}
    Player.Offline = not playerData.source or playerData.source == 0
    Player.PlayerData = BFRCore.Shared.GetDefaultPlayerData(playerData.source, playerData)
    Player.Functions = {}

    normalizeMoney(Player.PlayerData)
    normalizeJob(Player.PlayerData)
    normalizeGang(Player.PlayerData)

    local function triggerClient(eventName, ...)
        if Player.Offline or not Player.PlayerData.source or Player.PlayerData.source == 0 then
            return
        end

        TriggerClientEvent(eventName, Player.PlayerData.source, ...)
    end

    function Player.Functions.UpdatePlayerData()
        if Player.Offline or not Player.PlayerData.source or Player.PlayerData.source == 0 then
            return
        end

        TriggerEvent('BFRCore:Player:SetPlayerData', Player.PlayerData.source, Player.PlayerData)
        TriggerClientEvent('BFRCore:Player:SetPlayerData', Player.PlayerData.source, Player.PlayerData)
    end

    function Player.Functions.SetPlayerData(key, value)
        if not key then
            return false
        end

        Player.PlayerData[key] = value
        Player.Functions.UpdatePlayerData()

        return true
    end

    function Player.Functions.SetMetaData(key, value)
        if not key then
            return false
        end

        Player.PlayerData.metadata = Player.PlayerData.metadata or {}
        Player.PlayerData.metadata[key] = value
        Player.Functions.UpdatePlayerData()
        TriggerEvent('BFRCore:Server:OnMetaDataUpdate', Player.PlayerData.source, key, value)

        return true
    end

    function Player.Functions.GetMetaData(key)
        Player.PlayerData.metadata = Player.PlayerData.metadata or {}

        return Player.PlayerData.metadata[key]
    end

    function Player.Functions.AddRep(repType, amount)
        amount = tonumber(amount) or 0
        Player.PlayerData.metadata.rep = Player.PlayerData.metadata.rep or {}
        Player.PlayerData.metadata.rep[repType] = (tonumber(Player.PlayerData.metadata.rep[repType]) or 0) + amount
        Player.Functions.UpdatePlayerData()
    end

    function Player.Functions.RemoveRep(repType, amount)
        amount = tonumber(amount) or 0
        Player.PlayerData.metadata.rep = Player.PlayerData.metadata.rep or {}
        Player.PlayerData.metadata.rep[repType] = math.max((tonumber(Player.PlayerData.metadata.rep[repType]) or 0) - amount, 0)
        Player.Functions.UpdatePlayerData()
    end

    function Player.Functions.GetMoney(moneyType)
        if not Config.Player.MoneyTypes[moneyType] then
            return false
        end

        return tonumber(Player.PlayerData.money[moneyType]) or 0
    end

    function Player.Functions.SetMoney(moneyType, amount, reason)
        if not Config.Player.MoneyTypes[moneyType] then
            return false
        end

        amount = BFRCore.Shared.Round(tonumber(amount) or 0, 2)

        if amount < 0 and not Config.Player.AllowNegativeMoney[moneyType] then
            return false
        end

        local oldAmount = tonumber(Player.PlayerData.money[moneyType]) or 0
        Player.PlayerData.money[moneyType] = amount
        Player.Functions.UpdatePlayerData()

        TriggerEvent('BFRCore:Server:OnMoneyChange', Player.PlayerData.source, moneyType, amount, 'set', reason, oldAmount)
        triggerClient('BFRCore:Client:OnMoneyChange', moneyType, amount, 'set', reason, oldAmount)

        return true
    end

    function Player.Functions.AddMoney(moneyType, amount, reason)
        amount = BFRCore.Shared.Round(tonumber(amount) or 0, 2)

        if amount <= 0 then
            return false
        end

        local current = Player.Functions.GetMoney(moneyType)

        if current == false then
            return false
        end

        local newAmount = current + amount
        Player.PlayerData.money[moneyType] = newAmount
        Player.Functions.UpdatePlayerData()

        TriggerEvent('BFRCore:Server:OnMoneyChange', Player.PlayerData.source, moneyType, amount, 'add', reason, current)
        triggerClient('BFRCore:Client:OnMoneyChange', moneyType, amount, 'add', reason, current)

        return true
    end

    function Player.Functions.RemoveMoney(moneyType, amount, reason)
        amount = BFRCore.Shared.Round(tonumber(amount) or 0, 2)

        if amount <= 0 then
            return false
        end

        local current = Player.Functions.GetMoney(moneyType)

        if current == false then
            return false
        end

        local newAmount = current - amount

        if newAmount < 0 and not Config.Player.AllowNegativeMoney[moneyType] then
            return false
        end

        Player.PlayerData.money[moneyType] = newAmount
        Player.Functions.UpdatePlayerData()

        TriggerEvent('BFRCore:Server:OnMoneyChange', Player.PlayerData.source, moneyType, amount, 'remove', reason, current)
        triggerClient('BFRCore:Client:OnMoneyChange', moneyType, amount, 'remove', reason, current)

        return true
    end

    function Player.Functions.SetJob(jobName, gradeLevel)
        local job = BFRCore.Shared.BuildJob(jobName, gradeLevel)

        if not job then
            return false
        end

        Player.PlayerData.job = job
        Player.Functions.UpdatePlayerData()
        TriggerEvent('BFRCore:Server:OnJobUpdate', Player.PlayerData.source, job)
        triggerClient('BFRCore:Client:OnJobUpdate', job)

        return true
    end

    function Player.Functions.SetGang(gangName, gradeLevel)
        local gang = BFRCore.Shared.BuildGang(gangName, gradeLevel)

        if not gang then
            return false
        end

        Player.PlayerData.gang = gang
        Player.Functions.UpdatePlayerData()
        TriggerEvent('BFRCore:Server:OnGangUpdate', Player.PlayerData.source, gang)
        triggerClient('BFRCore:Client:OnGangUpdate', gang)

        return true
    end

    function Player.Functions.SetJobDuty(onDuty)
        Player.PlayerData.job.onduty = onDuty == true
        Player.Functions.UpdatePlayerData()
        TriggerEvent('BFRCore:Server:SetDuty', Player.PlayerData.source, Player.PlayerData.job.onduty)
        triggerClient('BFRCore:Client:SetDuty', Player.PlayerData.job.onduty)
    end

    function Player.Functions.SetPosition(position, updateClient)
        if type(position) ~= 'table' then
            return false
        end

        Player.PlayerData.position = {
            x = tonumber(position.x) or Player.PlayerData.position.x,
            y = tonumber(position.y) or Player.PlayerData.position.y,
            z = tonumber(position.z) or Player.PlayerData.position.z,
            w = tonumber(position.w or position.heading) or Player.PlayerData.position.w or 0.0
        }

        if updateClient ~= false then
            Player.Functions.UpdatePlayerData()
        end

        return true
    end
    function Player.Functions.AddItem(itemName, amount, slot, info)
        amount = tonumber(amount) or 1
        itemName = itemName:lower()
        local itemInfo = BFRCore.Shared.Items[itemName]

        if not itemInfo then
            return false
        end

        Player.PlayerData.items = Player.PlayerData.items or {}

        local slotFound = nil
        if slot then
            local strSlot = tostring(slot)
            if not Player.PlayerData.items[strSlot] and not Player.PlayerData.items[slot] then
                slotFound = strSlot
            end
        else
            -- Find first free slot or stack
            local maxSlots = 40
            for i = 1, maxSlots do
                local strI = tostring(i)
                local currentItem = Player.PlayerData.items[strI] or Player.PlayerData.items[i]
                if not currentItem then
                    if not slotFound then slotFound = strI end
                elseif currentItem.name == itemName and not itemInfo.unique then
                    currentItem.amount = (currentItem.amount or 0) + amount
                    Player.Functions.UpdatePlayerData()
                    return true
                end
            end
        end

        if slotFound then
            Player.PlayerData.items[slotFound] = {
                name = itemName,
                amount = amount,
                info = info or {},
                label = itemInfo.label,
                description = itemInfo.description or '',
                weight = itemInfo.weight or 0,
                type = itemInfo.type or 'item',
                unique = itemInfo.unique or false,
                useable = itemInfo.useable or false,
                image = itemInfo.image or '',
                slot = tonumber(slotFound) or slotFound
            }
            Player.Functions.UpdatePlayerData()
            return true
        end

        return false
    end

    function Player.Functions.RemoveItem(itemName, amount, slot)
        amount = tonumber(amount) or 1
        itemName = itemName:lower()

        Player.PlayerData.items = Player.PlayerData.items or {}

        if slot then
            local strSlot = tostring(slot)
            local item = Player.PlayerData.items[strSlot] or Player.PlayerData.items[slot]
            if item and item.name == itemName then
                if item.amount > amount then
                    item.amount = item.amount - amount
                    Player.Functions.UpdatePlayerData()
                    return true
                else
                    Player.PlayerData.items[strSlot] = nil
                    Player.PlayerData.items[slot] = nil
                    Player.Functions.UpdatePlayerData()
                    return true
                end
            end
        else
            -- Remove from stacks
            local amountToRemove = amount
            for k, item in pairs(Player.PlayerData.items) do
                if item and item.name == itemName then
                    if item.amount > amountToRemove then
                        item.amount = item.amount - amountToRemove
                        Player.Functions.UpdatePlayerData()
                        return true
                    else
                        amountToRemove = amountToRemove - item.amount
                        Player.PlayerData.items[k] = nil
                    end
                end
                if amountToRemove <= 0 then
                    break
                end
            end
            if amountToRemove <= 0 then
                Player.Functions.UpdatePlayerData()
                return true
            end
        end

        return false
    end

    function Player.Functions.HasItem(itemName, amount)
        amount = tonumber(amount) or 1
        itemName = itemName:lower()
        local count = 0
        Player.PlayerData.items = Player.PlayerData.items or {}

        for _, item in pairs(Player.PlayerData.items) do
            if item and item.name == itemName then
                count = count + (tonumber(item.amount or item.count) or 1)
            end
        end

        return count >= amount
    end

    function Player.Functions.GetItemByName(itemName)
        itemName = itemName:lower()
        Player.PlayerData.items = Player.PlayerData.items or {}
        for _, item in pairs(Player.PlayerData.items) do
            if item and item.name == itemName then
                return item
            end
        end
        return nil
    end

    function Player.Functions.GetItemBySlot(slot)
        local strSlot = tostring(slot)
        return Player.PlayerData.items and (Player.PlayerData.items[strSlot] or Player.PlayerData.items[slot]) or nil
    end

    function Player.Functions.ClearInventory()
        Player.PlayerData.items = {}
        Player.Functions.UpdatePlayerData()
    end

    function Player.Functions.Save()
        if not Player.PlayerData.citizenid then
            return false
        end

        if Player.PlayerData.source and Player.PlayerData.source > 0 then
            Player.PlayerData.name = GetPlayerName(Player.PlayerData.source) or Player.PlayerData.name
        end

        BFRCore.Database.SavePlayer(Player.PlayerData)
        TriggerEvent('BFRCore:Server:OnPlayerSaved', Player.PlayerData.source, Player.PlayerData)

        return true
    end

    function Player.Functions.Logout()
        return BFRCore.Player.Logout(Player.PlayerData.source)
    end

    return Player
end

function BFRCore.Player.Login(source, citizenid, newData)
    source = tonumber(source)

    if not source or source <= 0 then
        return false
    end

    local license = BFRCore.Functions.GetIdentifier(source, Config.Server.IdentifierType)

    if not license then
        DropPlayer(source, _L('core.missing_identifier'))
        return false
    end

    local playerData = nil

    if citizenid then
        playerData = BFRCore.Database.FetchPlayerByCitizenId(citizenid)

        if playerData and playerData.license ~= license then
            return false
        end
    else
        local characters = BFRCore.Database.FetchPlayersByLicense(license)
        playerData = characters and characters[1] or nil
    end

    if not playerData then
        if not Config.Server.AutoCreateCharacter and not newData then
            return false
        end

        playerData = BFRCore.Shared.GetDefaultPlayerData(source, newData or {})
        playerData.citizenid = playerData.citizenid or BFRCore.Player.CreateCitizenId()
        playerData.license = license
        playerData.name = GetPlayerName(source) or playerData.name

        BFRCore.Database.CreatePlayer(playerData)
        TriggerEvent('BFRCore:Server:OnPlayerCreated', source, playerData)
    end

    playerData.source = source
    playerData.license = license
    playerData.name = GetPlayerName(source) or playerData.name

    local Player = BFRCore.Player.CreatePlayer(playerData)
    BFRCore.Players[source] = Player

    if BFRCore.Functions.LoadPlayerPermissions then
        BFRCore.Functions.LoadPlayerPermissions(source)
    end

    Player.Functions.UpdatePlayerData()
    TriggerEvent('BFRCore:Server:OnPlayerLoaded', source, Player)
    TriggerClientEvent('BFRCore:Client:OnPlayerLoaded', source, Player.PlayerData)

    return true, Player
end

function BFRCore.Player.GetOfflinePlayer(citizenid)
    local playerData = BFRCore.Database.FetchPlayerByCitizenId(citizenid)

    if not playerData then
        return nil
    end

    playerData.source = 0
    local Player = BFRCore.Player.CreatePlayer(playerData)
    Player.Offline = true

    return Player
end

function BFRCore.Player.Logout(source)
    source = tonumber(source)
    local Player = BFRCore.Functions.GetPlayer(source)

    if not Player then
        return false
    end

    Player.Functions.Save()
    TriggerClientEvent('BFRCore:Client:OnPlayerUnload', source)
    TriggerEvent('BFRCore:Server:OnPlayerUnload', source, Player)

    if BFRCore.Functions.UnloadPlayerPermissions then
        BFRCore.Functions.UnloadPlayerPermissions(source)
    end

    BFRCore.Players[source] = nil

    return true
end
