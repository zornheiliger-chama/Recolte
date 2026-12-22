local _, R = ...
local D = {}
R.Direction = D

-- Map X is east, map Y is south. Facing is counter-clockwise from north.
function D.Relative(dx, dy, facing)
    if not R.Number(dx) or not R.Number(dy) or not R.Number(facing) then return nil end
    local distance = math.sqrt(dx * dx + dy * dy)
    if distance < 1 then return nil end
    local c, s = math.cos(facing), math.sin(facing)
    return (dx * c - dy * s) / distance, (-dx * s - dy * c) / distance, distance
end

function D.Vector(node)
    if node.directionDemo then return 30, -40 end
    local gm = R.Source.GetGatherMate()
    local hbd = gm and gm.HBD
    if not hbd then return nil end
    local zone, nx, ny = node.zone, node.x, node.y
    if node.live then
        if not node.guid then return nil end
        if node.guid and R.Call(UnitGUID, node.unit) ~= node.guid then return nil end
        local wx, wy, instance = R.Call(hbd.GetUnitWorldPosition, hbd, node.unit)
        zone = R.Call(hbd.GetPlayerZone, hbd)
        if not R.Number(wx) or not R.Number(wy) or not R.Number(instance) or not R.Number(zone) then return nil end
        nx, ny = R.Call(hbd.GetZoneCoordinatesFromWorldInstance, hbd, wx, wy, instance, zone)
    end
    if not R.Number(zone) or not R.Number(nx) or not R.Number(ny) then return nil end
    local px, py, instance = R.Call(hbd.GetPlayerWorldPosition, hbd)
    if not R.Number(px) or not R.Number(py) or not R.Number(instance) then return nil end
    px, py = R.Call(hbd.GetZoneCoordinatesFromWorldInstance, hbd, px, py, instance, zone)
    local width, height = R.Call(hbd.GetZoneSize, hbd, zone)
    if not R.Number(px) or not R.Number(py) or not R.Number(width) or not R.Number(height) or width <= 0 or height <= 0 then return nil end
    return (nx - px) * width * .9144, (ny - py) * height * .9144
end

function D.Create(parent)
    local f = CreateFrame("Frame", nil, parent)
    -- A separate compass medallion follows the banner's position and scale,
    -- while inheriting its visibility so it cannot remain orphaned on screen.
    f:SetPoint("TOP", parent, "BOTTOM", 0, -12); f:SetSize(112, 108)
    f.lines, f.rim = {}, {}
    if type(f.CreateLine) ~= "function" then return f end
    local function decoration(x1, y1, x2, y2, thickness, role)
        local line = f:CreateLine(nil, "BACKGROUND")
        line:SetThickness(thickness)
        line:SetStartPoint("CENTER", f, x1, y1 + 8); line:SetEndPoint("CENTER", f, x2, y2 + 8)
        f.rim[#f.rim + 1] = { line = line, role = role }
    end
    for i = 0, 31 do
        local a, b = i * math.pi / 16, (i + 1) * math.pi / 16
        decoration(math.cos(a) * 35, math.sin(a) * 35, math.cos(b) * 35, math.sin(b) * 35, 7, "bg")
        decoration(math.cos(a) * 35, math.sin(a) * 35, math.cos(b) * 35, math.sin(b) * 35, 1.5, "gold")
        decoration(math.cos(a) * 30, math.sin(a) * 30, math.cos(b) * 30, math.sin(b) * 30, 1, "accent")
    end
    for i = 0, 3 do
        local a = i * math.pi / 2
        decoration(math.cos(a) * 32, math.sin(a) * 32, math.cos(a) * 41, math.sin(a) * 41, 2, "gold")
    end
    decoration(-49, 0, -42, 0, 2, "accent"); decoration(42, 0, 49, 0, 2, "accent")
    for i = 1, 12 do
        local line = f:CreateLine(nil, "OVERLAY")
        line:SetThickness(i == 1 and 10 or i == 2 and 5 or 2.5); f.lines[i] = line
    end
    f.caption = f:CreateFontString(nil, "OVERLAY")
    R.Theme.Font(f.caption, 11); R.Theme.Text(f.caption, "text")
    f.caption:SetPoint("TOP", f, "CENTER", 0, -36); f.caption:SetWidth(140); f.caption:SetText(R.L.DIRECTION)
    f:Hide()
    return f
end

function D.Distance(node)
    local dx, dy = D.Vector(node)
    if R.Number(dx) and R.Number(dy) then return math.sqrt(dx * dx + dy * dy) end
end

function D.Update(f, node)
    if not f or #f.lines == 0 then return end
    if not R.settings.direction or not node then f:Hide(); return end
    local dx, dy = D.Vector(node)
    local facing = node.directionDemo and 0 or R.Call(GetPlayerFacing)
    local x, y, distance = D.Relative(dx, dy, facing)
    if not x then f:Hide(); return end
    for _, entry in ipairs(f.rim) do entry.line:SetColorTexture(unpack(R.Theme.colors[entry.role])) end
    local function stroke(i, along1, across1, along2, across2, role)
        local line = f.lines[i]
        line:SetColorTexture(unpack(R.Theme.colors[role]))
        line:SetStartPoint("CENTER", f, x * along1 + y * across1, y * along1 - x * across1 + 8)
        line:SetEndPoint("CENTER", f, x * along2 + y * across2, y * along2 - x * across2 + 8)
    end
    stroke(1, -18, 0, 11, 0, "accent")
    stroke(2, -17, 0, 13, 0, "gold")
    for i = 0, 8 do
        local along, width = 25 - i * 2.2, i * 1.4
        stroke(i + 3, along, -width, along, width, "gold")
    end
    stroke(12, -15, 0, 17, 0, "text")
    f.caption:SetText(string.format(R.L.METERS, math.floor(distance + .5)))
    f:Show()
    return distance
end
