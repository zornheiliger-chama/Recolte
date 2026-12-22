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
    f:SetPoint("TOP", parent, "BOTTOM", 0, -12); f:SetSize(112, 114)
    f.ring = f:CreateTexture(nil, "BACKGROUND")
    f.ring:SetPoint("CENTER", 0, 8); f.ring:SetSize(100, 100)
    R.Theme.Asset(f.ring, "Compass", true)
    f.needle = f:CreateTexture(nil, "ARTWORK")
    f.needle:SetPoint("CENTER", 0, 8); f.needle:SetSize(82, 82)
    R.Theme.Asset(f.needle, "Arrow")
    f.caption = f:CreateFontString(nil, "OVERLAY")
    R.Theme.Font(f.caption, 17); R.Theme.Text(f.caption, "gold")
    f.caption:SetPoint("TOP", f, "CENTER", 0, -43); f.caption:SetWidth(140); f.caption:SetText(R.L.DIRECTION)
    f:Hide()
    return f
end

function D.Distance(node)
    local dx, dy = D.Vector(node)
    if R.Number(dx) and R.Number(dy) then return math.sqrt(dx * dx + dy * dy) end
end

function D.Update(f, node)
    if not f then return end
    if not R.settings.direction or not node then f:Hide(); return end
    local dx, dy = D.Vector(node)
    local facing = node.directionDemo and 0 or R.Call(GetPlayerFacing)
    local x, y, distance = D.Relative(dx, dy, facing)
    if not x then f:Hide(); return end
    -- One HD texture rotates as a single piece, rather than a collection of
    -- short pixel-snapped strokes. The pointer remains relative to the player.
    f.needle:SetRotation(math.atan2(-x, y))
    f.caption:SetText(string.format(R.L.METERS, math.floor(distance + .5)))
    f:Show()
    return distance
end
