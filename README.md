# nva_clothing

A free character creator, clothing store, barber shop and saved-outfits resource for FiveM by
[NVA Studio](https://nva-studio.store). Every menu is drawn by **nva_lib** (required), so it looks like the rest of
your NVA resources. Keyboard only, Lua 5.4, no SQL.

<p align="center">
  <img src="https://nva-studio.store/clothes1.png" alt="nva_clothing Preview 1" width="320" />
  &nbsp;&nbsp;
  <img src="https://nva-studio.store/clothes2.png" alt="nva_clothing Preview 2" width="320" />
</p>

<p align="left">
  <a href="https://nva-studio.store/"><img src="https://nva-studio.store/button-nva-studio-store.png" alt="NVA Studio Store" height="144"></a>
  &nbsp;
  <a href="https://discord.gg/RpmfNkMaTZ"><img src="https://nva-studio.store/button-nva-studio-discord.png" alt="NVA Studio Discord" height="144"></a>
</p>

- **Character creator** for the freemode models: sex, heritage (22 mothers, 24 fathers, resemblance and skin tone),
  20 face features, hair (style, variant, colour, highlights), eyebrows, facial hair, makeup, blush, lipstick,
  eye colour, skin details, chest hair, and the full wardrobe.
- **Clothing stores**: all 14 GTA V stores (Suburban, Ponsonbys, Binco, Discount Store) with blips and an `[E]` prompt.
  15 slots: tops, undershirts, arms/gloves, pants, shoes, masks, bags/parachutes, accessories/chains, body armor,
  decals, hats, glasses, ears, watches, bracelets. Each has style, texture and "go to style number".
- **Barber shops**: all 7 GTA V barbers (hair, facial hair, eyebrows, makeup).
- **Saved outfits**: save under a name, wear, overwrite, rename and delete (two presses to confirm).
- **Preview camera** that glides to the body, head, torso, legs or feet for the page you are on.
  Q / E (or A / D) turn the ped, W / S zoom.
- **Frameworks**: qbx_core, qb-core, es_extended, ox_core or standalone, detected automatically.
- **nva_spawn**: new characters go straight into the creator; existing characters get their saved look back.

| | |
|---|---|
| Clothing stores | 14 |
| Barber shops | 7 |
| Clothing slots | 15 (10 components, 5 props) |
| Face features | 20 |
| Head overlays | 12 |
| Exports | 8 |
| Idle cost | the store loop sleeps 1.5 s when you are far from every store |

## Requirements

- nva_lib (its menu toolkit `@nva_lib/imports/menu.lua`)

## Install

1. Put the `nva_clothing` folder in your server's `resources`.
2. In `server.cfg`, start nva_lib before it:
   ```
   ensure nva_lib
   ensure nva_clothing
   ```
3. Remove or stop any other clothing / appearance resource that does the same job
   (qb-clothing, illenium-appearance, fivem-appearance, esx_skin...), so two menus don't fight over the ped.

**Don't rename the resource.** Saved looks and outfits are stored in KVP, which belongs to the resource name.

## Saved data

Looks and outfits are saved with FiveM KVP **on each player's PC** (client side), the same way nva_spawn saves the
last location. Nothing is written to a database.

- Framework mode: one look and one outfit list per character id (qb/qbx `citizenid`, ESX `identifier`, ox `charId`).
- Standalone mode: one look and one outfit list per PC.

A player who joins from a different PC starts without their saved look. With nva_spawn running, a character with
no saved look is sent to the character creator.

## Commands

| Command | Default | What it does |
|---|---|---|
| `/clothing` | everyone | the clothing store menu anywhere |
| `/outfits` | everyone | the saved outfits menu anywhere |
| `/skin [id]` | ACE `nva_clothing.skin` | the full character creator for yourself, or for player `id` |

Names, on/off and the ACE of each command are in `Config.Commands`. `ace = false` lets everyone use it. Example:

```
add_ace group.admin nva_clothing.skin allow
```

## Configuration (`config.lua`)

| Setting | What it does |
|---|---|
| `Config.Framework` | `'auto'`, `'standalone'`, `'qbx'`, `'qb'`, `'esx'` or `'ox'` |
| `Config.AutoLoad` | put the saved look back when a character loads or the player spawns |
| `Config.MenuPosition` | `'left'` or `'right'` |
| `Config.MaxOutfits`, `Config.OutfitNameLength` | outfit limits |
| `Config.Creator.coords` | optional `vector4`: where new characters are made (they are moved back afterwards) |
| `Config.Interact` | key, distance and marker of the store prompts |
| `Config.Blips` | blip sprite, colour, scale and name for stores and barbers |
| `Config.Camera` | camera presets, smoothing, turn and zoom speed |
| `Config.ClothingStores`, `Config.BarberShops` | the locations |
| `Config.Wardrobes` | optional spots that open the saved outfits menu: `{ label = 'Wardrobe', coords = vector3(x, y, z) }` |

`config.lua` and `bridge/*.lua` are left out of escrow so they can be edited.

## Exports (client)

```lua
exports.nva_clothing:OpenCreator(isNewCharacter, opts) -- opts = { charId = ..., gender = 'Male' | 'Female' } (optional)
exports.nva_clothing:OpenClothingStore()
exports.nva_clothing:OpenBarberShop()
exports.nva_clothing:OpenOutfits()
exports.nva_clothing:GetAppearance()          -- the full look as a table
exports.nva_clothing:SetAppearance(data, save) -- put a look on; save = true also keeps it as the saved look
exports.nva_clothing:LoadAppearance(opts)     -- put the saved look back; opts = { charId = ... }
                                              -- true = found, false = this character has none, nil = id not known yet
exports.nva_clothing:SaveAppearance()         -- save what the player looks like now
```

A new character can't leave the creator without choosing **Save Character**. In the store, the barber and `/skin`,
leaving without saving asks for a second Back and then puts the old look back.

## Events (client)

```lua
AddEventHandler('nva_clothing:menuClosed', function(kind, saved, isNewCharacter)
    -- kind: 'creator' | 'store' | 'barber' | 'outfits'
end)
```

## nva_spawn

nva_spawn's `bridge/client.lua` checks `GetResourceState('nva_clothing') == 'started'` after the spawn:

- new character: `exports.nva_clothing:OpenCreator(true, { charId, gender })`
- existing character: `exports.nva_clothing:LoadAppearance({ charId })`, and the creator when that returns `false`
- without nva_clothing: new characters still get `Config.DefaultAppearanceTrigger` (illenium-appearance / fivem-appearance)

While nva_spawn runs, nva_clothing doesn't load looks on the framework's "player loaded" event itself, so nothing
is applied twice.

## Other frameworks

`bridge/server.lua` returns the character id for each framework, and `bridge/client.lua` lists the events that mean
"a character loaded". Add yours there.

## License

**nva_clothing is free, but it is not open source.** It's released under the
[NVA Studio Free Resource License](LICENSE). In short:

- ✅ Use it on servers you own or run, including servers that make money, and change it for your own server.
- ❌ Don't sell it, put it in anything paid, re-upload it anywhere else, or remove the credits.
- ❌ Don't claim it as your own or use the NVA Studio name or logo for your own products.

Want to share it? Link to this repository or to [nva-studio.store/products/clothing](https://nva-studio.store/products/clothing).
Questions or permission requests: [Discord](https://discord.gg/RpmfNkMaTZ).

`nva_lib` is a separate NVA Studio resource with its own license; this repository only uses its exports.

## Links

- **Store:** [nva-studio.store/products/clothing](https://nva-studio.store/products/clothing)
- **Docs:** [nva-studio.store/docs/clothing](https://nva-studio.store/docs/clothing)
- **Support:** [Discord](https://discord.gg/RpmfNkMaTZ)

© 2026 NVA Studio. All rights reserved except as granted in the [LICENSE](LICENSE).
