Config = Config or {}

Config.FrameworkName = 'bfr_core'
Config.Debug = false
Config.Locale = 'es'

Config.Database = {
    PlayerTable = 'players',
    PermissionTable = 'bfr_permissions',
    BanTable = 'bfr_bans'
}

Config.Server = {
    AutoLogin = true,
    AutoCreateCharacter = true,
    Closed = false,
    ClosedReason = nil,
    IdentifierType = 'license',
    SaveInterval = 10,
    DefaultPermission = 'user',
    PermissionAcePrefix = 'bfr_core',
    PermissionGroups = { 'user', 'mod', 'admin', 'god' },
    PermissionInheritance = {
        god = { 'admin', 'mod', 'user' },
        admin = { 'mod', 'user' },
        mod = { 'user' }
    },
    WhitelistedIdentifiers = {}
}

Config.Commands = {
    Suggestions = true,
    AllowConsole = true,
    EnableLogout = true
}

Config.Notify = {
    DefaultType = 'primary',
    DefaultLength = 5000
}

Config.Player = {
    DefaultSpawn = {
        x = -1035.71,
        y = -2731.87,
        z = 20.17,
        w = 330.0
    },
    PositionUpdateInterval = 30,
    StartingMoney = {
        cash = 500,
        bank = 5000,
        crypto = 0
    },
    MoneyTypes = {
        cash = true,
        bank = true,
        crypto = true
    },
    AllowNegativeMoney = {
        cash = false,
        bank = false,
        crypto = false
    },
    CharacterDefaults = {
        firstname = nil,
        lastname = nil,
        birthdate = '2000-01-01',
        gender = 0,
        nationality = nil,
        phone = nil,
        account = nil
    },
    MetadataDefaults = {
        hunger = 100,
        thirst = 100,
        stress = 0,
        armor = 0,
        isdead = false,
        inlaststand = false,
        jail = 0,
        tracker = false,
        licences = {
            driver = true,
            weapon = false,
            business = false
        },
        rep = {},
        phone = {},
        status = {}
    },
    ClientWritableMetadata = {
        hunger = true,
        thirst = true,
        stress = true,
        armor = true
    }
}
