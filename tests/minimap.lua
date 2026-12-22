return function(R, eq, yes, near, widget, setClock, setCombat, secret)
    local oldAPI, b = C_Minimap, R.Minimap.button
    local changes = {}
    -- Different native indices and an unrelated tracked category catch hardcoded indices / clear-all bugs.
    local tracks = {
        { name = "Mailbox", active = true },
        { spellID = 2383, name = "Herbs", active = false },
        { spellID = 2580, name = "Ore", active = true },
    }
    C_Minimap = {
        GetNumTrackingTypes = function() return #tracks end,
        GetTrackingInfo = function(i) return tracks[i] end,
        SetTracking = function(index, on)
            changes[#changes + 1] = { index = index, on = on }
            if on then
                for _, t in ipairs(tracks) do if t.spellID then t.active = false end end
            end
            tracks[index].active = on
        end,
    }
    R.settings = R.Validate({})
    R.Engine.states, R.Engine.lastAlert = {}, -math.huge
    R.Alert.Hide(true)
    eq(R.settings.linkTracking, true, "tracking link enabled by default")
    eq(R.Validate({ trackingOnly = false }).linkTracking, false, "migration preserves an existing tracking bypass")
    eq(R.Validate({ minimapAngle = 0/0 }).minimapAngle, 225, "invalid minimap angle repaired")
    eq(R.Validate({ minimapAngle = 450 }).minimapAngle, 90, "minimap angle normalized")
    yes(b, "minimap button created")
    eq(b:GetParent(), Minimap, "native minimap parent")
    R.Scan(); eq(b.badge:GetText(), "ON", "button indicates active source")

    local function click(button) b.scripts.OnClick(b, button or "LeftButton") end
    local function changed() R.eventFrame.scripts.OnEvent(R.eventFrame, "MINIMAP_UPDATE_TRACKING") end
    click()
    eq(R.settings.enabled, false, "left click suspends alerts")
    eq(tracks[3].active, false, "linked click disables mining tracking")
    eq(tracks[1].active, true, "unrelated tracking remains enabled")
    eq(changes[1].index, 3, "native tracking index resolved dynamically")
    eq(b.badge:GetText(), "OFF", "disabled badge")
    click()
    eq(R.settings.enabled, true, "second left click enables alerts")
    eq(tracks[3].active, true, "last mining tracking restored")
    eq(tracks[2].active, false, "does not turn on competing herb tracking")
    eq(tracks[1].active, true, "unrelated tracking preserved on activation")

    local count = #changes
    local wasShown = R.Options.frame:IsShown()
    click("RightButton")
    eq(R.Options.frame:IsShown(), not wasShown, "right click opens settings")
    eq(R.settings.enabled, true, "right click leaves alert switch alone")
    eq(#changes, count, "right click leaves native tracking alone")

    tracks[2].active, tracks[3].active = true, false
    changed()
    eq(R.Tracking.lastSpell, 2383, "manual Tracking menu selection remembered")
    eq(R.status.key, "ACTIVE", "manual herb selection immediately reflected")
    eq(#changes, count, "native change event performs no native write")
    tracks[2].active = false; changed()
    eq(R.status.key, "NO_TRACKING", "clearing native gathering tracking pauses detection")
    eq(b.badge:GetText(), "...", "waiting badge distinguishes tracking pause")
    eq(R.settings.enabled, true, "tracking pause preserves master enable preference")
    eq(R.Alert.frame:IsShown(), false, "tracking stop hides a stale resource banner")
    tracks[2].active = true; changed()
    eq(R.status.key, "ACTIVE", "manual native reactivation resumes detection")
    eq(#changes, count, "automatic resume does not write tracking")

    click(); click()
    eq(tracks[2].active, true, "last manual herb choice restored on button reactivation")
    eq(tracks[3].active, false, "does not select a second mutually exclusive track")
    click()
    tracks[3].active = true; changed()
    eq(R.settings.enabled, false, "manual native activation cannot override an explicit master pause")
    eq(b.badge:GetText(), "OFF", "explicit pause stays visible")

    R.settings.linkTracking = false
    count = #changes
    click(); click()
    eq(#changes, count, "independent mode changes alerts only")
    eq(tracks[3].active, true, "independent pause leaves mining tracking enabled")

    -- Checkboxes share the same explicit toggle as the minimap button.
    R.settings.linkTracking = true; R.settings.enabled = true
    R.Options.checks.enabled:SetChecked(false)
    R.Options.checks.enabled.scripts.OnClick(R.Options.checks.enabled)
    eq(tracks[3].active, false, "settings switch also synchronizes native tracking")
    R.Options.checks.trackingOnly:SetChecked(false)
    R.Options.checks.trackingOnly.scripts.OnClick(R.Options.checks.trackingOnly)
    eq(R.settings.linkTracking, false, "bypassing tracking also unlinks native toggles")
    R.Options.checks.linkTracking:SetChecked(true)
    R.Options.checks.linkTracking.scripts.OnClick(R.Options.checks.linkTracking)
    eq(R.settings.trackingOnly, true, "linking restores native tracking filter")

    setCombat(true); count = #changes
    local ok, reason = R.SetEnabled(true)
    eq(ok, false, "combat tracking change is refused")
    eq(reason, "TRACKING_COMBAT", "combat reason is explicit")
    eq(R.settings.enabled, true, "master alert switch remains usable in combat")
    eq(#changes, count, "combat never writes native tracking")
    setCombat(false); R.Scan()
    eq(#changes, count, "no tracking change queued after combat")
    R.SetEnabled(false); R.SetEnabled(true)
    eq(tracks[3].active, true, "a fresh user click can enable tracking outside combat")

    local read = C_Minimap.GetNumTrackingTypes
    C_Minimap.GetNumTrackingTypes = function() return nil end
    local rows, status = R.Source.Snapshot()
    eq(rows, nil, "missing tracking API does not become an empty tracking list")
    eq(status, "TRACKING_API", "missing tracking API explained")
    C_Minimap.GetNumTrackingTypes = read
    tracks[3].active = secret
    eq(R.Tracking.Read(), nil, "restricted active state is not compared or acted on")
    tracks[3].active = false
    local setter = C_Minimap.SetTracking
    C_Minimap.SetTracking = function() error("blocked") end
    ok, reason = R.Tracking.SetNative(true)
    eq(ok, false, "native tracking error contained"); eq(reason, "TRACKING_API", "tracking error reason")
    C_Minimap.SetTracking = nil
    ok, reason = R.Tracking.SetNative(true)
    eq(ok, false, "absent native setter handled")
    C_Minimap.SetTracking = setter
    local savedTracks = tracks
    tracks = { { name = "Mailbox", active = true } }
    ok, reason = R.Tracking.SetNative(true)
    eq(reason, "TRACKING_NONE", "no known gathering skill explained")
    tracks = savedTracks

    local x, y = R.Minimap.Offset(225, 200, 200, "ROUND")
    near(math.sqrt(x*x+y*y), 105, "round minimap button follows rim")
    x, y = R.Minimap.Offset(225, 200, 200, "SQUARE")
    near(x, -105, "square minimap left edge"); near(y, -105, "square minimap bottom edge")
    setClock(900)
    GetCursorPosition = function() return 1105, 700 end
    b.scripts.OnDragStart(b); b.scripts.OnUpdate(b, .1); b.scripts.OnDragStop(b)
    near(R.settings.minimapAngle, 0, "drag stores cursor angle")
    local enabled = R.settings.enabled
    click(); eq(R.settings.enabled, enabled, "drag release cannot toggle alerts")
    local point = b.point
    b:SetParent(widget(UIParent)); R.Minimap.Place()
    eq(b.point, point, "minimap collector owns reparented button placement")
    b:SetParent(Minimap); R.Minimap.Place()
    b.scripts.OnEnter(b); eq(GameTooltip.owner, b, "tooltip is attached to launcher")
    yes(GameTooltip:IsShown(), "launcher tooltip shown")
    b.scripts.OnLeave(b); eq(GameTooltip:IsShown(), false, "launcher tooltip hidden on leave")
    C_Minimap = oldAPI
end
