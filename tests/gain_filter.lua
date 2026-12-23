return function(R, eq, yes, near, setClock)
    local G, E, A, V = R.Growth, R.Engine, R.Alert, R.Live
    local oldProfessions, oldInfo = GetProfessions, GetProfessionInfo
    local oldSnapshot, oldRead, oldLast, oldPending, oldSound = R.Source.Snapshot, V.Read, V.lastRead, V.Pending, PlaySound
    local rank, cap = 99, 150
    GetProfessions = function() return 7 end
    GetProfessionInfo = function() return "Mining", 1, rank, cap, 0, 0, 186, 0 end
    setClock(8000); G.Invalidate()
    local gray = {kind="Mining",nodeID=201,key="filter:copper",distance=20,name="Copper"}
    local green = {kind="Mining",nodeID=204,key="filter:silver",distance=30,name="Silver"}
    local yellow = {kind="Mining",nodeID=202,key="filter:tin",distance=40,name="Tin"}
    local orange = {kind="Mining",nodeID=219,key="filter:incendicite",distance=50,name="Incendicite"}
    local unknown = {kind="Mining",nodeID=99999,key="filter:unknown",distance=15,name="Unknown"}
    -- Test each positive tier, then exercise scans and manual handoff.
    R.settings = R.Validate({sound=true,trackingOnly=false,linkTracking=false,radius=120,duration=60})
    eq(R.settings.gainOnly,false,"existing installs keep no-gain resources by default")
    eq(R.Validate({gainOnly="yes"}).gainOnly,false,"invalid saved gain filter resets safely")
    eq(R.Validate({gainOnly=true}).gainOnly,true,"explicit saved gain filter is retained")
    rank=100; G.Invalidate()
    yes(G.Allowed(gray),"filter off retains gray resources")
    R.settings.gainOnly=true
    eq(G.Allowed(gray),false,"filter on excludes gray resources")
    for _,pair in ipairs({{75,"ORANGE"},{100,"YELLOW"},{125,"GREEN"}}) do
        rank=pair[1]; G.Invalidate()
        eq(G.Assess(green).status,pair[2],"fixture spans positive gain tier")
        yes(G.Allowed(green),"filter retains "..pair[2])
    end
    rank,cap=75,75; G.Invalidate()
    eq(G.Allowed(green),false,"trained cap is hidden despite an otherwise orange node")
    rank,cap=50,150; G.Invalidate()
    eq(G.Allowed(green),false,"inaccessible node is not advertised as progress")
    eq(G.Allowed(unknown),false,"unknown threshold is excluded by progression-only filtering")
    local savedAPI=GetProfessions
    GetProfessions=nil; G.Invalidate()
    eq(G.Allowed(gray),false,"unavailable rank cannot pass a progression-only filter")
    GetProfessions=function() return nil end; G.Invalidate()
    eq(G.Allowed(green),false,"unlearned profession cannot pass progression-only filtering")
    GetProfessions=savedAPI

    local nodes,live,sounds={gray,green},nil,0
    PlaySound=function() sounds=sounds+1; return true end
    R.Source.Snapshot=function() return nodes,"ACTIVE",#nodes end
    V.Read=function() return live end
    V.told,V.currentKey={},nil
    E.states,E.lastAlert={},-math.huge
    A.Dismiss(); rank=99; G.Invalidate(); setClock(8100); R.Scan()
    eq(A.currentNode.key,green.key,"progression-only scan selects eligible resource")
    -- Force the displayed Copper green just before it turns gray.
    A.Dismiss(); E.states,E.lastAlert={},-math.huge; nodes={gray}; setClock(8101); R.Scan()
    eq(A.currentNode.key,gray.key,"last green rank can still be displayed")
    local before=sounds
    rank=100; R.eventFrame.scripts.OnEvent(R.eventFrame,"SKILL_LINES_CHANGED")
    setClock(8101.1); R.Scan()
    eq(A.frame:IsShown(),false,"skill-up to gray closes a held banner before its minimum")
    eq(A.currentNode,nil,"filtered target no longer owns the arrow or eye restore")
    eq(sounds,before,"filtering does not play an alert sound")
    eq(E.states[gray.key].announced,false,"automatic filtering does not dismiss the target")
    eq(R.status.nearby,0,"nearby count excludes filtered predictions")
    eq(A.ShowNode(gray,false),false,"direct real alert cannot bypass filter")
    eq(sounds,before,"direct filtered alert also stays silent")

    local toggle=R.Options.checks.gainOnly
    toggle:SetChecked(false); toggle.scripts.OnClick(toggle)
    eq(R.settings.gainOnly,false,"settings checkbox disables filter")
    setClock(8101.5); R.Scan()
    eq(A.currentNode.key,gray.key,"disabling filter restores gray without its location cooldown")
    toggle:SetChecked(true); toggle.scripts.OnClick(toggle)
    eq(A.frame:IsShown(),false,"enabling filter immediately removes a visible gray target")
    eq(R.settings.gainOnly,true,"settings checkbox enables filter")

    rank,cap=199,300; G.Invalidate()
    green.nodeID, yellow.nodeID, orange.nodeID=203,205,206
    nodes={gray,unknown,green,yellow,orange}; E.states,E.lastAlert={},-math.huge
    setClock(8200); R.Scan()
    eq(A.currentNode.key,orange.key,"filter keeps orange-first selection")
    setClock(8200.1); A.Next(); eq(A.currentNode.key,yellow.key,"Next chooses yellow after orange")
    setClock(8200.2); A.Next(); eq(A.currentNode.key,green.key,"Next chooses green after yellow")
    before=sounds
    setClock(8200.3); A.Next()
    eq(A.frame:IsShown(),false,"Next never falls back to gray or unknown resources")
    eq(sounds,before,"empty filtered handoff is silent")

    live={kind="Mining",nodeID=201,key="live:filtered",live=true,name="Live copper"}
    nodes={}; V.told,V.currentKey={},nil; E.states,E.lastAlert={},-math.huge
    setClock(8300); R.Scan()
    eq(A.frame:IsShown(),false,"native confirmation cannot bypass gray filtering")
    eq(V.told[live.key],nil,"filtered native resource is not consumed or put on cooldown")
    live.nodeID=206; setClock(8300.1); R.Scan()
    eq(A.currentNode.key,live.key,"positive native confirmation passes filter")
    rank,cap=225,225; G.Invalidate(); before=sounds
    setClock(8300.2); R.Scan()
    eq(A.frame:IsShown(),false,"reaching trained cap closes live confirmation")
    eq(V.told[live.key],nil,"filtered current live target is deferred")
    cap=300; R.eventFrame.scripts.OnEvent(R.eventFrame,"SKILL_LINES_CHANGED")
    setClock(8300.3); R.Scan()
    eq(A.currentNode.key,live.key,"training a new cap permits that live resource again")
    yes(sounds>before,"newly eligible native resource receives an alert")
    A.gainDemoIndex=3; A.Test(true)
    eq(G.Assess(A.currentNode,true).status,"GRAY","preview still includes fictional gray example")
    yes(A.frame:IsShown(),"preview remains available when gain filter is enabled")

    A.Dismiss(); R.settings.gainOnly=false
    GetProfessions,GetProfessionInfo=oldProfessions,oldInfo
    R.Source.Snapshot,V.Read,V.lastRead,V.Pending,PlaySound=oldSnapshot,oldRead,oldLast,oldPending,oldSound
    G.Invalidate()
end
