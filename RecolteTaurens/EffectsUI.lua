local _,R=...
local U={cards={}}
R.EffectsUI=U
function U.Create(parent)
    U.frame=parent
    local O,L=R.Options,R.L
    O.Check(parent,"worldGlow",L.GLOW_ENABLE,0,0,540)
    local preview=CreateFrame("Frame",nil,parent,"BackdropTemplate")
    preview:SetPoint("TOPLEFT",0,-36);preview:SetSize(178,188);R.Theme.Frame(preview,"panel","panel")
    U.title=O.Label(preview,"",8,-10,162,12,"gold",30);U.title:SetJustifyH("CENTER")
    local icon=preview:CreateTexture(nil,"ARTWORK");icon:SetSize(32,32);icon:SetPoint("CENTER",0,-10)
    icon:SetTexture("Interface\\Icons\\Trade_Herbalism")
    U.preview=R.Effects.CreateRenderer(preview);U.preview:SetPoint("CENTER",0,-10);U.preview.previewScale=.85
    O.Label(preview,L.RESOURCE,12,-161,154,11,"muted",20):SetJustifyH("CENTER")
    for i,style in ipairs(R.effectStyles) do
        local card=O.Button(parent,R.Effects.Title(style),194+((i-1)%3)*118,-36-math.floor((i-1)/3)*64,110,function()
            R.settings.glowStyle=style;R.SettingsChanged()
        end)
        card:SetHeight(60);R.Theme.Font(card.text,10);card.text:ClearAllPoints();card.text:SetPoint("TOPLEFT",5,-6)
        card.text:SetSize(100,26);card.text:SetWordWrap(true)
        card.effect=R.Effects.CreateRenderer(card);card.effect:SetPoint("CENTER",0,-16)
        card.effect.previewStyle,card.effect.previewScale=style,.21;card.effect:SetScript("OnUpdate",nil)
        card:SetScript("OnEnter",function(self)
            if not GameTooltip then return end
            GameTooltip:SetOwner(self,"ANCHOR_RIGHT");GameTooltip:SetText(R.Effects.Title(style))
            GameTooltip:AddLine(R.Effects.Description(style),.8,.85,.85,true);GameTooltip:Show()
        end)
        card:SetScript("OnLeave",function() if GameTooltip then GameTooltip:Hide() end end)
        U.cards[style]=card
    end
    local percent=function(n) return string.format("%d %%",math.floor(n*100+.5)) end
    O.Slider(parent,"glowScale",L.GLOW_SIZE,0,-242,166,.05,percent)
    O.Slider(parent,"glowIntensity",L.GLOW_INTENSITY,187,-242,166,.1,percent)
    O.Slider(parent,"glowOpacity",L.GLOW_OPACITY,374,-242,166,.05,percent)
    O.Slider(parent,"glowSpeed",L.GLOW_SPEED,0,-307,166,.1,function(n) return string.format("x %.1f",n) end)
    O.Slider(parent,"glowOffset",L.GLOW_OFFSET,187,-307,166,5,function(n) return string.format("%+d px",n) end)
    O.Button(parent,L.GLOW_RESET,374,-330,166,function()
        for _,key in ipairs({"glowStyle","glowScale","glowIntensity","glowOpacity","glowSpeed","glowOffset"}) do R.settings[key]=R.defaults[key] end
        R.SettingsChanged()
    end)
    U.prepare=O.Button(parent,L.GLOW_REPAIR,0,-380,260,function() R.Effects.Repair() end)
    U.restore=O.Button(parent,L.GLOW_RESTORE_ALL,280,-380,260,function() R.Effects.Restore() end)
    parent:SetScript("OnHide",function() if GameTooltip then GameTooltip:Hide() end end)
end
function U.UpdateStatus()
    if R.Options.importText and R.Options.tab=="effects" then R.Options.importText:SetText(R.L[R.Effects.status] or R.L.EFFECT_HELP) end
end
function U.Refresh()
    if not U.frame then return end
    for style,card in pairs(U.cards) do
        R.Theme.Frame(card,style==R.settings.glowStyle and "selected" or "panel","panel",style==R.settings.glowStyle and "gold" or "line")
        R.Effects.Draw(card.effect,style,"Herb Gathering",.9)
    end
    U.title:SetText(R.Effects.Title(R.settings.glowStyle))
    U.preview.previewStyle=R.settings.glowStyle
    R.Effects.Draw(U.preview,R.settings.glowStyle,"Herb Gathering",U.preview.age)
    if R.Options.tab=="effects" then U.UpdateStatus() else R.Options.importText:SetText(R.L.IMPORT_HELP) end
end
