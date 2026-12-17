-- Whose looks are saved, the exports, the commands and loading the saved look on spawn.
local CharKey = nil -- the character id, or 'standalone'
local waiting = {}  -- requests for the character id that are waiting for the server

function ClothingNotify(message, kind)
    if NvaUI.Notify then
        NvaUI.Notify({ title = Config.NotifyTitle, message = message, type = kind or 'info' })
        return
    end
    BeginTextCommandThefeedPost('STRING')
    AddTextComponentSubstringPlayerName(message)
    EndTextCommandThefeedPostTicker(false, false)
end

RegisterNetEvent('nva_clothing:client:notify', function(message, kind)
    ClothingNotify(message, kind)
end)

local function IsStandalone() return ClientBridge.Framework() == 'standalone' end

-- --------------------------------------------------------------------------------------------
-- The character id (asked from the server, which knows the framework's player data)
-- --------------------------------------------------------------------------------------------
RegisterNetEvent('nva_clothing:client:characterId', function(id)
    local list = waiting
    waiting = {}
    for _, finish in ipairs(list) do finish(id) end
end)

local function RequestCharacterId()
    local p, done = promise.new(), false
    local function finish(id)
        if done then return end
        done = true
        p:resolve(id)
    end
    waiting[#waiting + 1] = finish
    TriggerServerEvent('nva_clothing:server:characterId')
    SetTimeout(5000, function() finish(false) end)
    local id = Citizen.Await(p)
    if not id then return nil end
    return tostring(id)
end

--- Whose looks to use; `charId` from another resource wins. Call inside a thread.
local function ResolveKey(charId)
    if charId ~= nil and charId ~= false and charId ~= '' then
        CharKey = tostring(charId)
        return CharKey
    end
    if IsStandalone() then
        CharKey = 'standalone'
        return CharKey
    end
    if CharKey then return CharKey end
    CharKey = RequestCharacterId()
    return CharKey
end

local function CurrentKey()
    return CharKey or (IsStandalone() and 'standalone') or nil
end

-- Inside a thread. True when a saved look was found and put on.
local function ApplySaved(key)
    local saved = Storage.LoadAppearance(key)
    if not saved then return false end
    return Appearance.Apply(saved)
end

-- --------------------------------------------------------------------------------------------
-- Opening the menus
-- --------------------------------------------------------------------------------------------
local function WithCharacter(open)
    CreateThread(function()
        local key = ResolveKey(nil)
        if not key then
            ClothingNotify('Load a character first.', 'error')
            return
        end
        open(key)
    end)
end

function OpenClothingStore(label, coords)
    WithCharacter(function(key) Menus.OpenStore(key, label, coords) end)
end

function OpenBarberShop(label, coords)
    WithCharacter(function(key) Menus.OpenBarber(key, label, coords) end)
end

function OpenOutfits(label)
    WithCharacter(function(key) Menus.OpenOutfits(key, label) end)
end

--- opts = { charId = id of the character (optional), gender = 'Male' | 'Female' (new characters) }
function OpenCreator(isNew, opts)
    opts = type(opts) == 'table' and opts or {}
    CreateThread(function()
        local key = ResolveKey(opts.charId)
        if not key then
            ClothingNotify('Load a character first.', 'error')
            return
        end
        Menus.OpenCreator(key, { isNew = isNew == true, gender = opts.gender })
    end)
end

RegisterNetEvent('nva_clothing:client:command', function(kind)
    if kind == 'clothing' then
        OpenClothingStore(nil, nil)
    elseif kind == 'outfits' then
        OpenOutfits(nil)
    elseif kind == 'skin' then
        OpenCreator(false, {})
    end
end)

-- --------------------------------------------------------------------------------------------
-- Loading the saved look
-- --------------------------------------------------------------------------------------------

--- Put on the saved look of a character. opts = { charId } (optional in standalone mode).
--- Returns true when a saved look was found (it is put on right after), false when the character
--- has none, nil when the character id is not known yet (it is asked from the server and applied).
local function LoadAppearance(opts)
    opts = type(opts) == 'table' and opts or {}
    local key
    if opts.charId ~= nil and opts.charId ~= false and opts.charId ~= '' then
        key = tostring(opts.charId)
    else
        key = CurrentKey()
    end
    if not key then
        CreateThread(function()
            local resolved = ResolveKey(nil)
            if resolved then ApplySaved(resolved) end
        end)
        return nil
    end
    CharKey = key
    local saved = Storage.LoadAppearance(key)
    if not saved or not Appearance.Validate(saved) then return false end
    CreateThread(function() Appearance.Apply(saved) end)
    return true
end

-- Framework "character loaded" events (see bridge/client.lua). nva_spawn passes the character
-- itself through LoadAppearance / OpenCreator, so these are skipped while it runs.
function OnCharacterLoaded()
    if GetResourceState('nva_spawn') == 'started' then return end
    CharKey = nil
    if not Config.AutoLoad then return end
    CreateThread(function()
        for _ = 1, 5 do
            local key = ResolveKey(nil)
            if key then
                ApplySaved(key)
                return
            end
            Wait(1000)
        end
    end)
end

function OnCharacterUnloaded()
    CharKey = nil
end

-- Spawning (spawnmanager): the first spawn in standalone mode, and every respawn.
AddEventHandler('playerSpawned', function()
    if not Config.AutoLoad then return end
    if GetResourceState('nva_spawn') == 'started' and exports.nva_spawn:IsInSpawnSelection() then return end
    local key = CurrentKey()
    if not key then return end
    CharKey = key
    CreateThread(function() ApplySaved(key) end)
end)

-- --------------------------------------------------------------------------------------------
-- Exports
-- --------------------------------------------------------------------------------------------
exports('OpenCreator', function(isNew, opts) OpenCreator(isNew, opts) end)
exports('OpenClothingStore', function() OpenClothingStore(nil, nil) end)
exports('OpenBarberShop', function() OpenBarberShop(nil, nil) end)
exports('OpenOutfits', function() OpenOutfits(nil) end)
exports('GetAppearance', function() return Appearance.Get() end)

--- Put a look on the player. save = true also keeps it as the character's saved look.
exports('SetAppearance', function(data, save)
    local clean = Appearance.Validate(data)
    if not clean then return false end
    CreateThread(function()
        if Appearance.Apply(clean) and save then
            local key = CurrentKey()
            if key then Storage.SaveAppearance(key, Appearance.Get()) end
        end
    end)
    return true
end)

exports('LoadAppearance', LoadAppearance)

exports('SaveAppearance', function()
    local key = CurrentKey()
    if not key then return false end
    Storage.SaveAppearance(key, Appearance.Get())
    return true
end)

AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() then Menus.Abort() end
end)
