local _,R=...
local E={}
R.Economy=E
function E.Context()
    if type(AtelierDB)~="table" or AtelierDB.schema~=1 then return nil,nil end
    local guid=R.Session.Character()
    local character=guid and type(AtelierDB.characters)=="table" and AtelierDB.characters[guid]
    local region,realm,faction=R.Call(GetCurrentRegion),R.Call(GetRealmName),R.Call(UnitFactionGroup,"player")
    local market
    if region and type(realm)=="string" and type(faction)=="string" then
        local key=tostring(region)..":"..realm..":"..faction
        market=type(AtelierDB.markets)=="table" and AtelierDB.markets[key]
    end
    return type(character)=="table" and character or nil,type(market)=="table" and market or nil
end
function E.Price(id)
    local _,m=E.Context()
    if not m then return end
    local override=type(m.overrides)=="table" and m.overrides[id]
    local o=type(override)=="table" and override.sell
    if type(o)=="table" and R.Number(o.unit) and o.unit>=0 then return o.unit,R.L.SESSION_MANUAL,o.at end
    local item=type(m.items)=="table" and m.items[id]
    local lowest
    if type(item)=="table" and type(item.levels)=="table" then
        for _,tier in ipairs(item.levels) do
            if type(tier)=="table" and R.Number(tier.unit) and tier.unit>0 and R.Number(tier.qty) and tier.qty>0 then
                lowest=lowest and math.min(lowest,tier.unit) or tier.unit
            end
        end
    end
    if lowest then return lowest,R.L.SESSION_AH,item.at,item.partial end
end
function E.Item(id)
    local fn=C_Item and C_Item.GetItemInfo or GetItemInfo
    if type(fn)=="function" then
        local ok,name,_,_,_,_,_,_,_,_,icon=pcall(fn,id)
        if ok and R.Plain(name) and type(name)=="string" then return name,R.Plain(icon) and icon or nil end
    end
    if C_Item and type(C_Item.RequestLoadItemDataByID)=="function" then
        E.requested=E.requested or {}
        if not E.requested[id] then E.requested[id]=true; pcall(C_Item.RequestLoadItemDataByID,id) end
    end
    return string.format(R.L.SESSION_ITEM,id)
end
function E.Money(n)
    if not R.Number(n) then return R.L.SESSION_UNKNOWN end
    n=math.floor(n+.5)
    return string.format(R.L.SESSION_MONEY,math.floor(n/10000),math.floor(n/100)%100,n%100)
end
function E.Recipes(force)
    if not force and E.recipes and R.Now()<(E.nextRead or 0) then return E.recipes,E.index end
    E.nextRead,E.recipes,E.index,E.matches=R.Now()+5,{},{},{}
    local c=E.Context()
    if not c or type(c.professions)~="table" or type(GetProfessions)~="function" or type(GetProfessionInfo)~="function" then return E.recipes,E.index end
    local ok,a,b=pcall(GetProfessions)
    if not ok or not R.Plain(a) or not R.Plain(b) then return E.recipes,E.index end
    local active={}
    for _,slot in pairs({a,b}) do
        if R.Number(slot) then
            local read,_,_,_,_,_,_,line=pcall(GetProfessionInfo,slot)
            if read and R.Number(line) then active[line]=true end
        end
    end
    for line,p in pairs(c.professions) do
        if active[line] and type(p)=="table" and type(p.recipes)=="table" then
            for _,r in pairs(p.recipes) do
                if type(r)=="table" and R.Number(r.id) and not r.unsupported and R.Number(r.outputItemID)
                    and type(r.reagents)=="table" and #r.reagents>0 then
                    local valid=R.Number(r.quantityMin) and r.quantityMin>=1
                    for _,v in ipairs(r.reagents) do valid=valid and type(v)=="table" and R.Number(v.itemID) and R.Number(v.quantity) and v.quantity>0 end
                    if valid then
                        E.recipes[#E.recipes+1]=r
                        E.index[r.outputItemID]=E.index[r.outputItemID] or {}; table.insert(E.index[r.outputItemID],r)
                    end
                end
            end
        end
    end
    table.sort(E.recipes,function(x,y) return x.id<y.id end)
    return E.recipes,E.index
end
function E.Uses(recipe,itemID,index,path,depth,budget)
    if depth>6 or path[recipe.id] or budget.left<=0 then return end
    budget.left=budget.left-1
    path[recipe.id]=true
    local found
    for _,v in ipairs(recipe.reagents) do
        if v.itemID==itemID then found="direct"; break end
        for _,child in ipairs(index[v.itemID] or {}) do if E.Uses(child,itemID,index,path,depth+1,budget) then found=found or "chain" end end
    end
    path[recipe.id]=nil
    return found
end
function E.ForItem(id)
    local recipes,index=E.Recipes()
    if E.matches[id] then return E.matches[id] end
    local matches={}
    for _,r in ipairs(recipes) do
        local route=E.Uses(r,id,index,{},0,{left=256})
        if route then matches[#matches+1]={recipe=r,route=route} end
    end
    E.matches[id]=matches
    return matches
end
function E.BagCrafts(recipe)
    local max
    for _,v in ipairs(recipe.reagents) do
        local n=R.Call(C_Item and C_Item.GetItemCount or GetItemCount,v.itemID,false,false)
        if not R.Number(n) or n<0 then return nil end
        local count=math.floor(n/v.quantity); max=max and math.min(max,count) or count
    end
    return max
end
function E.Rows()
    local rows,total,known,value={},0,0,0
    for id,stored in pairs(R.Session.db and R.Session.db.items or {}) do
        local name,icon=E.Item(id)
        local price,source,at,partial=E.Price(id)
        local row={id=id,name=name,icon=icon,kind=stored.kind,quantity=stored.quantity,price=price,source=source,at=at,partial=partial}
        rows[#rows+1]=row; total=total+stored.quantity
        if price then known=known+1; row.value=stored.quantity*price; value=value+row.value end
    end
    table.sort(rows,function(a,b) if a.kind~=b.kind then return a.kind<b.kind end if a.name~=b.name then return a.name<b.name end return a.id<b.id end)
    return rows,{quantity=total,known=known,types=#rows,value=value}
end
