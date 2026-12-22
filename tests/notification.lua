return function(R, eq, yes, near, setClock, setCombat)
    local A, E = R.Alert, R.Engine
    local oldSnapshot, oldPending, oldRead = R.Source.Snapshot, R.Live.Pending, R.Live.Read
    local oldLastRead, oldPrint = R.Live.lastRead, R.Print
    local nodes, live, snapshots, messages = {}, nil, 0, {}
    R.Source.Snapshot = function() snapshots = snapshots + 1; return nodes, "ACTIVE", #nodes end
    R.Live.Pending = function() R.Live.lastRead = live; return nil end
    R.Print = function(text) messages[#messages + 1] = text end
    R.settings = R.Validate({sound = false, trackingOnly = false, linkTracking = false, radius = 120, duration = 60})
    E.states, E.lastAlert = {}, -math.huge
    A.Dismiss()
    local a = {key = "next:a", name = "A", distance = 25, kind = "Mining"}
    local b = {key = "next:b", name = "B", distance = 45, kind = "Herb Gathering"}
    local c = {key = "next:c", name = "C", distance = 30, kind = "Mining"}
    nodes = {a, b}
    setClock(4000); R.Scan(); eq(A.currentNode.key, a.key, "initial next target")
    nodes = {a, b, c}
    local before = snapshots
    setClock(4000.1); A.nextButton.scripts.OnClick(A.nextButton)
    eq(snapshots, before + 1, "manual next takes a fresh source snapshot")
    eq(A.currentNode.key, c.key, "manual next selects the nearest current alternative immediately")
    near(A.started, 4000.1, "manual next bypasses minimum duration and automatic spacing")
    eq(E.states[a.key].announced, true, "skipped target is treated for this approach")
    eq(R.settings.enabled, true, "next does not pause the addon")
    eq(R.settings.linkTracking, false, "next does not change tracking preferences")
    nodes = {c, b}; setClock(4000.2); A.Next()
    eq(A.currentNode.key, b.key, "repeated click cannot return to a skipped target")
    nodes = {b}; setClock(4000.3)
    eq(A.Next(), false, "next reports no alternative")
    eq(A.frame:IsShown(), false, "no alternative closes the banner")
    eq(messages[#messages], R.L.NEXT_EMPTY, "no alternative gives explicit feedback")
    R.Scan(); eq(A.frame:IsShown(), false, "the last skipped point does not immediately return")
    nodes = {a, b, c}; R.Scan()
    eq(A.frame:IsShown(), false, "temporarily absent skipped points respect cooldown")

    E.states, E.lastAlert = {}, -math.huge
    setClock(4100); R.Scan(); setCombat(true)
    before = snapshots
    A.Next()
    eq(snapshots, before, "next does not bypass the combat pause")
    eq(R.status.key, "PAUSED_COMBAT", "combat pause is reported after next")
    eq(A.frame:IsShown(), false, "next cannot force an alert while paused")
    setCombat(false)

    local actual = {key = "live:next", name = "Confirmed", live = true, kind = "Mining"}
    R.Live.Read = function() return actual end
    R.Live.Pending = oldPending
    R.Live.told, R.Live.currentKey = {}, nil
    E.states, E.lastAlert = {}, -math.huge
    nodes = {b}; setClock(4200); R.Scan()
    eq(A.currentNode.key, actual.key, "live confirmation has priority")
    setClock(4200.1); A.Next()
    eq(A.currentNode.key, b.key, "next dismisses the live target and selects a known alternative")
    eq(R.Live.told[actual.key], 4200.1, "skipped live identity is suppressed")
    setClock(4200.2); R.Scan()
    eq(A.currentNode.key, b.key, "same live target cannot immediately undo a manual next")

    -- Graphic direction remains attached to the banner's lifetime and position.
    A.ShowNode({name = "Compass", directionDemo = true}, true, true)
    local pointer = A.frame.direction
    eq(pointer:GetParent(), A.frame, "separate pointer cannot outlive its banner")
    local point, parent, relative, x, y = pointer:GetPoint()
    eq(point, "TOP", "compass top anchor")
    eq(parent, A.frame, "compass follows dragged banner")
    eq(relative, "BOTTOM", "compass is below the banner")
    near(x, 0, "compass horizontally centred"); yes(y < 0, "gap separates compass and banner")
    yes(pointer:IsShown(), "compass appears with usable direction")
    R.settings.direction = false; A.ApplySettings()
    eq(pointer:IsShown(), false, "direction option also hides the separate compass")
    R.settings.direction = true; A.ApplySettings()
    A.nextButton.scripts.OnEnter(A.nextButton)
    eq(GameTooltip:GetText(), R.L.NEXT_TITLE, "next button has a translated tooltip")
    A.Hide(true); eq(GameTooltip:IsShown(), false, "hiding a banner closes the next-button tooltip")

    -- A real confirmation is larger and gently pulses without restarting.
    R.settings.scale = 1.25
    setClock(4300); A.ShowNode(actual, false, true)
    near(A.frame:GetScale(), 1.4, "live banner adds twelve percent emphasis to the user's scale")
    near(A.controls:GetScale(), 1.4, "independent eye and close controls match live banner scale")
    local _, size = A.frame.name:GetFont()
    eq(size, 32, "confirmed resource name uses a larger font")
    near(A.frame.point[4] * A.frame:GetScale(), 960, "live enlargement remains centred")
    local started = A.started
    setClock(4300.45); A.frame.scripts.OnUpdate(A.frame, .1)
    near(A.frame.alpha, 1, "gentle pulse reaches full visibility")
    setClock(4301.35); A.frame.scripts.OnUpdate(A.frame, .1)
    near(A.frame.alpha, .82, "gentle pulse remains legible at its low point")
    eq(A.started, started, "pulse does not restart the notification")
    near(A.VisualAlpha(0, 60), 0, "pulse retains fade-in")
    near(A.VisualAlpha(5, 0), 0, "pulse retains fade-out")

    for _, theme in ipairs({"Alliance", "Horde", "Sobre"}) do
        R.Theme.Select(theme)
        local expected = R.Theme.assetRoot .. "Banner" .. theme .. ".tga"
        eq(A.frame.background:GetTexture(), expected, "selected skin paints the live banner")
        eq(A.frame.direction.ring:GetTexture(), R.Theme.assetRoot .. "Compass" .. theme .. ".tga", "compass matches the selected banner skin")
        eq(A.frame.skinMark:IsShown(), theme ~= "Sobre", "faction emblem follows selected skin")
        if theme ~= "Sobre" then eq(A.frame.skinMark:GetTexture(), R.Theme.icons[theme], "correct faction emblem") end
        A.Hide(true); A.ShowNode(actual, false, true)
        eq(A.frame.background:GetTexture(), expected, "skin persists on the next banner")
    end

    A.ShowNode({name = "Known", directionDemo = true}, false, true)
    near(A.frame:GetScale(), 1.25, "known-location banner returns to configured size")
    _, size = A.frame.name:GetFont(); eq(size, 26, "known-location font returns to normal")
    near(A.VisualAlpha(1.35, 40), 1, "predictions do not pulse like confirmations")
    A.Test(true)
    local fictional = A.currentNode.name
    before = snapshots; A.Next()
    yes(A.currentNode.name ~= fictional, "next in a preview cycles fictional resources")
    eq(snapshots, before, "preview next never scans or consumes real locations")
    eq(A.isTest, true, "preview remains explicitly fictional")
    near(A.VisualAlpha(1.35, 40), 1, "fictional previews do not pulse like live confirmations")

    R.Source.Snapshot, R.Live.Pending, R.Live.Read = oldSnapshot, oldPending, oldRead
    R.Live.lastRead, R.Print = oldLastRead, oldPrint
    A.Dismiss()
end
