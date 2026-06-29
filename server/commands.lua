BFRCore = BFRCore or {}
BFRCore.Commands = BFRCore.Commands or {}
BFRCore.Commands.List = BFRCore.Commands.List or {}

local function parseValue(value)
    if value == 'true' then
        return true
    end

    if value == 'false' then
        return false
    end

    local number = tonumber(value)

    if number ~= nil then
        return number
    end

    return value
end

local function sendSuggestion(source, name, command)
    if not Config.Commands.Suggestions or source == 0 then
        return
    end

    TriggerClientEvent('chat:addSuggestion', source, '/' .. name, command.help, command.arguments)
end

local function commandArg(key)
    return {
        name = _L(('command_args.%s.name'):format(key)),
        help = _L(('command_args.%s.help'):format(key))
    }
end

function BFRCore.Commands.Add(name, help, arguments, argsRequired, callback, permission)
    name = name:lower()
    permission = permission or Config.Server.DefaultPermission

    BFRCore.Commands.List[name] = {
        name = name,
        help = help,
        arguments = arguments or {},
        argsRequired = argsRequired,
        callback = callback,
        permission = permission
    }

    RegisterCommand(name, function(source, args, raw)
        local command = BFRCore.Commands.List[name]

        if source == 0 and not Config.Commands.AllowConsole then
            return
        end

        if source ~= 0 and not BFRCore.Functions.HasPermission(source, command.permission) then
            BFRCore.Functions.Notify(source, _L('core.no_permission'), 'error')
            return
        end

        if command.argsRequired and #args < #command.arguments then
            BFRCore.Functions.Notify(source, _L('commands.missing_args'), 'error')
            return
        end

        command.callback(source, args, raw)
    end, false)

    for _, source in ipairs(BFRCore.Functions.GetPlayers()) do
        sendSuggestion(source, name, BFRCore.Commands.List[name])
    end
end

function BFRCore.Commands.Refresh(source)
    source = tonumber(source)

    if not source or source == 0 then
        return
    end

    for name, command in pairs(BFRCore.Commands.List) do
        if BFRCore.Functions.HasPermission(source, command.permission) then
            sendSuggestion(source, name, command)
        end
    end
end

if Config.Commands.EnableLogout then
    BFRCore.Commands.Add('logout', _L('commands.logout'), {}, false, function(source)
        if source == 0 then
            print(_L('console.command_ingame_only'))
            return
        end

        if BFRCore.Player.Logout(source) then
            BFRCore.Functions.Notify(source, _L('core.player_logged_out'), 'success')
        end
    end, Config.Server.DefaultPermission)
end

BFRCore.Commands.Add('save', _L('commands.save'), {}, false, function(source)
    if source == 0 then
        print(_L('console.saveall_only'))
        return
    end

    if BFRCore.Functions.Save(source) then
        BFRCore.Functions.Notify(source, _L('core.saved'), 'success')
    end
end, Config.Server.DefaultPermission)

BFRCore.Commands.Add('saveall', _L('commands.saveall'), {}, false, function(source)
    local count = BFRCore.Functions.SavePlayers()
    local message = ('%s (%s)'):format(_L('core.save_all'), count)

    if source == 0 then
        print(message)
    else
        BFRCore.Functions.Notify(source, message, 'success')
    end
end, 'admin')

BFRCore.Commands.Add('setmoney', _L('commands.setmoney'), {
    commandArg('player_id'),
    commandArg('money_type'),
    commandArg('amount')
}, true, function(source, args)
    local target = tonumber(args[1])
    local moneyType = args[2]
    local amount = tonumber(args[3])
    local Player = BFRCore.Functions.GetPlayer(target)

    if not Player then
        BFRCore.Functions.Notify(source, _L('core.player_not_found'), 'error')
        return
    end

    if not amount then
        BFRCore.Functions.Notify(source, _L('core.invalid_amount'), 'error')
        return
    end

    if not Player.Functions.SetMoney(moneyType, amount, 'admin-set') then
        BFRCore.Functions.Notify(source, _L('core.invalid_money_type'), 'error')
        return
    end

    BFRCore.Functions.Notify(source, _L('core.saved'), 'success')
end, 'admin')

BFRCore.Commands.Add('givemoney', _L('commands.givemoney'), {
    commandArg('player_id'),
    commandArg('money_type'),
    commandArg('amount')
}, true, function(source, args)
    local target = tonumber(args[1])
    local moneyType = args[2]
    local amount = tonumber(args[3])
    local Player = BFRCore.Functions.GetPlayer(target)

    if not Player then
        BFRCore.Functions.Notify(source, _L('core.player_not_found'), 'error')
        return
    end

    if not amount then
        BFRCore.Functions.Notify(source, _L('core.invalid_amount'), 'error')
        return
    end

    if not Player.Functions.AddMoney(moneyType, amount, 'admin-give') then
        BFRCore.Functions.Notify(source, _L('core.invalid_money_type'), 'error')
        return
    end

    BFRCore.Functions.Notify(source, _L('core.saved'), 'success')
end, 'admin')

BFRCore.Commands.Add('removemoney', _L('commands.removemoney'), {
    commandArg('player_id'),
    commandArg('money_type'),
    commandArg('amount')
}, true, function(source, args)
    local target = tonumber(args[1])
    local moneyType = args[2]
    local amount = tonumber(args[3])
    local Player = BFRCore.Functions.GetPlayer(target)

    if not Player then
        BFRCore.Functions.Notify(source, _L('core.player_not_found'), 'error')
        return
    end

    if not amount then
        BFRCore.Functions.Notify(source, _L('core.invalid_amount'), 'error')
        return
    end

    if not Player.Functions.RemoveMoney(moneyType, amount, 'admin-remove') then
        BFRCore.Functions.Notify(source, _L('core.not_enough_money'), 'error')
        return
    end

    BFRCore.Functions.Notify(source, _L('core.saved'), 'success')
end, 'admin')

BFRCore.Commands.Add('setmetadata', _L('commands.setmetadata'), {
    commandArg('player_id'),
    commandArg('metadata_key'),
    commandArg('metadata_value')
}, true, function(source, args)
    local target = tonumber(args[1])
    local key = args[2]
    local value = parseValue(args[3])
    local Player = BFRCore.Functions.GetPlayer(target)

    if not Player then
        BFRCore.Functions.Notify(source, _L('core.player_not_found'), 'error')
        return
    end

    Player.Functions.SetMetaData(key, value)
    BFRCore.Functions.Notify(source, _L('core.saved'), 'success')
end, 'admin')

BFRCore.Commands.Add('playerdata', _L('commands.playerdata'), {
    commandArg('player_id')
}, true, function(source, args)
    local target = tonumber(args[1])
    local Player = BFRCore.Functions.GetPlayer(target)

    if not Player then
        BFRCore.Functions.Notify(source, _L('core.player_not_found'), 'error')
        return
    end

    local data = Player.PlayerData
    local summary = _L('commands.playerdata_summary',
        data.citizenid,
        data.charinfo.firstname,
        data.charinfo.lastname,
        data.money.cash,
        data.money.bank
    )

    if source == 0 then
        print(summary)
        print(json.encode(data))
    else
        BFRCore.Functions.Notify(source, summary, 'primary', 10000)
    end
end, 'admin')

BFRCore.Commands.Add('addpermission', _L('commands.addpermission'), {
    commandArg('player_id'),
    commandArg('permission')
}, true, function(source, args)
    local target = tonumber(args[1])
    local permission = args[2]

    if not BFRCore.Shared.TableContains(Config.Server.PermissionGroups, permission) then
        BFRCore.Functions.Notify(source, _L('core.invalid_permission'), 'error')
        return
    end

    if not BFRCore.Functions.GetPlayer(target) then
        BFRCore.Functions.Notify(source, _L('core.player_not_found'), 'error')
        return
    end

    BFRCore.Functions.AddPermission(target, permission)
    BFRCore.Functions.Notify(source, _L('core.saved'), 'success')
end, 'god')

BFRCore.Commands.Add('removepermission', _L('commands.removepermission'), {
    commandArg('player_id'),
    commandArg('permission')
}, true, function(source, args)
    local target = tonumber(args[1])
    local permission = args[2]

    if not BFRCore.Shared.TableContains(Config.Server.PermissionGroups, permission) then
        BFRCore.Functions.Notify(source, _L('core.invalid_permission'), 'error')
        return
    end

    if not BFRCore.Functions.GetPlayer(target) then
        BFRCore.Functions.Notify(source, _L('core.player_not_found'), 'error')
        return
    end

    BFRCore.Functions.RemovePermission(target, permission)
    BFRCore.Functions.Notify(source, _L('core.saved'), 'success')
end, 'god')

BFRCore.Commands.Add('ban', _L('commands.ban'), {
    commandArg('player_id'),
    commandArg('reason')
}, true, function(source, args)
    local target = tonumber(args[1])
    local Player = BFRCore.Functions.GetPlayer(target)

    if not Player then
        BFRCore.Functions.Notify(source, _L('core.player_not_found'), 'error')
        return
    end

    local reason = table.concat(args, ' ', 2)

    if reason == '' then
        reason = _L('core.banned_default')
    end

    local bannedBy = source == 0 and 'console' or BFRCore.Functions.GetIdentifier(source, Config.Server.IdentifierType)
    BFRCore.Functions.BanPlayer(target, reason, nil, bannedBy)
    BFRCore.Functions.Notify(source, _L('core.saved'), 'success')
end, 'admin')

BFRCore.Commands.Add('unban', _L('commands.unban'), {
    commandArg('license')
}, true, function(source, args)
    BFRCore.Functions.Unban(args[1])
    BFRCore.Functions.Notify(source, _L('core.saved'), 'success')
end, 'admin')
