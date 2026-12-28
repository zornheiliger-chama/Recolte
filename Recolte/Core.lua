local addonName, R = ...
R.name, R.version, R.author = addonName, "0.6.2-beta", "Chamalla"
R.effectStyles = { "halo", "spiral", "runes", "beam", "beacon", "orbit", "vortex", "fountain", "ripples" }
R.effectStyleSet = {}
for _, key in ipairs(R.effectStyles) do R.effectStyleSet[key] = true end
R.scanInterval, R.alertSpacing = .10, .35
R.arrivalRadius, R.arrivalRelease = 10, 18
R.defaults = {
    enabled = true, herbs = true, ore = true, sound = true, icon = true, direction = true, liveEnabled = true, keepVisible = true,
    pauseCombat = true, pauseInstance = true, pauseFlight = true, trackingOnly = true, respectFilters = true, linkTracking = true, gainOnly = false,
    radius = 80, duration = 6, cooldown = 180, scale = 1, theme = "Sobre", soundChoice = "ping",
    worldGlow = true, glowStyle = "halo", glowScale = 1, glowOpacity = .65, glowIntensity = 1.8, glowSpeed = 1, glowOffset = -30,
}
R.bounds = { radius = { 20, 200 }, duration = { 2, 60 }, cooldown = { 30, 600 }, scale = { .6, 1.6 } }
R.bounds.glowScale, R.bounds.glowOpacity = { .5, 2 }, { .1, 1 }
R.bounds.glowSpeed, R.bounds.glowOffset = { .5, 2 }, { -100, 100 }
R.bounds.glowIntensity = { .5, 3 }
R.status = { key = "POSITION" }

function R.Plain(v) return not (issecretvalue and issecretvalue(v)) end
function R.Number(v)
    return R.Plain(v) and type(v) == "number" and v == v and v > -math.huge and v < math.huge
end
function R.Call(fn, ...)
    if type(fn) ~= "function" then return nil end
    local ok, a, b, c, d, e = pcall(fn, ...)
    if not ok or not R.Plain(a) or not R.Plain(b) or not R.Plain(c) or not R.Plain(d) or not R.Plain(e) then return nil end
    return a, b, c, d, e
end
function R.Now() return R.Call(GetTime) or 0 end
function R.Print(text)
    if DEFAULT_CHAT_FRAME then DEFAULT_CHAT_FRAME:AddMessage("|cff60d8bfRécolte|r  " .. text) end
end
function R.Validate(s)
    if type(s) ~= "table" then s = {} end
    if s.durationVersion ~= 2 then
        if s.duration == 4 then s.duration = 6 end
        s.durationVersion = 2
    end
    if s.linkTracking == nil and s.trackingOnly == false then s.linkTracking = false end
    for k, v in pairs(R.defaults) do
        if type(v) == "boolean" then
            if type(s[k]) ~= "boolean" then s[k] = v end
        elseif R.bounds[k] then
            local b = R.bounds[k]
            s[k] = R.Number(s[k]) and math.max(b[1], math.min(b[2], s[k])) or v
        elseif type(s[k]) ~= "string" then s[k] = v end
    end
    if s.theme ~= "Sobre" and s.theme ~= "Alliance" and s.theme ~= "Horde" then s.theme = "Sobre" end
    if s.soundChoice ~= "ping" and s.soundChoice ~= "raid" and s.soundChoice ~= "ready" then s.soundChoice = "ping" end
    if not R.effectStyleSet[s.glowStyle] then s.glowStyle = "halo" end
    if s.linkTracking then s.trackingOnly = true end
    s.minimapAngle = R.Number(s.minimapAngle) and s.minimapAngle % 360 or 225
    -- Move previous releases' low banner up once; later manual placement remains respected.
    if s.alertPositionVersion ~= 2 then
        if not R.Number(s.posY) or s.posY < .82 then s.posY = .84; s.posX = R.Number(s.posX) and s.posX or .5 end
        s.alertPositionVersion = 2
    end
    -- Store position as a fraction of the parent dimensions, independent of alert scale.
    if not R.Number(s.posX) or not R.Number(s.posY) then s.posX, s.posY = nil, nil
    else s.posX = math.max(.05, math.min(.95, s.posX)); s.posY = math.max(.05, math.min(.95, s.posY)) end
    return s
end
function R.SetStatus(key, count, nearby)
    local old = R.status
    if old.key == key and old.count == count and old.nearby == nearby then return end
    R.status = { key = key, count = count, nearby = nearby }
    if R.Options then R.Options.UpdateStatus() end
    if R.Minimap then R.Minimap.Update() end
end
function R.StatusText()
    local s = R.status
    if s.key == "ACTIVE" then return string.format(R.L.ACTIVE, s.count or 0, s.nearby or 0) end
    return R.L[s.key] or R.L.UNKNOWN
end
function R.SettingsChanged()
    R.Validate(R.settings)
    if R.Engine then R.Engine.LeaveAll() end
    if R.Alert then
        R.Alert.ClearFiltered()
        local node = R.Alert.currentNode
        if node and not R.Alert.isTest and ((node.kind and R.Tracking and not R.Tracking.Allowed(node.kind))
            or (node.live and not R.settings.liveEnabled)) then R.Alert.Dismiss() end
        R.Alert.ApplySettings()
    end
    if R.Options then R.Options.Refresh() end
    if R.Minimap then R.Minimap.Update() end
    if R.Effects then R.Effects.Refresh() end
    R.scanElapsed = 1
end

-- Native tracking is changed only in response to an explicit user toggle.
function R.SetEnabled(enabled)
    R.settings.enabled = not not enabled
    local ok, reason = true, nil
    if R.settings.linkTracking and R.Tracking then ok, reason = R.Tracking.SetNative(R.settings.enabled) end
    R.SettingsChanged()
    if not R.settings.enabled and R.Alert then R.Alert.Hide(true) end
    if R.Scan then R.Scan() end
    if not ok and reason then R.Print(R.L[reason] or R.L.TRACKING_API) end
    return ok, reason
end

function R.HandleControlClick(mouseButton)
    if mouseButton == "RightButton" then R.Options.Toggle()
    elseif mouseButton == "LeftButton" then R.SetEnabled(not R.settings.enabled) end
end
