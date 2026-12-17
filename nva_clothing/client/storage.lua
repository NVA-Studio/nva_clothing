-- Saved looks and outfits, kept in client KVP (on the player's PC) under the character id.
-- KVP belongs to the resource name: renaming the resource loses everything saved.
Storage = {}

local function Read(key)
    local raw = GetResourceKvpString(key)
    if not raw or raw == '' then return nil end
    local ok, data = pcall(json.decode, raw)
    if ok then return data end
    return nil
end

function Storage.LoadAppearance(charKey)
    local data = Read('nva_clothing:appearance:' .. charKey)
    if type(data) == 'table' then return data end
    return nil
end

function Storage.SaveAppearance(charKey, data)
    SetResourceKvp('nva_clothing:appearance:' .. charKey, json.encode(data))
end

--- Saved outfits of a character: { { name, model, components, props }, ... }
function Storage.LoadOutfits(charKey)
    local list = Read('nva_clothing:outfits:' .. charKey)
    if type(list) ~= 'table' then return {} end
    local out = {}
    for _, outfit in ipairs(list) do
        if type(outfit) == 'table' and type(outfit.name) == 'string' and outfit.name ~= '' then
            out[#out + 1] = outfit
        end
    end
    return out
end

function Storage.SaveOutfits(charKey, list)
    SetResourceKvp('nva_clothing:outfits:' .. charKey, json.encode(list))
end
