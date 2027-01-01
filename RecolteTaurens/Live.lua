local _,R=...
local V={setupValues={SoftTargetInteract="3",SoftTargetInteractOnlyInRange="0",SoftTargetInteractRange="15"}}
R.Live=V
-- Only an actual native herb target may receive an effect. Map points are never projected into the world.
function V.CursorHerb()
    if type(SetUnitCursorTexture)~="function" then return false end
    V.probe=V.probe or CreateFrame("Frame"):CreateTexture(nil,"ARTWORK")
    if not R.Call(SetUnitCursorTexture,V.probe,"softinteract",nil,false) then return false end
    local texture=R.Call(V.probe.GetTexture,V.probe)
    for _,prefix in ipairs({"","Unable"}) do
        local path="Interface\\Cursor\\"..prefix.."GatherHerbs"
        if texture==path or texture==path..".blp" then return true end
        local id=R.Call(GetFileIDFromPath,path)
        if R.Number(id) and texture==id then return true end
    end
    return false
end
function V.Read()
    if not R.settings.liveEnabled or R.Call(UnitIsGameObject,"softinteract")~=true then return end
    local gm=R.Source.GetGatherMate()
    local name=R.Call(UnitName,"softinteract")
    local names={}
    if type(name)=="string" and name~="" then names[#names+1]=name end
    local tooltip=C_TooltipInfo and R.Call(C_TooltipInfo.GetUnit,"softinteract")
    if type(tooltip)=="table" and R.Plain(tooltip.lines) and type(tooltip.lines)=="table" then
        for i=1,math.min(12,#tooltip.lines) do
            local line=tooltip.lines[i]
            if R.Plain(line) and type(line)=="table" and R.Plain(line.leftText) and type(line.leftText)=="string" then names[#names+1]=line.leftText end
        end
    end
    local id,found
    for _,text in ipairs(names) do
        local candidate=gm and R.Call(gm.GetIDForNode,gm,"Herb Gathering",text)
        if R.Number(candidate) then id,found=candidate,text;break end
    end
    if not id and not V.CursorHerb() then return end
    local guid=R.Call(UnitGUID,"softinteract")
    if type(guid)~="string" or guid=="" then return end
    return {key="live:"..guid,guid=guid,unit="softinteract",live=true,kind="Herb Gathering",
        nodeID=id,name=R.Source.Name(gm,"Herb Gathering",id,found or name)}
end
