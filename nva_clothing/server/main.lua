-- Tell a client which character it is playing (its looks are saved under that id).
RegisterNetEvent('nva_clothing:server:characterId', function()
    local src = source
    TriggerClientEvent('nva_clothing:client:characterId', src, Bridge.GetCharacterId(src) or false)
end)

local function Notify(target, message, kind)
    TriggerClientEvent('nva_clothing:client:notify', target, message, kind)
end

local function Allowed(src, ace)
    if not ace then return true end
    return IsPlayerAceAllowed(src, ace)
end

for kind, command in pairs(Config.Commands) do
    if command.enabled then
        RegisterCommand(command.name, function(src, args)
            if src == 0 then
                print(('[nva_clothing] /%s can only be used in game.'):format(command.name))
                return
            end
            if not Allowed(src, command.ace) then
                Notify(src, 'You are not allowed to use this command.', 'error')
                return
            end

            local target = src
            if kind == 'skin' and args[1] then
                target = tonumber(args[1])
                if not target or not GetPlayerName(target) then
                    Notify(src, ('No player with id [%s].'):format(tostring(args[1])), 'error')
                    return
                end
                if target ~= src then
                    Notify(src, ('Opened the character creator for %s.'):format(GetPlayerName(target)), 'success')
                end
            end

            TriggerClientEvent('nva_clothing:client:command', target, kind)
        end, false)
    end
end
