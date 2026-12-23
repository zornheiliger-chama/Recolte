local _, R = ...
local S = { seen = {}, sources = {} }
R.Session = S
function S.Clock() return R.Call(time) or math.floor(R.Now()) end
function S.Character() local id=R.Call(UnitGUID,"player"); return type(id)=="string" and id or nil end
function S.Initialize()
    if type(RecolteDB)~="table" then return end
    local guid=S.Character()
    if not guid then return end
    RecolteDB.sessions=type(RecolteDB.sessions)=="table" and RecolteDB.sessions or {}
    local db=RecolteDB.sessions[guid]
    if type(db)~="table" or type(db.items)~="table" then db=nil end
    if not db then db={items={},started=S.Clock(),elapsed=0,paused=false}; RecolteDB.sessions[guid]=db end
    S.db=db
    db.paused=db.paused==true
    db.elapsed=R.Number(db.elapsed) and math.max(0,db.elapsed) or 0
    db.started=R.Number(db.started) and db.started or S.Clock()
    db.activeAt=S.Clock()
    for id,row in pairs(db.items) do
        if not R.Number(id) or type(row)~="table" or not R.Number(row.quantity) or row.quantity<=0
            or (row.kind~="Mining" and row.kind~="Herb Gathering") then db.items[id]=nil end
    end
end
function S.Seconds()
    local d=S.db
    return d and d.elapsed+(not d.paused and math.max(0,S.Clock()-(d.activeAt or S.Clock())) or 0) or 0
end
function S.Pause()
    if not S.db then return end
    S.db.elapsed=S.Seconds(); S.db.paused=not S.db.paused; S.db.activeAt=S.Clock()
    S.window,S.cast=nil,nil
end
function S.Reset()
    if not S.db then S.Initialize() end
    if not S.db then return end
    S.db.items,S.db.elapsed,S.db.started,S.db.activeAt,S.db.paused={},0,S.Clock(),S.Clock(),false
    S.window,S.cast,S.seen,S.sources=nil,nil,{},{}
end
function S.Kind(spellID)
    if not R.Number(spellID) then return end
    local name=R.Call(C_Spell and C_Spell.GetSpellName or GetSpellInfo,spellID)
    for _,p in ipairs({{2575,"Mining"},{2366,"Herb Gathering"}}) do
        if spellID==p[1] or name and name==R.Call(C_Spell and C_Spell.GetSpellName or GetSpellInfo,p[1]) then return p[2] end
    end
end
function S.Spell(unit,castID,spellID)
    if not R.Plain(unit) or unit~="player" then return end
    local kind=S.Kind(spellID)
    S.cast=kind and {kind=kind,at=R.Now()} or nil
end
function S.Source(slot)
    if type(GetLootSourceInfo)~="function" then return end
    local data={pcall(GetLootSourceInfo,slot)}
    if not data[1] or #data<3 then return end
    local kind,guids=nil,{}
    for i=2,#data,2 do
        local guid,qty=data[i],data[i+1]
        if not R.Plain(guid) or type(guid)~="string" or not guid:match("^GameObject%-") or not R.Number(qty) or qty<1 then return end
        local k=S.sources[guid] or (S.cast and R.Now()-S.cast.at<=10 and S.cast.kind)
        if not k or kind and k~=kind then return end
        kind=k; guids[#guids+1]=guid
    end
    for _,guid in ipairs(guids) do S.sources[guid]=kind end
    return kind
end
function S.Open()
    if not S.db or S.db.paused then S.window=nil; return end
    -- LOOT_READY may precede complete item links. Later events can add missing
    -- rows without replenishing quantities already consumed by chat receipts.
    local prior=S.window and not S.window.closed and S.window
    local count=R.Call(GetNumLootItems)
    if not R.Number(count) or count<1 or count>100 then return end
    local items={}
    for slot=1,count do
        local link=R.Call(GetLootSlotLink,slot)
        local id=type(link)=="string" and tonumber(link:match("item:(%d+)"))
        local _,_,qty=R.Call(GetLootSlotInfo,slot)
        if id and R.Number(qty) and qty>0 then
            local kind=S.Source(slot)
            if kind then
                items[id]=items[id] or {left=0,kind=kind,link=link}
                items[id].left=items[id].left+qty
            end
        end
    end
    if prior then
        for id,row in pairs(items) do if not prior.items[id] then prior.items[id]=row end end
    else S.window={items=items,at=R.Now()} end
    if next(items) then S.cast=nil end
end
local function literal(s) return (s:gsub("([%^%$%(%)%%%.%[%]%*%+%-%?])","%%%1")) end
-- Build exact self-loot patterns, preserving positional French/English tokens.
function S.Pattern(format)
    if type(format)~="string" then return end
    local result,fields,index,position={}, {},1,1
    while index<=#format do
        local a,b,n,t=format:find("%%([12])%$([sd])",index)
        local c,d,u=format:find("%%([sd])",index)
        if c and (not a or c<a) then a,b,n,t=c,d,position,u; position=position+1 end
        if not a then result[#result+1]=literal(format:sub(index)); break end
        result[#result+1]=literal(format:sub(index,a-1))
        result[#result+1]=t=="d" and "(%d+)" or "(.+)"; fields[#fields+1]=tonumber(n); index=b+1
    end
    return "^"..table.concat(result).."$",fields
end
function S.Loot(message,lineID)
    local w=S.window
    if not S.db or S.db.paused or not w or w.closed and R.Now()-w.closed>2 or not R.Plain(message) or type(message)~="string" then return end
    local deduplicate=R.Number(lineID) and lineID>0
    if deduplicate and S.seen[lineID] then return end
    local link,qty
    for _,format in ipairs({LOOT_ITEM_SELF_MULTIPLE or false,LOOT_ITEM_SELF or false}) do
        local pattern,fields=S.Pattern(format)
        if pattern then
            local captures={message:match(pattern)}
            if #captures>0 then
                qty=1
                for i,key in ipairs(fields) do if key==1 then link=captures[i] elseif key==2 then qty=tonumber(captures[i]) end end
                break
            end
        end
    end
    local id=type(link)=="string" and tonumber(link:match("item:(%d+)"))
    local row=id and w.items[id]
    if not row or not R.Number(qty) or qty<1 or qty>row.left then return end
    row.left=row.left-qty
    if deduplicate then S.seen[lineID]=true end
    local stored=S.db.items[id] or {quantity=0,kind=row.kind,link=row.link}
    S.db.items[id]=stored; stored.quantity=stored.quantity+qty
    if R.SessionUI then R.SessionUI.dirty=true end
end
local f=CreateFrame("Frame")
S.frame=f
for _,event in ipairs({"PLAYER_LOGIN","PLAYER_ENTERING_WORLD","PLAYER_LOGOUT","UNIT_SPELLCAST_SUCCEEDED","LOOT_READY","LOOT_OPENED","LOOT_CLOSED","CHAT_MSG_LOOT"}) do
    pcall(f.RegisterEvent,f,event)
end
f:SetScript("OnEvent",function(_,event,...)
    if event=="PLAYER_LOGIN" then S.Initialize()
    elseif event=="PLAYER_ENTERING_WORLD" then
        local initial,reload=...
        if R.Plain(initial) and R.Plain(reload) and initial==true and reload~=true then S.Reset() end
    elseif event=="PLAYER_LOGOUT" then
        if S.db then S.db.elapsed=S.Seconds(); S.db.activeAt=S.Clock() end
    elseif event=="UNIT_SPELLCAST_SUCCEEDED" then S.Spell(...)
    elseif event=="LOOT_READY" or event=="LOOT_OPENED" then S.Open()
    elseif event=="LOOT_CLOSED" then if S.window then S.window.closed=R.Now() end
    elseif event=="CHAT_MSG_LOOT" then local msg=...; S.Loot(msg,select(11,...)) end
end)
