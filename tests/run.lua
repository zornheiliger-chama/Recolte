-- Run from Recolte_Project: lua tests/run.lua [optional installed GatherMate2 folder]
local checks, clock, sounds, combat, inInstance, dead = 0, 0, 0, false, false, false
local secret = {}
local function eq(got, expected, why)
    checks = checks + 1
    assert(got == expected, (why or "check") .. ": expected " .. tostring(expected) .. ", got " .. tostring(got))
end
local function yes(v, why) eq(not not v, true, why) end
local function near(a, b, why) yes(math.abs(a - b) < .02, why) end
local function widget(parent)
    local w = { parent = parent, scripts = {}, shown = true, width = 100, height = 20, scale = 1, value = 0, text = "" }
    local m = {}
    function m:SetScript(k, f) self.scripts[k] = f end
    function m:SetPoint(a, b, c, d, e)
        if type(b) == "number" then self.point = { a, self.parent, a, b, c }
        else self.point = { a, b, c, d or 0, e or 0 } end
    end
    function m:SetAllPoints(target) self.allPoints = target end
    function m:SetRotation(value) self.rotation = value end
    function m:GetPoint() return unpack(self.point) end
    function m:ClearAllPoints() self.point = nil end
    function m:SetSize(a, b) self.width, self.height = a, b end
    function m:SetWidth(a) self.width = a end
    function m:SetHeight(a) self.height = a end
    function m:GetWidth() return self.width end
    function m:GetHeight() return self.height end
    function m:GetParent() return rawget(self, "parent") end
    function m:SetParent(p) self.parent = p end
    function m:GetFrameLevel() return rawget(self, "frameLevel") or 1 end
    function m:SetFrameLevel(n) self.frameLevel = n end
    function m:SetScale(a) self.scale = a end
    function m:GetScale() return self.scale end
    function m:GetEffectiveScale() local p = rawget(self, "parent"); return self.scale * (p and p:GetEffectiveScale() or 1) end
    function m:GetCenter() return self.point[4], self.point[5] end
    function m:SetText(a) self.text = a end
    function m:GetText() return self.text end
    function m:SetTexture(a) self.texture = a end
    function m:IsVisible() local p=rawget(self,"parent"); return self.shown and (not p or p:IsVisible()) end
    function m:IsForbidden() return rawget(self,"forbidden") or false end
    function m:IsProtected() return rawget(self,"protected") or false end
    function m:GetTexture() return rawget(self, "texture") end
    function m:SetDesaturated(a) self.desaturated = a end
    function m:SetOwner(a) self.owner = a end
    function m:GetOwner() return rawget(self, "owner") end
    function m:AddLine(a) self.lines = rawget(self, "lines") or {}; self.lines[#self.lines + 1] = a end
    function m:SetFont(a, b) self.font, self.fontSize = a, b; return true end
    function m:GetFont() return self.font, self.fontSize end
    function m:GetStringWidth() return #self.text * self.fontSize * .5 end
    function m:CreateFontString() return widget(self) end
    function m:CreateTexture() return widget(self) end
    function m:CreateLine() return widget(self) end
    function m:SetThickness(n) self.thickness = n end
    function m:SetStartPoint(...) self.startPoint = { ... } end
    function m:SetEndPoint(...) self.endPoint = { ... } end
    function m:SetThumbTexture() self.thumb = widget(self) end
    function m:GetThumbTexture() return self.thumb end
    function m:SetAlpha(a) self.alpha = a end
    function m:SetFrameStrata(a) self.strata = a end
    function m:GetFrameStrata() return rawget(self, "strata") or "MEDIUM" end
    function m:SetValue(a)
        if self.value ~= a then self.value = a; if self.scripts.OnValueChanged then self.scripts.OnValueChanged(self, a) end end
    end
    function m:SetChecked(a) self.checked = a end
    function m:GetChecked() return self.checked end
    function m:SetMinMaxValues(a, b) self.minimum, self.maximum = a, b end
    function m:SetBackdrop(value) self.backdrop = value end
    function m:SetBackdropColor(...) self.backdropColor = {...} end
    function m:SetBackdropBorderColor(...) self.borderColor = {...} end
    function m:SetColorTexture(...) self.color = {...} end
    function m:SetTextColor(...) self.textColor = {...} end
    function m:SetVertexColor(...) self.vertexColor = {...} end
    function m:Show() local old = self.shown; self.shown = true; if not old and self.scripts.OnShow then self.scripts.OnShow(self) end end
    function m:Hide() local old = self.shown; self.shown = false; if old and self.scripts.OnHide then self.scripts.OnHide(self) end end
    function m:SetShown(a) if a then self:Show() else self:Hide() end end
    function m:IsShown() return self.shown end
    for _, k in ipairs({ "SetClampedToScreen", "SetMovable", "EnableMouse", "RegisterForDrag",
        "SetShadowColor", "SetShadowOffset", "SetBlendMode", "SetJustifyH", "SetJustifyV", "SetWordWrap", "SetTexCoord",
        "StartMoving", "StopMovingOrSizing", "SetOrientation", "SetValueStep", "SetObeyStepOnDrag", "SetCheckedTexture", "RegisterEvent", "RegisterForClicks", "SetHighlightTexture" }) do
        m[k] = function() end
    end
    return setmetatable(w, { __index = function(_, k) assert(m[k], "Unknown widget API: " .. k); return m[k] end })
end
function CreateFrame(_, name, parent)
    local w = widget(parent); if name then _G[name] = w end; return w
end
UIParent = widget(); UIParent:SetSize(1920, 1080)
Minimap = widget(UIParent); Minimap:SetSize(200, 200); Minimap:SetPoint("CENTER", UIParent, "BOTTOMLEFT", 1000, 700)
GameTooltip = widget(UIParent)
STANDARD_TEXT_FONT, UISpecialFrames, SlashCmdList = "Font", {}, {}
DEFAULT_CHAT_FRAME = { AddMessage = function() end }
function GetLocale() return os.getenv("RECOLTE_TEST_LOCALE") or "frFR" end
function GetTime() return clock end
function GetBuildInfo() return "1.60.1", "71542", "Dec 2026", 16001 end
function issecretvalue(v) return v == secret end
function PlaySound(id, channel) sounds = sounds + 1; eq(channel, "Master", "uses chosen output channel without changing volume"); return true, 1 end
function InCombatLockdown() return combat end
function IsInInstance() return inInstance end
function UnitIsDeadOrGhost() return dead end

local R = {}
for _, name in ipairs({ "Edition", "Locale", "Core", "Themes", "Tracking", "Growth", "Priority", "Source", "Interaction", "Live", "Effects", "Engine", "Direction", "Alert", "Session", "Crafting", "Options", "SessionUI", "EffectsUI", "Minimap", "Bootstrap" }) do
    assert(loadfile((os.getenv("RECOLTE_TEST_ADDON") or "Recolte") .. "/" .. name .. ".lua"))("Recolte", R)
end
R.Initialize()
local expectedEdition = os.getenv("RECOLTE_TEST_EDITION")
if expectedEdition then eq(R.locale, expectedEdition, "release edition overrides client language") end
eq(R.settings.duration, 6, "six-second minimum default")
eq(R.settings.radius, 80, "80 metre default")
eq(R.settings.theme, "Sobre", "independent sober default theme")
local bad = R.Validate({ radius = 0 / 0, duration = 9999, scale = -.1, cooldown = -1, posX = 0 / 0, posY = .5, enabled = "true", theme = "other" })
eq(bad.radius, 80, "invalid radius reset"); eq(bad.duration, 60, "duration clamped")
eq(bad.scale, .6, "scale clamped"); eq(bad.cooldown, 30, "cooldown clamped"); eq(bad.posX, .5, "invalid saved position reset to default centre")
eq(bad.enabled, true, "boolean validated"); eq(bad.theme, "Sobre", "theme validated")
eq(R.Call(function() return secret end), nil, "secret API result rejected")
eq(R.Call(function() return 1, secret end), nil, "secret secondary API result rejected")
eq(R.Number(math.huge), false, "infinity rejected")

local function reset()
    R.settings = R.Validate({}); R.Engine.states = {}; R.Engine.lastAlert = -math.huge
end
local function n(key, distance, dx, dy) return { key = key, distance = distance, dx = dx or distance, dy = dy or 0, name = key } end
reset()
local far, close = n("far", 70), n("close", 20)
eq(R.Engine.Evaluate({far, close}, 0, true), close, "nearest eligible location first")
local fresh = n("fresh", 40, -40, 0)
eq(R.Engine.Evaluate({far, close, fresh}, .1, true), nil, "short global spacing prevents rapid bursts")
eq(R.Engine.Evaluate({far, close, fresh}, .4, true), fresh, "fresh snapshot chooses the nearest remaining location")
eq(R.Engine.Evaluate({far, close, fresh}, 5, true), far, "unshown nearby candidate remains available for a handoff")
eq(R.Engine.Evaluate({far, close}, 500, true), nil, "no stationary repeat after cooldown")
eq(R.Engine.Evaluate({}, 501, true), nil, "leave detection")
eq(R.Engine.Evaluate({close}, 502, true), close, "return after cooldown can alert")
reset()
local a, b = n("a", 20), n("b", 22)
eq(R.Engine.Evaluate({a, b}, 0, false), nil, "preview or live alert suppresses known-location notifications")
eq(R.Engine.Evaluate({a, b}, 1, true), a, "waiting candidates are not consumed behind another banner")
eq(R.Engine.Evaluate({a, b}, 200, true), b, "only the displayed candidate is consumed")
R.Engine.Evaluate({n("a", 85)}, 201, true)
eq(R.Engine.Evaluate({a}, 202, true), nil, "boundary jitter does not rearm")
R.Engine.Evaluate({n("a", 95)}, 203, true)
eq(R.Engine.Evaluate({a}, 204, true), a, "hysteresis exit rearms")
reset()
R.Engine.Evaluate({a}, 0, true); R.Engine.Evaluate({}, 1, true)
eq(R.Engine.Evaluate({a}, 5, true), nil, "quick reentry respects same-location cooldown")
eq(R.Engine.Evaluate({a}, 181, true), a, "cooldown expiry releases pending entry")
R.Engine.Evaluate({}, 3000, true); eq(next(R.Engine.states), nil, "old state pruned")

-- Fixtures use GatherMate2 1.52.8 iterator semantics and encoded coordinates.
reset()
local db = { ["Herb Gathering"] = {}, Mining = {} }
local filter = { ["Herb Gathering"] = { [401] = true }, Mining = { [201] = true } }
local function encode(x, y) return math.floor(x * 10000 + .5) * 1000000 + math.floor(y * 10000 + .5) * 100 end
local zone, playerX, playerY = 1426, .5, .5
local herbCoord = encode(.55, .5)
db["Herb Gathering"][1426] = { [herbCoord] = 401, [encode(.54, .5)] = 402 }
db.Mining[1426] = { [encode(.60, .5)] = 201 }
local hbd = {
    GetPlayerWorldPosition = function() return playerX, playerY, 0 end,
    GetPlayerZone = function() return zone end,
    GetZoneCoordinatesFromWorldInstance = function(_, x, y) return x, y end,
    GetZoneSize = function() return 1000, 1000 end,
}
local gm = { HBD = hbd, phasing = {}, gmdbs = db, nodeTextures = { ["Herb Gathering"] = { [401] = "herb-icon" }, Mining = {} } }
function gm:DecodeLoc(id) return math.floor(id / 1000000) / 10000, math.floor(id % 1000000 / 100) / 10000 end
function gm:GetNameForNode(kind, id) return "Node " .. id end
function gm:GetNodesForZone(z, kind, ignore)
    local source, output = db[kind][z] or {}, {}
    for coord, id in pairs(source) do if ignore or filter[kind][id] then output[coord] = id end end
    return pairs(output)
end
function gm:FindNearbyNode(z, x, y, kind, radius, ignore)
    local output = {}
    for coord, id in self:GetNodesForZone(z, kind, ignore) do
        local nx, ny = self:DecodeLoc(coord)
        if ((nx - x) * 1000)^2 + ((ny - y) * 1000)^2 <= radius^2 then output[coord] = id end
    end
    return pairs(output)
end
local usingInstalled = false
if arg[1] then
    local f = assert(io.open(arg[1] .. "/GatherMate2.lua")); local source = f:read("*a"):gsub("\r\n", "\n"); f:close()
    local start = assert(source:find("-- Do-end block for iterator", 1, true))
    local finish = assert(source:find("function GatherMate:GetIDForNode", start, true))
    local fragment = source:sub(start, finish - 1)
    assert(loadstring("local GatherMate, gmdbs, filter, floor = ...\n" .. fragment))(gm, db, filter, math.floor)
    usingInstalled = true
end
local ace = { GetAddon = function() return gm end }
LibStub = function() return ace end
local trackHerbs, trackOre = true, true
C_Minimap = { GetNumTrackingTypes = function() return 2 end, GetTrackingInfo = function(i)
    return { spellID = i == 1 and 2383 or 2580, active = i == 1 and trackHerbs or i == 2 and trackOre }
end }
local rows, status, count = R.Source.Snapshot()
eq(status, "ACTIVE", "source ready"); eq(count, 2, "GatherMate filters respected")
eq(#rows, 2, "padded scan radius includes edge nodes")
local herb
for _, row in ipairs(rows) do if row.nodeID == 401 then herb = row end end
yes(herb, "herb available"); eq(herb.icon, "herb-icon", "native GatherMate icon selected")
near(herb.distance, 45.72, "yards converted to metres")
eq(herb.name, "Node 401", "name from GatherMate catalogue")
R.settings.respectFilters = false
rows, status, count = R.Source.Snapshot(); eq(count, 3, "optional independent filters")
db["Herb Gathering"][1426][encode(.53, .5)] = 403
rows, status, count = R.Source.Snapshot(); eq(count, 4, "import updates visible without reload")
trackHerbs, trackOre = false, false
rows, status = R.Source.Snapshot(); eq(status, "NO_TRACKING", "no active tracking is explained")
R.settings.trackingOnly, R.settings.linkTracking = false, false
rows, status = R.Source.Snapshot(); eq(status, "ACTIVE", "tracking filter can be disabled")
zone = 999
rows, status = R.Source.Snapshot(); eq(status, "EMPTY", "empty zone explained")
zone = 1426
local oldPosition = hbd.GetPlayerWorldPosition
hbd.GetPlayerWorldPosition = function() return secret, .5, 0 end
rows, status = R.Source.Snapshot(); eq(rows, nil, "restricted position unavailable"); eq(status, "POSITION", "restricted position status")
hbd.GetPlayerWorldPosition = oldPosition
local oldStub = LibStub
LibStub = nil
rows, status = R.Source.Snapshot(); eq(status, "MISSING", "missing dependency does not throw")
LibStub = oldStub

-- UI and runtime smoke checks run the actual modules with widgets simulated.
R.Theme.Initialize(); R.Options.Toggle()
yes(R.Options.frame:IsShown(), "settings opens")
R.Alert.Test(); local f = R.Alert.frame
yes(f:IsShown(), "preview displayed"); eq(f.detail:GetText(), R.L.DEMO_DETAIL, "preview honestly labelled")
eq(f.strata, "TOOLTIP", "preview stays above the settings window")
near(f.point[4], 960, "default horizontally centred"); near(f.point[5], 907.2, "banner moved to 16 percent below top")
local before = sounds
R.settings.sound = false; R.Alert.Test(); eq(sounds, before, "mute respected")
R.settings.enabled = false; R.Scan(); yes(f:IsShown(), "test still works with automatic alerts disabled")
clock = clock + R.settings.duration + .1; f.scripts.OnUpdate(f); eq(f:IsShown(), false, "preview fades and hides")
R.settings.scale = 1.5; R.Alert.ApplySettings()
near(f.point[4] * 1.5, 960, "scaling preserves horizontal position")
near(f.point[5] * 1.5, 907.2, "scaling preserves vertical position")
R.Alert.SavePosition(); near(R.settings.posX, .5, "saved normalized x"); near(R.settings.posY, .84, "saved normalized y")
R.settings.icon = false; R.Alert.ApplySettings(); eq(f.iconFrame:IsShown(), false, "icon toggle")
eq(f.name:GetWidth(), 402, "resource name uses the freed icon space on its own row")
for _, theme in ipairs({ "Alliance", "Horde", "Sobre" }) do
    yes(R.Theme.Select(theme), "theme applies"); eq(R.settings.theme, theme, "theme persists")
end
R.Alert.ToggleMove(); yes(R.Alert.unlocked, "moving unlocked")
clock = clock + 50; f.scripts.OnUpdate(f); yes(f:IsShown(), "moving preview remains visible")
R.Options.frame:Hide(); eq(R.Alert.unlocked, false, "closing settings restores click-through behaviour")
eq(f:IsShown(), false, "closing settings hides moving preview")
reset(); clock = 500
combat = true; R.Scan(); eq(R.status.key, "PAUSED_COMBAT", "combat pause")
combat, inInstance = false, true; R.Scan(); eq(R.status.key, "PAUSED_INSTANCE", "instance pause")
inInstance, dead = false, true; R.Scan(); eq(R.status.key, "PAUSED_DEAD", "death pause")
dead = false; trackHerbs, trackOre = true, true
R.Scan(); yes(R.Alert.frame:IsShown(), "automatic alert shown")
eq(R.Alert.sourceLabel, R.L.KNOWN, "automatic alert never claims live detection")
eq(f.strata, "HIGH", "automatic alert restores ordinary game overlay priority")
yes(f.detail:GetText():find(R.L.UNVERIFIED:lower(), 1, true), "automatic alert carries uncertainty")
local oldSource = R.Source.Snapshot
R.Source.Snapshot = function() error("fixture failure") end
R.Scan(); eq(R.status.key, "ERROR", "source failure contained"); yes(R.lastError, "diagnostic error retained")
R.Source.Snapshot = oldSource
SlashCmdList.RECOLTE("off"); eq(R.settings.enabled, false, "off command")
SlashCmdList.RECOLTE("on"); eq(R.settings.enabled, true, "on command")
SlashCmdList.RECOLTE("diag")
assert(loadfile("tests/minimap.lua"))()(R, eq, yes, near, widget, function(v) clock = v end, function(v) combat = v end, secret)
assert(loadfile("tests/reactivity.lua"))()(R, eq, yes, near, function(v) clock = v end, function(v) combat = v end, secret, hbd, gm)
assert(loadfile("tests/banner.lua"))()(R, eq, yes, near, function(v) clock = v end)
assert(loadfile("tests/arrival.lua"))()(R, eq, yes, near, function(v) clock = v end, function(v) combat = v end, function(v) inInstance = v end)
assert(loadfile("tests/notification.lua"))()(R, eq, yes, near, function(v) clock = v end, function(v) combat = v end)
assert(loadfile("tests/priority.lua"))()(R, eq, yes, near, function(v) clock = v end, secret, gm)
assert(loadfile("tests/flight.lua"))()(R, eq, yes, near, function(v) clock = v end, secret)
assert(loadfile("tests/growth.lua"))()(R, eq, yes, near, function(v) clock = v end, secret)
assert(loadfile("tests/gain_filter.lua"))()(R, eq, yes, near, function(v) clock = v end)
assert(loadfile("tests/session.lua"))()(R, eq, yes, near, function(v) clock = v end, secret)
assert(loadfile("tests/crafting.lua"))()(R, eq, yes, near, function(v) clock = v end, secret)
assert(loadfile("tests/options_window.lua"))()(R, eq, yes, near)
assert(loadfile("tests/effects.lua"))()(R, eq, yes, near, widget, function(v) clock = v end, function(v) combat = v end, function(v) inInstance = v end, secret)
assert(loadfile("tests/effect_variety.lua"))()(R, eq, yes, near)
print(string.format("PASS: %d checks | locale=%s | installed GatherMate iterators=%s", checks, R.locale, tostring(usingInstalled)))
