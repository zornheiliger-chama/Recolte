return function(R, eq, yes, near, setClock, setCombat, secret, hbd, gm)
    local D = R.Direction
    local x, y = D.Relative(0, -100, 0)
    near(x, 0, "north facing north: horizontal"); near(y, 1, "north facing north: forward")
    x, y = D.Relative(100, 0, 0); near(x, 1, "east facing north: right"); near(y, 0, "east facing north: sideways")
    x, y = D.Relative(-100, 0, 0); near(x, -1, "west facing north: left")
    x, y = D.Relative(0, 100, 0); near(y, -1, "south facing north: behind")
    x, y = D.Relative(100, 0, 3 * math.pi / 2); near(x, 0, "east facing east: centred"); near(y, 1, "east facing east: forward")
    eq(D.Relative(0, 0, 0), nil, "no invented bearing at the destination")
    eq(D.Relative(1, 0, secret), nil, "restricted facing rejected")
    local s = R.Validate({ posX = .4, posY = .5 })
    near(s.posX, .4, "migration preserves horizontal placement"); near(s.posY, .84, "migration raises old placement")
    s.posY = .6; R.Validate(s); near(s.posY, .6, "manual placement after migration is preserved")

    R.settings = R.Validate({ sound = false, herbs = false, radius = 120 })
    GetPlayerFacing = function() return 0 end
    local node = { zone = 1426, x = .6, y = .5 }
    x, y = D.Vector(node); near(x, 91.44, "known node direction uses current player position"); near(y, 0, "known eastward node has zero north/south component")
    local originalPosition = hbd.GetPlayerWorldPosition
    hbd.GetPlayerWorldPosition = function() return .59, .5, 0 end
    x, y = D.Vector(node); near(x, 9.144, "direction follows player movement")
    hbd.GetPlayerWorldPosition = originalPosition
    R.Alert.ShowNode({ name = "Preview", directionDemo = true }, true, true)
    yes(R.Alert.frame.direction:IsShown(), "direction visible in preview")
    R.settings.direction = false; R.Alert.ApplySettings()
    eq(R.Alert.frame.direction:IsShown(), false, "arrow toggle hides it")
    R.settings.direction = true

    local oldAPI, oldName, oldGuid = C_Minimap, UnitName, UnitGUID
    local oldObject, oldCursor, oldFiles, oldTooltips = UnitIsGameObject, SetUnitCursorTexture, GetFileIDFromPath, C_TooltipInfo
    local present, cursor, objectName, guid = false, 101, R.L.COPPER, "GameObject-0-0-0-0-1731-001"
    local object = true
    local header
    UnitIsGameObject = function(unit) return unit == "softinteract" and present and object end
    UnitName = function() return objectName end
    UnitGUID = function() return guid end
    GetFileIDFromPath = function(path)
        if path == "Interface\\Cursor\\Mine" then return 101 end
        if path == "Interface\\Cursor\\GatherHerbs" then return 102 end
    end
    SetUnitCursorTexture = function(texture) texture:SetTexture(cursor); return true end
    C_TooltipInfo = { GetUnit = function() return { lines = { { leftText = header or objectName }, { leftText = "Requires Mining 100" } } } end }
    C_Minimap = { GetNumTrackingTypes = function() return 2 end, GetTrackingInfo = function(i)
        return { spellID = i == 1 and 2383 or 2580, active = i == 2 }
    end }
    local oldResolver, oldNameResolver = gm.GetIDForNode, gm.GetNameForNode
    gm.GetNameForNode = function(_,kind,id)
        if kind=="Mining" and id==201 then return R.L.COPPER end
        if kind=="Herb Gathering" and id==401 then return R.L.PEACEBLOOM end
    end
    gm.GetIDForNode = function(_, kind, name)
        if kind == "Mining" and name == R.L.COPPER then return 201 end
        if kind == "Herb Gathering" and (name == R.L.PEACEBLOOM or name == "Pacifique fanée" or name == "Wilted Peacebloom") then return 401 end
    end
    gm.nodeTextures.Mining[201] = "copper-icon"
    R.Live.told, R.Live.currentKey = {}, nil
    R.Engine.states, R.Engine.lastAlert = {}, -math.huge
    R.Alert.Hide(true); setClock(1100)
    R.Scan(); eq(R.Alert.sourceLabel, R.L.KNOWN, "known-location mode remains distinct")
    present = true
    R.Scan()
    eq(R.Alert.sourceLabel, R.L.LIVE, "real proximity immediately replaces a known-location banner")
    eq(R.Alert.currentNode.name, R.L.COPPER, "live native name displayed")
    eq(R.Alert.currentNode.icon, "copper-icon", "live icon comes from matched catalogue entry")
    eq(R.Alert.frame.detail:GetText(), R.L.LIVE_DETAIL, "live detection is not presented as an unverified map prediction")
    eq(R.Alert.frame.direction:IsShown(), false, "no live arrow when object position is unavailable")
    local started = R.Alert.started
    setClock(1100.1); R.Scan(); eq(R.Alert.started, started, "same live object does not repeatedly restart the alert")
    guid = "GameObject-0-0-0-0-1731-002"
    setClock(1100.15)
    R.eventFrame.scripts.OnEvent(R.eventFrame, "PLAYER_SOFT_INTERACT_CHANGED")
    near(R.Alert.started, 1100.15, "native interaction event triggers without waiting for the polling timer")
    present = false; R.Scan(); present = true
    eq(R.Live.Pending(), nil, "returning to the same spawn respects the cooldown")
    object = false; eq(R.Live.Read(), nil, "NPCs excluded even with a matching name")
    object = true; cursor, objectName = 999, "Treasure Chest"
    eq(R.Live.Read(), nil, "chests and unknown interactable objects excluded")
    cursor, objectName, header, guid = secret, secret, secret, secret
    eq(R.Live.Read(), nil, "restricted name and cursor do not invent a resource")
    cursor = 101
    local generic = R.Live.Read()
    yes(generic and generic.live, "recognized gathering cursor still confirms resource category")
    eq(generic.name, R.L.ORE_NEAR, "restricted title uses generic ore name, never a tooltip requirement")
    eq(D.Vector(generic), nil, "anonymous live object has no invented direction")
    cursor, objectName, header, guid = 101, R.L.COPPER, nil, "GameObject-0-0-0-0-1731-003"
    R.settings.ore = false; eq(R.Live.Read(), nil, "live mode respects profession category filter"); R.settings.ore = true
    R.settings.liveEnabled = false; eq(R.Live.Read(), nil, "live mode can be disabled"); R.settings.liveEnabled = true
    local oldHerbs = R.settings.herbs
    R.settings.herbs, cursor, objectName = true, 102, "Pacifique fanée"
    local oldTracking = C_Minimap
    C_Minimap = { GetNumTrackingTypes = function() return 1 end, GetTrackingInfo = function() return { spellID = 2383, active = true } end }
    local herb = R.Live.Read()
    eq(herb.name, R.L.PEACEBLOOM, "native Wilted Peacebloom alias keeps canonical herb name")
    eq(herb.nodeID, 401, "canonical name preserves underlying resource identity")
    eq(R.Source.Name(gm, "Herb Gathering", 401), herb.name, "map and interaction names remain identical")
    R.Alert.ShowNode(herb, false, true)
    eq(R.Alert.frame.name:GetText(), R.L.PEACEBLOOM, "confirmed banner never appends or substitutes the wilted variant")
    objectName = "Wilted Peacebloom"
    eq(R.Live.Read().name, R.L.PEACEBLOOM, "English variant also uses the same canonical name")
    eq(R.Source.Name(gm, "Mining", nil, "Original unidentified vein"), "Original unidentified vein", "unknown resources keep their supplied real name")
    R.settings.herbs, C_Minimap, cursor, objectName = oldHerbs, oldTracking, 101, R.L.COPPER
    local oldUnitPosition = hbd.GetUnitWorldPosition
    hbd.GetUnitWorldPosition = function() return .6, .5, 0 end
    local live = R.Live.Read()
    x, y = D.Vector(live); near(x, 91.44, "live arrow uses only a readable actual object position")
    guid = "GameObject-0-0-0-0-1731-004"
    eq(D.Vector(live), nil, "a different soft target cannot reuse the previous object's arrow")
    hbd.GetUnitWorldPosition = oldUnitPosition

    -- Setup is explicit and reversible, and leaves subsequent user CVar edits alone.
    local oldCVars, writes = C_CVar, 0
    local cvars = { SoftTargetInteract = "0", SoftTargetInteractOnlyInRange = "1", SoftTargetInteractRange = "10" }
    C_CVar = { GetCVar = function(k) return cvars[k] end, SetCVar = function(k, v) writes = writes + 1; cvars[k] = v end }
    RecolteDB.liveCVars = nil
    yes(R.Live.Setup(), "explicit setup succeeds")
    eq(cvars.SoftTargetInteract, "3", "interaction target enabled by explicit setup")
    eq(cvars.SoftTargetInteractOnlyInRange, "0", "detection is not limited to immediate reach")
    eq(cvars.SoftTargetInteractRange, "15", "native interaction range stays within its supported short range")
    local before = writes; R.Scan(); eq(writes, before, "scanning never writes interaction preferences")
    cvars.SoftTargetInteractRange = "25"
    yes(R.Live.Setup(), "setup can restore previous settings")
    eq(cvars.SoftTargetInteract, "0", "original interaction preference restored")
    eq(cvars.SoftTargetInteractOnlyInRange, "1", "original range-only preference restored")
    eq(cvars.SoftTargetInteractRange, "25", "later user changes preserved")
    eq(RecolteDB.liveCVars, nil, "restoration clears its backup")
    setCombat(true); before = writes
    eq(R.Live.Setup(), false, "setup refuses combat")
    eq(writes, before, "no settings written in combat")
    setCombat(false); R.Scan(); eq(writes, before, "combat setup is not queued automatically")

    local scan = R.Scan
    local ticks = 0
    R.Scan = function() ticks = ticks + 1 end
    R.scanElapsed = 0
    R.eventFrame.scripts.OnUpdate(R.eventFrame, .09); eq(ticks, 0, "does not scan earlier than the configured interval")
    R.eventFrame.scripts.OnUpdate(R.eventFrame, .02); eq(ticks, 1, "polls after 0.1 seconds instead of 0.75")
    R.eventFrame.scripts.OnEvent(R.eventFrame, "PLAYER_SOFT_INTERACT_CHANGED"); eq(ticks, 2, "native event bypasses polling delay")
    R.Scan = scan
    C_Minimap, UnitName, UnitGUID = oldAPI, oldName, oldGuid
    UnitIsGameObject, SetUnitCursorTexture, GetFileIDFromPath, C_TooltipInfo = oldObject, oldCursor, oldFiles, oldTooltips
    C_CVar, gm.GetIDForNode, gm.GetNameForNode = oldCVars, oldResolver, oldNameResolver
end
