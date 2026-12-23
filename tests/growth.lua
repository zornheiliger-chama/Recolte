return function(R, eq, yes, near, setClock, secret)
    local G, P, A, E = R.Growth, R.Priority, R.Alert, R.Engine
    local oldProfessions, oldInfo = GetProfessions, GetProfessionInfo
    local skills, reads = {
        [2]={rank=200,cap=300,line=182,bonus=0},
        [7]={rank=200,cap=300,line=186,bonus=0},
    }, 0
    GetProfessions = function() reads=reads+1; return 2,7 end
    GetProfessionInfo = function(index)
        local s=skills[index]
        return index==2 and "Localized herb profession" or "Localized mining profession", 1, s.rank, s.cap, 3, 0, s.line, s.bonus
    end
    local copper={kind="Mining",nodeID=201,key="growth:copper",distance=15,name="Copper"}
    local earthroot={kind="Herb Gathering",nodeID=403,key="growth:earthroot",distance=30,name="Earthroot"}
    setClock(7000); G.Invalidate()
    for _,pair in ipairs({{1,"ORANGE"},{24,"ORANGE"},{25,"YELLOW"},{49,"YELLOW"},{50,"GREEN"},{99,"GREEN"},{100,"GRAY"}}) do
        skills[7].rank=pair[1]; G.Invalidate()
        eq(G.Assess(copper).status,pair[2],"Copper boundary "..pair[1])
    end
    for _,pair in ipairs({{14,"BLOCKED"},{15,"ORANGE"},{39,"ORANGE"},{40,"YELLOW"},{64,"YELLOW"},{65,"GREEN"},{114,"GREEN"},{115,"GRAY"}}) do
        skills[2].rank=pair[1]; G.Invalidate()
        eq(G.Assess(earthroot).status,pair[2],"Earthroot boundary "..pair[1])
    end
    local silver={kind="Mining",nodeID=204,key="growth:silver",distance=20,name="Silver"}
    skills[7]={rank=70,cap=150,line=186,bonus=5}; G.Invalidate()
    local result=G.Assess(silver)
    eq(result.status,"ORANGE","gathering bonus can unlock a node")
    eq(result.rank,70,"progression uses base rank, not added equipment bonus")
    eq(result.bonus,5,"bonus is exposed in the tooltip data")
    skills[7].rank,skills[7].bonus=69,5; G.Invalidate()
    eq(G.Assess(silver).status,"BLOCKED","insufficient effective skill remains blocked")
    skills[7].rank,skills[7].cap,skills[7].bonus=75,75,0; G.Invalidate()
    eq(G.Assess(silver).status,"CAPPED","trained cap prevents a false gain promise")
    eq(G.Rank(silver),0,"capped profession is ranked with no-gain resources")
    eq(G.Title(G.Assess(silver)),R.L.GAIN_CAPPED,"cap has explicit banner wording")
    eq(G.Assess({kind="Mining",nodeID=99999}).status,"UNKNOWN","uncatalogued threshold is not invented")

    GetProfessions=function() return nil,7 end
    skills[7]={rank=40,cap=150,line=186,bonus=0}; G.Invalidate()
    eq(G.Assess(copper).status,"YELLOW","a sparse second profession slot is preserved")
    eq(G.Assess(earthroot).status,"UNLEARNED","other unlearned profession is explicit")
    GetProfessions=function() reads=reads+1; return 2,7 end
    skills[2]={rank=200,cap=300,line=182,bonus=0}
    skills[7]={rank=200,cap=300,line=186,bonus=0}
    G.Invalidate(); local before=reads
    for _=1,20 do G.Assess(copper) end
    eq(reads,before+1,"profession reads are cached across repeated node evaluations")
    for _=1,100 do R.eventFrame.scripts.OnEvent(R.eventFrame,"SKILL_LINES_CHANGED") end
    eq(reads,before+1,"skill event burst does not synchronously rescan professions")
    G.Assess(copper); eq(reads,before+2,"one later read handles the event burst")
    eq(R.scanElapsed,1,"skill change schedules a candidate refresh")
    GetProfessions=nil; G.Invalidate()
    eq(G.Assess(copper).status,"UNKNOWN","missing profession API has a neutral unknown state")
    GetProfessions=function() error("unavailable") end; G.Invalidate()
    eq(G.Assess(copper).status,"UNKNOWN","API error does not become an unlearned profession")
    GetProfessions=function() return secret,7 end; G.Invalidate()
    eq(G.Assess(copper).status,"UNKNOWN","restricted profession index is ignored")
    GetProfessions=function() return 2,7 end
    skills[7].rank=secret; G.Invalidate()
    eq(G.Assess(copper).status,"UNKNOWN","restricted skill rank is ignored")
    skills[7].rank,skills[7].bonus=200,secret; G.Invalidate()
    eq(G.Assess(copper).status,"UNKNOWN","restricted skill bonus is ignored")
    skills[7].bonus=0; G.Invalidate()

    -- Mixed professions: progression always precedes rarity and distance.
    R.settings=R.Validate({sound=false,trackingOnly=false,linkTracking=false,radius=120,duration=60})
    local orange={kind="Herb Gathering",nodeID=416,key="growth:orange",name="Orange herb",distance=110,quality=1}
    local yellow={kind="Mining",nodeID=205,key="growth:yellow",name="Yellow ore",distance=18,quality=2}
    local green={kind="Mining",nodeID=203,key="growth:green",name="Green ore",distance=16,quality=1}
    local gray={kind="Mining",nodeID=201,key="growth:gray",name="Gray ore",distance=14,quality=1}
    local red={kind="Mining",nodeID=208,key="growth:red",name="Blocked ore",distance=12,quality=2}
    local nodes={gray,green,yellow,orange,red}
    E.states,E.lastAlert={},-math.huge
    eq(E.Evaluate(nodes,7001,true),orange,"orange common herb precedes closer uncommon yellow ore")
    eq(E.Evaluate(nodes,7002,true),yellow,"yellow follows orange")
    eq(E.Evaluate(nodes,7003,true),green,"green follows yellow")
    eq(E.Evaluate(nodes,7004,true),gray,"gray follows all positive skill gains")
    eq(E.Evaluate(nodes,7005,true),red,"unharvestable resources cannot outrank gray")
    orange.distance=121; E.states,E.lastAlert={},-math.huge
    eq(E.Evaluate(nodes,7006,true),yellow,"skill gain cannot bypass configured radius")
    orange.distance=8; E.states,E.lastAlert={},-math.huge
    eq(E.Evaluate(nodes,7007,true),yellow,"already reached orange resources stay excluded")
    orange.distance=110
    skills[7].rank=160; G.Invalidate(); E.states,E.lastAlert={},-math.huge
    eq(G.Assess(yellow).status,"ORANGE","second profession can independently have orange ore")
    eq(E.Evaluate({orange,yellow},7008,true),yellow,"equal progression keeps uncommon material priority")
    skills[7].rank=200; G.Invalidate()

    local oldSnapshot,oldRead,oldPending,oldLast,oldSound = R.Source.Snapshot,R.Live.Read,R.Live.Pending,R.Live.lastRead,PlaySound
    local live={kind="Mining",nodeID=203,key="live:growth",name="Live green",live=true,unit="softinteract",quality=1}
    local sounds=0
    PlaySound=function() sounds=sounds+1; return true end
    R.Source.Snapshot=function() return nodes,"ACTIVE",#nodes end
    R.Live.Read=function() return live end
    R.Live.told,R.Live.currentKey={},nil
    E.states,E.lastAlert={},-math.huge
    A.Dismiss(); nodes={orange}; R.settings.sound=true
    setClock(7100); R.Scan()
    eq(A.currentNode.key,orange.key,"known orange precedes confirmed green")
    eq(sounds,1,"candidate comparison produces one sound rather than two")
    eq(A.frame.gainTitle:GetText(),"("..R.L.GAIN_POSSIBLE..")","positive skill chance is shown as possible in parentheses")
    eq(A.frame.gainDetail:GetText(),string.format(R.L.GAIN_PROGRESS,200,300),"rank is displayed before the status dot")
    near(A.frame.gainSwatch.vertexColor[1],1,"orange status dot red channel")
    near(A.frame.gainSwatch.vertexColor[2],.5,"orange status dot green channel")
    near(A.frame.name.textColor[1],1,"common item name remains white, independently of orange progression")
    yes(A.frame.name.point[4]+A.frame.name:GetWidth()<A.frame:GetWidth()-14,"resource name remains within the banner")
    -- Regression: native glyph widths can exceed the old fixed 46-unit field.
    local rankText = A.frame.gainDetail
    local oldMeasure = rawget(rankText,"GetStringWidth")
    rankText.GetStringWidth = function(self) return #self:GetText() * 10 end
    for _,rank in ipairs({239,300}) do
        skills[2].rank=rank; G.Invalidate(); A.UpdateGain()
        eq(rankText:GetText(),rank.."/300","full three-digit rank and cap are retained")
        yes(rankText:GetWidth()>=rankText:GetStringWidth()+4,"rank field fits the full native glyph width with padding")
        yes(A.frame.gainSwatch.point[2]==rankText and A.frame.gainSwatch.point[3]=="RIGHT" and A.frame.gainSwatch.point[4]>=4,"status dot stays clear of the expanded rank")
    end
    rankText.GetStringWidth=oldMeasure
    skills[2].rank=200; G.Invalidate(); A.UpdateGain()
    setClock(7100.4); A.Next()
    eq(A.currentNode.key,live.key,"Next can offer the lower-gain live resource after orange is skipped")
    local another={kind="Herb Gathering",nodeID=415,key="growth:another-orange",name="Another orange",distance=80,quality=1}
    nodes={another}; setClock(7101); R.Scan()
    eq(A.currentNode.key,another.key,"new orange target can interrupt a maintained confirmed green")
    eq(R.Live.told[live.key],nil,"interrupted live target is deferred rather than lost")
    setClock(7101.4); A.Next()
    eq(A.currentNode.key,live.key,"deferred live target can return after the higher-gain route")

    -- Same progression: native confirmation remains preferable to a prediction.
    live={kind="Herb Gathering",nodeID=416,key="live:orange",name="Live orange",live=true,quality=1}
    nodes={another}; E.states,E.lastAlert={},-math.huge
    R.Live.told,R.Live.currentKey={},nil
    A.Dismiss(); setClock(7200); R.Scan()
    eq(A.currentNode.key,live.key,"live confirmation wins at equal progression")
    -- Confirming an already displayed route at the same progression tier must
    -- not immediately requeue its unverified duplicate behind Next.
    live=nil; nodes={another}; E.states,E.lastAlert={},-math.huge
    A.Dismiss(); setClock(7201); R.Scan()
    live={kind="Herb Gathering",nodeID=415,key="live:same-tier",name="Confirmed route",live=true,quality=1}
    R.Live.told,R.Live.currentKey={},nil
    setClock(7201.4); R.Scan()
    eq(A.currentNode.key,live.key,"confirmation can replace the matching progression route")
    eq(E.states[another.key].announced,true,"same-tier confirmation does not requeue its known route")
    R.settings.sound=false

    -- An actual rank change updates the held badge without restarting it.
    live=nil; nodes={copper}; skills[7]={rank=24,cap=150,line=186,bonus=0}
    G.Invalidate(); E.states,E.lastAlert={},-math.huge
    A.Dismiss(); setClock(7300); R.Scan()
    local started=A.started
    eq(A.frame.gainDetail:GetText(),string.format(R.L.GAIN_PROGRESS,24,150),"rank 24 appears beside the orange dot")
    skills[7].rank=25
    R.eventFrame.scripts.OnEvent(R.eventFrame,"SKILL_LINES_CHANGED")
    setClock(7300.1); R.Scan(); A.UpdateDynamic()
    eq(A.frame.gainDetail:GetText(),string.format(R.L.GAIN_PROGRESS,25,150),"skill-up refreshes the separate rank display")
    eq(A.started,started,"skill-up does not restart the banner or replay its sound")
    A.frame.gainFrame.scripts.OnEnter(A.frame.gainFrame)
    eq(GameTooltip:GetOwner(),A.frame.gainFrame,"gain tooltip is anchored to its indicator")
    yes(GameTooltip:GetText():find(R.L.MINING,1,true),"gain tooltip identifies the actual profession")
    A.Hide(true); eq(GameTooltip:IsShown(),false,"hiding the banner also closes the gain tooltip")
    A.gainDemoIndex=0
    for _,status in ipairs({"ORANGE","YELLOW","GREEN","GRAY"}) do
        A.Test(true)
        eq(G.Assess(A.currentNode,true).status,status,"fictional preview cycles progression colours")
    end
    eq(skills[7].rank,25,"preview does not modify real skill data")
    A.Dismiss()
    GetProfessions,GetProfessionInfo=oldProfessions,oldInfo
    R.Source.Snapshot,R.Live.Read,R.Live.Pending,R.Live.lastRead,PlaySound=oldSnapshot,oldRead,oldPending,oldLast,oldSound
    G.Invalidate()
end
