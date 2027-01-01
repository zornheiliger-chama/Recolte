local _,R=...
local O={checks={},sliders={}}
R.Options=O
local function label(parent,text,x,y,width,size,role)
    local f=parent:CreateFontString(nil,"OVERLAY")
    R.Theme.Font(f,size or 12);R.Theme.Text(f,role or "text")
    f:SetPoint("TOPLEFT",x,y);f:SetWidth(width);f:SetJustifyH("LEFT");f:SetText(text)
    return f
end
local function button(parent,text,x,y,width,fn)
    local b=CreateFrame("Button",nil,parent,"BackdropTemplate")
    b:SetPoint("TOPLEFT",x,y);b:SetSize(width,32);R.Theme.Frame(b,"button","button")
    b.text=label(b,text,6,-8,width-12,12);b.text:SetJustifyH("CENTER")
    b:SetScript("OnClick",fn);return b
end
local function check(parent,key,text,x,y,width)
    local b=CreateFrame("CheckButton",nil,parent,"BackdropTemplate")
    b:SetPoint("TOPLEFT",x,y);b:SetSize(20,20);R.Theme.Frame(b,"field","field")
    b:SetCheckedTexture("Interface\\Buttons\\UI-CheckBox-Check")
    b.text=label(b,text,28,-3,width-28,12)
    local function toggle()
        if key=="enabled" then R.SetEnabled(not R.settings.enabled)
        else R.settings[key]=not R.settings[key];R.SettingsChanged() end
    end
    b:SetScript("OnClick",toggle)
    local hit=CreateFrame("Button",nil,b);hit:SetPoint("TOPLEFT",22,0);hit:SetSize(width-22,22)
    hit:SetScript("OnClick",toggle);O.checks[key]=b
end
local function slider(parent,key,text,y,step,format)
    label(parent,text,84,y,270,12)
    local value=label(parent,"",360,y,110,12,"accent");value:SetJustifyH("RIGHT")
    local s=CreateFrame("Slider",nil,parent,"BackdropTemplate")
    s:SetPoint("TOPLEFT",89,y-30);s:SetSize(376,7);R.Theme.Frame(s,"track","track")
    s:SetOrientation("HORIZONTAL");s:SetMinMaxValues(unpack(R.bounds[key]))
    s:SetValueStep(step);s:SetObeyStepOnDrag(true)
    s:SetThumbTexture("Interface\\Buttons\\WHITE8X8");R.Theme.Thumb(s:GetThumbTexture())
    s:SetScript("OnValueChanged",function(_,n)
        n=math.floor(n/step+.5)*step;value:SetText(format(n))
        if not O.refreshing and R.settings[key]~=n then R.settings[key]=n;R.SettingsChanged() end
    end)
    O.sliders[key]=s
end
function O.Create()
    if O.frame then return end
    local L=R.L
    local f=CreateFrame("Frame","RecolteTaurensOptionsFrame",UIParent,"BackdropTemplate")
    O.frame=f;f:SetSize(560,700);f:SetPoint("CENTER");f:SetFrameStrata("DIALOG");f:SetClampedToScreen(true)
    R.Theme.Frame(f,"bg","window");f:SetMovable(true);f:EnableMouse(true);f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart",function(self) self:StartMoving() end)
    f:SetScript("OnDragStop",function(self) self:StopMovingOrSizing() end)
    f:SetScript("OnShow",function()
        f:SetScale(math.max(.3,math.min(1,(UIParent:GetWidth()-24)/560,(UIParent:GetHeight()-24)/700)))
        O.Refresh()
    end)
    f:SetScript("OnHide",function() if R.Alert.unlocked then R.Alert.ToggleMove() end end)
    if UISpecialFrames then table.insert(UISpecialFrames,"RecolteTaurensOptionsFrame") end
    label(f,L.NAME,84,-101,350,24,"gold")
    label(f,L.SUBTITLE,84,-143,390,12,"muted")
    O.closeButton=button(f,"X",444,-102,30,function() f:Hide() end)
    local status=CreateFrame("Frame",nil,f,"BackdropTemplate")
    status:SetPoint("TOPLEFT",78,-177);status:SetSize(404,80);R.Theme.Frame(status,"panel","panel")
    O.statusText=label(status,"",12,-12,380,12,"accent");O.statusText:SetHeight(31)
    label(status,L.LIMIT,12,-49,380,11,"muted"):SetHeight(29)
    check(f,"enabled",L.ENABLED,84,-278,208);check(f,"sound",L.SOUND,300,-278,175)
    slider(f,"radius",L.RADIUS,-327,5,function(n) return string.format(L.METERS,n) end)
    slider(f,"duration",L.DURATION,-401,1,function(n) return string.format("%d s",n) end)
    slider(f,"scale",L.SCALE,-475,.05,function(n) return string.format("%d %%",math.floor(n*100+.5)) end)
    check(f,"pauseFlight",L.FLIGHT,84,-533,390)
    button(f,L.PREVIEW,84,-575,104,function() R.Alert.Test() end)
    O.moveButton=button(f,L.MOVE,198,-575,170,function() R.Alert.ToggleMove() end)
    button(f,L.CLOSE,378,-575,100,function() f:Hide() end)
    label(f,L.IMPORT_HELP,84,-618,392,10,"muted"):SetHeight(36)
    f:Hide();O.Refresh()
end
function O.UpdateStatus()
    if O.statusText then O.statusText:SetText(R.StatusText()) end
end
function O.Refresh()
    if not O.frame or not R.settings then return end
    O.refreshing=true
    for key,b in pairs(O.checks) do b:SetChecked(R.settings[key]) end
    for key,s in pairs(O.sliders) do s:SetValue(R.settings[key]) end
    O.moveButton.text:SetText(R.Alert.unlocked and R.L.LOCK or R.L.MOVE)
    O.UpdateStatus();O.refreshing=false
end
function O.Toggle()
    O.Create()
    if O.frame:IsShown() then O.frame:Hide() else O.frame:Show() end
end
