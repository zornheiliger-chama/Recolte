return function(R, eq, yes, near, setClock, secret)
    local A, E = R.Alert, R.Engine
    local oldTaxi, oldFlying, oldSnapshot, oldPending = UnitOnTaxi, IsFlying, R.Source.Snapshot, R.Live.Pending
    local taxi, flying, reads = false, false, 0
    UnitOnTaxi = function(unit) eq(unit,"player","taxi check uses player unit"); return taxi end
    IsFlying = function() return flying end
    local node = {key="flight:node",name="Resource",distance=30}
    R.Source.Snapshot = function() reads=reads+1; return {node},"ACTIVE",1 end
    R.Live.Pending = function() R.Live.lastRead=nil; return nil end
    R.settings = R.Validate({sound=false,trackingOnly=false,linkTracking=false})
    eq(R.settings.pauseFlight, true, "flight pause enabled by default on new and old settings")
    E.states, E.lastAlert = {}, -math.huge
    A.Dismiss(); setClock(6000); R.Scan()
    yes(A.frame:IsShown(), "ground resource alert initially shown")
    local before = reads
    taxi = true; R.eventFrame.scripts.OnEvent(R.eventFrame,"PLAYER_CONTROL_LOST")
    eq(R.status.key,"PAUSED_FLIGHT","taxi departure pauses immediately")
    eq(A.frame:IsShown(),false,"flight hides the current banner and its compass")
    eq(R.settings.enabled,true,"flight preserves the user's enabled preference")
    eq(reads,before,"flight does not scan known or live resources")
    R.Scan(true); eq(reads,before,"manual next cannot bypass flight pause")
    taxi = false; node.key="flight:destination"
    setClock(6001); R.eventFrame.scripts.OnEvent(R.eventFrame,"PLAYER_CONTROL_GAINED")
    eq(R.status.key,"ACTIVE","landing resumes monitoring automatically")
    eq(A.currentNode.key,node.key,"resources at destination can be announced")
    flying=true; R.Scan(); eq(R.status.key,"PAUSED_FLIGHT","other readable flying state is paused")
    R.Options.Refresh()
    local button=R.Options.checks.pauseFlight
    eq(button:GetChecked(),false,"flight checkbox unchecked means alerts are suspended")
    button:SetChecked(true); button.scripts.OnClick(button); R.Scan()
    eq(R.settings.pauseFlight,false,"flight checkbox explicitly allows alerts")
    eq(R.status.key,"ACTIVE","flight monitoring can be explicitly allowed")
    button:SetChecked(false); button.scripts.OnClick(button)
    flying,taxi=false,secret; R.Scan()
    eq(R.status.key,"ACTIVE","restricted taxi state is not used as a boolean")
    UnitOnTaxi,IsFlying=nil,nil; R.Scan()
    eq(R.status.key,"ACTIVE","missing flight APIs do not throw or permanently pause")
    R.settings.enabled=false; R.Scan(); eq(R.status.key,"PAUSED","manual pause remains in effect after landing")
    UnitOnTaxi,IsFlying,R.Source.Snapshot,R.Live.Pending=oldTaxi,oldFlying,oldSnapshot,oldPending
    A.Dismiss()
end
