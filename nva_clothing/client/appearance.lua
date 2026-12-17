-- A full look: model, head (parents, face, overlays, hair colour, eyes), hair style, clothes and props.
Appearance = {}

local MALE = GetHashKey(Data.ModelNames.male)
local FEMALE = GetHashKey(Data.ModelNames.female)
Appearance.MALE, Appearance.FEMALE = MALE, FEMALE

-- The look last applied or edited here. The game has no simple getter for the parents,
-- so the head data is kept here rather than read back from the ped.
local Current = nil
local applyToken = 0

local function IsFreemode(model) return model == MALE or model == FEMALE end
Appearance.IsFreemode = IsFreemode

local function Copy(t)
    if type(t) ~= 'table' then return t end
    local out = {}
    for k, v in pairs(t) do out[k] = Copy(v) end
    return out
end
Appearance.Copy = Copy

--- Whole number within lo..hi (either may be nil), otherwise `default`.
local function Int(v, lo, hi, default)
    v = tonumber(v)
    if not v or v ~= v then return default end
    v = math.floor(v + 0.5)
    if (lo and v < lo) or (hi and v > hi) then return default end
    return v
end

local function Float(v, lo, hi, default)
    v = tonumber(v)
    if not v or v ~= v then return default end
    if v < lo then v = lo elseif v > hi then v = hi end
    return v + 0.0
end

local function MaxColour(kind)
    local count = kind == 'makeup' and GetNumMakeupColors() or GetNumHairColors()
    if count <= 0 then count = 64 end
    return count - 1
end

local function DefaultHead()
    local features, overlays = {}, {}
    for i = 1, #Data.FaceFeatures do features[i] = 0.0 end
    for key in pairs(Data.Overlays) do overlays[key] = { style = -1, opacity = 1.0, color = 0 } end
    overlays.eyebrows.style = 0
    return {
        headBlend = { mother = Data.Mothers[1].id, father = Data.Fathers[1].id, shapeMix = 0.5, skinMix = 0.5 },
        faceFeatures = features,
        overlays = overlays,
        hair = { style = 0, texture = 0, color = 0, highlight = 0 },
        eyeColor = 0,
    }
end

-- --------------------------------------------------------------------------------------------
-- Reading the ped
-- --------------------------------------------------------------------------------------------
local function ReadClothes(ped)
    local components, props = {}, {}
    for _, slot in ipairs(Data.ComponentSlots) do
        components[#components + 1] = {
            id = slot, drawable = GetPedDrawableVariation(ped, slot), texture = GetPedTextureVariation(ped, slot),
        }
    end
    for _, slot in ipairs(Data.PropSlots) do
        local drawable = GetPedPropIndex(ped, slot)
        props[#props + 1] = {
            id = slot, drawable = drawable, texture = drawable >= 0 and GetPedPropTextureIndex(ped, slot) or 0,
        }
    end
    return components, props
end

-- Everything the game can report. The parents can't be read, so they stay at their defaults.
local function ReadPed(ped)
    local d = DefaultHead()
    d.model = GetEntityModel(ped)
    if IsFreemode(d.model) then
        for i = 1, #Data.FaceFeatures do
            d.faceFeatures[i] = Float(GetPedFaceFeature(ped, i - 1), -1.0, 1.0, 0.0)
        end
        for key, def in pairs(Data.Overlays) do
            local ok, value, _, colour, _, opacity = GetPedHeadOverlayData(ped, def.id)
            if ok then
                value = tonumber(value) or 255
                d.overlays[key] = {
                    style = (value < 0 or value == 255) and -1 or value,
                    opacity = Float(opacity, 0.0, 1.0, 1.0),
                    color = Int(colour, 0, 255, 0),
                }
            end
        end
        d.hair.color = Int(GetPedHairColor(ped), 0, 255, 0)
        d.hair.highlight = Int(GetPedHairHighlightColor(ped), 0, 255, 0)
        d.eyeColor = Int(GetPedEyeColor(ped), 0, #Data.EyeColours - 1, 0)
    end
    d.hair.style = GetPedDrawableVariation(ped, 2)
    d.hair.texture = GetPedTextureVariation(ped, 2)
    d.components, d.props = ReadClothes(ped)
    return d
end

--- The player's look right now (a copy). Clothes and hair style are read from the ped,
--- because other scripts can change them at any time.
function Appearance.Get()
    local ped = PlayerPedId()
    local d
    if Current and Current.model == GetEntityModel(ped) then d = Copy(Current) else d = ReadPed(ped) end
    d.components, d.props = ReadClothes(ped)
    d.hair.style = GetPedDrawableVariation(ped, 2)
    d.hair.texture = GetPedTextureVariation(ped, 2)
    d.v = 1
    return d
end

-- --------------------------------------------------------------------------------------------
-- Checking saved data
-- --------------------------------------------------------------------------------------------
local function CleanSlots(list, allowed, minDrawable)
    local ok, out, seen = {}, {}, {}
    for _, slot in ipairs(allowed) do ok[slot] = true end
    if type(list) ~= 'table' then return out end
    for _, entry in ipairs(list) do
        if type(entry) == 'table' then
            local id = Int(entry.id, 0, 11, nil)
            if id and ok[id] and not seen[id] then
                seen[id] = true
                out[#out + 1] = {
                    id = id,
                    drawable = Int(entry.drawable, minDrawable, nil, minDrawable),
                    texture = Int(entry.texture, 0, nil, 0),
                }
            end
        end
    end
    return out
end

--- A cleaned copy of saved or passed-in data, or nil if it isn't a look.
function Appearance.Validate(data)
    if type(data) ~= 'table' then return nil end
    local model = data.model
    if type(model) == 'string' then model = GetHashKey(model) end
    model = Int(model, nil, nil, nil)
    if not model or model == 0 then return nil end

    local d = DefaultHead()
    d.model = model

    local hb = type(data.headBlend) == 'table' and data.headBlend or {}
    d.headBlend.mother = Int(hb.mother, 0, 45, d.headBlend.mother)
    d.headBlend.father = Int(hb.father, 0, 45, d.headBlend.father)
    d.headBlend.shapeMix = Float(hb.shapeMix, 0.0, 1.0, 0.5)
    d.headBlend.skinMix = Float(hb.skinMix, 0.0, 1.0, 0.5)

    if type(data.faceFeatures) == 'table' then
        for i = 1, #Data.FaceFeatures do d.faceFeatures[i] = Float(data.faceFeatures[i], -1.0, 1.0, 0.0) end
    end
    if type(data.overlays) == 'table' then
        for key in pairs(Data.Overlays) do
            local o = data.overlays[key]
            if type(o) == 'table' then
                d.overlays[key] = {
                    style = Int(o.style, -1, 254, -1),
                    opacity = Float(o.opacity, 0.0, 1.0, 1.0),
                    color = Int(o.color, 0, 255, 0),
                }
            end
        end
    end

    local hair = type(data.hair) == 'table' and data.hair or {}
    d.hair = {
        style = Int(hair.style, 0, nil, 0),
        texture = Int(hair.texture, 0, nil, 0),
        color = Int(hair.color, 0, 255, 0),
        highlight = Int(hair.highlight, 0, 255, 0),
    }
    d.eyeColor = Int(data.eyeColor, 0, #Data.EyeColours - 1, 0)
    d.components = CleanSlots(data.components, Data.ComponentSlots, 0)
    d.props = CleanSlots(data.props, Data.PropSlots, -1)
    d.v = 1
    return d
end

-- --------------------------------------------------------------------------------------------
-- Applying to the ped (values the game doesn't have, e.g. a removed addon item, fall back to 0)
-- --------------------------------------------------------------------------------------------
local function ApplyOverlay(ped, key, o)
    local def = Data.Overlays[key]
    local style = o.style
    if style >= GetPedHeadOverlayNum(def.id) then style = -1 end
    SetPedHeadOverlay(ped, def.id, style >= 0 and style or 255, o.opacity)
    if def.colorType then
        local colour = math.min(o.color, MaxColour(def.colorType == 2 and 'makeup' or 'hair'))
        SetPedHeadOverlayColor(ped, def.id, def.colorType, colour, colour)
    end
end

local function ApplyHairStyle(ped, hair)
    local style, texture = hair.style, hair.texture
    if style >= GetNumberOfPedDrawableVariations(ped, 2) then style = 0 end
    if texture >= GetNumberOfPedTextureVariations(ped, 2, style) then texture = 0 end
    SetPedComponentVariation(ped, 2, style, texture, 0)
end

local function ApplyHairColour(ped, hair)
    local max = MaxColour('hair')
    SetPedHairTint(ped, math.min(hair.color, max), math.min(hair.highlight, max))
end

-- Head blend first: the face, overlay and hair colour natives need it (FiveM native docs).
local function ApplyHead(ped, d)
    local hb = d.headBlend
    SetPedHeadBlendData(ped, hb.mother, hb.father, 0, hb.mother, hb.father, 0, hb.shapeMix, hb.skinMix, 0.0, false)
    for i = 1, #Data.FaceFeatures do SetPedFaceFeature(ped, i - 1, d.faceFeatures[i]) end
    for key in pairs(Data.Overlays) do ApplyOverlay(ped, key, d.overlays[key]) end
    ApplyHairColour(ped, d.hair)
    SetPedEyeColor(ped, d.eyeColor)
end

local function ApplyClothes(ped, components, props)
    for _, c in ipairs(components) do
        local drawable, texture = c.drawable, c.texture
        if drawable >= GetNumberOfPedDrawableVariations(ped, c.id) then drawable, texture = 0, 0 end
        if texture >= GetNumberOfPedTextureVariations(ped, c.id, drawable) then texture = 0 end
        SetPedComponentVariation(ped, c.id, drawable, texture, 0)
    end
    for _, p in ipairs(props) do
        if p.drawable < 0 or p.drawable >= GetNumberOfPedPropDrawableVariations(ped, p.id) then
            ClearPedProp(ped, p.id)
        else
            local texture = p.texture
            if texture >= GetNumberOfPedPropTextureVariations(ped, p.id, p.drawable) then texture = 0 end
            SetPedPropIndex(ped, p.id, p.drawable, texture, true)
        end
    end
end

--- Switch the player's model, keeping health and armour. Call inside a thread.
function Appearance.SetModel(model)
    local ped = PlayerPedId()
    if GetEntityModel(ped) == model then return true end
    if not IsModelInCdimage(model) or not IsModelAPed(model) then return false end
    RequestModel(model)
    local deadline = GetGameTimer() + 10000
    while not HasModelLoaded(model) do
        if GetGameTimer() > deadline then return false end
        Wait(10)
    end
    local health, armour = GetEntityHealth(ped), GetPedArmour(ped)
    SetPlayerModel(PlayerId(), model)
    SetModelAsNoLongerNeeded(model)
    ped = PlayerPedId()
    SetPedDefaultComponentVariation(ped)
    if health > 0 then SetEntityHealth(ped, math.min(health, GetEntityMaxHealth(ped))) end
    SetPedArmour(ped, armour)
    return true
end

--- Apply a whole look. Call inside a thread (a model change has to load). Returns true when done.
function Appearance.Apply(data)
    local d = Appearance.Validate(data)
    if not d then return false end
    applyToken = applyToken + 1
    local token = applyToken
    if not Appearance.SetModel(d.model) then return false end
    if token ~= applyToken then return false end -- a newer call took over while the model loaded
    local ped = PlayerPedId()
    if IsFreemode(d.model) then ApplyHead(ped, d) end
    ApplyHairStyle(ped, d.hair)
    ApplyClothes(ped, d.components, d.props)
    Current = d
    return true
end

--- A fresh freemode character: default parents, face and the model's default clothes. Inside a thread.
function Appearance.ApplyDefault(model)
    applyToken = applyToken + 1
    local token = applyToken
    if not Appearance.SetModel(model) then return false end
    if token ~= applyToken then return false end
    local ped = PlayerPedId()
    SetPedDefaultComponentVariation(ped)
    ClearAllPedProps(ped)
    local d = DefaultHead()
    d.model = model
    ApplyHead(ped, d)
    ApplyHairStyle(ped, d.hair)
    d.components, d.props = ReadClothes(ped)
    Current = d
    return true
end

-- --------------------------------------------------------------------------------------------
-- Editing piece by piece (the menus)
-- --------------------------------------------------------------------------------------------
local function Live()
    local ped = PlayerPedId()
    if not Current or Current.model ~= GetEntityModel(ped) then Current = ReadPed(ped) end
    return Current, ped
end

--- The look being edited (a copy, for showing values in the menus).
function Appearance.Live()
    local d, ped = Live()
    d = Copy(d)
    d.hair.style = GetPedDrawableVariation(ped, 2)
    d.hair.texture = GetPedTextureVariation(ped, 2)
    return d
end

function Appearance.SetHeadBlend(field, value)
    local d, ped = Live()
    d.headBlend[field] = value
    ApplyHead(ped, d)
end

function Appearance.SetFaceFeature(index, value)
    local d, ped = Live()
    d.faceFeatures[index] = value
    SetPedFaceFeature(ped, index - 1, value)
end

function Appearance.SetOverlay(key, field, value)
    local d, ped = Live()
    d.overlays[key][field] = value
    ApplyOverlay(ped, key, d.overlays[key])
end

function Appearance.SetHair(field, value)
    local d, ped = Live()
    d.hair.style = GetPedDrawableVariation(ped, 2)
    d.hair.texture = GetPedTextureVariation(ped, 2)
    d.hair[field] = value
    if field == 'style' then d.hair.texture = 0 end
    if field == 'style' or field == 'texture' then ApplyHairStyle(ped, d.hair) else ApplyHairColour(ped, d.hair) end
end

function Appearance.SetEyeColor(value)
    local d, ped = Live()
    d.eyeColor = value
    SetPedEyeColor(ped, value)
end

function Appearance.SetComponent(slot, drawable, texture)
    SetPedComponentVariation(PlayerPedId(), slot, drawable, texture, 0)
end

function Appearance.SetProp(slot, drawable, texture)
    local ped = PlayerPedId()
    if drawable < 0 then ClearPedProp(ped, slot) else SetPedPropIndex(ped, slot, drawable, texture, true) end
end

-- --------------------------------------------------------------------------------------------
-- Outfits (clothes and props only)
-- --------------------------------------------------------------------------------------------
function Appearance.GetOutfit()
    local ped = PlayerPedId()
    local components, props = ReadClothes(ped)
    return { model = GetEntityModel(ped), components = components, props = props }
end

--- Put an outfit on. Returns false, 'model' when it was saved on the other model.
function Appearance.ApplyOutfit(outfit)
    if type(outfit) ~= 'table' then return false end
    local ped = PlayerPedId()
    if Int(outfit.model, nil, nil, nil) ~= GetEntityModel(ped) then return false, 'model' end
    ApplyClothes(ped, CleanSlots(outfit.components, Data.ComponentSlots, 0), CleanSlots(outfit.props, Data.PropSlots, -1))
    return true
end

local function Same(a, b)
    if type(a) ~= type(b) then return false end
    if type(a) == 'number' then return math.abs(a - b) < 0.001 end
    if type(a) ~= 'table' then return a == b end
    for k, v in pairs(a) do
        if not Same(v, b[k]) then return false end
    end
    for k in pairs(b) do
        if a[k] == nil then return false end
    end
    return true
end
Appearance.Same = Same

--- `now` (optional) = Appearance.GetOutfit(), when checking many outfits at once.
function Appearance.IsWearing(outfit, now)
    now = now or Appearance.GetOutfit()
    return Int(outfit.model, nil, nil, nil) == now.model
        and Same(CleanSlots(outfit.components, Data.ComponentSlots, 0), now.components)
        and Same(CleanSlots(outfit.props, Data.PropSlots, -1), now.props)
end

-- --------------------------------------------------------------------------------------------
-- Colour swatches for nva_lib lists ({ r, g, b } per colour)
-- --------------------------------------------------------------------------------------------
local palettes = {}

function Appearance.Palette(kind)
    if palettes[kind] then return palettes[kind] end
    local out, any = {}, false
    for i = 0, MaxColour(kind) do
        local r, g, b
        if kind == 'makeup' then r, g, b = GetPedMakeupRgbColor(i) else r, g, b = GetPedHairRgbColor(i) end
        r, g, b = tonumber(r) or 0, tonumber(g) or 0, tonumber(b) or 0
        if r + g + b > 0 then any = true end
        out[#out + 1] = { r, g, b }
    end
    if any then palettes[kind] = out end -- don't keep an all-black palette read before the game was ready
    return out
end
