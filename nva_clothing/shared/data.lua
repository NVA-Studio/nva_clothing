-- Game data used by the menus. Nothing here needs editing.
Data = {}

Data.ModelNames = { male = 'mp_m_freemode_01', female = 'mp_f_freemode_01' }

-- Head blend face ids: 0-20 and 42-44 are male, 21-41 and 45 female.
-- The first id of the blend is the mother, the second the father (FiveM native docs).
Data.Mothers = {
    { id = 21, name = 'Hannah' }, { id = 22, name = 'Audrey' }, { id = 23, name = 'Jasmine' },
    { id = 24, name = 'Giselle' }, { id = 25, name = 'Amelia' }, { id = 26, name = 'Isabella' },
    { id = 27, name = 'Zoe' }, { id = 28, name = 'Ava' }, { id = 29, name = 'Camila' },
    { id = 30, name = 'Violet' }, { id = 31, name = 'Sophia' }, { id = 32, name = 'Evelyn' },
    { id = 33, name = 'Nicole' }, { id = 34, name = 'Ashley' }, { id = 35, name = 'Grace' },
    { id = 36, name = 'Brianna' }, { id = 37, name = 'Natalie' }, { id = 38, name = 'Olivia' },
    { id = 39, name = 'Elizabeth' }, { id = 40, name = 'Charlotte' }, { id = 41, name = 'Emma' },
    { id = 45, name = 'Misty' },
}

Data.Fathers = {
    { id = 0, name = 'Benjamin' }, { id = 1, name = 'Daniel' }, { id = 2, name = 'Joshua' },
    { id = 3, name = 'Noah' }, { id = 4, name = 'Andrew' }, { id = 5, name = 'Juan' },
    { id = 6, name = 'Alex' }, { id = 7, name = 'Isaac' }, { id = 8, name = 'Evan' },
    { id = 9, name = 'Ethan' }, { id = 10, name = 'Vincent' }, { id = 11, name = 'Angel' },
    { id = 12, name = 'Diego' }, { id = 13, name = 'Adrian' }, { id = 14, name = 'Gabriel' },
    { id = 15, name = 'Michael' }, { id = 16, name = 'Santiago' }, { id = 17, name = 'Kevin' },
    { id = 18, name = 'Louis' }, { id = 19, name = 'Samuel' }, { id = 20, name = 'Anthony' },
    { id = 42, name = 'Claude' }, { id = 43, name = 'Niko' }, { id = 44, name = 'John' },
}

-- SetPedFaceFeature indexes 0-19 (stored 1-20 here). left / right = what -1.0 / +1.0 do.
Data.FaceFeatures = {
    { name = 'Nose Width',        left = 'narrow',  right = 'wide' },
    { name = 'Nose Peak Height',  left = 'down',    right = 'up' },
    { name = 'Nose Peak Length',  left = 'long',    right = 'short' },
    { name = 'Nose Bone Curve',   left = 'crooked', right = 'curved' },
    { name = 'Nose Tip',          left = 'up',      right = 'down' },
    { name = 'Nose Bone Twist',   left = 'left',    right = 'right' },
    { name = 'Brow Height',       left = 'up',      right = 'down' },
    { name = 'Brow Depth',        left = 'in',      right = 'out' },
    { name = 'Cheekbone Height',  left = 'up',      right = 'down' },
    { name = 'Cheekbone Width',   left = 'in',      right = 'out' },
    { name = 'Cheek Width',       left = 'puffed',  right = 'gaunt' },
    { name = 'Eye Opening',       left = 'wide',    right = 'squinted' },
    { name = 'Lip Thickness',     left = 'full',    right = 'thin' },
    { name = 'Jaw Width',         left = 'narrow',  right = 'wide' },
    { name = 'Jaw Shape',         left = 'round',   right = 'square' },
    { name = 'Chin Height',       left = 'down',    right = 'up' },
    { name = 'Chin Length',       left = 'in',      right = 'out' },
    { name = 'Chin Shape',        left = 'pointed', right = 'square' },
    { name = 'Chin Cleft',        left = 'none',    right = 'deep' },
    { name = 'Neck Thickness',    left = 'thin',    right = 'thick' },
}

-- Head overlays (SetPedHeadOverlay ids). colorType: 1 = hair colours, 2 = makeup colours.
Data.Overlays = {
    blemishes  = { id = 0,  name = 'Blemishes' },
    beard      = { id = 1,  name = 'Facial Hair',      colorType = 1 },
    eyebrows   = { id = 2,  name = 'Eyebrows',         colorType = 1 },
    ageing     = { id = 3,  name = 'Ageing' },
    makeup     = { id = 4,  name = 'Makeup' },
    blush      = { id = 5,  name = 'Blush',            colorType = 2 },
    complexion = { id = 6,  name = 'Complexion' },
    sundamage  = { id = 7,  name = 'Sun Damage' },
    lipstick   = { id = 8,  name = 'Lipstick',         colorType = 2 },
    freckles   = { id = 9,  name = 'Moles & Freckles' },
    chesthair  = { id = 10, name = 'Chest Hair',       colorType = 1 },
    bodymarks  = { id = 11, name = 'Body Blemishes' },
}

Data.EyeColours = {
    'Green', 'Emerald', 'Light Blue', 'Ocean Blue', 'Light Brown', 'Dark Brown', 'Hazel', 'Dark Gray',
    'Light Gray', 'Pink', 'Yellow', 'Purple', 'Blackout', 'Shades of Gray', 'Tequila Sunrise', 'Atomic',
    'Warp', 'ECola', 'Space Ranger', 'Ying Yang', 'Bullseye', 'Lizard', 'Dragon', 'Extra Terrestrial',
    'Goat', 'Smiley', 'Possessed', 'Demon', 'Infected', 'Alien', 'Undead', 'Zombie',
}

-- Clothing slots. kind 'component' = SetPedComponentVariation, 'prop' = SetPedPropIndex.
-- focus = camera preset, badge = the pill on the right of the menu row.
Data.Wardrobe = {
    { key = 'tops',        label = 'Jackets & Tops',       kind = 'component', slot = 11, focus = 'torso', badge = 'TORSO' },
    { key = 'undershirts', label = 'Undershirts',          kind = 'component', slot = 8,  focus = 'torso', badge = 'TORSO' },
    { key = 'arms',        label = 'Arms & Gloves',        kind = 'component', slot = 3,  focus = 'torso', badge = 'ARMS' },
    { key = 'pants',       label = 'Pants',                kind = 'component', slot = 4,  focus = 'legs',  badge = 'LEGS' },
    { key = 'shoes',       label = 'Shoes',                kind = 'component', slot = 6,  focus = 'feet',  badge = 'FEET' },
    { key = 'masks',       label = 'Masks',                kind = 'component', slot = 1,  focus = 'head',  badge = 'HEAD' },
    { key = 'bags',        label = 'Bags & Parachutes',    kind = 'component', slot = 5,  focus = 'body',  badge = 'BACK' },
    { key = 'accessories', label = 'Accessories & Chains', kind = 'component', slot = 7,  focus = 'torso', badge = 'NECK' },
    { key = 'armor',       label = 'Body Armor',           kind = 'component', slot = 9,  focus = 'torso', badge = 'TORSO' },
    { key = 'decals',      label = 'Decals',               kind = 'component', slot = 10, focus = 'torso', badge = 'TORSO' },
    { key = 'hats',        label = 'Hats',                 kind = 'prop',      slot = 0,  focus = 'head',  badge = 'HEAD' },
    { key = 'glasses',     label = 'Glasses',              kind = 'prop',      slot = 1,  focus = 'head',  badge = 'HEAD' },
    { key = 'ears',        label = 'Ears',                 kind = 'prop',      slot = 2,  focus = 'head',  badge = 'HEAD' },
    { key = 'watches',     label = 'Watches',              kind = 'prop',      slot = 6,  focus = 'torso', badge = 'WRIST' },
    { key = 'bracelets',   label = 'Bracelets',            kind = 'prop',      slot = 7,  focus = 'torso', badge = 'WRIST' },
}

-- Component and prop slots an outfit holds (component 0 is the head, 2 is hair).
Data.ComponentSlots = { 1, 3, 4, 5, 6, 7, 8, 9, 10, 11 }
Data.PropSlots = { 0, 1, 2, 6, 7 }
