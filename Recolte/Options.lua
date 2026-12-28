local _, R = ...
local O = { checks = {}, sliders = {}, choices = {} }
R.Options = O
local function label(parent, text, x, y, width, size, role)
    local s = parent:CreateFontString(nil, "OVERLAY")
    R.Theme.Font(s, size or 12); R.Theme.Text(s, role or "text")
    s:SetPoint("TOPLEFT", x, y); s:SetWidth(width); s:SetJustifyH("LEFT"); s:SetText(text)
    return s
end
local function button(parent, text, x, y, width, fn, primary)
    local b = CreateFrame("Button", nil, parent, "BackdropTemplate")
    b:SetPoint("TOPLEFT", x, y); b:SetSize(width, 31)
    R.Theme.Frame(b, primary and "primary" or "button", "button")
    b.text = label(b, text, 4, -8, width - 8, 12, primary and "accent" or "text"); b.text:SetJustifyH("CENTER")
    b:SetScript("OnClick", fn)
    return b
end
local function check(parent, key, text, x, y, width, inverted, help)
    local b = CreateFrame("CheckButton", nil, parent, "BackdropTemplate")
    b:SetPoint("TOPLEFT", x, y); b:SetSize(20, 20); R.Theme.Frame(b, "field", "field")
    b:SetCheckedTexture("Interface\\Buttons\\UI-CheckBox-Check")
    b.text = label(b, text, 28, -3, width - 30, 12)
    -- Both the checkbox and its label respond to a click.
    local hit = CreateFrame("Button", nil, b); hit:SetPoint("TOPLEFT", 22, 0); hit:SetSize(width - 22, 22)
    local function update(value)
        if key == "enabled" then R.SetEnabled(value); return end
        R.settings[key] = value
        if key == "trackingOnly" and not value then R.settings.linkTracking = false end
        R.SettingsChanged()
    end
    b.inverted = not not inverted
    b:SetScript("OnClick", function(self)
        local checked = not not self:GetChecked()
        update(inverted and not checked or not inverted and checked)
    end)
    hit:SetScript("OnClick", function() update(not R.settings[key]) end)
    if help then
        local function enter(self)
            GameTooltip:SetOwner(self, "ANCHOR_TOP"); GameTooltip:SetText(text)
            GameTooltip:AddLine(help, .8, .85, .85, true); GameTooltip:Show()
        end
        b:SetScript("OnEnter", enter); hit:SetScript("OnEnter", enter)
        b:SetScript("OnLeave", function() GameTooltip:Hide() end)
        hit:SetScript("OnLeave", function() GameTooltip:Hide() end)
    end
    O.checks[key] = b
    return b
end
local function slider(parent, key, text, x, y, width, step, format)
    label(parent, text, x, y, width, 12):SetHeight(32)
    local value = label(parent, "", x, y - 34, width, 17, "gold")
    local s = CreateFrame("Slider", nil, parent, "BackdropTemplate")
    s:SetPoint("TOPLEFT", x + 5, y - 68); s:SetSize(width - 10, 7)
    R.Theme.Frame(s, "track", "track"); s:SetOrientation("HORIZONTAL")
    s:SetMinMaxValues(unpack(R.bounds[key])); s:SetValueStep(step); s:SetObeyStepOnDrag(true)
    s:SetThumbTexture("Interface\\Buttons\\WHITE8X8"); R.Theme.Thumb(s:GetThumbTexture(), true)
    s:SetScript("OnValueChanged", function(_, n)
        n = math.floor(n / step + .5) * step
        value:SetText(format(n))
        if not O.refreshing and R.settings[key] ~= n then
            R.settings[key] = n; R.SettingsChanged()
        end
    end)
    s.valueLabel, s.format = value, format
    O.sliders[key] = s
end
local function choice(parent, key, value, text, x, y, width)
    local b = button(parent, text, x, y, width, function()
        R.settings[key] = value
        if key == "theme" then R.Theme.Select(value) else R.Alert.PlaySound(); O.Refresh() end
    end)
    b.key, b.value = key, value; O.choices[#O.choices + 1] = b
end

function O.Create()
    if O.frame then return end
    local L = R.L
    local f = CreateFrame("Frame", "RecolteOptionsFrame", UIParent, "BackdropTemplate")
    -- Keep a stable window reference: f is later reused for the General panel.
    local outer = f
    O.frame = f
    f:SetSize(780, 824); f:SetPoint("CENTER"); f:SetFrameStrata("DIALOG"); f:SetClampedToScreen(true)
    R.Theme.Frame(f, "bg", "window", "gold")
    f:SetMovable(true); f:EnableMouse(true); f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", function(self) self:StartMoving() end)
    f:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)
    f:SetScript("OnHide", function() if R.Alert.unlocked then R.Alert.ToggleMove() end end)
    f:SetScript("OnShow", function()
        local maxScale = math.min(1, (UIParent:GetWidth() - 24) / 780, (UIParent:GetHeight() - 24) / 824)
        outer:SetScale(math.max(.3, maxScale)); O.Refresh()
    end)
    if UISpecialFrames then table.insert(UISpecialFrames, "RecolteOptionsFrame") end
    label(f, L.NAME, 28, -23, 420, 30, "gold")
    label(f, L.SUBTITLE .. " · " .. R.version .. " · Chamalla", 30, -62, 650, 11, "muted")
    O.closeButton = button(outer, "X", 714, -25, 36, function() outer:Hide() end)
    O.tabs = {
        general = button(outer, L.TAB_GENERAL, 30, -94, 140, function() O.SetTab("general") end),
        session = button(outer, L.TAB_SESSION, 182, -94, 235, function() O.SetTab("session") end),
        effects = button(outer, L.TAB_EFFECTS, 429, -94, 235, function() O.SetTab("effects") end),
    }
    O.general = CreateFrame("Frame", nil, outer)
    O.general:SetPoint("TOPLEFT", 0, -44); O.general:SetSize(780, 780)
    f = O.general
    local status = CreateFrame("Frame", nil, f, "BackdropTemplate")
    status:SetPoint("TOPLEFT", 26, -93); status:SetSize(728, 74); R.Theme.Frame(status, "panel", "panel")
    O.statusText = label(status, "", 13, -12, 700, 12, "accent")
    label(status, L.LIMIT, 13, -38, 700, 11, "muted")

    check(f, "enabled", L.ENABLED, 30, -185, 345)
    check(f, "sound", L.SOUND, 410, -185, 345)
    check(f, "herbs", L.HERBS, 30, -215, 160)
    check(f, "ore", L.ORE, 210, -215, 165)
    check(f, "icon", L.ICON, 410, -215, 345)
    check(f, "trackingOnly", L.TRACKING, 30, -245, 365)
    check(f, "pauseCombat", L.COMBAT, 410, -245, 345, true)
    check(f, "respectFilters", L.GMFILTER, 30, -275, 365)
    check(f, "pauseInstance", L.OUTSIDE, 410, -275, 345, true)
    check(f, "linkTracking", L.LINK_TRACKING, 30, -309, 365)
    check(f, "direction", L.DIRECTION_ENABLED, 410, -309, 345)
    check(f, "liveEnabled", L.LIVE_ENABLED, 30, -339, 365)
    check(f, "keepVisible", L.KEEP_VISIBLE, 410, -339, 345, false, L.KEEP_HELP)
    check(f, "gainOnly", L.GAIN_ONLY, 30, -369, 365, false, L.GAIN_ONLY_HELP)
    check(f, "pauseFlight", L.FLIGHT, 410, -369, 345, true)
    label(f, L.LIVE_HELP, 30, -401, 715, 11, "muted")
    label(f, L.ARRIVAL_HELP, 30, -423, 715, 11, "muted")
    local function meters(n) return string.format(L.METERS, n) end
    local function seconds(n) return string.format(L.SECONDS, n) end
    slider(f, "radius", L.RADIUS, 30, -453, 160, 5, meters)
    slider(f, "duration", L.DURATION, 215, -453, 145, .5, function(n) return string.format("%.1f s", n) end)
    slider(f, "cooldown", L.COOLDOWN, 397, -453, 170, 15, seconds)
    slider(f, "scale", L.SCALE, 596, -453, 150, .05, function(n) return string.format(L.PERCENT, math.floor(n * 100 + .5)) end)

    label(f, L.THEME, 30, -543, 300, 11, "muted")
    choice(f, "theme", "Sobre", L.SOBER, 30, -564, 103)
    choice(f, "theme", "Alliance", L.ALLIANCE, 140, -564, 103)
    choice(f, "theme", "Horde", L.HORDE, 250, -564, 103)
    label(f, L.SOUND_CHOICE, 410, -543, 310, 11, "muted")
    choice(f, "soundChoice", "ping", L.PING, 410, -564, 108)
    choice(f, "soundChoice", "raid", L.RAID, 525, -564, 108)
    choice(f, "soundChoice", "ready", L.READY_SOUND, 640, -564, 108)
    button(f, L.PREVIEW, 30, -622, 218, function() R.Alert.Test() end, true)
    O.moveButton = button(f, L.MOVE, 264, -622, 250, function() R.Alert.ToggleMove() end)
    button(f, L.RESET_POSITION, 530, -622, 218, function()
        R.settings.posX, R.settings.posY = nil, nil; R.Alert.Create(); R.Alert.Place(); R.Alert.Test(true)
    end)
    button(f, L.REFRESH, 30, -672, 218, function() R.Scan(); O.UpdateStatus() end)
    button(f, L.IMPORT, 264, -672, 250, function() R.Print(L.IMPORT_HELP) end)
    O.liveButton = button(f, L.LIVE_SETUP, 530, -672, 218, function() R.Live.Setup() end)
    label(f, L.IMPORT_HELP, 30, -721, 718, 12, "muted")
    R.SessionUI.Create(outer)
    R.EffectsUI.Create(outer)
    O.SetTab("general")
    outer:Hide()
end
function O.SetTab(tab)
    O.Create()
    O.tab = (tab == "session" or tab == "effects") and tab or "general"
    O.general:SetShown(O.tab == "general")
    R.SessionUI.frame:SetShown(O.tab == "session")
    R.EffectsUI.frame:SetShown(O.tab == "effects")
    for key, b in pairs(O.tabs) do R.Theme.Frame(b, key == O.tab and "selected" or "button", "button") end
    if O.tab == "session" then R.SessionUI.Refresh() end
    if O.tab == "effects" then R.EffectsUI.Refresh() end
end
function O.UpdateStatus()
    if O.statusText then O.statusText:SetText(R.StatusText()) end
end
function O.Refresh()
    if not O.frame or O.refreshing then return end
    O.refreshing = true
    for key, b in pairs(O.checks) do
        b:SetChecked(b.inverted and not R.settings[key] or not b.inverted and R.settings[key])
    end
    for key, s in pairs(O.sliders) do s:SetValue(R.settings[key]); s.valueLabel:SetText(s.format(R.settings[key])) end
    for _, b in ipairs(O.choices) do
        local selected = R.settings[b.key] == b.value
        R.Theme.Frame(b, selected and "selected" or "button", "button", selected and "gold" or "line")
    end
    O.moveButton.text:SetText(R.Alert.unlocked and R.L.LOCK or R.L.MOVE)
    O.liveButton.text:SetText(type(RecolteDB.liveCVars) == "table" and R.L.LIVE_RESTORE or R.L.LIVE_SETUP)
    O.UpdateStatus(); O.refreshing = false
    if O.tab == "session" then R.SessionUI.Refresh() end
    if O.tab == "effects" then R.EffectsUI.Refresh() end
end
function O.Toggle()
    O.Create(); O.frame:SetShown(not O.frame:IsShown())
end
