-- Client bridge: framework detection and the "character loaded" events of each framework.
-- Edit this file to support another framework (it is not escrowed).
ClientBridge = {}

function ClientBridge.Framework()
    if Config.Framework and Config.Framework ~= 'auto' then return Config.Framework end
    if GetResourceState('qbx_core') == 'started' then return 'qbx' end
    if GetResourceState('qb-core') == 'started' then return 'qb' end
    if GetResourceState('es_extended') == 'started' then return 'esx' end
    if GetResourceState('ox_core') == 'started' then return 'ox' end
    return 'standalone'
end

-- A character finished loading: OnCharacterLoaded (client/main.lua) applies its saved look.
RegisterNetEvent('QBCore:Client:OnPlayerLoaded', function() OnCharacterLoaded() end) -- qb-core and qbx_core
RegisterNetEvent('esx:playerLoaded', function() OnCharacterLoaded() end)
AddEventHandler('ox:playerLoaded', function() OnCharacterLoaded() end)

-- The character was unloaded (logout): forget whose looks we were saving.
RegisterNetEvent('QBCore:Client:OnPlayerUnload', function() OnCharacterUnloaded() end)
RegisterNetEvent('qbx_core:client:playerLoggedOut', function() OnCharacterUnloaded() end)
