return function(R, eq, yes, near, widget, setClock, setCombat, setInstance, secret)
    local G, U, O = R.Effects, R.EffectsUI, R.Options
    local savedSettings, oldNamePlate, oldCVars = R.settings, C_NamePlate, C_CVar
    local oldRead, oldObject, oldName, oldGuid = R.Live.Read, UnitIsGameObject, UnitName, UnitGUID
    local oldCursor, oldFiles, oldTooltip = SetUnitCursorTexture, GetFileIDFromPath, C_TooltipInfo
    local oldTaxi, oldFlying, oldDead = UnitOnTaxi, IsFlying, UnitIsDeadOrGhost
    local oldBackup, oldGlowApplied = RecolteDB.glowCVars, RecolteDB.glowCVarsApplied
    local oldLiveBackup, oldLiveApplied = RecolteDB.liveCVars, RecolteDB.liveCVarsApplied
    local function settings(extra)
        extra = extra or {}; extra.trackingOnly, extra.linkTracking = false, false
        R.settings = R.Validate(extra); setCombat(false); setInstance(false)
        UnitOnTaxi, IsFlying, UnitIsDeadOrGhost = function() return false end, function() return false end, function() return false end
    end
    settings()
    eq(R.settings.glowStyle, "halo", "default style is the approved halo")
    local bad = R.Validate({ worldGlow = "yes", glowStyle = "bad", glowScale = 1/0, glowOpacity = 0/0, glowSpeed = -1, glowOffset = 1000 })
    eq(bad.worldGlow, true, "invalid effect toggle migrated")
    eq(bad.glowStyle, "halo", "invalid style migrated")
    eq(bad.glowScale, 1, "infinite scale rejected")
    eq(bad.glowOpacity, .65, "NaN opacity rejected")
    eq(bad.glowSpeed, .5, "speed clamped")
    eq(bad.glowOffset, 100, "offset clamped")
    C_NamePlate = nil; G.Refresh(); eq(G.status, "GLOW_API", "missing API is explained without an error")
    R.settings.worldGlow = false; G.Refresh(); eq(G.status, "GLOW_DISABLED", "effect disabled independently")
    R.settings.worldGlow = true
    local plate, nextPlate = widget(UIParent), widget(UIParent)
    local currentPlate = plate
    C_NamePlate = { GetNamePlateForUnit = function(unit, forbidden)
        eq(unit, "softinteract", "only real interaction target can be anchored")
        eq(forbidden, false, "forbidden plates are never requested")
        return currentPlate
    end }
    local target = { key = "actual-ore", guid = "GameObject-0-0-0-0-1731-001", kind = "Mining", name = R.L.COPPER, live = true, unit = "softinteract", nodeID = 201 }
    R.Live.Read = function() return target end
    G.Refresh(); eq(G.status, "GLOW_ACTIVE", "real gathering target attaches")
    yes(G.frame:IsShown(), "live effect shown")
    eq(G.frame:GetParent(), UIParent, "world overlay avoids native plate alpha inheritance")
    eq(G.frame.point[2], plate, "world overlay is still positioned on the actual native plate")
    near(G.frame.point[5], -30, "prototype anchor offset retained")
    eq(G.frame.scripts.OnUpdate ~= nil, true, "effect animates independently of scanner")
    local f = G.frame
    local references = { f.ring, f.motes[1], f.runes[1] }
    f.scripts.OnUpdate(f, .05); yes(f.age > 0, "animation advances")
    yes(f.reveal > 0 and f.reveal < 1, "new target fades in progressively")
    local firstAlpha = f.ring.alpha
    f.scripts.OnUpdate(f, .05); yes(f.ring.alpha ~= firstAlpha, "halo breathes")
    yes(f.ring:IsShown(), "halo uses open ring")
    eq(f.motes[1]:IsShown(), false, "unselected particles hidden")
    R.Alert.Hide(true); G.Refresh(); yes(f:IsShown(), "banner dismissal does not remove a confirmed resource effect")
    R.settings.glowStyle = "spiral"; G.Refresh()
    yes(f.motes[1]:IsShown(), "spiral particles shown")
    eq(f.ring:IsShown(), false, "changing style removes old ring")
    eq(f.wisps[1]:IsShown(), false, "changing style removes old wisps")
    local x = f.motes[1].point[4]
    f.scripts.OnUpdate(f, .06); yes(f.motes[1].point[4] ~= x, "spiral moves in screen space")
    R.settings.glowStyle = "runes"; G.Refresh()
    yes(f.runes[1]:IsShown(), "runic style shows glyphs")
    eq(f.motes[1]:IsShown(), false, "old spiral particles removed")
    local runeX = f.runes[1].point[4]
    f.scripts.OnUpdate(f, .06); yes(f.runes[1].point[4] ~= runeX, "runes orbit gently")
    for i, t in ipairs({ f.ring, f.motes[1], f.runes[1] }) do eq(t, references[i], "style changes reuse allocated textures") end
    target.kind, target.key, target.guid = "Herb Gathering", "actual-herb", "GameObject-0-0-0-0-1618-002"
    G.Refresh(); eq(G.frame, f, "target changes reuse the same world frame")
    near(f.age, 0, "new target restarts the entrance")
    near(f.ring.vertexColor[1], .60, "plant uses green tint")
    near(f.ring.vertexColor[2], 1, "plant green channel")
    target = nil; G.Refresh(); eq(f:IsShown(), false, "losing interaction immediately hides world effect")
    eq(G.key, nil, "lost target not retained")
    target = { key = "known-only", kind = "Mining", name = "Historical point", distance = 1 }
    G.Refresh(); eq(f:IsShown(), false, "historical coordinate cannot invent a world anchor")
    target.guid = "GameObject-test"
    G.Refresh(); eq(f:IsShown(), false, "historical node with a GUID still cannot become a real interaction target")
    target.live, target.unit = true, "softinteract"
    currentPlate = nil; G.Refresh(); eq(G.status, "GLOW_NO_ANCHOR", "missing plate diagnosed")
    eq(f:IsShown(), false, "missing plate has no centre-screen fallback")
    currentPlate = secret; G.Refresh(); eq(f:IsShown(), false, "restricted plate rejected")
    currentPlate = plate; plate.forbidden = true; G.Refresh(); eq(f:IsShown(), false, "forbidden plate rejected")
    plate.forbidden, plate.protected = false, true; G.Refresh(); yes(f:IsShown(), "accessible protected plate can anchor our own overlay without being modified")
    plate.protected = false; plate:Hide(); G.Refresh(); eq(f:IsShown(), false, "hidden plate rejected")
    local hiddenParent = widget(UIParent)
    plate:SetParent(hiddenParent); plate:Show(); hiddenParent:Hide()
    G.Refresh(); eq(f:IsShown(), false, "a shown plate beneath a hidden parent remains hidden")
    hiddenParent:Show(); G.Refresh(); yes(f:IsShown(), "restoring native plate visibility restores the effect")
    hiddenParent:Hide(); f.scripts.OnUpdate(f, .05)
    eq(f:IsShown(), false, "independent overlay hides immediately when its anchor loses visibility")
    plate:SetParent(UIParent)
    plate:Show(); currentPlate = nextPlate; G.Refresh(); eq(f.point[2], nextPlate, "replacement plate becomes the anchor")
    f.scripts.OnUpdate(f, .05); local preservedAge = f.age
    R.eventFrame.scripts.OnEvent(R.eventFrame, "NAME_PLATE_UNIT_REMOVED", "nameplate7")
    yes(f:IsShown(), "unrelated plate removal does not flicker a valid target")
    eq(f.age, preservedAge, "unrelated plate event preserves animation progress")
    currentPlate = nil
    R.eventFrame.scripts.OnEvent(R.eventFrame, "NAME_PLATE_UNIT_REMOVED", "nameplate8")
    eq(f:IsShown(), false, "nameplate removal event hides before next poll")
    currentPlate = nextPlate
    G.Refresh(); yes(f:IsShown(), "next snapshot can reacquire a live anchor")
    for _, key in ipairs({ "enabled", "liveEnabled", "worldGlow" }) do
        R.settings[key] = false; G.Refresh(); eq(f:IsShown(), false, key .. " hides world effect")
        R.settings[key] = true; G.Refresh()
    end
    setCombat(true); G.Refresh(); eq(G.status, "GLOW_PAUSED", "combat pause respected")
    setCombat(false); setInstance(true); G.Refresh(); eq(f:IsShown(), false, "instance pause respected")
    setInstance(false); UnitOnTaxi = function() return true end
    G.Refresh(); eq(f:IsShown(), false, "taxi flight pauses effect")
    UnitOnTaxi = function() return false end; IsFlying = function() return true end
    G.Refresh(); eq(f:IsShown(), false, "flying pauses effect")
    R.settings.pauseFlight = false; G.Refresh(); yes(f:IsShown(), "explicit flight override respected")
    IsFlying = function() return false end; UnitIsDeadOrGhost = function() return true end
    G.Refresh(); eq(f:IsShown(), false, "death pauses effect")
    UnitIsDeadOrGhost = function() return false end
    R.settings.gainOnly = true; G.Refresh(); eq(f:IsShown(), false, "unknown gain excluded by progression-only filter")
    R.settings.gainOnly = false

    -- Exercise the real classifier as well as the renderer: no copied NODES
    -- catalogue, chest, NPC or secret GUID can become a gathering overlay.
    R.Live.Read = oldRead
    local object, cursor, guid = true, "Interface\\Cursor\\Mine", "GameObject-0-0-0-0-1731-003"
    UnitIsGameObject = function() return object end
    UnitName = function() return "Not a GatherMate name" end
    UnitGUID = function() return guid end
    SetUnitCursorTexture = function(t) t:SetTexture(cursor); return true end
    GetFileIDFromPath = function() return nil end
    C_TooltipInfo = nil
    G.Refresh(); yes(f:IsShown(), "real mining cursor classifies a real object without an empty ID catalogue")
    cursor = "Interface\\Cursor\\GatherHerbs"; R.settings.herbs = false
    G.Refresh(); eq(f:IsShown(), false, "herb resource filter respected")
    R.settings.herbs = true; G.Refresh(); yes(f:IsShown(), "herb allowed after enabling its category")
    object = false; G.Refresh(); eq(f:IsShown(), false, "NPC never receives a gathering effect")
    object = true; cursor = "Interface\\Cursor\\Open"
    G.Refresh(); eq(f:IsShown(), false, "chest or quest object excluded")
    cursor = "Interface\\Cursor\\Mine"; guid = secret
    G.Refresh(); eq(f:IsShown(), false, "secret GUID does not fall back to a fake node key")
    guid = "GameObject-known"; C_NamePlate.GetNamePlateForUnit = function() error("restricted") end
    G.Refresh(); eq(f:IsShown(), false, "native anchor exception contained")

    -- Explicit, transactional, independently restorable nameplate preferences.
    C_NamePlate = nil
    local cvars = { SoftTargetNameplateInteract = "0", SoftTargetIconGameObject = "0", nameplateGameObjectMaxDistance = "30", SoftTargetInteract = "0" }
    local writes, failKey = 0, nil
    C_CVar = { GetCVar = function(k) return cvars[k] end, SetCVar = function(k, v)
        writes = writes + 1
        if k == failKey then error("fixture write failure") end
        cvars[k] = v
    end }
    RecolteDB.glowCVars = nil
    local before = writes; G.Refresh(); eq(writes, before, "scanning never writes CVars")
    eq(G.Setup(), false, "unsupported anchor API cannot write game preferences")
    eq(writes, before, "unsupported anchor setup has no CVar writes")
    C_NamePlate = { GetNamePlateForUnit = function() return nil end }
    yes(G.Setup(), "explicit anchor setup succeeds")
    eq(cvars.SoftTargetIconGameObject, "1", "native object icon requested explicitly")
    eq(cvars.nameplateGameObjectMaxDistance, "40", "native object anchor range requested explicitly")
    eq(cvars.SoftTargetInteract, "0", "anchor setup does not overwrite the separate proximity preference")
    cvars.nameplateGameObjectMaxDistance = "25"
    yes(G.Setup(), "anchor setup restores")
    eq(cvars.SoftTargetIconGameObject, "0", "previous icon preference restored")
    eq(cvars.nameplateGameObjectMaxDistance, "25", "later user CVar change preserved")
    eq(RecolteDB.glowCVars, nil, "successful restore clears backup")
    setCombat(true); before = writes
    eq(G.Setup(), false, "anchor setup rejected during combat")
    eq(writes, before, "combat setup has no writes")
    setCombat(false); G.Refresh(); eq(writes, before, "rejected setup is not queued")
    cvars.nameplateGameObjectMaxDistance = nil; before = writes
    eq(G.Setup(), false, "unsupported CVar prevents setup")
    eq(writes, before, "all original values checked before first write")
    cvars.nameplateGameObjectMaxDistance = "30"; failKey = "nameplateGameObjectMaxDistance"
    eq(G.Setup(), false, "partial setup failure reported")
    eq(cvars.SoftTargetIconGameObject, "0", "partly written preferences rolled back")
    eq(cvars.nameplateGameObjectMaxDistance, "30", "failed preference retains original value")
    eq(RecolteDB.glowCVars, nil, "successful rollback clears backup")
    failKey = nil
    yes(G.Setup(), "setup can retry after fixing unavailable preference")
    failKey = "SoftTargetIconGameObject"
    eq(G.Setup(), false, "failed restoration reported")
    yes(type(RecolteDB.glowCVars) == "table", "failed restoration keeps recovery backup")
    failKey = nil; yes(G.Setup(), "remaining restoration retried explicitly")
    eq(RecolteDB.glowCVars, nil, "recovered restoration clears backup")
    local setCVar = C_CVar.SetCVar
    C_CVar.SetCVar = function() end
    eq(G.Setup(), false, "silently ignored native CVar write is detected")
    eq(RecolteDB.glowCVars, nil, "ignored write leaves no unnecessary recovery backup")
    C_CVar.SetCVar = setCVar

    -- Reproduce the first preview's missing native-nameplate setting. The
    -- fixture returns a real anchor only after the actual CVars enable it.
    cvars = { SoftTargetInteract = "3", SoftTargetInteractOnlyInRange = "0", SoftTargetInteractRange = "40",
        SoftTargetIconGameObject = "1", nameplateGameObjectMaxDistance = "40", SoftTargetNameplateInteract = "0" }
    RecolteDB.liveCVars = { SoftTargetInteract = "0", SoftTargetInteractOnlyInRange = "1", SoftTargetInteractRange = "10" }
    RecolteDB.glowCVars = { SoftTargetIconGameObject = "0", nameplateGameObjectMaxDistance = "30" }
    RecolteDB.liveCVarsApplied, RecolteDB.glowCVarsApplied = nil, nil
    plate:SetAlpha(0); plate.protected = true
    C_NamePlate.GetNamePlateForUnit = function()
        if cvars.SoftTargetNameplateInteract == "1" and cvars.SoftTargetInteract == "3" and cvars.SoftTargetIconGameObject == "1" then return plate end
    end
    R.Live.Read = function() return { key = "repair-fixture", guid = "GameObject-repair", unit = "softinteract", kind = "Mining", live = true } end
    G.Refresh(); eq(G.status, "GLOW_NEEDS_SETUP", "missing creation CVar explains a menu-only effect")
    eq(f:IsShown(), false, "native plate cannot be invented before setup")
    yes(G.Repair(), "one explicit repair upgrades the original setup")
    eq(cvars.SoftTargetNameplateInteract, "1", "repair requests the actual interaction nameplate")
    eq(cvars.SoftTargetInteractRange, "15", "repair corrects the unsupported 40-unit interaction request")
    yes(f:IsShown(), "repair now obtains a real plate and displays the effect")
    eq(f:GetParent(), UIParent, "zero native plate alpha is not inherited by the independent overlay")
    eq(f.point[2], plate, "protected-but-accessible plate is used only as an anchor")
    near(plate.alpha, 0, "native plate remains unmodified")
    eq(RecolteDB.liveCVars.SoftTargetInteractRange, "10", "upgrade preserves pre-preview original proximity preference")
    eq(RecolteDB.glowCVars.nameplateGameObjectMaxDistance, "30", "upgrade preserves pre-preview original anchor preference")
    eq(RecolteDB.glowCVars.SoftTargetNameplateInteract, "0", "newly managed preference gets its own original backup")
    before = writes; yes(G.Repair(), "repair is idempotent instead of toggling settings off")
    eq(writes, before, "repeated repair writes no already-correct CVars")
    eq(RecolteDB.glowCVars.SoftTargetIconGameObject, "0", "idempotent repair keeps the earliest backup")
    yes(G.Setup(), "upgraded anchor backup can be restored")
    eq(cvars.SoftTargetNameplateInteract, "0", "restore includes the new native-nameplate preference")
    eq(cvars.SoftTargetIconGameObject, "0", "restore includes pre-preview icon value")
    yes(R.Live.Setup(), "upgraded proximity backup can be restored")
    eq(cvars.SoftTargetInteractRange, "10", "restoration uses recorded applied value rather than the old hard-coded 40")
    RecolteDB.liveCVars = { SoftTargetInteractRange = "10" }; RecolteDB.liveCVarsApplied = nil
    cvars.SoftTargetInteractRange = "40.000000"
    yes(R.Live.Setup(), "legacy 40-value backup restores without a repair first")
    eq(cvars.SoftTargetInteractRange, "10", "legacy numeric formatting does not lose original preference")
    cvars = { SoftTargetInteract = "0", SoftTargetInteractOnlyInRange = "1", SoftTargetInteractRange = "10",
        SoftTargetIconGameObject = "0", nameplateGameObjectMaxDistance = "30", SoftTargetNameplateInteract = "0" }
    RecolteDB.liveCVars, RecolteDB.glowCVars = nil, nil
    RecolteDB.liveCVarsApplied, RecolteDB.glowCVarsApplied = nil, nil
    before = writes; setCombat(true)
    eq(G.Repair(), false, "combined repair refuses combat")
    eq(writes, before, "refused combined repair has no writes")
    setCombat(false); failKey = "nameplateGameObjectMaxDistance"
    eq(G.Repair(), false, "combined repair reports failure after earlier interaction writes")
    eq(cvars.SoftTargetInteract, "0", "combined transaction rolls back proximity on an anchor write failure")
    eq(cvars.SoftTargetNameplateInteract, "0", "combined transaction rolls back nameplate creation on failure")
    eq(cvars.SoftTargetIconGameObject, "0", "combined transaction rolls back object icon on failure")
    eq(RecolteDB.liveCVars, nil, "rolled-back combined repair leaves no new proximity backup")
    eq(RecolteDB.glowCVars, nil, "rolled-back combined repair leaves no new anchoring backup")
    failKey = nil
    R.Live.Read = oldRead

    -- The third tab is a real panel with live choices, not a static concept.
    O.SetTab("effects"); O.frame:Show()
    yes(U.frame:IsShown(), "effects tab visible")
    eq(O.general:IsShown(), false, "general panel hidden on effects tab")
    eq(R.SessionUI.frame:IsShown(), false, "session panel hidden on effects tab")
    U.cards.spiral.scripts.OnClick(); eq(R.settings.glowStyle, "spiral", "card selection persists")
    U.ore.scripts.OnClick(); eq(U.cards.spiral.effect.kind, "Mining", "ore preview updates renderer")
    U.herb.scripts.OnClick(); eq(U.cards.halo.effect.kind, "Herb Gathering", "herb preview updates renderer")
    local chosen = R.settings.glowStyle
    U.toggle.scripts.OnClick(); eq(R.settings.worldGlow, false, "effects toggle disables world effect")
    eq(R.settings.glowStyle, chosen, "disabling effect retains selected style")
    U.toggleLabel.scripts.OnClick(); eq(R.settings.worldGlow, true, "checkbox label also toggles")
    U.sliders.glowScale:SetValue(1.7); near(R.settings.glowScale, 1.7, "size control persists")
    U.sliders.glowOpacity:SetValue(.3); near(R.settings.glowOpacity, .3, "opacity control persists")
    U.sliders.glowOffset:SetValue(35); eq(R.settings.glowOffset, 35, "offset control persists")
    U.sliders.glowSpeed:SetValue(1.5); near(R.settings.glowSpeed, 1.5, "speed control persists")
    U.reset.scripts.OnClick()
    eq(R.settings.glowStyle, "halo", "reset restores recommended style")
    near(R.settings.glowScale, 1, "reset restores effect size")
    eq(R.settings.enabled, true, "reset does not change overall addon state")
    O.closeButton.scripts.OnClick(); eq(O.frame:IsShown(), false, "close button works from third tab")
    SlashCmdList.RECOLTE("effects"); eq(O.tab, "effects", "English effects command opens tab")
    O.SetTab("general"); SlashCmdList.RECOLTE("effets"); eq(O.tab, "effects", "French effects command opens tab")
    eq(R.Live.Read, oldRead, "live classifier restored after fixtures")
    G.Hide(); O.frame:Hide(); O.SetTab("general")
    R.settings, C_NamePlate, C_CVar = savedSettings, oldNamePlate, oldCVars
    UnitIsGameObject, UnitName, UnitGUID = oldObject, oldName, oldGuid
    SetUnitCursorTexture, GetFileIDFromPath, C_TooltipInfo = oldCursor, oldFiles, oldTooltip
    UnitOnTaxi, IsFlying, UnitIsDeadOrGhost = oldTaxi, oldFlying, oldDead
    RecolteDB.glowCVars, RecolteDB.glowCVarsApplied = oldBackup, oldGlowApplied
    RecolteDB.liveCVars, RecolteDB.liveCVarsApplied = oldLiveBackup, oldLiveApplied
    setCombat(false); setInstance(false)
end
