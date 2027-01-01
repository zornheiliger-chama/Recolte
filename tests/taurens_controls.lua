local R,H,eligible=...
local eq,yes,near=H.eq,H.yes,H.near
local O,G=R.Options,R.Effects
eligible("Tauren");R.SetEnabled(true);H.clock(3000)
local invalid=R.Validate({scanInterval=0,arrivalRadius=100,glowStyle="bad",soundChoice="bad",glowIntensity=0/0})
eq(invalid.scanInterval,.05,"scan interval bounded");eq(invalid.arrivalRadius,20,"arrival bounded")
eq(invalid.glowStyle,"halo","invalid effect migrated");eq(invalid.soundChoice,"ping","invalid sound migrated")
near(invalid.glowIntensity,1.8,"invalid intensity migrated")
O.Toggle();O.SetTab("detection")
yes(O.pages.detection:IsShown() and not O.pages.general:IsShown(),"tabs switch content")
O.sliders.scanInterval:SetValue(.25);near(R.settings.scanInterval,.25,"scan setting saved")
local calls=0;local oldScan=R.Scan;R.Scan=function() calls=calls+1 end
R.scanElapsed=0;R.eventFrame.scripts.OnUpdate(R.eventFrame,.20);eq(calls,0,"scanner waits configured interval")
R.eventFrame.scripts.OnUpdate(R.eventFrame,.05);eq(calls,1,"configured interval drives scanner")
R.Scan=oldScan
O.sliders.scale:SetValue(.65);near(R.Alert.frame:GetScale(),.65,"size applied to banner")
O.moveButton.scripts.OnClick();yes(R.Alert.unlocked,"menu unlocks banner")
R.Alert.frame:SetPoint("CENTER",UIParent,"BOTTOMLEFT",1000,700);R.Alert.SavePosition()
yes(R.settings.posX~=nil and R.settings.posY~=nil,"drag saves position")
O.moveButton.scripts.OnClick();eq(R.Alert.unlocked,false,"menu relocks banner")
R.Alert.ResetPosition();eq(R.settings.posX,nil,"reset clears horizontal position");eq(R.settings.posY,nil,"reset clears vertical position")
O.sliders.scale:SetValue(1)
-- Outer artwork reserves 20% side margins; native content must stay on leather.
yes(O.content.point[4]>=O.frame:GetWidth()*.19,"central content clears left totem")
yes(O.content.point[4]+O.content:GetWidth()<=O.frame:GetWidth()*.81,"central content clears right totem")
yes(-O.content.point[5]>=O.frame:GetHeight()*.19,"title below upper ornament")
yes(-O.content.point[5]+O.content:GetHeight()<=O.frame:GetHeight()*.91,"footer above fringe")
local function inside(widget,ancestor)
    local x,y=0,0
    while widget~=ancestor do
        local p=rawget(widget,"point")
        if not p or p[1]~="TOPLEFT" or p[3]~="TOPLEFT" then return end
        x=x+p[4];y=y-p[5];widget=p[2]
        if not widget then return end
    end
    return x,y
end
local fitted=0
for _,w in ipairs(H.widgets) do
    if rawget(w,"kind")=="FontString" then
        local x,y=inside(w,O.content)
        if x then
            yes(x>=0 and x+w:GetWidth()<=O.content:GetWidth()+.01,"text horizontal safe area: "..w:GetText())
            yes(y>=0 and y+w:GetHeight()<=O.content:GetHeight()+.01,"text vertical safe area: "..w:GetText())
            if not rawget(w,"wordWrap") then
                yes(w:GetStringWidth()<=w:GetWidth(),"unwrapped label fits: "..w:GetText())
            end
            fitted=fitted+1
        end
    end
end
yes(fitted>50,"layout includes titles, controls, values and footer")
local closeX=O.closeButton.point[4]+O.content.point[4]
yes(closeX+O.closeButton:GetWidth()<=O.frame:GetWidth()*.81,"close button clears right ornament")
yes(R.Alert.controls.point[4]<=-50,"banner controls inset from artwork")
yes(R.Alert.nextButton.point[4]<=-50,"Next inset from artwork")
-- Moving and previewing never starts the manual cooldown.
R.Alert.collectButton.scripts.OnClick();eq(R.RestRemaining(),0,"preview cannot start cooldown")
R.Engine.states={};R.Engine.lastAlert=-math.huge;R.Alert.Dismiss();R.Scan()
yes(R.Alert.frame:IsShown(),"real known point displayed")
local activeKey=R.Alert.currentNode.key
R.Alert.RefreshPresence({{key=activeKey,distance=3}})
yes(R.Alert.frame:IsShown(),"arrival leaves Collected accessible")
eq(R.Alert.ExpiresAt(),GetTime()+R.settings.duration,"arrival grants full configured collection grace")
R.Alert.collectButton.scripts.OnClick();eq(R.RestRemaining(),900,"Collected starts 15 minute pause")
eq(R.status.key,"PAUSED_RACIAL","collection pause explained");yes(not R.Alert.frame:IsShown(),"Collected hides banner")
local savedReady=RecolteTaurensDB.racialReadyAt
H.clock(3061);R.Scan();eq(R.RestRemaining(),839,"wall clock countdown advances")
R.initialized=false;R.Initialize();eq(R.RestRemaining(),839,"reinitializing keeps saved wall clock pause")
R.SettingsChanged();eq(RecolteTaurensDB.racialReadyAt,savedReady,"settings refresh retains countdown")
G.Refresh();eq(G.status,"GLOW_PAUSED","collection pause also suppresses world effects")
H.clock(3900);R.Scan();eq(R.RestRemaining(),0,"pause expires automatically")
eq(R.status.key,"ACTIVE","tracker automatically resumes");yes(R.Alert.frame:IsShown(),"eligible location can alert after pause")
R.MarkCollected();R.Resume();eq(R.RestRemaining(),0,"manual resume clears cooldown")
R.settings.pauseAfterCollect=false;R.MarkCollected();eq(R.RestRemaining(),0,"pause option respected")
R.settings.pauseAfterCollect=true
-- The real classifier excludes ore, chests, NPCs and hidden/forbidden plates.
local cursor="Interface\\Cursor\\GatherHerbs";local object=true;local guid="GameObject-herb"
UnitIsGameObject=function() return object end;UnitName=function() return "Unknown plant" end
UnitGUID=function() return guid end
SetUnitCursorTexture=function(t) t:SetTexture(cursor);return true end
local plate=CreateFrame("Frame",nil,UIParent)
C_NamePlate={GetNamePlateForUnit=function(unit,forbidden)
    eq(unit,"softinteract","native interaction target only");eq(forbidden,false,"no forbidden plate request");return plate
end}
G.Refresh();eq(G.status,"GLOW_ACTIVE","herb cursor anchors effect without Herbalism")
eq(G.frame.point[2],plate,"effect anchored to actual resource plate")
eq(G.frame:GetParent(),UIParent,"overlay does not modify native plate")
R.Alert.Hide(true);G.Refresh();yes(G.frame:IsShown(),"effect independent of banner duration")
local function snapshot(f)
    local parts,total={},0
    for i,layer in ipairs(f.layers) do if layer:IsShown() then
        yes(R.Number(layer.alpha) and layer.alpha>=0 and layer.alpha<=1,"finite effect alpha")
        total=total+layer.alpha
        parts[#parts+1]=string.format("%d:%.3f:%.3f:%.3f:%.3f:%.3f:%.3f",i,layer.alpha,layer.point[4],layer.point[5],layer.rotation,layer.width,layer.height)
    end end
    return table.concat(parts,"|"),total
end
O.SetTab("effects");local distinct={}
for _,style in ipairs(R.effectStyles) do
    local card=R.EffectsUI.cards[style];card.scripts.OnClick()
    eq(R.settings.glowStyle,style,"style saved: "..style)
    eq(R.EffectsUI.preview.previewStyle,style,"animated preview follows: "..style)
    G.frame.reveal=1;R.settings.glowIntensity=3;G.Draw(G.frame,style,"Herb Gathering",.9)
    local first,bright=snapshot(G.frame);yes(not distinct[first],"distinct style: "..style);distinct[first]=true
    G.Draw(G.frame,style,"Herb Gathering",1.4);local moved=snapshot(G.frame)
    yes(first~=moved,"style animates: "..style)
    R.settings.glowIntensity=.5;G.Draw(G.frame,style,"Herb Gathering",.9)
    local _,dim=snapshot(G.frame);yes(bright>dim,"intensity changes output: "..style)
end
R.settings.glowIntensity=1.8
cursor="Interface\\Cursor\\Mine";G.Refresh();eq(G.frame:IsShown(),false,"ore rejected")
cursor="Interface\\Cursor\\Open";G.Refresh();eq(G.frame:IsShown(),false,"chest rejected")
cursor="Interface\\Cursor\\UnableGatherHerbs";G.Refresh();yes(G.frame:IsShown(),"non-herbalist unable cursor accepted")
object=false;G.Refresh();eq(G.frame:IsShown(),false,"NPC rejected");object=true
plate.forbidden=true;G.Refresh();eq(G.frame:IsShown(),false,"forbidden plate rejected");plate.forbidden=false
plate:Hide();G.Refresh();eq(G.frame:IsShown(),false,"hidden plate rejected");plate:Show()
guid=H.secret;G.Refresh();eq(G.frame:IsShown(),false,"restricted GUID rejected");guid="GameObject-herb"
eligible("Orc");G.Refresh();eq(G.frame:IsShown(),false,"race gate applies to world effect");eligible("Tauren")
H.combat(true);G.Refresh();eq(G.frame:IsShown(),false,"combat pauses effect");H.combat(false)
-- Explicit setup saves this edition's own backups and restores transactionally.
local vars={SoftTargetInteract="0",SoftTargetInteractOnlyInRange="1",SoftTargetInteractRange="10",
 SoftTargetNameplateInteract="0",SoftTargetIconGameObject="0",nameplateGameObjectMaxDistance="30"}
local writes,fail=0,nil
C_CVar={GetCVar=function(k) return vars[k] end,SetCVar=function(k,v)
    writes=writes+1;if k==fail then error("fixture write failure") end;vars[k]=v
end}
G.Refresh();eq(writes,0,"polling never changes game preferences")
fail="SoftTargetNameplateInteract";eq(G.Repair(),false,"setup failure reported")
eq(vars.SoftTargetInteract,"0","failed setup rolls back interaction")
eq(RecolteTaurensDB.liveCVars,nil,"failed transaction does not commit backup")
fail=nil;yes(G.Repair(),"explicit Prepare configures native anchor")
eq(vars.SoftTargetInteract,"3","interaction prepared");eq(vars.SoftTargetNameplateInteract,"1","nameplate prepared")
eq(RecolteDB.liveCVars,nil,"standard addon backups untouched")
yes(G.Repair(),"repeat prepare is idempotent");eq(RecolteTaurensDB.liveCVars.SoftTargetInteract,"0","original backup preserved")
vars.SoftTargetInteractRange="25" -- A later player change must survive restore.
yes(G.Restore(),"restore succeeds");eq(vars.SoftTargetInteract,"0","interaction restored")
eq(vars.SoftTargetInteractRange,"25","later player setting preserved")
eq(vars.SoftTargetNameplateInteract,"0","nameplate restored")
H.combat(true);local before=writes;eq(G.Repair(),false,"combat setup blocked");eq(writes,before,"combat cannot write CVars");H.combat(false)
O.closeButton.scripts.OnClick();yes(not O.frame:IsShown(),"close works from effects tab")
