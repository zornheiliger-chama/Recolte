return function(R, eq, yes, near, setClock)
    local A = R.Alert
    local oldSnapshot, oldPending, oldRead, oldAPI = R.Source.Snapshot, R.Live.Pending, R.Live.lastRead, C_Minimap
    local node = { key = "fixture:mining:1", name = R.L.COPPER, kind = "Mining", icon = "ore-icon", zone = 1426, x = .6, y = .5, distance = 90 }
    local nodes, live = { node }, nil
    R.Source.Snapshot = function() return nodes, "ACTIVE", #nodes end
    R.Live.Pending = function() R.Live.lastRead = live; return nil end
    R.settings = R.Validate({ sound = false, trackingOnly = false, linkTracking = false, radius = 120 })
    A.Dismiss()
    eq(R.Validate({ duration = 4 }).duration, 6, "old four-second default upgraded to six")
    eq(R.Validate({ duration = 20 }).duration, 20, "custom duration preserved")
    eq(R.Validate({ duration = 4, durationVersion = 2 }).duration, 4, "new explicitly chosen short duration preserved")
    eq(R.settings.keepVisible, true, "hold enabled initially")

    setClock(2000); A.ShowNode(node, false, true); A.RefreshPresence(nodes, nil)
    near(A.ExpiresAt(), 2006, "minimum expiry is six seconds")
    local started = A.started
    setClock(2060); A.RefreshPresence(nodes, nil); A.frame.scripts.OnUpdate(A.frame, .1)
    yes(A.frame:IsShown(), "known target remains visible beyond the minimum while in range")
    eq(A.started, started, "holding does not restart the notification or replay its sound")
    eq(A.CanShowKnown(), false, "another map prediction cannot replace the held target")
    near(A.frame.progress:GetWidth(), 498, "holding shows a steady progress strip")
    setClock(2060.5); A.RefreshPresence({}, nil); A.frame.scripts.OnUpdate(A.frame, .1)
    yes(A.frame:IsShown(), "brief source interruption has a grace period")
    setClock(2062); A.frame.scripts.OnUpdate(A.frame, .1)
    eq(A.frame:IsShown(), false, "banner closes once target leaves and the grace/minimum have elapsed")
    eq(A.controls:IsShown(), false, "controls follow an automatically hidden banner")

    setClock(2100); A.Test(true); A.RefreshPresence(nodes, nil)
    setClock(2113); A.frame.scripts.OnUpdate(A.frame, .1)
    eq(A.frame:IsShown(), false, "fictional previews do not stay on screen indefinitely")
    R.settings.keepVisible = false
    setClock(2120); A.ShowNode(node, false, true)
    setClock(2140); A.RefreshPresence(nodes, nil); A.frame.scripts.OnUpdate(A.frame, .1)
    eq(A.frame:IsShown(), false, "hold option can be disabled")
    R.settings.keepVisible = true

    setClock(2200)
    R.Engine.states[node.key] = { inside = true, announced = false, last = -math.huge }
    A.ShowNode(node, false, true); A.RefreshPresence(nodes, nil)
    A.closeButton.scripts.OnClick(A.closeButton, "LeftButton")
    eq(A.frame:IsShown(), false, "close button dismisses the banner")
    eq(A.controls:IsShown(), false, "close button also hides toolbar")
    eq(R.settings.enabled, true, "close leaves the addon enabled")
    eq(R.Engine.states[node.key].announced, true, "close marks the current known target as dismissed")
    R.Scan(); eq(A.frame:IsShown(), false, "closed known target is not immediately shown again")

    local target = { key = "live:fixture", guid = "fixture", unit = "softinteract", kind = "Mining", live = true, name = R.L.COPPER }
    live, nodes = target, {}
    setClock(2300); A.ShowNode(target, false, true)
    setClock(2360); R.Scan(); A.frame.scripts.OnUpdate(A.frame, .1)
    yes(A.frame:IsShown(), "same live interaction target keeps the banner visible")
    live = { key = "live:different" }
    setClock(2362); R.Scan(); A.frame.scripts.OnUpdate(A.frame, .1)
    eq(A.frame:IsShown(), false, "a different live identity cannot keep an old banner alive")
    setClock(2370); live = target; A.ShowNode(target, false, true)
    A.closeButton.scripts.OnClick(A.closeButton, "LeftButton")
    eq(R.Live.told[target.key], 2370, "closed live resource remains suppressed by its cooldown")

    setClock(2400); nodes, live = { node }, nil
    R.Engine.states, R.Engine.lastAlert = {}, -math.huge
    R.Scan()
    yes(A.frame:IsShown(), "known banner shown for eye-button test")
    A.eyeButton.scripts.OnClick(A.eyeButton, "LeftButton")
    eq(R.settings.enabled, false, "eye pauses the same master switch as the minimap")
    eq(A.frame:IsShown(), false, "eye pause removes the resource notification")
    yes(A.controls:IsShown(), "eye remains available to resume after pausing")
    eq(A.controls:GetParent(), UIParent, "toolbar does not inherit hidden banner visibility")
    yes(A.eyeButton.slash:IsShown(), "paused eye is visibly crossed out")
    setClock(2400.2); A.eyeButton.scripts.OnClick(A.eyeButton, "LeftButton")
    eq(R.settings.enabled, true, "eye resumes alerts")
    yes(A.frame:IsShown(), "eye restores a target that is still in the latest source snapshot")
    eq(A.currentNode.key, node.key, "resumed arrow keeps the same target")
    eq(A.eyeButton.slash:IsShown(), false, "resumed eye is open")
    local shown = R.Options.frame:IsShown()
    A.eyeButton.scripts.OnClick(A.eyeButton, "RightButton")
    eq(R.Options.frame:IsShown(), not shown, "right-click eye shares the minimap settings action")
    eq(R.settings.enabled, true, "right-click eye does not pause alerts")
    A.eyeButton.scripts.OnClick(A.eyeButton, "LeftButton")
    A.closeButton.scripts.OnClick(A.closeButton, "LeftButton")
    eq(A.controls:IsShown(), false, "close can hide the compact paused toolbar")
    eq(R.settings.enabled, false, "closing a paused toolbar does not re-enable alerts")
    R.Minimap.button.scripts.OnClick(R.Minimap.button, "LeftButton")
    eq(R.settings.enabled, true, "minimap can still resume after compact controls are closed")

    local tracked, changes = true, 0
    C_Minimap = { GetNumTrackingTypes = function() return 1 end,
        GetTrackingInfo = function() return { spellID = 2580, active = tracked } end,
        SetTracking = function(_, on) tracked = on; changes = changes + 1 end }
    R.settings.linkTracking, R.settings.trackingOnly = true, true
    A.ShowNode(node, false, true); A.RefreshPresence(nodes, nil)
    A.eyeButton.scripts.OnClick(A.eyeButton, "LeftButton")
    eq(tracked, false, "eye shares native tracking-off linkage")
    A.eyeButton.scripts.OnClick(A.eyeButton, "LeftButton")
    eq(tracked, true, "eye shares native tracking-on linkage")
    eq(changes, 2, "eye native tracking changes occur once per explicit toggle")
    local before = changes
    A.closeButton.scripts.OnClick(A.closeButton, "LeftButton")
    eq(changes, before, "close never modifies native tracking")

    A.ToggleMove(); yes(A.unlocked, "moving preview opened")
    A.closeButton.scripts.OnClick(A.closeButton, "LeftButton")
    eq(A.unlocked, false, "close also locks a moving preview")
    eq(A.frame:IsShown(), false, "moving preview closed")
    A.eyeButton.scripts.OnEnter(A.eyeButton)
    eq(GameTooltip.owner, A.eyeButton, "eye tooltip anchored to eye")
    A.eyeButton.scripts.OnLeave(A.eyeButton)
    A.closeButton.scripts.OnEnter(A.closeButton)
    eq(GameTooltip:GetText(), R.L.CLOSE_ALERT, "close tooltip explains its local scope")
    A.closeButton.scripts.OnLeave(A.closeButton)
    local oldCombat = InCombatLockdown
    R.settings.linkTracking = false
    A.ShowNode(node, false, true); A.RefreshPresence(nodes, nil)
    InCombatLockdown = function() return true end
    A.eyeButton.scripts.OnClick(A.eyeButton, "LeftButton")
    A.eyeButton.scripts.OnClick(A.eyeButton, "LeftButton")
    eq(R.status.key, "PAUSED_COMBAT", "eye resume respects an automatic combat pause")
    eq(A.frame:IsShown(), false, "stale source presence cannot restore a banner during an automatic pause")
    InCombatLockdown = oldCombat
    A.Dismiss()
    R.Source.Snapshot, R.Live.Pending, R.Live.lastRead, C_Minimap = oldSnapshot, oldPending, oldRead, oldAPI
end
