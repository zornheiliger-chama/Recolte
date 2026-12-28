local _, R = ...
local S = { kinds = { "Herb Gathering", "Mining" } }
R.Source = S

function S.GetGatherMate()
    if not LibStub then return nil end
    local ok, ace = pcall(function() return LibStub("AceAddon-3.0", true) end)
    if not ok or not ace then return nil end
    return R.Call(ace.GetAddon, ace, "GatherMate2", true)
end

function S.Tracking()
    return R.Tracking.Active()
end

-- GatherMate aliases (for example Wilted Peacebloom) share a canonical node ID.
-- Use the same display name for both recorded and actual interaction targets.
function S.Name(gm, kind, id, fallback)
    local name = R.Number(id) and gm and R.Call(gm.GetNameForNode, gm, kind, id)
    if type(name) == "string" and name ~= "" then return name end
    return type(fallback) == "string" and fallback ~= "" and fallback or R.L.RESOURCE
end

-- Uses GatherMate's public iterator; never examines native minimap dots or tooltips.
function S.Snapshot()
    local gm = S.GetGatherMate()
    if not gm then return nil, "MISSING" end
    S.gm = gm
    local hbd = gm.HBD
    if not hbd or type(gm.FindNearbyNode) ~= "function" or type(gm.GetNodesForZone) ~= "function"
        or type(gm.DecodeLoc) ~= "function" then return nil, "API" end
    local tracking = {}
    if R.settings.trackingOnly or R.settings.linkTracking then tracking = S.Tracking() end
    if not tracking then return nil, "TRACKING_API" end
    local kinds = {}
    for _, kind in ipairs(S.kinds) do
        local enabled = kind == "Mining" and R.settings.ore or kind == "Herb Gathering" and R.settings.herbs
        if enabled and (not (R.settings.trackingOnly or R.settings.linkTracking) or tracking[kind]) then kinds[#kinds + 1] = kind end
    end
    if #kinds == 0 then return {}, "NO_TRACKING", 0 end
    local wx, wy, instance = R.Call(hbd.GetPlayerWorldPosition, hbd)
    local zone = R.Call(hbd.GetPlayerZone, hbd)
    if not R.Number(wx) or not R.Number(wy) or not R.Number(instance) or not R.Number(zone) then return nil, "POSITION" end
    zone = gm.phasing and gm.phasing[zone] or zone
    if not R.Number(zone) then return nil, "POSITION" end
    local x, y = R.Call(hbd.GetZoneCoordinatesFromWorldInstance, hbd, wx, wy, instance, zone)
    local width, height = R.Call(hbd.GetZoneSize, hbd, zone)
    if not R.Number(x) or not R.Number(y) or not R.Number(width) or not R.Number(height) or width <= 0 or height <= 0 then
        return nil, "POSITION"
    end
    local list, total = {}, 0
    local searchYards = (R.settings.radius + 15) / .9144
    for _, kind in ipairs(kinds) do
        -- Import does not emit per-node events, so read the live database rather than caching it.
        for _ in gm:GetNodesForZone(zone, kind, not R.settings.respectFilters) do total = total + 1 end
        for coord, nodeID in gm:FindNearbyNode(zone, x, y, kind, searchYards, not R.settings.respectFilters) do
            if R.Number(coord) and R.Number(nodeID) then
                local nx, ny = R.Call(gm.DecodeLoc, gm, coord)
                if R.Number(nx) and R.Number(ny) then
                    local dx, dy = (nx - x) * width * .9144, (ny - y) * height * .9144
                    local texture = gm.nodeTextures and gm.nodeTextures[kind] and gm.nodeTextures[kind][nodeID]
                    local name = S.Name(gm, kind, nodeID)
                    local quality, itemID = R.Priority.Quality(kind, nodeID)
                    list[#list + 1] = {
                        key = tostring(zone) .. ":" .. kind .. ":" .. tostring(coord), zone = zone,
                        kind = kind, nodeID = nodeID, quality = quality, itemID = itemID,
                        name = type(name) == "string" and name or R.L.RESOURCE,
                        icon = texture or (kind == "Mining" and "Interface\\Icons\\Trade_Mining" or "Interface\\Icons\\Trade_Herbalism"),
                        distance = math.sqrt(dx * dx + dy * dy), dx = dx, dy = dy, x = nx, y = ny,
                    }
                end
            end
        end
    end
    return list, total == 0 and "EMPTY" or "ACTIVE", total
end
