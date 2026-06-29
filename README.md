# BFrame

A FiveM framework base.

## Requirements

- A modern FiveM artifact with Lua 5.4.
- `oxmysql`.
- A MySQL/MariaDB database.

## Installation

1. Place the `bfr_core` folder inside your resources.
2. Import `sql/bfr_core.sql` into your database.
3. Configure your `oxmysql` connection.
4. Ensure `oxmysql` starts before `bfr_core`.

Example `server.cfg`:

```cfg
set mysql_connection_string "mysql://username:password@localhost/bfr?charset=utf8mb4"

ensure oxmysql
ensure bfr_core

add_ace bfr_core.user bfr_core.user allow
add_ace bfr_core.mod bfr_core.mod allow
add_ace bfr_core.admin bfr_core.admin allow
add_ace bfr_core.god bfr_core.god allow

add_principal bfr_core.god bfr_core.admin
add_principal bfr_core.admin bfr_core.mod
add_principal bfr_core.mod bfr_core.user

# Replace this with your real license.
add_principal identifier.license:xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx bfr_core.god
```

## Quick start

Server:

```lua
local BFRCore = exports['bfr_core']:GetCoreObject()

local Player = BFRCore.Functions.GetPlayer(source)

if Player then
    Player.Functions.AddMoney('cash', 250, 'reward')
    Player.Functions.SetMetaData('stress', 5)
end
```

Client:

```lua
local BFRCore = exports['bfr_core']:GetCoreObject()

BFRCore.Functions.TriggerCallback('BFRCore:Server:GetPlayerData', function(PlayerData)
    print(PlayerData.citizenid)
end)
```

You can also load it in other resources with:

```lua
shared_script '@bfr_core/import.lua'
```

## Main API

- `exports['bfr_core']:GetCoreObject()`
- `BFRCore.Functions.GetPlayer(source)`
- `BFRCore.Functions.GetPlayerByCitizenId(citizenid)`
- `BFRCore.Functions.GetPlayerByLicense(license)`
- `BFRCore.Functions.Notify(source, message, type, length)`
- `BFRCore.Functions.Save(source)`
- `BFRCore.Functions.SavePlayers()`
- `BFRCore.Functions.CreateCallback(name, cb)`
- `BFRCore.Functions.TriggerClientCallback(source, name, cb, ...)`
- `BFRCore.Functions.CreateUseableItem(itemName, cb)`
- `BFRCore.Functions.HasPermission(source, permission)`
- `BFRCore.Functions.AddPermission(source, permission)`
- `BFRCore.Functions.BanPlayer(source, reason, expiresAt, bannedBy)`
- `BFRCore.Functions.Unban(license)`
- `BFRCore.Commands.Add(name, help, args, required, cb, permission)`

## Player methods

- `Player.Functions.GetMoney(type)`
- `Player.Functions.SetMoney(type, amount, reason)`
- `Player.Functions.AddMoney(type, amount, reason)`
- `Player.Functions.RemoveMoney(type, amount, reason)`
- `Player.Functions.SetMetaData(key, value)`
- `Player.Functions.GetMetaData(key)`
- `Player.Functions.SetJob(jobName, grade)`
- `Player.Functions.SetGang(gangName, grade)`
- `Player.Functions.SetJobDuty(state)`
- `Player.Functions.SetPosition(position)`
- `Player.Functions.Save()`
- `Player.Functions.Logout()`

## Useful events

Server:

- `BFRCore:Server:OnPlayerCreated`
- `BFRCore:Server:OnPlayerLoaded`
- `BFRCore:Server:OnPlayerUnload`
- `BFRCore:Server:OnPlayerDropped`
- `BFRCore:Server:OnPlayerSaved`
- `BFRCore:Server:OnMoneyChange`
- `BFRCore:Server:OnJobUpdate`
- `BFRCore:Server:OnGangUpdate`

Client:

- `BFRCore:Client:PlayerLoaded`
- `BFRCore:Client:PlayerUnloaded`
- `BFRCore:Client:OnMoneyChange`
- `BFRCore:Client:OnJobUpdate`
- `BFRCore:Client:OnGangUpdate`

## Design notes

- `Config.Server.AutoLogin = true` automatically creates/loads a base character. When multichar is added later, this can be set to `false` and `BFRCore.Player.Login(source, citizenid, data)` can be called from the character resource.
- Only `unemployed` and `none` are available as system job/gang defaults. Real jobs will be added later.
- Inventory is not implemented here. The core stores `items` for data compatibility, registers usable items, and exposes the callback `BFRCore:Server:HasItem`.
- Permissions work through ACE, memory, and SQL persistence via `bfr_permissions`.
