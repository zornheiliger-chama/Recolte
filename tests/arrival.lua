return function(R, eq, yes, near, setClock, setCombat, setInstance)
    local A, E = R.Alert, R.Engine
    local oldSnapshot, oldPending, oldRead = R.Source.Snapshot, R.Live.Pending, R.Live.lastRead
    local oldDistance, oldLiveRead = R.Direction.Distance, R.Live.Read
    local nodes, live = {}, nil
    R.Source.Snapshot = function() return nodes, "ACTIVE", #nodes end
    R.Live.Pending = function() R.Live.lastRead = live; return nil end
    R.settings = R.Validate({ sound = false, trackingOnly = false, linkTracking = false, duration = 60 })
    E.states, E.lastAlert = {}, -math.huge
    A.Dismiss()
    local a = { key = "arrival:a", name = "A", distance = 25, kind = "Mining" }
    local b = { key = "arrival:b", name = "B", distance = 40, kind = "Herb Gathering" }
    nodes = {a, b}
    setClock(3000); R.Scan(); eq(A.currentNode.key, a.key, "nearest target selected first")
    setClock(3001); R.Scan(); eq(A.currentNode.key, a.key, "nearby alternative does not interrupt the maintained target")
    a.distance = 10
    setClock(3001.1); R.Scan()
    eq(A.currentNode.key, b.key, "arrival hands over in the same scan before the sixty-second minimum")
    near(A.started, 3001.1, "replacement gets its own display duration")
    yes(E.states[a.key].arrived, "arrived target recorded")
    eq(E.states[b.key].announced, true, "previously unshown target remains eligible for arrival handoff")
    b.distance = 3; setClock(3001.5); R.Scan()
    eq(A.frame:IsShown(), false, "banner closes on arrival without another candidate")
    eq(A.currentNode, nil, "arrival clears the target so the eye cannot resurrect it")
    eq(A.controls:IsShown(), false, "arrival closes the toolbar too")
    a.distance, b.distance = 15, 17
    setClock(3300); R.Scan(); eq(A.frame:IsShown(), false, "arrival hysteresis prevents repeats despite elapsed cooldown")
    a.distance = 19; setClock(3301); R.Scan()
    eq(A.currentNode.key, a.key, "moving beyond eighteen metres after cooldown rearms an arrived point")

    -- Candidates are selected only from the latest snapshot, never a saved queue.
    A.Dismiss(); E.states, E.lastAlert = {}, -math.huge
    a.distance, b.distance = 25, 30; nodes = {a, b}
    setClock(3400); R.Scan(); nodes = {a}; a.distance = 5
    setClock(3401); R.Scan(); eq(A.frame:IsShown(), false, "a departed candidate cannot be replayed after arrival")
    nodes = {{key = "arrival:standing", name = "Already here", distance = 0}}
    setClock(3402); R.Scan(); eq(A.frame:IsShown(), false, "points already under the player are not announced")
    nodes = {{key = "arrival:invalid", distance = -1}}
    eq(E.Evaluate(nodes, 3403, true), nil, "invalid distances stay excluded")

    -- Without hold, the configured minimum still applies before the next point.
    A.Dismiss(); E.states, E.lastAlert = {}, -math.huge
    R.settings.keepVisible, R.settings.duration = false, 2
    a.distance, b.distance = 25, 35; nodes = {a, b}
    setClock(3500); R.Scan()
    setClock(3501.9); R.Scan(); eq(A.currentNode.key, a.key, "minimum duration respected when hold disabled")
    b.distance = 21; setClock(3502); R.Scan()
    eq(A.currentNode.key, b.key, "expired banner yields to the nearest currently eligible target")
    R.settings.keepVisible = true

    -- Actual positions are used for live arrival, independently of arrow visibility.
    local actual = { key = "live:arrival", name = "Live", live = true, kind = "Mining" }
    local metres = 30
    R.Direction.Distance = function(node) if node.live then return metres end end
    R.Live.Read = function() return actual end
    R.Live.Pending = oldPending
    R.Live.told, R.Live.currentKey = {}, nil
    nodes = {}; setClock(3600); R.Scan()
    eq(A.currentNode.key, actual.key, "live target appears before arrival")
    R.settings.direction = false; metres = 8; setClock(3601); R.Scan()
    eq(A.frame:IsShown(), false, "live arrival closes even when the arrow is disabled")
    eq(R.Live.told[actual.key], 3601, "live arrival is marked to prevent immediate repetition")
    local distance = R.Live.told[actual.key]
    setClock(3602); R.Scan(); eq(A.frame:IsShown(), false, "remaining beside the live resource cannot reopen its banner")
    yes(R.Live.told[actual.key] >= distance, "live arrival remains suppressed")
    actual = {key = "live:unknown-distance", name = "Unknown distance", live = true, kind = "Mining"}
    metres = nil; setClock(3700); R.Scan()
    eq(A.currentNode.key, actual.key, "unavailable live position never invents an arrival")
    A.Dismiss()

    -- The public control panel exposes every requested range and independent toggle.
    R.Options.Create(); R.Options.Refresh()
    for _, key in ipairs({"radius", "duration", "scale"}) do
        local slider = R.Options.sliders[key]
        eq(slider.minimum, R.bounds[key][1], key .. " slider minimum")
        eq(slider.maximum, R.bounds[key][2], key .. " slider maximum")
    end
    R.Options.sliders.radius:SetValue(200); eq(R.settings.radius, 200, "radius slider saves")
    R.Options.sliders.duration:SetValue(60); eq(R.settings.duration, 60, "duration slider saves")
    R.Options.sliders.scale:SetValue(1.6); near(R.settings.scale, 1.6, "scale slider saves")
    for _, key in ipairs({"keepVisible", "herbs", "ore"}) do
        local button = R.Options.checks[key]
        button:SetChecked(false); button.scripts.OnClick(button)
        eq(R.settings[key], false, key .. " checkbox disables independently")
        button:SetChecked(true); button.scripts.OnClick(button)
        eq(R.settings[key], true, key .. " checkbox enables independently")
    end
    for _, pair in ipairs({{"pauseCombat", setCombat, "PAUSED_COMBAT"}, {"pauseInstance", setInstance, "PAUSED_INSTANCE"}}) do
        local key, setState, status = unpack(pair)
        local button = R.Options.checks[key]
        button:SetChecked(true); button.scripts.OnClick(button)
        eq(R.settings[key], false, key .. " checked means alerts allowed")
        nodes = {}; setState(true); R.Scan()
        eq(R.status.key, "ACTIVE", key .. " allows monitoring")
        button:SetChecked(false); button.scripts.OnClick(button); R.Scan()
        eq(R.status.key, status, key .. " unchecked pauses monitoring")
        setState(false)
    end
    R.Direction.Distance, R.Live.Read = oldDistance, oldLiveRead
    R.Source.Snapshot, R.Live.Pending, R.Live.lastRead = oldSnapshot, oldPending, oldRead
    A.Dismiss()
end
