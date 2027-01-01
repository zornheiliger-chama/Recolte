local _,R=...
local O={checks={},sliders={},tabs={},pages={}}
R.Options=O
-- Controls occupy only the central leather area, clear of the totems and fringe.
O.layout={width=900,height=900,left=180,top=180,contentWidth=540,contentHeight=630}
function O.Label(parent,text,x,y,width,size,role,height)
    local f=parent:CreateFontString(nil,"OVERLAY")
    R.Theme.Font(f,size or 12);R.Theme.Text(f,role or "text")
    f:SetPoint("TOPLEFT",x,y);f:SetWidth(width);f:SetJustifyH("LEFT");f:SetJustifyV("TOP")
    f:SetWordWrap(height~=nil);if height then f:SetHeight(height) end;f:SetText(text)
    return f
end
function O.Button(parent,text,x,y,width,fn)
    local b=CreateFrame("Button",nil,parent,"BackdropTemplate")
    b:SetPoint("TOPLEFT",x,y);b:SetSize(width,32);R.Theme.Frame(b,"button","button")
    b.text=O.Label(b,text,10,-8,width-20,12);b.text:SetJustifyH("CENTER")
    b:SetScript("OnClick",fn);return b
end
function O.Check(parent,key,text,x,y,width)
    local b=CreateFrame("CheckButton",nil,parent,"BackdropTemplate")
    b:SetPoint("TOPLEFT",x,y);b:SetSize(20,20);R.Theme.Frame(b,"field","field")
    b:SetCheckedTexture("Interface\\Buttons\\UI-CheckBox-Check")
    b.text=O.Label(b,text,28,-3,width-28,12)
    local function toggle()
        if key=="enabled" then R.SetEnabled(not R.settings.enabled)
        else R.settings[key]=not R.settings[key];R.SettingsChanged() end
    end
    b:SetScript("OnClick",toggle)
    local hit=CreateFrame("Button",nil,b);hit:SetPoint("TOPLEFT",22,0);hit:SetSize(width-22,22)
    hit:SetScript("OnClick",toggle);O.checks[key]=b
    return b
end
function O.Slider(parent,key,text,x,y,width,step,format)
    local title=O.Label(parent,text,x,y,width,12)
    local value=O.Label(parent,"",x,y-22,width,12,"accent");value:SetJustifyH("RIGHT")
    local s=CreateFrame("Slider",nil,parent,"BackdropTemplate")
    s:SetPoint("TOPLEFT",x+6,y-48);s:SetSize(width-12,7);R.Theme.Frame(s,"track","track")
    s:SetOrientation("HORIZONTAL");s:SetMinMaxValues(unpack(R.bounds[key]))
    s:SetValueStep(step);s:SetObeyStepOnDrag(true)
    s:SetThumbTexture("Interface\\Buttons\\WHITE8X8");R.Theme.Thumb(s:GetThumbTexture())
    s:SetScript("OnValueChanged",function(_,n)
        n=math.floor(n/step+.5)*step;value:SetText(format(n))
        if not O.refreshing and R.settings[key]~=n then R.settings[key]=n;R.SettingsChanged() end
    end)
    s.title,s.valueLabel,s.format=title,value,format;O.sliders[key]=s
    return s
end
function O.SetTab(tab)
    O.tab=O.pages[tab] and tab or "general"
    for key,page in pairs(O.pages) do
        page:SetShown(key==O.tab)
        R.Theme.Frame(O.tabs[key],key==O.tab and "selected" or "button","button",key==O.tab and "gold" or "line")
    end
    O.Refresh()
end
function O.Create()
    if O.frame then return end
    local L,g=R.L,O.layout
    local f=CreateFrame("Frame","RecolteTaurensOptionsFrame",UIParent,"BackdropTemplate")
    O.frame=f;f:SetSize(g.width,g.height);f:SetPoint("CENTER");f:SetFrameStrata("DIALOG");f:SetClampedToScreen(true)
    R.Theme.Frame(f,"bg","window");f:SetMovable(true);f:EnableMouse(true);f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart",function(self) self:StartMoving() end)
    f:SetScript("OnDragStop",function(self) self:StopMovingOrSizing() end)
    f:SetScript("OnShow",function()
        f:SetScale(math.max(.3,math.min(1,(UIParent:GetWidth()-24)/g.width,(UIParent:GetHeight()-24)/g.height)))
        O.Refresh()
    end)
    f:SetScript("OnHide",function()
        if R.Alert.unlocked then R.Alert.ToggleMove() end
        if GameTooltip then GameTooltip:Hide() end
    end)
    if UISpecialFrames then table.insert(UISpecialFrames,"RecolteTaurensOptionsFrame") end
    local c=CreateFrame("Frame",nil,f);O.content=c
    c:SetPoint("TOPLEFT",g.left,-g.top);c:SetSize(g.contentWidth,g.contentHeight)
    O.title=O.Label(c,L.NAME,0,0,490,26,"gold",36)
    O.subtitle=O.Label(c,L.SUBTITLE,0,-45,540,14,"muted",28)
    O.closeButton=O.Button(c,"X",508,0,32,function() f:Hide() end)
    for i,entry in ipairs({{"general",L.TAB_GENERAL},{"detection",L.TAB_DETECTION},{"effects",L.TAB_EFFECTS}}) do
        local key=entry[1]
        O.tabs[key]=O.Button(c,entry[2],(i-1)*184,-84,172,function() O.SetTab(key) end)
        local page=CreateFrame("Frame",nil,c);O.pages[key]=page
        page:SetPoint("TOPLEFT",0,-130);page:SetSize(540,428)
    end
    O.importText=O.Label(c,L.IMPORT_HELP,0,-590,420,11,"muted",40)
    O.Button(c,L.CLOSE,440,-588,100,function() f:Hide() end)
    local p=O.pages.general
    local status=CreateFrame("Frame",nil,p,"BackdropTemplate")
    status:SetPoint("TOPLEFT",0,0);status:SetSize(540,80);R.Theme.Frame(status,"panel","panel")
    O.statusText=O.Label(status,"",12,-12,350,12,"accent",30)
    O.resumeButton=O.Button(status,L.RESUME,374,-10,154,R.Resume)
    O.Label(status,L.LIMIT,12,-49,516,11,"muted",26)
    O.Check(p,"enabled",L.ENABLED,0,-102,260);O.Check(p,"sound",L.SOUND,280,-102,260)
    O.Check(p,"direction",L.DIRECTION_TOGGLE,0,-138,260);O.Check(p,"pauseFlight",L.FLIGHT,280,-138,260)
    O.Check(p,"pauseCombat",L.COMBAT_PAUSE,0,-174,260);O.Check(p,"pauseInstance",L.INSTANCE_PAUSE,280,-174,260)
    O.soundButton=O.Button(p,"",0,-217,172,function()
        local nextSound={ping="raid",raid="ready",ready="ping"}
        R.settings.soundChoice=nextSound[R.settings.soundChoice];R.SettingsChanged();R.Alert.PlaySound()
    end)
    O.Slider(p,"scale",L.SCALE,0,-268,540,.05,function(n) return string.format("%d %%",math.floor(n*100+.5)) end)
    O.Button(p,L.PREVIEW,0,-337,100,function() R.Alert.Test() end)
    O.moveButton=O.Button(p,L.MOVE,112,-337,204,function() R.Alert.ToggleMove() end)
    O.Button(p,L.RESET_POSITION,328,-337,212,R.Alert.ResetPosition)
    O.Label(p,L.GENERAL_HELP,0,-386,540,11,"muted",40)
    p=O.pages.detection
    O.Slider(p,"radius",L.RADIUS,0,0,260,5,function(n) return string.format(L.METERS,n) end)
    O.Slider(p,"scanInterval",L.SCAN_INTERVAL,280,0,260,.05,function(n) return string.format("%.2f s",n) end)
    O.Slider(p,"duration",L.DURATION,0,-78,260,1,function(n) return string.format("%d s",n) end)
    O.Slider(p,"cooldown",L.COOLDOWN,280,-78,260,15,function(n) return string.format("%d s",n) end)
    O.Slider(p,"arrivalRadius",L.ARRIVAL_RADIUS,0,-156,260,1,function(n) return string.format(L.METERS,n) end)
    O.Check(p,"keepVisible",L.KEEP_VISIBLE,0,-236,540)
    O.Check(p,"pauseAfterCollect",L.PAUSE_AFTER_COLLECT,0,-274,540)
    O.Label(p,L.RACIAL_HELP,0,-316,540,12,"muted",50)
    O.Label(p,L.DETECTION_HELP,0,-380,540,11,"muted",45)
    R.EffectsUI.Create(O.pages.effects)
    f:Hide();O.SetTab("general")
end
function O.UpdateStatus()
    if O.statusText then
        local resting=R.RestRemaining()>0
        O.statusText:SetWidth(resting and 350 or 516);O.statusText:SetText(R.StatusText())
        O.resumeButton:SetShown(resting)
    end
end
function O.Refresh()
    if not O.frame or not R.settings or O.refreshing then return end
    O.refreshing=true
    for key,b in pairs(O.checks) do b:SetChecked(R.settings[key]) end
    for key,s in pairs(O.sliders) do s:SetValue(R.settings[key]);s.valueLabel:SetText(s.format(R.settings[key])) end
    O.moveButton.text:SetText(R.Alert.unlocked and R.L.LOCK or R.L.MOVE)
    local index={ping=1,raid=2,ready=3};O.soundButton.text:SetText(string.format(R.L.SOUND_CHOICE,index[R.settings.soundChoice]))
    O.UpdateStatus();R.EffectsUI.Refresh();O.refreshing=false
end
function O.Toggle()
    O.Create()
    if O.frame:IsShown() then O.frame:Hide() else O.frame:Show() end
end
