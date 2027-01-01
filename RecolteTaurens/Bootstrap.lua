local addonName,R=...
local frame=CreateFrame("Frame")
R.eventFrame=frame
function R.Scan(manual)
    if not R.settings then return end
    local s=R.settings
    local function pause(key) R.Alert.Hide(true);R.SetStatus(key) end
    if not s.enabled then pause("PAUSED");return end
    if R.RestRemaining()>0 then pause("PAUSED_RACIAL");if R.Options then R.Options.UpdateStatus() end;return end
    if RecolteTaurensDB.racialReadyAt~=nil then
        RecolteTaurensDB.racialReadyAt=nil;R.Engine.states={};R.Engine.lastAlert=-math.huge
    end
    local allowed,reason=R.Eligibility.Check()
    if not allowed then R.Alert.Dismiss();R.SetStatus(reason);return end
    if s.pauseCombat and R.Call(InCombatLockdown) then pause("PAUSED_COMBAT");return end
    if s.pauseInstance and R.Call(IsInInstance) then pause("PAUSED_INSTANCE");return end
    if s.pauseFlight and (R.Call(UnitOnTaxi,"player")==true or R.Call(IsFlying)==true) then pause("PAUSED_FLIGHT");return end
    if R.Call(UnitIsDeadOrGhost,"player") then pause("PAUSED_DEAD");return end
    if R.Alert.unlocked then return end
    local ok,nodes,status,count=pcall(R.Source.Snapshot)
    if not ok then
        R.lastError=type(nodes)=="string" and nodes or "GatherMate2 error"
        pause("ERROR");return
    end
    R.lastError=nil
    R.Alert.RefreshPresence(nodes)
    if not nodes then pause(status);return end
    local nearby=0
    for _,node in ipairs(nodes) do if node.distance<=s.radius then nearby=nearby+1 end end
    R.SetStatus(status,count,nearby)
    local chosen=R.Engine.Evaluate(nodes,R.Now(),R.Alert.CanShowKnown(),manual==true)
    if chosen then R.Alert.ShowNode(chosen) end
end
function R.Initialize()
    if R.initialized then return end
    RecolteTaurensDB=type(RecolteTaurensDB)=="table" and RecolteTaurensDB or {}
    R.settings=R.Validate(RecolteTaurensDB.settings);RecolteTaurensDB.settings=R.settings
    R.initialized=true;R.Theme.Initialize();R.Minimap.Create();R.scanElapsed=1
    R.Print(R.L.READY)
end
for _,event in ipairs({"ADDON_LOADED","PLAYER_LOGIN","PLAYER_ENTERING_WORLD","ZONE_CHANGED_NEW_AREA",
    "DISPLAY_SIZE_CHANGED","UI_SCALE_CHANGED","SKILL_LINES_CHANGED","PLAYER_CONTROL_LOST","PLAYER_CONTROL_GAINED"}) do
    frame:RegisterEvent(event)
end
frame:SetScript("OnEvent",function(_,event,name)
    if event=="ADDON_LOADED" then if name==addonName then R.Initialize() end;return end
    if event=="PLAYER_LOGIN" then R.Initialize() end
    if not R.initialized then return end
    if event=="DISPLAY_SIZE_CHANGED" or event=="UI_SCALE_CHANGED" then R.Alert.Place();R.Minimap.Place()
    else R.Eligibility.Invalidate();R.Alert.Hide(true);R.Effects.Hide();R.scanElapsed=1 end
end)
frame:SetScript("OnUpdate",function(_,elapsed)
    if not R.initialized then return end
    R.effectElapsed=(R.effectElapsed or 0)+elapsed
    if R.effectElapsed>=.05 then R.effectElapsed=0;R.Effects.Refresh() end
    R.scanElapsed=(R.scanElapsed or 0)+elapsed
    if R.scanElapsed>=R.settings.scanInterval then R.scanElapsed=0;R.Scan() end
end)
SLASH_RECOLTETAURENS1,SLASH_RECOLTETAURENS2="/recoltetaurens","/rct"
SlashCmdList.RECOLTETAURENS=function(text)
    R.Initialize()
    local command=(text or ""):lower():match("^%s*(%S+)") or ""
    if command=="effects" or command=="effets" then R.Options.Create();R.Options.frame:Show();R.Options.SetTab("effects")
    elseif command=="test" then R.Alert.Test()
    elseif command=="move" then R.Alert.ToggleMove()
    elseif command=="on" or command=="off" then R.SetEnabled(command=="on")
    elseif command=="diag" then
        R.Scan();R.Print(R.StatusText());if R.lastError then R.Print(R.lastError) end
    else R.Options.Toggle() end
end
function RecolteTaurens_OnAddonCompartmentClick() R.Options.Toggle() end
