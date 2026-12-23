local _, R = ...
local V = { told = {}, setupValues = { SoftTargetInteract = "3", SoftTargetInteractOnlyInRange = "0", SoftTargetInteractRange = "40" } }
R.Live = V

local function knownName(gm, kind, name)
    if not gm or type(name) ~= "string" or name == "" then return nil end
    return R.Call(gm.GetIDForNode, gm, kind, name)
end

function V.CursorKind(unit)
    if type(SetUnitCursorTexture) ~= "function" then return nil end
    V.probe = V.probe or CreateFrame("Frame"):CreateTexture(nil, "ARTWORK")
    if not R.Call(SetUnitCursorTexture, V.probe, unit, nil, false) then return nil end
    local texture = R.Call(V.probe.GetTexture, V.probe)
    local paths = { ["Herb Gathering"] = "GatherHerbs", Mining = "Mine" }
    for kind, file in pairs(paths) do
        for _, prefix in ipairs({ "", "Unable" }) do
            local path = "Interface\\Cursor\\" .. prefix .. file
            if texture == path or texture == path .. ".blp" then return kind end
            local id = R.Call(GetFileIDFromPath, path)
            if R.Number(id) and texture == id then return kind end
        end
    end
end

function V.Read()
    if not R.settings.liveEnabled or R.Call(UnitIsGameObject, "softinteract") ~= true then return nil end
    local gm = R.Source.GetGatherMate()
    local names, name = {}, R.Call(UnitName, "softinteract")
    local displayName = type(name) == "string" and name ~= "" and name or nil
    if type(name) == "string" and name ~= "" then names[#names + 1] = name end
    local tooltip = C_TooltipInfo and R.Call(C_TooltipInfo.GetUnit, "softinteract")
    if type(tooltip) == "table" and R.Plain(tooltip.lines) and type(tooltip.lines) == "table" then
        for i = 1, math.min(#tooltip.lines, 12) do
            local line = tooltip.lines[i]
            if R.Plain(line) and type(line) == "table" and R.Plain(line.leftText) and type(line.leftText) == "string" then
                names[#names + 1] = line.leftText
                if i == 1 and not displayName and line.leftText ~= "" then displayName = line.leftText end
            end
        end
    end
    local kind, id = V.CursorKind("softinteract"), nil
    local foundName
    for _, text in ipairs(names) do
        for _, candidate in ipairs({ "Herb Gathering", "Mining" }) do
            local candidateID = knownName(gm, candidate, text)
            if R.Number(candidateID) and (not kind or kind == candidate) then kind, id, foundName = candidate, candidateID, text; break end
        end
        if foundName then break end
    end
    -- No generic interactable-object alert: NPCs, chests and quest objects are excluded.
    if not kind or not R.Tracking.Allowed(kind) then return nil end
    if R.settings.trackingOnly or R.settings.linkTracking then
        local active = R.Tracking.Active()
        if not active or not active[kind] then return nil end
    end
    foundName = foundName or displayName
    local guid = R.Call(UnitGUID, "softinteract")
    if type(guid) ~= "string" then guid = nil end
    local icon = id and gm and gm.nodeTextures and gm.nodeTextures[kind] and gm.nodeTextures[kind][id]
    local quality, itemID = R.Priority.Quality(kind, id)
    return { key = "live:" .. (guid or kind .. ":" .. (foundName or "?")), guid = guid,
        name = foundName or (kind == "Mining" and R.L.ORE_NEAR or R.L.HERB_NEAR), kind = kind,
        icon = icon or (kind == "Mining" and "Interface\\Icons\\Trade_Mining" or "Interface\\Icons\\Trade_Herbalism"),
        live = true, unit = "softinteract", nodeID = id, quality = quality, itemID = itemID }
end

function V.Pending()
    local node = V.Read()
    V.lastRead = node
    if not node then V.currentKey = nil; return nil end
    if not R.Growth.Allowed(node) then return nil end
    local distance = R.Direction.Distance(node)
    if distance and distance <= R.arrivalRadius then V.Mark(node); return nil end
    local now = R.Now()
    local last = V.told[node.key]
    if node.key == V.currentKey or (last and now - last < R.settings.cooldown) then return nil end
    return node
end
function V.Mark(node)
    local now = R.Now()
    V.currentKey, V.told[node.key] = node.key, now
    for key, stamp in pairs(V.told) do if now - stamp > math.max(1800, R.settings.cooldown * 2) then V.told[key] = nil end end
end

function V.Defer(node)
    V.told[node.key] = nil
    if V.currentKey == node.key then V.currentKey = nil end
end

-- Explicit setup button only; the scanner never writes game preferences.
function V.Setup()
    if R.Call(InCombatLockdown) then R.Print(R.L.LIVE_SETUP_COMBAT); return false end
    if not C_CVar or type(C_CVar.GetCVar) ~= "function" or type(C_CVar.SetCVar) ~= "function" then R.Print(R.L.LIVE_SETUP_FAILED); return false end
    local saved = RecolteDB.liveCVars
    if type(saved) == "table" then
        for key, desired in pairs(V.setupValues) do
            local old = saved[key]
            if type(old) == "string" and R.Call(C_CVar.GetCVar, key) == desired then
                local ok = pcall(C_CVar.SetCVar, key, old)
                if not ok then R.Print(R.L.LIVE_SETUP_FAILED); return false end
            end
        end
        RecolteDB.liveCVars = nil
        R.Print(R.L.LIVE_RESTORED)
    else
        local backup = {}
        for key in pairs(V.setupValues) do
            local value = R.Call(C_CVar.GetCVar, key)
            if type(value) ~= "string" then R.Print(R.L.LIVE_SETUP_FAILED); return false end
            backup[key] = value
        end
        RecolteDB.liveCVars = backup
        for key, desired in pairs(V.setupValues) do
            local ok = pcall(C_CVar.SetCVar, key, desired)
            if not ok then R.Print(R.L.LIVE_SETUP_FAILED); return false end
        end
        R.settings.liveEnabled = true
        R.Print(R.L.LIVE_CONFIGURED)
    end
    R.SettingsChanged()
    return true
end
