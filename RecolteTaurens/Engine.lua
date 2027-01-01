local _,R=...
local E={states={},lastAlert=-math.huge}
R.Engine=E
function E.LeaveAll() for _,s in pairs(E.states) do s.inside=false end end
function E.Skip(key,now)
    if type(key)~="string" then return end
    E.states[key]=E.states[key] or {}
    local s=E.states[key]; s.last,s.seen,s.announced=now,now,true
end
function E.Arrive(key,now) E.Skip(key,now); E.states[key].arrived=true end
function E.Before(a,b)
    if not b then return true end
    if a.distance~=b.distance then return a.distance<b.distance end
    return a.key<b.key
end
function E.Evaluate(nodes,now,canShow,manual)
    local chosen,seen=nil,{}
    for _,node in ipairs(nodes) do
        if node.kind=="Herb Gathering" and type(node.key)=="string" and R.Number(node.distance) and node.distance>=0 then
            seen[node.key]=true
            local s=E.states[node.key] or {}; E.states[node.key]=s; s.seen=now
            if s.arrived and node.distance>(R.settings.arrivalRadius+8) then s.arrived,s.announced=false,false end
            if node.distance<=R.settings.arrivalRadius then E.Arrive(node.key,now) end
            if node.distance<=R.settings.radius then s.inside=true
            elseif node.distance>R.settings.radius+12 then s.inside,s.announced=false,false end
            if node.distance<=R.settings.radius and not s.announced and not s.arrived and now-(s.last or -math.huge)>=R.settings.cooldown
                and E.Before(node,chosen) then chosen=node end
        end
    end
    for key,s in pairs(E.states) do
        if not seen[key] then s.inside,s.announced=false,false end
        if now-(s.seen or now)>1800 then E.states[key]=nil end
    end
    if not canShow or not chosen or not manual and now-E.lastAlert<R.alertSpacing then return nil end
    E.Skip(chosen.key,now); E.lastAlert=now
    return chosen
end
