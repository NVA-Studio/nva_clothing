-- Map blips and the [E] prompt at clothing stores, barber shops and wardrobe spots.
-- Far from every point the loop sleeps 1.5 s; it only runs every frame within the marker's draw distance.
local points, blips = {}, {}

local PROMPTS = {
    clothing = 'Browse %s',
    barber = 'Visit %s',
    wardrobe = 'Open %s',
}

local function Add(kind, list)
    for _, entry in ipairs(list or {}) do
        if entry.coords then
            points[#points + 1] = { kind = kind, label = entry.label or 'Wardrobe', coords = entry.coords }
        end
    end
end

Add('clothing', Config.ClothingStores)
Add('barber', Config.BarberShops)
Add('wardrobe', Config.Wardrobes)

for _, point in ipairs(points) do
    local style = Config.Blips[point.kind]
    if style and style.enabled then
        local blip = AddBlipForCoord(point.coords.x, point.coords.y, point.coords.z)
        SetBlipSprite(blip, style.sprite)
        SetBlipColour(blip, style.colour)
        SetBlipScale(blip, style.scale)
        SetBlipAsShortRange(blip, true)
        BeginTextCommandSetBlipName('STRING')
        AddTextComponentSubstringPlayerName(style.name)
        EndTextCommandSetBlipName(blip)
        blips[#blips + 1] = blip
    end
end

local function OpenPoint(point)
    if point.kind == 'clothing' then
        OpenClothingStore(point.label, point.coords)
    elseif point.kind == 'barber' then
        OpenBarberShop(point.label, point.coords)
    else
        OpenOutfits(point.label)
    end
end

CreateThread(function()
    if #points == 0 then return end
    local marker = Config.Interact.marker
    local showing = nil -- the point whose prompt is on screen

    while true do
        local sleep = 1500
        local ped = PlayerPedId()
        local busy = Menus.IsBusy() or IsPedInAnyVehicle(ped, false) or IsEntityDead(ped)

        if not busy then
            local pos = GetEntityCoords(ped)
            local best, bestDist = nil, math.huge
            for _, point in ipairs(points) do
                local d = #(pos - point.coords)
                if d < bestDist then best, bestDist = point, d end
            end

            if bestDist < marker.drawDistance then
                sleep = 0
                if marker.enabled then
                    local c, size, col = best.coords, marker.size, marker.color
                    DrawMarker(marker.type, c.x, c.y, c.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, size.x, size.y, size.z,
                        col[1], col[2], col[3], col[4], false, false, 2, false, nil, nil, false)
                end
                local dx, dy = pos.x - best.coords.x, pos.y - best.coords.y
                if math.sqrt(dx * dx + dy * dy) <= Config.Interact.distance and math.abs(pos.z - best.coords.z) < 3.0 then
                    if showing ~= best then
                        showing = best
                        NvaUI.Hud('prompt', ('~b~[%s]~s~ %s'):format(Config.Interact.keyLabel, PROMPTS[best.kind]:format(best.label)), 0)
                    end
                    if IsControlJustReleased(0, Config.Interact.key) then
                        showing = nil
                        NvaUI.Hud('prompt', nil)
                        OpenPoint(best)
                    end
                elseif showing then
                    showing = nil
                    NvaUI.Hud('prompt', nil)
                end
            elseif bestDist < 60.0 then
                sleep = 500
            end
        end

        if busy and showing then
            showing = nil
            NvaUI.Hud('prompt', nil)
        end
        if sleep > 0 and showing then
            showing = nil
            NvaUI.Hud('prompt', nil)
        end
        Wait(sleep)
    end
end)

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then return end
    for _, blip in ipairs(blips) do RemoveBlip(blip) end
end)
