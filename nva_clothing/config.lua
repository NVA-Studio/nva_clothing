Config = {}

-- 'auto' | 'standalone' | 'qbx' | 'qb' | 'esx' | 'ox'
-- auto uses the first one that is started: qbx_core, qb-core, es_extended, ox_core, otherwise standalone.
Config.Framework = 'auto'

-- Looks and outfits are saved with FiveM KVP on each player's PC (no SQL).
-- Framework mode keeps one save per character id; standalone mode keeps one save per player PC.
-- Apply the saved look automatically when a character loads (framework) or the player spawns.
-- When nva_spawn is running it does this itself, so nothing is applied twice.
Config.AutoLoad = true

Config.MenuPosition = 'left'      -- 'left' or 'right'
Config.NotifyTitle = 'Clothing'

-- Commands. ace = false: everyone may use it. ace = 'name': only players allowed that ACE,
-- e.g. add_ace group.admin nva_clothing.skin allow
Config.Commands = {
    clothing = { enabled = true, name = 'clothing', ace = false },              -- clothing menu anywhere
    outfits  = { enabled = true, name = 'outfits',  ace = false },              -- saved outfits anywhere
    skin     = { enabled = true, name = 'skin',     ace = 'nva_clothing.skin' } -- full creator; /skin [id] opens it for another player
}

Config.MaxOutfits = 50
Config.OutfitNameLength = 32

-- New characters
Config.Creator = {
    -- Optional: move the player here while they make a new character (vector4 with heading),
    -- then back to where they were. nil = make the character where the player stands.
    coords = nil,
}

-- Store and barber prompts
Config.Interact = {
    key = 38,              -- E (INPUT_PICKUP)
    keyLabel = 'E',
    distance = 1.8,        -- metres from the point
    marker = {
        enabled = true,
        type = 1,
        drawDistance = 12.0,
        size = vector3(1.2, 1.2, 0.35),
        color = { 56, 189, 248, 110 },
    },
}

Config.Blips = {
    clothing = { enabled = true, sprite = 73, colour = 0, scale = 0.7, name = 'Clothing Store' },
    barber   = { enabled = true, sprite = 71, colour = 0, scale = 0.7, name = 'Barber Shop' },
}

-- Preview camera while a menu is open. distance / height / look are metres from the ped's centre.
Config.Camera = {
    presets = {
        body  = { distance = 2.6,  height = 0.2,   look = 0.0,   fov = 45.0 },
        head  = { distance = 0.85, height = 0.65,  look = 0.65,  fov = 38.0 },
        torso = { distance = 1.4,  height = 0.35,  look = 0.25,  fov = 45.0 },
        legs  = { distance = 1.6,  height = -0.35, look = -0.5,  fov = 45.0 },
        feet  = { distance = 1.2,  height = -0.65, look = -0.85, fov = 45.0 },
    },
    smoothing = 8.0,       -- higher = faster camera moves between presets
    rotateSpeed = 120.0,   -- degrees per second while holding Q / E (or A / D)
    zoomSpeed = 1.5,       -- metres per second while holding W / S
    minDistance = 0.5,
    maxDistance = 4.0,
}

-- The 14 GTA V clothing stores (marker positions inside each store).
Config.ClothingStores = {
    { label = 'Discount Store', coords = vector3(72.3, -1399.1, 28.4) },    -- Strawberry
    { label = 'Ponsonbys',      coords = vector3(-703.8, -152.3, 36.4) },   -- Rockford Hills
    { label = 'Ponsonbys',      coords = vector3(-167.9, -299.0, 38.7) },   -- Burton
    { label = 'Binco',          coords = vector3(428.7, -800.1, 28.5) },    -- Textile City
    { label = 'Binco',          coords = vector3(-829.4, -1073.7, 10.3) },  -- Vespucci Canals
    { label = 'Ponsonbys',      coords = vector3(-1447.8, -242.5, 48.8) },  -- Morningwood
    { label = 'Discount Store', coords = vector3(11.6, 6514.2, 30.9) },     -- Paleto Bay
    { label = 'Suburban',       coords = vector3(123.6, -219.4, 53.6) },    -- Hawick
    { label = 'Discount Store', coords = vector3(1696.3, 4829.3, 41.1) },   -- Grapeseed
    { label = 'Suburban',       coords = vector3(618.1, 2759.6, 41.1) },    -- Harmony
    { label = 'Discount Store', coords = vector3(1190.6, 2713.4, 37.2) },   -- Route 68, east of Harmony
    { label = 'Suburban',       coords = vector3(-1193.4, -772.3, 16.3) },  -- Del Perro
    { label = 'Suburban',       coords = vector3(-3172.5, 1048.1, 19.9) },  -- Chumash
    { label = 'Discount Store', coords = vector3(-1108.4, 2708.9, 18.1) },  -- Route 68, by the Zancudo
}

-- The 7 GTA V barber shops (hair, facial hair, eyebrows and makeup).
Config.BarberShops = {
    { label = 'Bob Mulét',       coords = vector3(-814.3, -183.8, 36.6) },   -- Rockford Hills
    { label = 'Herr Kutz',       coords = vector3(136.8, -1708.4, 28.3) },   -- Davis
    { label = 'Beach Combover',  coords = vector3(-1282.6, -1116.8, 6.0) },  -- Vespucci
    { label = "O'Sheas Barbers", coords = vector3(1931.5, 3729.7, 31.8) },   -- Sandy Shores
    { label = 'Herr Kutz',       coords = vector3(1212.8, -472.9, 65.2) },   -- Mirror Park
    { label = 'Hair on Hawick',  coords = vector3(-32.9, -152.3, 56.1) },    -- Hawick
    { label = 'Herr Kutz',       coords = vector3(-278.1, 6228.5, 30.7) },   -- Paleto Bay
}

-- Optional wardrobe spots: they open the saved outfits menu (apartments, job lockers, ...).
-- Add one per spot: { label = 'Wardrobe', coords = vector3(x, y, z) }
Config.Wardrobes = {}
