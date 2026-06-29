BFRCore = BFRCore or {}
BFRCore.Database = BFRCore.Database or {}

local Tables = {
    players = ('`%s`'):format((Config.Database.PlayerTable or 'players'):gsub('`', '')),
    permissions = ('`%s`'):format((Config.Database.PermissionTable or 'bfr_permissions'):gsub('`', '')),
    bans = ('`%s`'):format((Config.Database.BanTable or 'bfr_bans'):gsub('`', ''))
}

local function encode(value)
    return json.encode(value or {})
end

local function decode(value, fallback)
    if not value or value == '' then
        return BFRCore.Shared.DeepCopy(fallback)
    end

    local ok, decoded = pcall(json.decode, value)

    if ok and decoded then
        return decoded
    end

    return BFRCore.Shared.DeepCopy(fallback)
end

function BFRCore.Database.DecodePlayer(row)
    if not row then
        return nil
    end

    local defaults = BFRCore.Shared.GetDefaultPlayerData(0)
    local playerData = {
        citizenid = row.citizenid,
        cid = tonumber(row.cid) or 1,
        license = row.license,
        name = row.name,
        money = decode(row.money, Config.Player.StartingMoney),
        charinfo = decode(row.charinfo, defaults.charinfo),
        job = decode(row.job, BFRCore.Shared.BuildJob('unemployed', 0)),
        gang = decode(row.gang, BFRCore.Shared.BuildGang('none', 0)),
        position = decode(row.position, Config.Player.DefaultSpawn),
        metadata = decode(row.metadata, Config.Player.MetadataDefaults),
        items = decode(row.items, {}),
        last_updated = row.last_updated
    }

    playerData.money = BFRCore.Shared.MergeWithDefaults(Config.Player.StartingMoney, playerData.money)
    playerData.charinfo = BFRCore.Shared.MergeWithDefaults(defaults.charinfo, playerData.charinfo)
    playerData.metadata = BFRCore.Shared.MergeWithDefaults(Config.Player.MetadataDefaults, playerData.metadata)

    local jobGrade = playerData.job.grade and playerData.job.grade.level or 0
    local baseJob = BFRCore.Shared.BuildJob(playerData.job.name, jobGrade) or BFRCore.Shared.BuildJob('unemployed', 0)
    playerData.job = BFRCore.Shared.MergeWithDefaults(baseJob, playerData.job)

    local gangGrade = playerData.gang.grade and playerData.gang.grade.level or 0
    local baseGang = BFRCore.Shared.BuildGang(playerData.gang.name, gangGrade) or BFRCore.Shared.BuildGang('none', 0)
    playerData.gang = BFRCore.Shared.MergeWithDefaults(baseGang, playerData.gang)

    return playerData
end

function BFRCore.Database.FetchPlayerByCitizenId(citizenid)
    local row = MySQL.single.await(('SELECT * FROM %s WHERE citizenid = ? LIMIT 1'):format(Tables.players), { citizenid })

    return BFRCore.Database.DecodePlayer(row)
end

function BFRCore.Database.FetchPlayersByLicense(license)
    local rows = MySQL.query.await(('SELECT * FROM %s WHERE license = ? ORDER BY cid ASC'):format(Tables.players), { license }) or {}
    local players = {}

    for index, row in ipairs(rows) do
        players[index] = BFRCore.Database.DecodePlayer(row)
    end

    return players
end

function BFRCore.Database.IsCitizenIdTaken(citizenid)
    local result = MySQL.scalar.await(('SELECT citizenid FROM %s WHERE citizenid = ? LIMIT 1'):format(Tables.players), { citizenid })

    return result ~= nil
end

function BFRCore.Database.CreatePlayer(playerData)
    return MySQL.insert.await(
        ('INSERT INTO %s (citizenid, cid, license, name, money, charinfo, job, gang, position, metadata, items) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)'):format(Tables.players),
        {
            playerData.citizenid,
            playerData.cid or 1,
            playerData.license,
            playerData.name,
            encode(playerData.money),
            encode(playerData.charinfo),
            encode(playerData.job),
            encode(playerData.gang),
            encode(playerData.position),
            encode(playerData.metadata),
            encode(playerData.items)
        }
    )
end

function BFRCore.Database.SavePlayer(playerData)
    return MySQL.update.await(
        ('UPDATE %s SET name = ?, money = ?, charinfo = ?, job = ?, gang = ?, position = ?, metadata = ?, items = ?, last_updated = NOW() WHERE citizenid = ?'):format(Tables.players),
        {
            playerData.name,
            encode(playerData.money),
            encode(playerData.charinfo),
            encode(playerData.job),
            encode(playerData.gang),
            encode(playerData.position),
            encode(playerData.metadata),
            encode(playerData.items),
            playerData.citizenid
        }
    )
end

function BFRCore.Database.DeletePlayer(citizenid)
    return MySQL.update.await(('DELETE FROM %s WHERE citizenid = ?'):format(Tables.players), { citizenid })
end

function BFRCore.Database.FetchPermissions(license)
    local rows = MySQL.query.await(('SELECT permission FROM %s WHERE license = ?'):format(Tables.permissions), { license }) or {}
    local permissions = {}

    for _, row in ipairs(rows) do
        permissions[#permissions + 1] = row.permission
    end

    return permissions
end

function BFRCore.Database.AddPermission(license, permission)
    return MySQL.insert.await(('INSERT IGNORE INTO %s (license, permission) VALUES (?, ?)'):format(Tables.permissions), { license, permission })
end

function BFRCore.Database.RemovePermission(license, permission)
    return MySQL.update.await(('DELETE FROM %s WHERE license = ? AND permission = ?'):format(Tables.permissions), { license, permission })
end

function BFRCore.Database.FetchBan(license)
    return MySQL.single.await(
        ('SELECT * FROM %s WHERE license = ? AND active = 1 AND (expires_at IS NULL OR expires_at > NOW()) LIMIT 1'):format(Tables.bans),
        { license }
    )
end

function BFRCore.Database.CreateBan(license, reason, expiresAt, bannedBy)
    return MySQL.insert.await(
        ('INSERT INTO %s (license, reason, expires_at, banned_by, active) VALUES (?, ?, ?, ?, 1)'):format(Tables.bans),
        { license, reason or _L('core.no_reason'), expiresAt, bannedBy or 'system' }
    )
end

function BFRCore.Database.Unban(license)
    return MySQL.update.await(('UPDATE %s SET active = 0 WHERE license = ?'):format(Tables.bans), { license })
end
