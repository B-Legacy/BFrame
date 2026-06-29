RegisterCommand('coords', function()
    local coords = BFRCore.Functions.GetCoords(PlayerPedId())
    local message = ('vector4(%.2f, %.2f, %.2f, %.2f)'):format(coords.x, coords.y, coords.z, coords.w)

    print(message)
    BFRCore.Functions.Notify(message, 'primary', 10000)
end, false)

CreateThread(function()
    Wait(1000)
    TriggerEvent('chat:addSuggestion', '/coords', _L('commands.coords'), {})
end)
