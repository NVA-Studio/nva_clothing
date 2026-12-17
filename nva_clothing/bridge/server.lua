-- Server bridge: works out which framework runs and which character a player is playing.
-- Edit this file to support another framework (it is not escrowed).
Bridge = {}

function Bridge.Framework()
    if Config.Framework and Config.Framework ~= 'auto' then return Config.Framework end
    if GetResourceState('qbx_core') == 'started' then return 'qbx' end
    if GetResourceState('qb-core') == 'started' then return 'qb' end
    if GetResourceState('es_extended') == 'started' then return 'esx' end
    if GetResourceState('ox_core') == 'started' then return 'ox' end
    return 'standalone'
end

-- ox_core sends the character id with its server event. It is kept on the player's state bag,
-- so it is still there after this resource restarts.
local OX_CHAR = 'nva_clothing:charId'

AddEventHandler('ox:playerLoaded', function(playerId, userId, charId)
    Player(playerId).state:set(OX_CHAR, charId, false)
end)

AddEventHandler('ox:playerLogout', function(playerId)
    Player(playerId).state:set(OX_CHAR, nil, false)
end)

--- The id of the character `src` is playing, as a string; 'standalone' in standalone mode;
--- nil when the player has no character loaded.
function Bridge.GetCharacterId(src)
    local framework = Bridge.Framework()
    local id

    if framework == 'standalone' then
        return 'standalone'
    elseif framework == 'qbx' then
        local player = exports.qbx_core:GetPlayer(src)
        id = player and player.PlayerData and player.PlayerData.citizenid
    elseif framework == 'qb' then
        local QBCore = exports['qb-core']:GetCoreObject()
        local player = QBCore.Functions.GetPlayer(src)
        id = player and player.PlayerData and player.PlayerData.citizenid
    elseif framework == 'esx' then
        local ESX = exports.es_extended:getSharedObject()
        local xPlayer = ESX.GetPlayerFromId(src)
        id = xPlayer and xPlayer.identifier
    elseif framework == 'ox' then
        id = Player(src).state[OX_CHAR]
    end

    if id == nil then return nil end
    return tostring(id)
end
