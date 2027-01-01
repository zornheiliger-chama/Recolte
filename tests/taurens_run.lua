local H=dofile("tests/taurens_stubs.lua")
local eq,yes,near=H.eq,H.yes,H.near
local race,first,second,lines="Tauren",nil,nil,{}
function UnitRace() return "Localized race",race end
function GetProfessions() return first,second end
function GetProfessionInfo(index) return "Profession","icon",1,300,0,0,lines[index] end
local forbiddenCalls=0
local function forbidden() forbiddenCalls=forbiddenCalls+1;error("Unrequested game action") end
C_Minimap={GetNumTrackingTypes=forbidden,SetTracking=forbidden}
C_CVar={SetCVar=forbidden};SetCVar=forbidden;CastSpellByID=forbidden
local mainSettings={enabled=false,herbs=false}
RecolteDB={settings=mainSettings}
local mainSlash=function() end;SlashCmdList.RECOLTE=mainSlash
local R={}
local toc=assert(io.open("RecolteTaurens/RecolteTaurens.toc")):read("*a")
for name in toc:gmatch("\n([%w]+)%.lua") do
    assert(loadfile((os.getenv("RECOLTE_TEST_ADDON") or "RecolteTaurens").."/"..name..".lua"))("RecolteTaurens",R)
end
eq(R.version,"0.2.0-taurens-alpha","edition version")
eq(R.Session,nil,"session recorder not loaded");eq(R.Growth,nil,"leveling not loaded")
eq(R.Priority,nil,"item or skill priority not loaded");yes(R.Live,"herb-only native effect reader loaded")
yes(R.Effects,"native-anchor effects loaded")
eq(SlashCmdList.RECOLTE,mainSlash,"original addon command preserved")
eq(SLASH_RECOLTETAURENS1,"/recoltetaurens","separate command")
R.Initialize()
eq(RecolteDB.settings,mainSettings,"original saved variables retained")
eq(RecolteDB.settings.enabled,false,"original edition not enabled")
eq(R.settings,RecolteTaurensDB.settings,"isolated saved settings")
local s=R.Validate({enabled=false,radius=0/0,duration=999,scale=-1,theme="Alliance",ore=true,gainOnly=true})
eq(s.enabled,false,"false setting preserved");eq(s.radius,80,"NaN replaced")
eq(s.duration,60,"duration bounded");eq(s.scale,.6,"scale bounded")
eq(s.theme,nil,"no faction setting");eq(s.ore,nil,"no ore setting");eq(s.gainOnly,nil,"no progression setting")
eq(R.Number(H.secret),false,"restricted number rejected")
local function eligible(newRace,a,b,newLines)
    race,first,second,lines=newRace,a,b,newLines or {}
    R.Eligibility.Invalidate();return R.Eligibility.Check()
end
eq(eligible("Tauren"),true,"Tauren with no professions can track")
eq(eligible("Tauren",nil,2,{[2]=202}),true,"second profession with first slot empty")
local ok,why=eligible("Orc");eq(ok,false,"other race blocked");eq(why,"WRONG_RACE","race status explained")
ok,why=eligible("Tauren",1,2,{[1]=186,[2]=182});eq(ok,false,"Herbalism in second slot blocked");eq(why,"HERBALIST","profession status")
ok,why=eligible("Tauren",1,nil,{});eq(ok,false,"incomplete profession info is not permission");eq(why,"PROFILE_WAIT","wait for profession")
ok,why=eligible(nil);eq(ok,false,"unknown race waits");eq(why,"PROFILE_WAIT","wait for race")
eligible("Tauren")

-- Real GatherMate iterator contract: hidden profession filters must be bypassed.
local db={["Herb Gathering"]={},Mining={}}
local filter={["Herb Gathering"]={},Mining={}}
local function encode(x,y) return math.floor(x*10000+.5)*1000000+math.floor(y*10000+.5)*100 end
local zone,x,y=1426,.5,.5
local nearCoord,farCoord=encode(.54,.5),encode(.57,.5)
db["Herb Gathering"][zone]={[nearCoord]=401,[farCoord]=431}
db.Mining[zone]={[encode(.51,.5)]=201}
local gm={
 HBD={
  GetPlayerWorldPosition=function() return x,y,0 end,GetPlayerZone=function() return zone end,
  GetZoneCoordinatesFromWorldInstance=function(_,wx,wy) return wx,wy end,
  GetZoneSize=function() return 1000,1000 end,
 },
 phasing={},nodeTextures={["Herb Gathering"]={[401]="herb-icon"}},gmdbs=db,
}
function gm:DecodeLoc(id) return math.floor(id/1000000)/10000,math.floor(id%1000000/100)/10000 end
function gm:GetNameForNode(_,id) return id==431 and "Black Lotus" or "Peacebloom" end
function gm:GetNodesForZone(z,kind,ignore)
    eq(kind,"Herb Gathering","only herbs queried");eq(ignore,true,"GM profession/display filters bypassed")
    local rows={};for coord,id in pairs(db[kind][z] or {}) do if ignore or filter[kind][id] then rows[coord]=id end end
    return pairs(rows)
end
function gm:FindNearbyNode(z,px,py,kind,radius,ignore)
    local rows={};for coord,id in self:GetNodesForZone(z,kind,ignore) do
        local nx,ny=self:DecodeLoc(coord)
        if ((nx-px)*1000)^2+((ny-py)*1000)^2<=radius^2 then rows[coord]=id end
    end;return pairs(rows)
end
local installed=false
if arg[1] then
    local f=assert(io.open(arg[1].."/GatherMate2.lua"));local source=f:read("*a"):gsub("\r\n","\n");f:close()
    local start=assert(source:find("-- Do-end block for iterator",1,true))
    local finish=assert(source:find("function GatherMate:GetIDForNode",start,true))
    assert(loadstring("local GatherMate, gmdbs, filter, floor = ...\n"..source:sub(start,finish-1)))(gm,db,filter,math.floor)
    installed=true
end
LibStub=function() return {GetAddon=function() return gm end} end
local rows,status,count=R.Source.Snapshot()
eq(status,"ACTIVE","non-herbalist source active with no native tracking")
eq(count,2,"ore records excluded from counts");eq(#rows,2,"all recorded herbs available despite hidden GM filters")
local nearNode,farNode
for _,node in ipairs(rows) do if node.nodeID==401 then nearNode=node else farNode=node end end
yes(nearNode,"nearest herb present");eq(nearNode.icon,"herb-icon","catalogue icon")
near(nearNode.distance,36.576,"distance in metres")
eq(nearNode.name,"Peacebloom","canonical name");eq(nearNode.live,nil,"record is never marked confirmed")
db["Herb Gathering"][zone][encode(.53,.5)]=403
rows,status,count=R.Source.Snapshot();eq(count,3,"database import immediately visible")
db["Herb Gathering"][zone][encode(.53,.5)]=nil
local oldZone=zone;zone=999;rows,status=R.Source.Snapshot();eq(status,"EMPTY","empty DB explained");zone=oldZone
local oldLib=LibStub;LibStub=nil;rows,status=R.Source.Snapshot();eq(status,"MISSING","missing dependency explained");LibStub=oldLib

local function reset() R.Engine.states={};R.Engine.lastAlert=-math.huge end
reset()
eq(R.Engine.Evaluate({farNode,nearNode},0,true),nearNode,"nearest first even when Black Lotus is farther")
eq(R.Engine.Evaluate({nearNode,farNode},.1,true),nil,"sound burst prevented")
eq(R.Engine.Evaluate({nearNode,farNode},.2,true,true),farNode,"Next bypasses only alert spacing")
eq(R.Engine.Evaluate({nearNode,farNode},500,true),nil,"standing still does not repeat after cooldown")
R.Engine.Evaluate({},501,true)
eq(R.Engine.Evaluate({nearNode},502,true),nearNode,"return after cooldown can alert")
reset();eq(R.Engine.Evaluate({nearNode},0,false),nil,"active banner defers new target")
eq(R.Engine.Evaluate({nearNode},1,true),nearNode,"deferred target not consumed")
reset()
local arrived={key="arrived",distance=3,kind="Herb Gathering"}
eq(R.Engine.Evaluate({arrived,farNode},0,true),farNode,"arrival releases another resource")
reset()
eq(R.Engine.Evaluate({{key="ore",distance=1,kind="Mining"},nearNode},0,true),nearNode,"ore injection cannot become a target")
eq(R.Engine.Evaluate({{key="bad",distance=0/0,kind="Herb Gathering"}},1,true),nil,"invalid distance rejected")
local rx,ry,dist=R.Direction.Relative(40,0,0)
near(rx,1,"east points right");near(ry,0,"east has no vertical offset");near(dist,40,"navigation distance")
eq(R.Direction.Relative(0,0,0),nil,"no fake direction at target")
reset();H.clock(1000)
R.Scan();eq(R.Alert.currentNode.nodeID,401,"scan displays nearest known herb")
yes(R.Alert.frame:IsShown(),"banner shown");eq(R.Alert.frame.presence:GetText(),R.L.UNVERIFIED,"presence is explicitly unverified")
eq(rawget(R.Alert.frame,"gainFrame"),nil,"skill button completely removed")
eq(R.Alert.frame.detail:GetText(),string.format(R.L.DISTANCE,37),"distance on its own row")
local initialSound=H.sounds()
R.Alert.Next();eq(R.Alert.currentNode.nodeID,431,"Next reads fresh data and switches")
eq(H.sounds(),initialSound+1,"one sound per handoff")
R.Alert.Dismiss();yes(not R.Alert.frame:IsShown(),"close banner works")
R.Options.Toggle();yes(R.Options.frame:IsShown(),"settings open")
yes(R.Options.tabs.general and R.Options.tabs.detection and R.Options.tabs.effects,"three settings tabs");eq(R.Options.checks.ore,nil,"no ore switch")
eq(R.Options.checks.gainOnly,nil,"no leveling switch")
R.Options.closeButton.scripts.OnClick();yes(not R.Options.frame:IsShown(),"settings X works")
R.Options.Toggle();R.Alert.ToggleMove();yes(R.Alert.unlocked,"position preview movable")
R.Options.frame:Hide();eq(R.Alert.unlocked,false,"closing settings locks preview")
reset();R.Alert.Dismiss();H.clock(2000);eligible("Orc");R.Scan()
eq(R.status.key,"WRONG_RACE","race gate applied to actual scan")
yes(not R.Alert.frame:IsShown(),"wrong race cannot show actual alert")
eligible("Tauren",1,nil,{[1]=182});R.Scan();eq(R.status.key,"HERBALIST","learned Herbalism stops tracker")
eligible("Tauren");H.flight(true);R.Scan();eq(R.status.key,"PAUSED_FLIGHT","flight pause")
H.flight(false);H.combat(true);R.Scan();eq(R.status.key,"PAUSED_COMBAT","combat pause")
H.combat(false);R.SetEnabled(false);eq(R.status.key,"PAUSED","minimap disable pauses")
eq(forbiddenCalls,0,"no tracking toggle, CVar change or spell cast")
eq(SlashCmdList.RECOLTE,mainSlash,"commands still isolated")
assert(loadfile("tests/taurens_controls.lua"))(R,H,eligible)
print(string.format("PASS: %d checks | locale=%s | installed GatherMate iterator=%s",H.checks(),R.locale,tostring(installed)))
