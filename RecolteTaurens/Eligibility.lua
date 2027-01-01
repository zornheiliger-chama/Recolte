local _,R=...
local E={nextRead=0}
R.Eligibility=E
function E.Invalidate() E.nextRead=0 end
function E.Check()
    if R.Now()<E.nextRead then return E.allowed,E.reason end
    E.nextRead=R.Now()+2
    local _,race=R.Call(UnitRace,"player")
    local allowed,reason=false,"PROFILE_WAIT"
    if type(race)=="string" and race~="" then
        if race~="Tauren" then reason="WRONG_RACE"
        elseif type(GetProfessions)=="function" and type(GetProfessionInfo)=="function" then
            local ok,first,second=pcall(GetProfessions)
            if ok and R.Plain(first) and R.Plain(second) then
                allowed,reason=true,nil
                for _,index in pairs({first,second}) do
                    if not R.Number(index) then allowed,reason=false,"PROFILE_WAIT"; break end
                    local read,_,_,_,_,_,_,line=pcall(GetProfessionInfo,index)
                    if not read or not R.Number(line) then allowed,reason=false,"PROFILE_WAIT"; break end
                    if line==182 then allowed,reason=false,"HERBALIST"; break end
                end
            end
        end
    end
    E.allowed,E.reason=allowed,reason
    return allowed,reason
end
