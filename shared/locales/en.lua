Locales.en = {
    core = {
        started = 'BFR Core started.',
        player_loaded = 'Player loaded successfully.',
        player_created = 'Character created successfully.',
        player_logged_out = 'Session closed successfully.',
        saved = 'Data saved.',
        save_all = 'All players have been saved.',
        no_permission = 'You do not have permission to use this.',
        player_not_found = 'Player not found.',
        invalid_money_type = 'Invalid money type.',
        invalid_permission = 'Invalid permission.',
        not_enough_money = 'Not enough money.',
        invalid_amount = 'Invalid amount.',
        invalid_metadata = 'Metadata is not allowed.',
        item_not_usable = 'That item cannot be used.',
        closed_reason = 'Server temporarily closed.',
        server_closed = 'Server closed: %s',
        banned = 'You are banned. Reason: %s',
        banned_default = 'Banned.',
        no_reason = 'No reason.',
        disconnected = 'Disconnected.',
        missing_identifier = 'Your identifier could not be found.'
    },
    console = {
        command_ingame_only = 'This command can only be used in game.',
        saveall_only = 'Use saveall from console.'
    },
    player = {
        unknown_name = 'Unknown',
        default_firstname = 'First name',
        default_lastname = 'Last name',
        default_nationality = 'US',
        default_grade = 'No grade'
    },
    commands = {
        logout = 'Log out from your character.',
        save = 'Save your character.',
        saveall = 'Save every online player.',
        setmoney = 'Set a player money value.',
        givemoney = 'Give money to a player.',
        removemoney = 'Remove money from a player.',
        setmetadata = 'Set player metadata.',
        playerdata = 'Show basic player data.',
        addpermission = 'Give a player permission.',
        removepermission = 'Remove a player permission.',
        ban = 'Ban a player.',
        unban = 'Unban a license.',
        coords = 'Show your coordinates.',
        missing_args = 'Missing arguments.',
        playerdata_summary = '%s | %s %s | cash %s | bank %s'
    },
    command_args = {
        player_id = { name = 'id', help = 'Player ID' },
        money_type = { name = 'type', help = 'cash/bank/crypto' },
        amount = { name = 'amount', help = 'Amount' },
        metadata_key = { name = 'key', help = 'Metadata key' },
        metadata_value = { name = 'value', help = 'Value' },
        permission = { name = 'permission', help = 'user/mod/admin/god' },
        reason = { name = 'reason', help = 'Reason' },
        license = { name = 'license', help = 'license:xxxx' }
    },
    items = {
        id_card = {
            label = 'ID card',
            description = 'Identity document.'
        },
        driver_license = {
            label = 'Driver license',
            description = 'Driving license.'
        },
        phone = {
            label = 'Phone',
            description = 'Personal phone.'
        },
        water_bottle = {
            label = 'Water bottle',
            description = 'Fresh water.'
        },
        sandwich = {
            label = 'Sandwich',
            description = 'Quick food.'
        },
        bandage = {
            label = 'Bandage',
            description = 'Basic medical bandage.'
        }
    },
    jobs = {
        unemployed = {
            label = 'Unemployed',
            grades = {
                ['0'] = 'No job'
            }
        }
    },
    gangs = {
        none = {
            label = 'No gang',
            grades = {
                ['0'] = 'No grade'
            }
        }
    }
}
