local _, R = ...
local G = { status = "GLOW_WAITING" }
R.Effects = G
G.colors = { ["Herb Gathering"] = { .60, 1, .70 }, Mining = { 1, .78, .40 } }
G.highlights = { ["Herb Gathering"] = { .91, 1, .94 }, Mining = { 1, .96, .84 } }
G.setupValues = { SoftTargetNameplateInteract = "1", SoftTargetIconGameObject = "1", nameplateGameObjectMaxDistance = "40" }
local tau, sin, cos = 2 * math.pi, math.sin, math.cos
G.labels = { halo="HALO", spiral="SPIRAL", runes="RUNES", beam="BEAM", beacon="BEACON", orbit="ORBIT", vortex="VORTEX", fountain="FOUNTAIN", ripples="RIPPLES" }
function G.Title(style) return R.L["GLOW_" .. (G.labels[style] or "HALO")] end
function G.Description(style) return R.L["GLOW_" .. (G.labels[style] or "HALO") .. "_HELP"] end
local function status(key)
    if G.status == key then return end
    G.status = key
    if R.EffectsUI then R.EffectsUI.UpdateStatus() end
end
local function texture(f, file, layer)
    local t = f:CreateTexture(nil, layer or "ARTWORK")
    t:SetTexture(R.Theme.assetRoot .. file .. ".tga", "CLAMP", "CLAMP", "TRILINEAR")
    t:SetBlendMode("ADD"); t:SetPoint("CENTER"); t:Hide()
    f.layers[#f.layers + 1] = t
    return t
end
function G.CreateRenderer(parent)
    local f = CreateFrame("Frame", nil, parent)
    f:SetSize(96, 96); f:EnableMouse(false); f.layers = {}
    f.bloom = texture(f, "EffectBloom", "BACKGROUND")
    f.corona = texture(f, "EffectCorona")
    f.ring = texture(f, "EffectHalo")
    f.ringLight = texture(f, "EffectHalo")
    f.seal = texture(f, "EffectSeal")
    f.vortex = texture(f, "EffectVortex")
    f.vortexCore = texture(f, "EffectVortex")
    f.diamond = texture(f, "EffectDiamond")
    f.diamondCore = texture(f, "EffectDiamond")
    f.wisps = { texture(f, "EffectWisp"), texture(f, "EffectWisp") }
    f.beams = { texture(f, "EffectBeam"), texture(f, "EffectBeam") }
    f.motes, f.moteCores, f.runes, f.sparks, f.sparkCores, f.orbits, f.waves = {}, {}, {}, {}, {}, {}, {}
    for i = 1, 7 do f.motes[i] = texture(f, "EffectMote"); f.moteCores[i] = texture(f, "EffectMote") end
    for i = 1, 8 do f.runes[i] = texture(f, "EffectRune" .. ((i - 1) % 3 + 1)) end
    for i = 1, 4 do f.sparks[i] = texture(f, "EffectMote"); f.sparkCores[i] = texture(f, "EffectMote") end
    for i = 1, 3 do f.orbits[i] = texture(f, "EffectHalo"); f.waves[i] = texture(f, "EffectHalo") end
    f.age, f.reveal, f.lastStyle, f.previewStyle, f.kind, f.previewScale = 0, 0, false, false, false, 1
    f:SetScript("OnUpdate", function(self, elapsed)
        local s = R.settings
        if not s then return end
        if not self.previewStyle and G.plate then
            local ok, shown = pcall(G.AnchorVisible, G.plate)
            if not ok or not shown then G.Hide("GLOW_NO_ANCHOR"); return end
        end
        local delta = math.min(elapsed, .1)
        self.age = (self.age + delta * s.glowSpeed) % 660
        self.reveal = math.min(1, self.reveal + delta / .35)
        G.Draw(self, self.previewStyle or s.glowStyle, self.kind or "Herb Gathering", self.age)
    end)
    return f
end
local function pose(t, f, x, y, w, h, alpha, color, rotation)
    t:ClearAllPoints(); t:SetPoint("CENTER", f, "CENTER", x, y)
    t:SetSize(w, h); t:SetVertexColor(color[1], color[2], color[3])
    t:SetAlpha(math.max(0, math.min(1, alpha))); t:SetRotation(rotation or 0); t:Show()
end
local function spark(f, i, x, y, size, a, color, light)
    pose(f.sparks[i], f, x, y, size * 2.4, size * 2.4, a * .40, color)
    pose(f.sparkCores[i], f, x, y, size, size, a, light)
end
local function base(f, y, size, a, color, light)
    pose(f.ring, f, 0, y, size, size, a * .72, color)
    pose(f.ringLight, f, 0, y, size * .96, size * .96, a * .50, light)
end
function G.Draw(f, style, kind, t)
    local s = R.settings
    local color, light = G.colors[kind] or G.colors["Herb Gathering"], G.highlights[kind] or G.highlights["Herb Gathering"]
    local p = .5 - .5 * cos(tau * t / 2.2)
    local a = s.glowOpacity * (f.previewStyle and 1 or f.reveal) * s.glowIntensity
    f:SetScale(f.previewStyle and math.min(s.glowScale, f.previewScale) or s.glowScale)
    if f.lastStyle ~= style then
        for _, layer in ipairs(f.layers) do layer:Hide() end
        f.lastStyle = style
    end
    if style == "halo" then
        local size = 94 * (1 + .08 * p)
        pose(f.bloom, f, 0, 4, 150 + 8*p, 150 + 8*p, a * (.42 + .12*p), color)
        pose(f.corona, f, 0, 4, 104 + 4*p, 104 + 4*p, a * (.66 + .14*p), light, t*.035)
        base(f, -22, size, a*(.72+.18*p), color, light)
        for i, w in ipairs(f.wisps) do
            pose(w, f, (i == 1 and -7 or 10) + sin(t + i)*3, 32 + sin(t*.8 + i)*3,
                i == 1 and 33 or 24, i == 1 and 56 or 45, a*(.42+.14*p), color, sin(t*.4+i)*.12)
        end
        for i=1,3 do
            local angle = t*.35 + (i-1)*tau/3
            spark(f,i,cos(angle)*36,4+sin(angle)*29,10+2*sin(t+i),a*(.68+.12*sin(t+i)),color,light)
        end
    elseif style == "spiral" or style == "fountain" then
        pose(f.bloom, f, 0, 5, 126, 126, a*.28, color)
        if style == "fountain" then base(f,-20,90,a*.7,color,light) end
        for i,m in ipairs(f.motes) do
            local rise = (t / (style=="fountain" and 2.8 or 3.8) + (i-1)/7)%1
            local angle = rise*tau*1.7
            local x = style=="fountain" and sin(i*2.4)*32*rise or cos(angle)*(30-rise*11)
            local y = style=="fountain" and -21+rise*96-25*rise*rise or -14+rise*69+sin(angle)*5
            local size = 10+5*(.5+.5*sin(angle))
            local alpha = a*sin(math.pi*rise)*(.8+.15*sin(angle)^2)
            pose(m,f,x,y,size*2.3,size*2.3,alpha*.45,color)
            pose(f.moteCores[i],f,x,y,size,size,alpha,light)
        end
    elseif style == "runes" then
        pose(f.bloom,f,0,0,154,154,a*(.48+.10*p),color)
        pose(f.corona,f,0,0,112,112,a*.66,color,-t*.04)
        pose(f.seal,f,0,0,100,100,a*(.8+.12*p),light,t*.09)
        base(f,-28,96,a*.58,color,light)
        for i,rune in ipairs(f.runes) do
            local angle=(i-1)*tau/8+t*.17
            local size=13+2*sin(angle)^2
            pose(rune,f,cos(angle)*42,sin(angle)*40,size,size*1.15,a*(.7+.1*sin(angle)),color,angle*.08)
        end
        spark(f,1,cos(t*.25)*43,sin(t*.25)*43,11,a*.9,color,light)
        spark(f,2,-cos(t*.25)*43,-sin(t*.25)*43,9,a*.8,color,light)
    elseif style == "beam" then
        base(f,-21,105,a,color,light)
        pose(f.bloom,f,0,-12,128,100,a*.55,color)
        pose(f.beams[1],f,0,34,41+4*p,132,a*.8,color)
        pose(f.beams[2],f,0,36,13,126,a*(.74+.12*p),light)
        spark(f,1,0,-19,18,a,color,light)
        spark(f,2,0,81,9,a*.75,color,light)
    elseif style == "beacon" then
        base(f,-18,100,a*.8,color,light)
        pose(f.bloom,f,0,-8,116,100,a*.44,color)
        pose(f.beams[1],f,0,8,13,57,a*.55,color)
        local y=45+sin(t*.9)*4
        pose(f.diamond,f,0,y,39,58,a*.70,color)
        pose(f.diamondCore,f,0,y,23,36,a*(.8+.12*p),light)
        spark(f,1,0,-18,13,a,color,light)
    elseif style == "orbit" then
        pose(f.bloom,f,0,0,142,142,a*.32,color)
        for i,ring in ipairs(f.orbits) do
            local rotation=(i-2)*.62+sin(t*.25)*.08
            local theta=t*.55+(i-1)*tau/3
            pose(ring,f,0,0,113,113,a*(.4+.12*p),i==2 and light or color,rotation)
            local x,y=cos(theta)*46,sin(theta)*13
            spark(f,i,x*cos(rotation)-y*sin(rotation),x*sin(rotation)+y*cos(rotation),11,a,color,light)
        end
    elseif style == "vortex" then
        pose(f.bloom,f,0,0,154,154,a*(.4+.12*p),color)
        pose(f.vortex,f,0,0,111+4*p,111+4*p,a*.72,color,t*.28)
        pose(f.vortexCore,f,0,0,98,98,a*.60,light,t*.28+.15)
        for i=1,3 do
            local theta=-t*.35+(i-1)*tau/3
            spark(f,i,cos(theta)*37,sin(theta)*35,9,a*.8,color,light)
        end
    elseif style == "ripples" then
        pose(f.bloom,f,0,-9,134,91,a*.28,color)
        for i,ring in ipairs(f.waves) do
            local phase=(t/2.5+(i-1)/3)%1
            local size=43+phase*99
            pose(ring,f,0,-15,size,size,a*sin(math.pi*phase)*.72,i==1 and light or color)
        end
        spark(f,1,0,-15,11,a*(.7+.12*p),color,light)
    end
end

function G.Hide(reason)
    if G.frame then G.frame:Hide() end
    G.plate, G.key = nil, nil
    status(reason or "GLOW_WAITING")
end

local function allowed()
    local s = R.settings
    if not s or not s.enabled or not s.worldGlow or not s.liveEnabled then return false, "GLOW_DISABLED" end
    if R.RestRemaining()>0 then return false, "GLOW_PAUSED" end
    if not R.Eligibility.Check() then return false, "GLOW_PAUSED" end
    if (s.pauseCombat and R.Call(InCombatLockdown)) or (s.pauseInstance and R.Call(IsInInstance))
        or (s.pauseFlight and (R.Call(UnitOnTaxi, "player") == true or R.Call(IsFlying) == true))
        or R.Call(UnitIsDeadOrGhost, "player") then return false, "GLOW_PAUSED" end
    return true
end

function G.AnchorVisible(plate)
    if type(plate.IsForbidden) == "function" and plate:IsForbidden() ~= false then return false end
    if type(plate.IsVisible) == "function" then return plate:IsVisible() == true end
    return plate:IsShown() == true
end

function G.Refresh()
    local ok, reason = allowed()
    if not ok then G.Hide(reason); return end
    if not C_NamePlate or type(C_NamePlate.GetNamePlateForUnit) ~= "function" then G.Hide("GLOW_API"); return end
    -- Never project a GatherMate location into the world. Read the actual native
    -- interaction target, even when its banner has timed out or reached 10 m.
    local readOK, node = pcall(R.Live.Read)
    if not readOK or not node or node.live ~= true or node.unit ~= "softinteract" or type(node.guid) ~= "string" or node.guid == ""
        or node.kind ~= "Herb Gathering" then G.Hide("GLOW_WAITING"); return end
    local plate = R.Call(C_NamePlate.GetNamePlateForUnit, "softinteract", false)
    if not plate then
        local enabled = C_CVar and R.Call(C_CVar.GetCVar, "SoftTargetNameplateInteract")
        G.Hide(type(enabled) == "string" and tonumber(enabled) == 0 and "GLOW_NEEDS_SETUP" or "GLOW_NO_ANCHOR"); return
    end
    local safe, attached = pcall(function()
        if not G.AnchorVisible(plate) then return false end
        local f = G.frame or G.CreateRenderer(UIParent)
        G.frame = f
        if G.plate ~= plate or G.key ~= node.key then
            -- Anchor our own overlay without changing the native plate. A
            -- protected plate can be read; forbidden plates are still excluded.
            -- UIParent also avoids inheriting a nameplate skin's zero alpha.
            f:Hide(); f:SetParent(UIParent); f.age, f.reveal = 0, 0
            f:SetFrameStrata("HIGH"); f:SetFrameLevel(5)
        end
        f:ClearAllPoints(); f:SetPoint("CENTER", plate, "CENTER", 0, R.settings.glowOffset)
        f.kind = node.kind
        G.Draw(f, R.settings.glowStyle, node.kind, f.age)
        f:Show()
        G.plate, G.key = plate, node.key
        return true
    end)
    G.lastError = not safe and R.Plain(attached) and type(attached) == "string" and attached or nil
    if not safe or not attached then G.Hide("GLOW_NO_ANCHOR"); return end
    status("GLOW_ACTIVE")
end

-- No automatic preference writes. Repair is idempotent and upgrades an old
-- two-CVar anchoring backup without throwing away its original values.
function G.Repair()
    if R.Call(InCombatLockdown) then R.Print(R.L.LIVE_SETUP_COMBAT); return false end
    if not C_NamePlate or type(C_NamePlate.GetNamePlateForUnit) ~= "function" then
        R.Print(R.L.GLOW_API); return false
    end
    local ok = R.Interaction.Apply({
        { backup = "liveCVars", values = R.Live.setupValues },
        { backup = "glowCVars", values = G.setupValues },
    })
    if not ok then R.Print(R.L.GLOW_SETUP_FAILED); return false end
    R.settings.worldGlow, R.settings.liveEnabled = true, true
    R.Print(R.L.GLOW_CONFIGURED); R.SettingsChanged()
    return true
end
function G.Setup()
    if R.Call(InCombatLockdown) then R.Print(R.L.LIVE_SETUP_COMBAT); return false end
    local restoring = type(RecolteTaurensDB.glowCVars) == "table"
    if not restoring and (not C_NamePlate or type(C_NamePlate.GetNamePlateForUnit) ~= "function") then
        R.Print(R.L.GLOW_API); return false
    end
    local ok
    if restoring then ok = R.Interaction.Restore("glowCVars", G.setupValues)
    else ok = R.Interaction.Apply({ { backup = "glowCVars", values = G.setupValues } }) end
    R.Print(ok and (restoring and R.L.GLOW_RESTORED or R.L.GLOW_CONFIGURED) or R.L.GLOW_SETUP_FAILED)
    if R.EffectsUI then R.EffectsUI.Refresh() end
    G.Refresh()
    return ok
end

function G.Restore()
    if R.Call(InCombatLockdown) then R.Print(R.L.LIVE_SETUP_COMBAT);return false end
    local ok=true
    for _,group in ipairs({{key="glowCVars",values=G.setupValues},{key="liveCVars",values=R.Live.setupValues}}) do
        if type(RecolteTaurensDB[group.key])=="table" then
            if not R.Interaction.Restore(group.key,group.values) then ok=false end
        end
    end
    R.settings.worldGlow=false;R.SettingsChanged()
    R.Print(ok and R.L.GLOW_RESTORED or R.L.GLOW_SETUP_FAILED)
    return ok
end
