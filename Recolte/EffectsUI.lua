local _, R = ...
local U = { cards = {}, sliders = {}, previewKind = "Herb Gathering" }
R.EffectsUI = U
local function text(parent, value, x, y, width, size, role, height)
    local t = parent:CreateFontString(nil, "OVERLAY")
    R.Theme.Font(t, size or 12); R.Theme.Text(t, role or "text")
    t:SetPoint("TOPLEFT", x, y); t:SetWidth(width); t:SetJustifyH("LEFT")
    if height then t:SetHeight(height); t:SetWordWrap(true) end
    t:SetText(value)
    return t
end
local function button(parent, value, x, y, width, fn)
    local b = CreateFrame("Button", nil, parent, "BackdropTemplate")
    b:SetPoint("TOPLEFT", x, y); b:SetSize(width, 31); R.Theme.Frame(b, "button", "button")
    b.text = text(b, value, 8, -8, width - 16); b.text:SetJustifyH("CENTER")
    b:SetScript("OnClick", fn)
    return b
end
local function slider(parent, key, title, x, y, width, step, format)
    text(parent, title, x, y, width, 12)
    local value = text(parent, "", x, y - 25, width, 17, "gold")
    local s = CreateFrame("Slider", nil, parent, "BackdropTemplate")
    s:SetPoint("TOPLEFT", x + 5, y - 57); s:SetSize(width - 10, 7)
    R.Theme.Frame(s, "track", "track"); s:SetOrientation("HORIZONTAL")
    s:SetMinMaxValues(unpack(R.bounds[key])); s:SetValueStep(step); s:SetObeyStepOnDrag(true)
    s:SetThumbTexture("Interface\\Buttons\\WHITE8X8"); R.Theme.Thumb(s:GetThumbTexture(), true)
    s:SetScript("OnValueChanged", function(_, n)
        n = math.floor(n / step + .5) * step
        value:SetText(format(n))
        if not U.refreshing and R.settings[key] ~= n then R.settings[key] = n; R.SettingsChanged() end
    end)
    s.valueLabel, s.format = value, format
    U.sliders[key] = s
end

function U.Create(parent)
    if U.frame then return end
    local L = R.L
    local f = CreateFrame("Frame", nil, parent)
    U.frame = f
    f:SetPoint("TOPLEFT", 30, -137); f:SetSize(720, 657)
    text(f,L.GLOW_TITLE,0,0,720,21,"gold")
    text(f,L.GLOW_INTRO,0,-31,720,12,"muted",34)
    U.toggle=CreateFrame("CheckButton",nil,f,"BackdropTemplate")
    U.toggle:SetPoint("TOPLEFT",0,-80); U.toggle:SetSize(20,20); R.Theme.Frame(U.toggle,"field","field")
    U.toggle:SetCheckedTexture("Interface\\Buttons\\UI-CheckBox-Check")
    text(U.toggle,L.GLOW_ENABLE,28,-3,380,12)
    local function toggle() R.settings.worldGlow=not R.settings.worldGlow; R.SettingsChanged() end
    U.toggle:SetScript("OnClick",toggle)
    U.toggleLabel=CreateFrame("Button",nil,U.toggle)
    U.toggleLabel:SetPoint("TOPLEFT",22,0); U.toggleLabel:SetSize(380,22); U.toggleLabel:SetScript("OnClick",toggle)
    U.herb=button(f,L.HERBS,460,-75,120,function() U.previewKind="Herb Gathering"; U.Refresh() end)
    U.ore=button(f,L.ORE,592,-75,128,function() U.previewKind="Mining"; U.Refresh() end)
    local preview=CreateFrame("Frame",nil,f,"BackdropTemplate")
    preview:SetPoint("TOPLEFT",0,-116); preview:SetSize(228,244); R.Theme.Frame(preview,"panel","panel","gold")
    U.previewTitle=text(preview,"",10,-13,208,16,"gold"); U.previewTitle:SetJustifyH("CENTER")
    U.previewIcon=preview:CreateTexture(nil,"ARTWORK")
    U.previewIcon:SetSize(36,36); U.previewIcon:SetPoint("CENTER",preview,"TOPLEFT",114,-126)
    U.preview=R.Effects.CreateRenderer(preview)
    U.preview:SetPoint("CENTER",preview,"TOPLEFT",114,-116)
    U.previewKindLabel=text(preview,"",12,-181,204,11,"accent"); U.previewKindLabel:SetJustifyH("CENTER")
    U.previewDescription=text(preview,"",12,-207,204,11,"muted",29); U.previewDescription:SetJustifyH("CENTER")
    for i,style in ipairs(R.effectStyles) do
        local card=CreateFrame("Button",nil,f,"BackdropTemplate"); U.cards[style]=card
        card:SetPoint("TOPLEFT",246+((i-1)%3)*162,-116-math.floor((i-1)/3)*83); card:SetSize(150,75)
        R.Theme.Frame(card,"panel","panel")
        card.title=text(card,R.Effects.Title(style),7,-9,136,11,"gold"); card.title:SetJustifyH("CENTER")
        card.effect=R.Effects.CreateRenderer(card)
        card.effect:SetPoint("CENTER",card,"TOPLEFT",75,-48)
        card.effect.previewStyle,card.effect.previewScale=style,.29
        -- Thumbnails are static; only the selected large preview animates.
        card.effect:SetScript("OnUpdate",nil)
        card:SetScript("OnClick",function() R.settings.glowStyle=style; R.SettingsChanged() end)
        card:SetScript("OnEnter",function(self)
            if not GameTooltip then return end
            GameTooltip:SetOwner(self,"ANCHOR_RIGHT"); GameTooltip:SetText(R.Effects.Title(style))
            GameTooltip:AddLine(R.Effects.Description(style),.8,.85,.85,true); GameTooltip:Show()
        end)
        card:SetScript("OnLeave",function() if GameTooltip then GameTooltip:Hide() end end)
    end
    text(f,L.GLOW_PREVIEW,0,-367,720,11,"muted")
    local function percent(n) return string.format("%d %%",math.floor(n*100+.5)) end
    slider(f,"glowScale",L.GLOW_SIZE,0,-391,126,.05,percent)
    slider(f,"glowIntensity",L.GLOW_INTENSITY,148,-391,126,.1,percent)
    slider(f,"glowOpacity",L.GLOW_OPACITY,296,-391,126,.05,percent)
    slider(f,"glowSpeed",L.GLOW_SPEED,444,-391,126,.1,function(n) return string.format("x %.1f",n) end)
    slider(f,"glowOffset",L.GLOW_OFFSET,592,-391,128,5,function(n) return string.format("%+d px",n) end)
    U.status=text(f,"",0,-478,520,12,"accent",42)
    U.proximity=button(f,"",246,-528,228,function() R.Live.Setup(); U.Refresh() end)
    U.setup=button(f,"",492,-528,228,function() R.Effects.Setup() end)
    U.repair=button(f,L.GLOW_REPAIR,0,-528,228,function() R.Effects.Repair() end)
    U.reset=button(f,L.GLOW_RESET,540,-482,180,function()
        for _,key in ipairs({"glowStyle","glowScale","glowIntensity","glowOpacity","glowSpeed","glowOffset"}) do R.settings[key]=R.defaults[key] end
        R.SettingsChanged()
    end)
    text(f,L.GLOW_SETUP_HELP,0,-571,720,11,"muted",36)
    text(f,L.GLOW_LIMIT,0,-614,720,11,"muted",38)
    f:SetScript("OnHide",function() if GameTooltip then GameTooltip:Hide() end end)
end
function U.UpdateStatus()
    if U.status then U.status:SetText(R.L[R.Effects.status or "GLOW_WAITING"]) end
end
function U.Refresh()
    if not U.frame or U.refreshing then return end
    U.refreshing=true
    U.toggle:SetChecked(R.settings.worldGlow)
    for key,s in pairs(U.sliders) do s:SetValue(R.settings[key]); s.valueLabel:SetText(s.format(R.settings[key])) end
    for style,card in pairs(U.cards) do
        local selected=style==R.settings.glowStyle
        R.Theme.Frame(card,selected and "selected" or "panel","panel",selected and "gold" or "line")
        card.effect.kind=U.previewKind
        R.Effects.Draw(card.effect,style,U.previewKind,.9)
    end
    U.previewTitle:SetText(R.Effects.Title(R.settings.glowStyle))
    U.previewDescription:SetText(R.Effects.Description(R.settings.glowStyle))
    U.previewKindLabel:SetText(U.previewKind=="Mining" and R.L.ORE or R.L.HERBS)
    U.previewIcon:SetTexture(U.previewKind=="Mining" and "Interface\\Icons\\INV_Ore_Copper_01" or "Interface\\Icons\\Trade_Herbalism")
    if U.preview.previewStyle~=R.settings.glowStyle then U.preview.age=0 end
    U.preview.previewStyle,U.preview.kind=R.settings.glowStyle,U.previewKind
    R.Effects.Draw(U.preview,R.settings.glowStyle,U.previewKind,U.preview.age)
    for _,pair in ipairs({{U.herb,"Herb Gathering"},{U.ore,"Mining"}}) do R.Theme.Frame(pair[1],U.previewKind==pair[2] and "selected" or "button","button") end
    U.proximity.text:SetText(type(RecolteDB.liveCVars)=="table" and R.L.LIVE_RESTORE or R.L.LIVE_SETUP)
    U.setup.text:SetText(type(RecolteDB.glowCVars)=="table" and R.L.GLOW_RESTORE or R.L.GLOW_SETUP)
    U.UpdateStatus(); U.refreshing=false
end
