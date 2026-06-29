Locales.es = {
    core = {
        started = 'BFR Core iniciado.',
        player_loaded = 'Jugador cargado correctamente.',
        player_created = 'Personaje creado correctamente.',
        player_logged_out = 'Sesion cerrada correctamente.',
        saved = 'Datos guardados.',
        save_all = 'Todos los jugadores han sido guardados.',
        no_permission = 'No tienes permisos para usar esto.',
        player_not_found = 'Jugador no encontrado.',
        invalid_money_type = 'Tipo de dinero invalido.',
        invalid_permission = 'Permiso invalido.',
        not_enough_money = 'No tienes suficiente dinero.',
        invalid_amount = 'Cantidad invalida.',
        invalid_metadata = 'Metadata no permitida.',
        item_not_usable = 'Ese item no se puede usar.',
        closed_reason = 'Servidor cerrado temporalmente.',
        server_closed = 'Servidor cerrado: %s',
        banned = 'Estas baneado. Motivo: %s',
        banned_default = 'Baneado.',
        no_reason = 'Sin motivo.',
        disconnected = 'Desconectado.',
        missing_identifier = 'No se ha podido encontrar tu identificador.'
    },
    console = {
        command_ingame_only = 'Este comando solo se puede usar dentro del juego.',
        saveall_only = 'Usa saveall desde la consola.'
    },
    player = {
        unknown_name = 'Desconocido',
        default_firstname = 'Nombre',
        default_lastname = 'Apellido',
        default_nationality = 'ES',
        default_grade = 'Sin rango'
    },
    commands = {
        logout = 'Cerrar tu sesion de personaje.',
        save = 'Guardar tu personaje.',
        saveall = 'Guardar todos los jugadores.',
        setmoney = 'Cambiar el dinero de un jugador.',
        givemoney = 'Dar dinero a un jugador.',
        removemoney = 'Quitar dinero a un jugador.',
        setmetadata = 'Cambiar metadata de un jugador.',
        playerdata = 'Ver datos basicos de un jugador.',
        addpermission = 'Dar permiso a un jugador.',
        removepermission = 'Quitar permiso a un jugador.',
        ban = 'Banear a un jugador.',
        unban = 'Desbanear una licencia.',
        coords = 'Mostrar tus coordenadas.',
        missing_args = 'Faltan argumentos.',
        playerdata_summary = '%s | %s %s | efectivo %s | banco %s'
    },
    command_args = {
        player_id = { name = 'id', help = 'ID del jugador' },
        money_type = { name = 'tipo', help = 'cash/bank/crypto' },
        amount = { name = 'cantidad', help = 'Cantidad' },
        metadata_key = { name = 'clave', help = 'Clave de metadata' },
        metadata_value = { name = 'valor', help = 'Valor' },
        permission = { name = 'permiso', help = 'user/mod/admin/god' },
        reason = { name = 'motivo', help = 'Motivo' },
        license = { name = 'licencia', help = 'license:xxxx' }
    },
    items = {
        id_card = {
            label = 'DNI',
            description = 'Documento de identidad.'
        },
        driver_license = {
            label = 'Carnet de conducir',
            description = 'Licencia de conduccion.'
        },
        phone = {
            label = 'Telefono',
            description = 'Telefono personal.'
        },
        water_bottle = {
            label = 'Botella de agua',
            description = 'Agua fresca.'
        },
        sandwich = {
            label = 'Sandwich',
            description = 'Comida rapida.'
        },
        bandage = {
            label = 'Venda',
            description = 'Venda medica basica.'
        }
    },
    jobs = {
        unemployed = {
            label = 'Desempleado',
            grades = {
                ['0'] = 'Sin empleo'
            }
        }
    },
    gangs = {
        none = {
            label = 'Sin banda',
            grades = {
                ['0'] = 'Sin rango'
            }
        }
    }
}
