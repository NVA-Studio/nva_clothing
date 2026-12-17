-- Every menu: character creator, clothing store, barber shop and saved outfits. All drawn by nva_lib.
Menus = {}

local S = nil -- the open session; one at a time

local function Notify(message, kind) ClothingNotify(message, kind) end

function Menus.IsBusy() return S ~= nil end

-- --------------------------------------------------------------------------------------------
-- Helpers
-- --------------------------------------------------------------------------------------------
local numbered = {}

--- { '1 / n', '2 / n', ... }, with 'None' first when withNone is true.
local function Numbered(count, withNone)
    local key = (withNone and 'n' or '') .. count
    if numbered[key] then return numbered[key] end
    local out = {}
    if withNone then out[1] = 'None' end
    for i = 1, count do out[#out + 1] = ('%d / %d'):format(i, count) end
    numbered[key] = out
    return out
end

local function Clamp(v, lo, hi) return math.max(lo, math.min(hi, v)) end
local function Round(v) return math.floor(v + 0.5) end

-- Mixes 0.0 .. 1.0 and face features -1.0 .. 1.0 shown on -10 .. 10 sliders.
local function MixToSlider(mix) return Clamp(Round(mix * 20 - 10), -10, 10) end
local function SliderToMix(v) return (v + 10) / 20 end

local function Names(list)
    local out = {}
    for i, entry in ipairs(list) do out[i] = entry.name end
    return out
end

local function IndexOfId(list, id)
    for i, entry in ipairs(list) do
        if entry.id == id then return i end
    end
    return 1
end

local function Zone(coords)
    if not coords then return nil end
    local label = GetLabelText(GetNameOfZone(coords.x, coords.y, coords.z))
    if not label or label == '' or label == 'NULL' then return nil end
    return label
end

local function GenderModel(gender)
    if gender == nil then return nil end
    local g = tostring(gender):lower()
    if g:sub(1, 1) == 'f' or g == '1' then return Appearance.FEMALE end
    if g:sub(1, 1) == 'm' or g == '0' then return Appearance.MALE end
    return nil
end

--- A page whose rows are built from the ped every time it is shown (opened, or come back to).
local function Page(title, subtitle, focus, build)
    local menu = NvaUI.Menu(title, subtitle, {
        position = Config.MenuPosition,
        onOpen = function(m)
            if focus then Camera.Focus(focus) end
            if m.build then
                m:Clear()
                m.build(m)
            end
        end,
    })
    menu.build = build
    return menu
end

local function Rebuild(menu)
    menu:Clear()
    menu.build(menu)
    NvaUI.Refresh(menu)
end

--- First press arms the row (its label turns into `warning`), a second press within 4 s runs `action`.
local function Confirm(item, menu, label, warning, action)
    local now = GetGameTimer()
    if item.armedUntil and now < item.armedUntil then
        item.armedUntil = nil
        item.label = label
        action()
        return
    end
    item.armedUntil = now + 4000
    item.label = warning
    NvaUI.Refresh(menu)
    SetTimeout(4000, function()
        if item.armedUntil and GetGameTimer() >= item.armedUntil then
            item.armedUntil = nil
            item.label = label
            NvaUI.Refresh(menu)
        end
    end)
end

local function CleanName(text)
    text = tostring(text or ''):gsub('~[%w_]*~', ''):gsub('[~%c]', ''):gsub('^%s+', ''):gsub('%s+$', '')
    local length = utf8.len(text)
    if not length then return '' end
    if length > Config.OutfitNameLength then
        text = text:sub(1, utf8.offset(text, Config.OutfitNameLength + 1) - 1)
    end
    return text
end

local function FindOutfit(list, name)
    local lower = name:lower()
    for i, outfit in ipairs(list) do
        if outfit.name:lower() == lower then return i end
    end
end

-- --------------------------------------------------------------------------------------------
-- Rows shared by several pages
-- --------------------------------------------------------------------------------------------

--- Style list (None first), opacity slider and, when the overlay takes one, a colour list.
local function OverlayRows(menu, key, label)
    local def = Data.Overlays[key]
    local o = Appearance.Live().overlays[key]
    local count = GetPedHeadOverlayNum(def.id)
    local styleIndex = (o.style >= 0 and o.style < count) and (o.style + 2) or 1

    menu:List(label, ('Left / Right to browse. None removes the %s.'):format(label:lower()),
        Numbered(count, true), styleIndex, function(i)
            Appearance.SetOverlay(key, 'style', i - 2)
        end)
    menu:Slider(label .. ' Opacity', 'How strongly it shows.', 0, 10, Clamp(Round(o.opacity * 10), 0, 10), function(v)
        Appearance.SetOverlay(key, 'opacity', v / 10)
    end)
    if def.colorType then
        local palette = Appearance.Palette(def.colorType == 2 and 'makeup' or 'hair')
        menu:List(label .. ' Colour', { description = 'Left / Right to pick a colour.', swatches = palette, swatchTitle = label .. ' colour' },
            Numbered(#palette), Clamp(o.color + 1, 1, math.max(#palette, 1)), function(i)
                Appearance.SetOverlay(key, 'color', i - 1)
            end)
    end
end

-- --------------------------------------------------------------------------------------------
-- Pages (built once; their rows are rebuilt from the ped whenever they are shown)
-- --------------------------------------------------------------------------------------------
local Pages = { categories = {} }

Pages.heritage = Page('HERITAGE', 'Parents, resemblance and skin', 'head', function(menu)
    local hb = Appearance.Live().headBlend
    menu:List('Mother', 'The mother your character takes after.', Names(Data.Mothers), IndexOfId(Data.Mothers, hb.mother), function(i)
        Appearance.SetHeadBlend('mother', Data.Mothers[i].id)
    end)
    menu:List('Father', 'The father your character takes after.', Names(Data.Fathers), IndexOfId(Data.Fathers, hb.father), function(i)
        Appearance.SetHeadBlend('father', Data.Fathers[i].id)
    end)
    menu:Slider('Resemblance', { description = 'Left: more like the mother. Right: more like the father.', divider = true },
        -10, 10, MixToSlider(hb.shapeMix), function(v)
            Appearance.SetHeadBlend('shapeMix', SliderToMix(v))
        end)
    menu:Slider('Skin Tone', { description = "Left: the mother's skin. Right: the father's skin.", divider = true },
        -10, 10, MixToSlider(hb.skinMix), function(v)
            Appearance.SetHeadBlend('skinMix', SliderToMix(v))
        end)
end)

Pages.features = Page('FACE FEATURES', 'Shape the face', 'head', function(menu)
    local features = Appearance.Live().faceFeatures
    for i, feature in ipairs(Data.FaceFeatures) do
        menu:Slider(feature.name, { description = ('Left: %s. Right: %s.'):format(feature.left, feature.right), divider = true },
            -10, 10, Clamp(Round(features[i] * 10), -10, 10), function(v)
                Appearance.SetFaceFeature(i, v / 10)
            end)
    end
end)

Pages.hair = Page('HAIR', 'Style and colour', 'head', function(menu)
    local hair = Appearance.Live().hair
    local ped = PlayerPedId()
    local styles = math.max(GetNumberOfPedDrawableVariations(ped, 2), 1)
    local palette = Appearance.Palette('hair')
    local variant

    menu:List('Hair Style', 'Left / Right to browse the hair styles.', Numbered(styles), Clamp(hair.style + 1, 1, styles), function(i)
        Appearance.SetHair('style', i - 1)
        variant.options = Numbered(math.max(GetNumberOfPedTextureVariations(PlayerPedId(), 2, i - 1), 1))
        variant.index = 1
        NvaUI.Refresh(menu)
    end)
    local variants = math.max(GetNumberOfPedTextureVariations(ped, 2, hair.style), 1)
    variant = menu:List('Style Variant', 'Some styles come in more than one version.', Numbered(variants), Clamp(hair.texture + 1, 1, variants), function(i)
        Appearance.SetHair('texture', i - 1)
    end)
    menu:List('Hair Colour', { description = 'Left / Right to pick a colour.', swatches = palette, swatchTitle = 'Hair colour' },
        Numbered(#palette), Clamp(hair.color + 1, 1, math.max(#palette, 1)), function(i)
            Appearance.SetHair('color', i - 1)
        end)
    menu:List('Highlights', { description = 'A second colour mixed into the hair.', swatches = palette, swatchTitle = 'Highlight colour' },
        Numbered(#palette), Clamp(hair.highlight + 1, 1, math.max(#palette, 1)), function(i)
            Appearance.SetHair('highlight', i - 1)
        end)
end)

Pages.eyebrows = Page('EYEBROWS', 'Shape and colour', 'head', function(menu)
    OverlayRows(menu, 'eyebrows', 'Eyebrows')
end)

Pages.beard = Page('FACIAL HAIR', 'Beard and stubble', 'head', function(menu)
    OverlayRows(menu, 'beard', 'Facial Hair')
end)

Pages.makeup = Page('MAKEUP', 'Makeup, blush and lipstick', 'head', function(menu)
    OverlayRows(menu, 'makeup', 'Makeup')
    OverlayRows(menu, 'blush', 'Blush')
    OverlayRows(menu, 'lipstick', 'Lipstick')
end)

Pages.grooming = Page('HAIR & GROOMING', 'Hair, brows, beard, makeup, eyes', 'head', function(menu)
    menu:Submenu('Hair', { description = 'Style, variant, colour and highlights.', rightLabel = 'HEAD' }, Pages.hair)
    menu:Submenu('Eyebrows', { description = 'Shape, opacity and colour.', rightLabel = 'HEAD' }, Pages.eyebrows)
    menu:Submenu('Facial Hair', { description = 'Beard style, opacity and colour.', rightLabel = 'HEAD' }, Pages.beard)
    menu:Submenu('Makeup', { description = 'Makeup, blush and lipstick.', rightLabel = 'HEAD' }, Pages.makeup)
    menu:List('Eye Colour', 'Left / Right to pick an eye colour.', Data.EyeColours,
        Clamp(Appearance.Live().eyeColor + 1, 1, #Data.EyeColours), function(i)
            Appearance.SetEyeColor(i - 1)
        end)
end)

Pages.skin = Page('SKIN DETAILS', 'Blemishes, ageing and more', 'head', function(menu)
    OverlayRows(menu, 'blemishes', 'Blemishes')
    OverlayRows(menu, 'ageing', 'Ageing')
    OverlayRows(menu, 'complexion', 'Complexion')
    OverlayRows(menu, 'sundamage', 'Sun Damage')
    OverlayRows(menu, 'freckles', 'Moles & Freckles')
end)

Pages.body = Page('BODY DETAILS', 'Chest hair and body blemishes', 'torso', function(menu)
    OverlayRows(menu, 'chesthair', 'Chest Hair')
    OverlayRows(menu, 'bodymarks', 'Body Blemishes')
end)

-- One page per clothing slot: style, texture, and "go to number" for long lists.
local function CategoryRows(menu, cat)
    local ped = PlayerPedId()
    local isProp = cat.kind == 'prop'
    local count, drawable, texture
    if isProp then
        count = GetNumberOfPedPropDrawableVariations(ped, cat.slot)
        drawable = GetPedPropIndex(ped, cat.slot)
        texture = drawable >= 0 and GetPedPropTextureIndex(ped, cat.slot) or 0
    else
        count = GetNumberOfPedDrawableVariations(ped, cat.slot)
        drawable = GetPedDrawableVariation(ped, cat.slot)
        texture = GetPedTextureVariation(ped, cat.slot)
    end

    local function Textures(d)
        if d < 0 then return 1 end
        local n
        if isProp then n = GetNumberOfPedPropTextureVariations(PlayerPedId(), cat.slot, d)
        else n = GetNumberOfPedTextureVariations(PlayerPedId(), cat.slot, d) end
        return math.max(n, 1)
    end

    local function Put(d, t)
        if isProp then Appearance.SetProp(cat.slot, d, t) else Appearance.SetComponent(cat.slot, d, t) end
    end

    local styleOptions = isProp and Numbered(count, true) or Numbered(math.max(count, 1))
    local styleItem, textureItem

    local function Choose(d)
        drawable = d
        Put(d, 0)
        styleItem.index = isProp and (d + 2) or (d + 1)
        textureItem.options = Numbered(Textures(d))
        textureItem.index = 1
        NvaUI.Refresh(menu)
    end

    styleItem = menu:List('Style', ('Left / Right to browse %s.'):format(cat.label:lower()), styleOptions,
        Clamp(isProp and (drawable + 2) or (drawable + 1), 1, #styleOptions), function(i)
            Choose(isProp and (i - 2) or (i - 1))
        end)
    local textures = Textures(drawable)
    textureItem = menu:List('Texture', 'The colour or pattern of this style.', Numbered(textures), Clamp(texture + 1, 1, textures), function(i)
        Put(drawable, i - 1)
    end)
    menu:Button('~c~Go to style number', ('Type a number from 1 to %d to jump straight to it.'):format(count), function()
        CreateThread(function()
            local text = NvaUI.AwaitInput({ title = ('%s: style number (1 - %d)'):format(cat.label, count), maxLength = 6 })
            local n = tonumber(text)
            if not n then return end
            n = math.floor(n)
            if n < 1 or n > count then
                Notify(('Pick a number from 1 to %d.'):format(count), 'error')
                return
            end
            Choose(n - 1)
        end)
    end)
end

for _, cat in ipairs(Data.Wardrobe) do
    Pages.categories[cat.key] = Page(cat.label:upper(), 'Style and texture', cat.focus, function(menu)
        CategoryRows(menu, cat)
    end)
end

local function CategoryLinks(menu)
    for _, cat in ipairs(Data.Wardrobe) do
        menu:Submenu(cat.label, { description = ('Browse %s.'):format(cat.label:lower()), rightLabel = cat.badge }, Pages.categories[cat.key])
    end
end

Pages.clothing = Page('CLOTHING', 'Everything you wear', 'body', CategoryLinks)

-- --------------------------------------------------------------------------------------------
-- Saved outfits
-- --------------------------------------------------------------------------------------------
local function Wear(outfit)
    local s = S
    if not s then return end
    local ok, why = Appearance.ApplyOutfit(outfit)
    if not ok then
        Notify(why == 'model' and 'That outfit was saved on the other model.' or 'That outfit could not be put on.', 'error')
        return
    end
    if s.kind == 'outfits' then
        Storage.SaveAppearance(s.key, Appearance.Get())
        Notify(('Now wearing [%s].'):format(outfit.name), 'success')
    else
        Notify(('Wearing [%s]. Save your look to keep it.'):format(outfit.name), 'info')
    end
end

local function OutfitPage(name)
    return Page(name, 'Saved outfit', 'body', function(menu)
        menu:Button('~g~Wear', 'Put this outfit on.', function()
            local list = Storage.LoadOutfits(S.key)
            local i = FindOutfit(list, name)
            if i then Wear(list[i]) end
        end)

        local overwriteLabel = 'Overwrite With Current Clothes'
        menu:Button(overwriteLabel, 'Replace this outfit with what you are wearing now.', function(item)
            Confirm(item, menu, overwriteLabel, '~o~Press again to overwrite', function()
                local s = S
                local list = Storage.LoadOutfits(s.key)
                local i = FindOutfit(list, name)
                if not i then return end
                local outfit = Appearance.GetOutfit()
                outfit.name = list[i].name
                list[i] = outfit
                Storage.SaveOutfits(s.key, list)
                Notify(('Updated [%s] with your current clothes.'):format(outfit.name), 'success')
                NvaUI.Refresh(menu)
            end)
        end)

        menu:Button('Rename', 'Give this outfit a new name.', function()
            CreateThread(function()
                local s = S
                local text = NvaUI.AwaitInput({ title = 'New outfit name', default = name, maxLength = Config.OutfitNameLength })
                if text == nil or S ~= s then return end
                local newName = CleanName(text)
                if newName == '' then
                    Notify("The name can't be empty.", 'error')
                    return
                end
                local list = Storage.LoadOutfits(s.key)
                local i = FindOutfit(list, name)
                if not i then return end
                local other = FindOutfit(list, newName)
                if other and other ~= i then
                    Notify(('You already have an outfit called [%s].'):format(newName), 'error')
                    return
                end
                list[i].name = newName
                Storage.SaveOutfits(s.key, list)
                Notify(('Renamed [%s] to [%s].'):format(name, newName), 'success')
                NvaUI.Back()
            end)
        end)

        local deleteLabel = '~r~Delete'
        menu:Button(deleteLabel, 'Remove this outfit for good.', function(item)
            Confirm(item, menu, deleteLabel, '~r~Press again to delete', function()
                local s = S
                local list = Storage.LoadOutfits(s.key)
                local i = FindOutfit(list, name)
                if not i then return end
                table.remove(list, i)
                Storage.SaveOutfits(s.key, list)
                Notify(('Deleted [%s].'):format(name), 'success')
                NvaUI.Back()
            end)
        end)
    end)
end

local function SaveNewOutfit(menu)
    local s = S
    if not s then return end
    local list = Storage.LoadOutfits(s.key)
    if #list >= Config.MaxOutfits then
        Notify(('You can keep %d outfits. Delete one first.'):format(Config.MaxOutfits), 'error')
        return
    end
    local text = NvaUI.AwaitInput({ title = 'Outfit name', placeholder = 'Work clothes', maxLength = Config.OutfitNameLength })
    if text == nil or S ~= s then return end
    local name = CleanName(text)
    if name == '' then
        Notify("The name can't be empty.", 'error')
        return
    end
    list = Storage.LoadOutfits(s.key)
    if FindOutfit(list, name) then
        Notify(('You already have an outfit called [%s]. Open it to overwrite it.'):format(name), 'error')
        return
    end
    local outfit = Appearance.GetOutfit()
    outfit.name = name
    list[#list + 1] = outfit
    Storage.SaveOutfits(s.key, list)
    Notify(('Saved outfit [%s].'):format(name), 'success')
    Rebuild(menu)
end

local function OutfitRows(menu)
    local list = Storage.LoadOutfits(S.key)
    menu:Button('~g~Save Current Outfit', {
        description = ('Save what you are wearing under a name. %d / %d used.'):format(#list, Config.MaxOutfits),
        rightLabel = 'NEW',
    }, function()
        CreateThread(function() SaveNewOutfit(menu) end)
    end)
    if #list == 0 then
        menu:Button('~c~No saved outfits yet', { description = 'Outfits you save show up here.', disabled = true })
    end
    local wearing = Appearance.GetOutfit()
    for _, outfit in ipairs(list) do
        local male = tonumber(outfit.model) == Appearance.MALE
        local female = tonumber(outfit.model) == Appearance.FEMALE
        menu:Submenu(outfit.name, {
            description = ('Wear, overwrite, rename or delete.~n~~c~Saved on the %s model.'):format(male and 'male' or female and 'female' or 'current'),
            rightLabel = Appearance.IsWearing(outfit, wearing) and 'WEARING' or 'SAVED',
        }, function() return OutfitPage(outfit.name) end)
    end
end

Pages.outfits = Page('SAVED OUTFITS', 'Your outfits', 'body', OutfitRows)

-- --------------------------------------------------------------------------------------------
-- Sessions: camera, frozen ped and the "leave without saving" rules
-- --------------------------------------------------------------------------------------------
local function Finish(s, saved)
    if not saved and s.revert and s.snapshot and not Appearance.Same(Appearance.Get(), s.snapshot) then
        Appearance.Apply(s.snapshot)
        Notify('Changes discarded.', 'info')
    end
    Camera.Stop()
    NvaUI.Hud('controls', nil)
    local ped = PlayerPedId()
    FreezeEntityPosition(ped, false)
    SetPlayerInvincible(PlayerId(), s.invincible == true)
    if s.returnTo then
        SetEntityCoords(ped, s.returnTo.x, s.returnTo.y, s.returnTo.z, false, false, false, false)
        SetEntityHeading(ped, s.returnTo.w)
    end
    if S == s then S = nil end
    TriggerEvent('nva_clothing:menuClosed', s.kind, saved == true, s.isNew)
end

--- Close the open menu. save = true keeps the look; false puts the old one back (store, barber, creator).
function Menus.Close(save)
    local s = S
    if not s or s.closing then return end
    s.closing = true
    if save then
        Storage.SaveAppearance(s.key, Appearance.Get())
        Notify(s.isNew and 'Character saved. Welcome!' or 'Look saved.', 'success')
    end
    NvaUI.Close()
    CreateThread(function() Finish(s, save == true) end)
end

--- The resource is stopping: undo the camera and freeze right away.
function Menus.Abort()
    local s = S
    if not s then return end
    S = nil
    s.closing = true
    Camera.Stop(true)
    FreezeEntityPosition(PlayerPedId(), false)
    SetPlayerInvincible(PlayerId(), s.invincible == true)
end

local function Reopen(s)
    SetTimeout(0, function()
        if S == s and not s.closing then NvaUI.Open(s.root) end
    end)
end

-- Back on the first page.
local function OnRootClose(s)
    if S ~= s or s.closing or s.quiet then return end
    if s.isNew then
        Notify('Finish your character first: choose ~g~Save Character~s~.', 'warning')
        Reopen(s)
        return
    end
    if s.revert and GetGameTimer() > (s.discardUntil or 0) and not Appearance.Same(Appearance.Get(), s.snapshot) then
        s.discardUntil = GetGameTimer() + 5000
        Notify('You have unsaved changes. Press ~b~Back~s~ again to leave without saving.', 'warning')
        Reopen(s)
        return
    end
    s.closing = true
    CreateThread(function() Finish(s, false) end)
end

local function Loop(s)
    local lastPed, checkAt, missingSince = nil, 0, nil
    while S == s do
        local ped = PlayerPedId()
        if ped ~= lastPed then -- the ped is replaced when the model changes
            FreezeEntityPosition(ped, true)
            lastPed = ped
        end
        DisableAllControlActions(0)
        EnableControlAction(0, 245, true) -- chat
        EnableControlAction(0, 249, true) -- push to talk
        HideHudAndRadarThisFrame()
        Camera.Update(ped)

        -- If something else closed our menu, end cleanly instead of leaving the camera stuck.
        local now = GetGameTimer()
        if now >= checkAt and not s.closing then
            checkAt = now + 250
            if exports.nva_lib:IsMenuOpen() or exports.nva_lib:IsInputOpen() then
                missingSince = nil
            elseif not missingSince then
                missingSince = now
            elseif now - missingSince > 1500 then
                missingSince = nil
                if s.isNew then
                    s.quiet = true
                    NvaUI.Close()
                    s.quiet = false
                    NvaUI.Open(s.root)
                else
                    Menus.Close(false)
                end
            end
        end
        Wait(0)
    end
end

-- Call inside a thread.
local function Start(kind, charKey, opts)
    if S then
        Notify('Close the menu you have open first.', 'error')
        return nil
    end
    local ped = PlayerPedId()
    if IsPedInAnyVehicle(ped, false) then
        Notify('Get out of the vehicle first.', 'error')
        return nil
    end
    if IsEntityDead(ped) then return nil end

    local s = { kind = kind, key = charKey, isNew = opts.isNew == true, revert = kind ~= 'outfits' and opts.isNew ~= true }
    S = s
    s.invincible = GetPlayerInvincible(PlayerId())
    s.snapshot = Appearance.Get()

    local room = s.isNew and Config.Creator.coords
    if room then
        local from, heading = GetEntityCoords(ped), GetEntityHeading(ped)
        s.returnTo = { x = from.x, y = from.y, z = from.z, w = heading }
        RequestCollisionAtCoord(room.x, room.y, room.z)
        SetEntityCoords(ped, room.x, room.y, room.z, false, false, false, false)
        SetEntityHeading(ped, room.w or 0.0)
        local deadline = GetGameTimer() + 3000
        while not HasCollisionLoadedAroundEntity(ped) and GetGameTimer() < deadline do Wait(10) end
    end

    SetCurrentPedWeapon(ped, GetHashKey('WEAPON_UNARMED'), true)
    ClearPedTasks(ped)
    FreezeEntityPosition(ped, true)
    SetPlayerInvincible(PlayerId(), true)
    Camera.Start()
    NvaUI.Hud('controls', '~b~Q / E~s~  rotate      ~b~W / S~s~  zoom', 1)
    CreateThread(function() Loop(s) end)
    return s
end

local function Root(s, title, subtitle, focus)
    local root = NvaUI.Menu(title, subtitle, {
        position = Config.MenuPosition,
        onOpen = function() Camera.Focus(focus) end,
        onClose = function() OnRootClose(s) end,
    })
    s.root = root
    return root
end

-- --------------------------------------------------------------------------------------------
-- The four menus (call inside a thread)
-- --------------------------------------------------------------------------------------------

--- opts = { isNew = true/false, gender = 'Male' | 'Female' (new characters) }
function Menus.OpenCreator(charKey, opts)
    opts = opts or {}
    local s = Start('creator', charKey, opts)
    if not s then return end

    local model = GetEntityModel(PlayerPedId())
    if s.isNew then
        model = GenderModel(opts.gender) or (Appearance.IsFreemode(model) and model) or Appearance.MALE
        Appearance.ApplyDefault(model)
    elseif not Appearance.IsFreemode(model) then
        model = Appearance.MALE
        Appearance.ApplyDefault(model)
    end
    if S ~= s then return end

    local root = Root(s, 'CHARACTER CREATOR', s.isNew and 'Create your character' or 'Edit your character', 'body')
    local sexToken = 0
    root:List('Sex', s.isNew and 'Male or female.' or 'Changing this starts the look over (Back without saving undoes it).',
        { 'Male', 'Female' }, model == Appearance.FEMALE and 2 or 1, function(i)
            sexToken = sexToken + 1
            local token = sexToken
            CreateThread(function()
                if S ~= s or token ~= sexToken then return end
                Appearance.ApplyDefault(i == 2 and Appearance.FEMALE or Appearance.MALE)
            end)
        end)
    root:Submenu('Heritage', { description = 'Parents, resemblance and skin tone.', rightLabel = 'HEAD' }, Pages.heritage)
    root:Submenu('Face Features', { description = 'Nose, brows, cheeks, eyes, lips, jaw, chin and neck.', rightLabel = 'HEAD' }, Pages.features)
    root:Submenu('Hair & Grooming', { description = 'Hair, eyebrows, facial hair, makeup and eye colour.', rightLabel = 'HEAD' }, Pages.grooming)
    root:Submenu('Skin Details', { description = 'Blemishes, ageing, complexion, sun damage and freckles.', rightLabel = 'HEAD' }, Pages.skin)
    root:Submenu('Body Details', { description = 'Chest hair and body blemishes.', rightLabel = 'TORSO' }, Pages.body)
    root:Submenu('Clothing', { description = 'Everything you wear, head to toe.', rightLabel = 'BODY' }, Pages.clothing)
    root:Button(s.isNew and '~g~Save Character' or '~g~Save Changes', {
        description = s.isNew and 'Save your character and start playing.' or 'Keep these changes.',
        rightLabel = 'SAVE',
    }, function() Menus.Close(true) end)
    NvaUI.Open(root)
end

function Menus.OpenStore(charKey, label, coords)
    local s = Start('store', charKey, {})
    if not s then return end
    local root = Root(s, (label or 'Clothing Store'):upper(), Zone(coords) or 'Pick your clothes', 'body')
    CategoryLinks(root)
    root:Submenu('Saved Outfits', { description = 'Wear, save, rename or delete your outfits.', rightLabel = 'OUTFITS' }, Pages.outfits)
    root:Button('~g~Save Look', {
        description = 'Keep what you have on. Leaving without saving puts your old clothes back.',
        rightLabel = 'SAVE',
    }, function() Menus.Close(true) end)
    NvaUI.Open(root)
end

function Menus.OpenBarber(charKey, label, coords)
    if not Appearance.IsFreemode(GetEntityModel(PlayerPedId())) then
        Notify('The barber only works on freemode characters.', 'error')
        return
    end
    local s = Start('barber', charKey, {})
    if not s then return end
    local root = Root(s, (label or 'Barber Shop'):upper(), Zone(coords) or 'Hair, beard, brows and makeup', 'head')
    root:Submenu('Hair', { description = 'Style, variant, colour and highlights.', rightLabel = 'HEAD' }, Pages.hair)
    root:Submenu('Facial Hair', { description = 'Beard style, opacity and colour.', rightLabel = 'HEAD' }, Pages.beard)
    root:Submenu('Eyebrows', { description = 'Shape, opacity and colour.', rightLabel = 'HEAD' }, Pages.eyebrows)
    root:Submenu('Makeup', { description = 'Makeup, blush and lipstick.', rightLabel = 'HEAD' }, Pages.makeup)
    root:Button('~g~Save Look', {
        description = 'Keep this look. Leaving without saving puts your old look back.',
        rightLabel = 'SAVE',
    }, function() Menus.Close(true) end)
    NvaUI.Open(root)
end

function Menus.OpenOutfits(charKey, label)
    local s = Start('outfits', charKey, {})
    if not s then return end
    local root = Root(s, (label or 'Wardrobe'):upper(), 'Your saved outfits', 'body')
    root.build = OutfitRows
    local open = root.onOpen
    root.onOpen = function(m)
        open(m)
        m:Clear()
        OutfitRows(m)
    end
    NvaUI.Open(root)
end
