BFRCore = BFRCore or {}
BFRCore.ServerPermissions = BFRCore.ServerPermissions or {}

local function aceName(permission)
    return ('%s.%s'):format(Config.Server.PermissionAcePrefix, permission)
end

local function permissionImplies(granted, requested, checked)
    if granted == requested or requested == Config.Server.DefaultPermission then
        return true
    end

    checked = checked or {}

    if checked[granted] then
        return false
    end

    checked[granted] = true

    for _, inherited in ipairs(Config.Server.PermissionInheritance[granted] or {}) do
        if permissionImplies(inherited, requested, checked) then
            return true
        end
    end

    return false
end

local function sourceHasStoredPermission(source, permission)
    local license = BFRCore.Functions.GetIdentifier(source, Config.Server.IdentifierType)

    if not license then
        return false
    end

    for granted in pairs(BFRCore.ServerPermissions[license] or {}) do
        if permissionImplies(granted, permission) then
            return true
        end
    end

    return false
end

function BFRCore.Functions.HasPermission(source, permission)
    source = tonumber(source)

    if not source then
        return false
    end

    if source == 0 then
        return true
    end

    if type(permission) == 'table' then
        for _, singlePermission in pairs(permission) do
            if BFRCore.Functions.HasPermission(source, singlePermission) then
                return true
            end
        end

        return false
    end

    permission = permission or Config.Server.DefaultPermission

    if permission == Config.Server.DefaultPermission then
        return true
    end

    if sourceHasStoredPermission(source, permission) then
        return true
    end

    return IsPlayerAceAllowed(source, aceName(permission)) or IsPlayerAceAllowed(source, permission)
end

function BFRCore.Functions.GetPermission(source)
    source = tonumber(source)

    if not source then
        return {}
    end

    local license = BFRCore.Functions.GetIdentifier(source, Config.Server.IdentifierType)

    if not license then
        return {}
    end

    return BFRCore.ServerPermissions[license] or {}
end

function BFRCore.Functions.AddPermission(source, permission)
    source = tonumber(source)

    if not source or source == 0 then
        return false
    end

    local license = BFRCore.Functions.GetIdentifier(source, Config.Server.IdentifierType)

    if not license or not permission then
        return false
    end

    BFRCore.ServerPermissions[license] = BFRCore.ServerPermissions[license] or {}
    BFRCore.ServerPermissions[license][permission] = true
    ExecuteCommand(('add_ace identifier.%s %s allow'):format(license, aceName(permission)))
    BFRCore.Database.AddPermission(license, permission)
    BFRCore.Commands.Refresh(source)

    return true
end

function BFRCore.Functions.RemovePermission(source, permission)
    source = tonumber(source)

    if not source or source == 0 then
        return false
    end

    local license = BFRCore.Functions.GetIdentifier(source, Config.Server.IdentifierType)

    if not license or not permission then
        return false
    end

    if BFRCore.ServerPermissions[license] then
        BFRCore.ServerPermissions[license][permission] = nil
    end

    ExecuteCommand(('remove_ace identifier.%s %s allow'):format(license, aceName(permission)))
    BFRCore.Database.RemovePermission(license, permission)
    BFRCore.Commands.Refresh(source)

    return true
end

function BFRCore.Functions.LoadPlayerPermissions(source)
    source = tonumber(source)

    if not source or source == 0 then
        return false
    end

    local license = BFRCore.Functions.GetIdentifier(source, Config.Server.IdentifierType)

    if not license then
        return false
    end

    BFRCore.ServerPermissions[license] = BFRCore.ServerPermissions[license] or {}

    for _, permission in ipairs(BFRCore.Database.FetchPermissions(license)) do
        BFRCore.ServerPermissions[license][permission] = true
        ExecuteCommand(('add_ace identifier.%s %s allow'):format(license, aceName(permission)))
    end

    return true
end

function BFRCore.Functions.UnloadPlayerPermissions(source)
    source = tonumber(source)

    if not source or source == 0 then
        return false
    end

    local license = BFRCore.Functions.GetIdentifier(source, Config.Server.IdentifierType)

    if not license then
        return false
    end

    for permission in pairs(BFRCore.ServerPermissions[license] or {}) do
        ExecuteCommand(('remove_ace identifier.%s %s allow'):format(license, aceName(permission)))
    end

    BFRCore.ServerPermissions[license] = nil

    return true
end
