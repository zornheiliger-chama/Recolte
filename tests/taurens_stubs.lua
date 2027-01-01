-- Simulated game widgets shared with the original Recolte 0.6.2 test harness.
local checks, clock, sounds, combat, inInstance, dead = 0, 0, 0, false, false, false
local widgets={}
local secret = {}
local function eq(got, expected, why)
    checks = checks + 1
    assert(got == expected, (why or "check") .. ": expected " .. tostring(expected) .. ", got " .. tostring(got))
end
local function yes(v, why) eq(not not v, true, why) end
local function near(a, b, why) yes(math.abs(a - b) < .02, why) end
local function widget(parent)
    local w = { parent = parent, scripts = {}, shown = true, width = 100, height = 20, scale = 1, value = 0, text = "" }
    widgets[#widgets+1]=w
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
    function m:CreateFontString() local f=widget(self);f.kind="FontString";return f end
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
    function m:SetWordWrap(a) self.wordWrap=a end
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
        "SetShadowColor", "SetShadowOffset", "SetBlendMode", "SetJustifyH", "SetJustifyV", "SetTexCoord",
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
function GetServerTime() return 1800000000+clock end
function GetBuildInfo() return "1.60.1", "71542", "Dec 2026", 16001 end
function issecretvalue(v) return v == secret end
function PlaySound(id, channel) sounds = sounds + 1; eq(channel, "Master", "uses chosen output channel without changing volume"); return true, 1 end
function InCombatLockdown() return combat end
function IsInInstance() return inInstance end
function UnitIsDeadOrGhost() return dead end


return { widgets=widgets, eq=eq, yes=yes, near=near, secret=secret, clock=function(n) clock=n end, sounds=function() return sounds end, checks=function() return checks end, combat=function(v) combat=v end, flight=function(v) _G.UnitOnTaxi=function() return v end end }
