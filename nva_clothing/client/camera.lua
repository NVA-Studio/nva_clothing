-- Preview camera while a clothing menu is open. It sits in front of where the ped faced when the
-- menu opened; Q / E (or A / D) turn the ped, W / S zoom, and Focus() glides to a body part.
Camera = {}

local cam = nil
local center, heading = nil, 0.0
local current, target = nil, nil
local zoom = 0.0

local function Preset(name)
    local p = Config.Camera.presets[name] or Config.Camera.presets.body
    return { distance = p.distance, height = p.height, look = p.look, fov = p.fov }
end

local function Place()
    local rad = math.rad(heading)
    local fx, fy = -math.sin(rad), math.cos(rad)
    local distance = current.distance + zoom
    SetCamCoord(cam, center.x + fx * distance, center.y + fy * distance, center.z + current.height)
    PointCamAtCoord(cam, center.x, center.y, center.z + current.look)
    SetCamFov(cam, current.fov)
end

function Camera.Start()
    if cam then return end
    local ped = PlayerPedId()
    center = GetEntityCoords(ped)
    heading = GetEntityHeading(ped)
    current, target, zoom = Preset('body'), Preset('body'), 0.0
    cam = CreateCamWithParams('DEFAULT_SCRIPTED_CAMERA', center.x, center.y, center.z, 0.0, 0.0, 0.0, current.fov, false, 0)
    Place()
    SetCamActive(cam, true)
    RenderScriptCams(true, true, 600, true, true)
end

--- Glide to a preset: 'body', 'head', 'torso', 'legs' or 'feet'.
function Camera.Focus(name)
    if not cam then return end
    target, zoom = Preset(name), 0.0
end

--- Every frame while a menu is open.
function Camera.Update(ped)
    if not cam then return end
    local dt = GetFrameTime()
    local k = 1.0 - math.exp(-Config.Camera.smoothing * dt)
    for key, value in pairs(target) do current[key] = current[key] + (value - current[key]) * k end

    local turn = 0.0
    if IsDisabledControlPressed(0, 44) or IsDisabledControlPressed(0, 34) then turn = turn + 1.0 end -- Q / A
    if IsDisabledControlPressed(0, 38) or IsDisabledControlPressed(0, 35) then turn = turn - 1.0 end -- E / D
    if turn ~= 0.0 then
        SetEntityHeading(ped, GetEntityHeading(ped) + turn * Config.Camera.rotateSpeed * dt)
    end

    local step = 0.0
    if IsDisabledControlPressed(0, 32) then step = step - 1.0 end -- W: closer
    if IsDisabledControlPressed(0, 33) then step = step + 1.0 end -- S: further
    zoom = zoom + step * Config.Camera.zoomSpeed * dt
    local distance = current.distance + zoom
    if distance < Config.Camera.minDistance then
        zoom = Config.Camera.minDistance - current.distance
    elseif distance > Config.Camera.maxDistance then
        zoom = Config.Camera.maxDistance - current.distance
    end

    Place()
end

function Camera.Stop(instant)
    if not cam then return end
    RenderScriptCams(false, not instant, instant and 0 or 500, true, true)
    DestroyCam(cam, false)
    cam = nil
end
