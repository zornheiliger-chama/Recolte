local _,R=...
local C={generation=0,revision=0}
R.Crafting=C
local nonCrafting={[182]=true,[393]=true,[356]=true,[794]=true}
local function number(v) return R.Number(v) and v>0 and v==math.floor(v) end
local function plainTable(v) return R.Plain(v) and type(v)=="table" end
local function plainName(v) return R.Plain(v) and type(v)=="string" and v~="" end
function C.Invalidate()
    C.recipes,C.index,C.matches,C.nextRead=nil,nil,nil,0
    C.revision=C.revision+1
    if R.SessionUI then R.SessionUI.dirty=true end
end
function C.Active()
    if type(GetProfessions)~="function" or type(GetProfessionInfo)~="function" then return end
    local slots={pcall(GetProfessions)}
    if not slots[1] then return end
    local active={}
    for i=2,7 do
        local slot=slots[i]
        if not R.Plain(slot) then return end
        if slot~=nil then
            if not number(slot) then return end
            local data={pcall(GetProfessionInfo,slot)}
            if not data[1] or not plainName(data[2]) or not number(data[8]) then return end
            if not nonCrafting[data[8]] then active[data[8]]=data[2] end
        end
    end
    return active
end
function C.Profile()
    local guid=R.Session.Character()
    if not guid or type(RecolteDB)~="table" then return end
    local db=RecolteDB.crafting
    if type(db)~="table" or db.schema~=1 or type(db.characters)~="table" then
        db={schema=1,characters={}}; RecolteDB.crafting=db
    end
    local profile=db.characters[guid]
    if type(profile)~="table" or type(profile.professions)~="table" then
        profile={professions={}}; db.characters[guid]=profile
    end
    return profile
end
function C.Prune()
    local profile,active=C.Profile(),C.Active()
    if not profile or not active then return end
    for id in pairs(profile.professions) do if not active[id] then profile.professions[id]=nil end end
    C.Invalidate()
end
function C.Coverage()
    local profile,active=C.Profile(),C.Active()
    if not profile or not active then return 0,0,false end
    local ready,total,complete=0,0,true
    for id in pairs(active) do
        total=total+1
        local p=profile.professions[id]
        if type(p)=="table" and type(p.recipes)=="table" then
            ready=ready+1
            if p.partial or p.stale then complete=false end
        else complete=false end
    end
    return ready,total,true,complete
end
function C.Complete()
    local _,_,available,complete=C.Coverage()
    return available and complete
end
function C.Status()
    local ready,total,available=C.Coverage()
    if not available then return R.L.CRAFT_API end
    if total==0 then return R.L.CRAFT_NONE end
    return string.format(R.L.CRAFT_STATUS,ready,total)
end
local function own()
    local T=C_TradeSkillUI
    if type(T)~="table" then return false end
    for _,fn in ipairs({"IsTradeSkillLinked","IsTradeSkillGuild","IsTradeSkillGuildMember","IsNPCCrafting","IsDataSourceChanging"}) do
        if type(T[fn])=="function" and R.Call(T[fn])~=false then return false end
    end
    if type(IsNPCCrafting)=="function" and R.Call(IsNPCCrafting)~=false then return false end
    return true
end
local function professionID(info,active)
    if not plainTable(info) then return end
    if number(info.parentProfessionID) and active[info.parentProfessionID] then return info.parentProfessionID end
    if number(info.professionID) and active[info.professionID] then return info.professionID end
end
function C.OpenProfession(active)
    if not C.open or not own() then return end
    local T=C_TradeSkillUI
    return professionID(R.Call(T.GetBaseProfessionInfo),active) or professionID(R.Call(T.GetChildProfessionInfo),active)
end
function C.Owner(id,active)
    local T=C_TradeSkillUI
    if type(T.GetProfessionInfoByRecipeID)=="function" then
        local info=R.Call(T.GetProfessionInfoByRecipeID,id)
        if not plainTable(info) then return end
        return professionID(info,active) or number(info.parentProfessionID) and info.parentProfessionID
            or number(info.professionID) and info.professionID or nil
    end
    if type(T.GetTradeSkillLineForRecipe)=="function" then
        local data={pcall(T.GetTradeSkillLineForRecipe,id)}
        if not data[1] then return end
        if number(data[7]) and active[data[7]] then return data[7] end
        if number(data[2]) and active[data[2]] then return data[2] end
    end
end
function C.ReadRecipe(id,job)
    local T=C_TradeSkillUI
    local info=R.Call(T.GetRecipeInfo,id)
    if not plainTable(info) then return nil,"pending" end
    if info.learned==false then return nil,"remove" end
    if info.learned~=true then return nil,"pending" end
    if info.isGatheringRecipe or info.isDummyRecipe or info.isRecraft or info.isSalvageRecipe
        or R.Number(info.maxQuality) and info.maxQuality>1 then return nil,"remove" end
    local owner=C.Owner(id,job.active)
    if not owner then return nil,"pending" end
    if owner~=job.profession then return nil,"foreign" end
    local s=R.Call(T.GetRecipeSchematic,id,false)
    if not plainTable(s) or not plainTable(s.reagentSlotSchematics) then return nil,"pending" end
    local itemType=Enum and Enum.TradeskillRecipeType and Enum.TradeskillRecipeType.Item or 1
    if R.Number(s.recipeType) and s.recipeType~=itemType then return nil,"remove" end
    local output=s.outputItemID
    if not number(output) then
        local data=R.Call(T.GetRecipeOutputItemData,id)
        output=plainTable(data) and data.itemID
    end
    if not number(output) then return nil,"pending" end
    if not number(s.quantityMin) then return nil,"pending" end
    local combined={}
    local basic=Enum and Enum.CraftingReagentType and Enum.CraftingReagentType.Basic or 1
    for _,slot in ipairs(s.reagentSlotSchematics) do
        if not plainTable(slot) then return nil,"pending" end
        if slot.required==true or slot.required~=false and slot.reagentType==basic then
            if not plainTable(slot.reagents) then return nil,"pending" end
            if #slot.reagents==0 or not number(slot.quantityRequired) then return nil,"pending" end
            if #slot.reagents~=1 then return nil,"remove" end
            if not plainTable(slot.reagents[1]) then return nil,"pending" end
            if not number(slot.reagents[1].itemID) then
                return nil,number(slot.reagents[1].currencyID) and "remove" or "pending"
            end
            local item=slot.reagents[1].itemID
            combined[item]=(combined[item] or 0)+slot.quantityRequired
        end
    end
    local reagents={}
    for item,qty in pairs(combined) do reagents[#reagents+1]={itemID=item,quantity=qty} end
    if #reagents==0 then return nil,"remove" end
    table.sort(reagents,function(a,b) return a.itemID<b.itemID end)
    return {id=id,name=plainName(info.name) and info.name or plainName(s.name) and s.name or C.Item(output),
        outputItemID=output,quantityMin=s.quantityMin,profession=job.active[owner],professionID=owner,reagents=reagents}
end
function C.Schedule(manual,retry)
    if not C.open then if manual then R.Print(R.L.CRAFT_OPEN) end; return false end
    C.generation=C.generation+1; C.job=nil
    C.pendingAt=C.pendingAt or R.Now()+.35
    if not retry then C.retries=0 end
    return true
end
function C.Start()
    local active=C.Active()
    local id=active and C.OpenProfession(active)
    if not id then return false end
    local ids=R.Call(C_TradeSkillUI.GetAllRecipeIDs)
    local filtered=false
    if not plainTable(ids) or #ids==0 then
        ids=R.Call(C_TradeSkillUI.GetFilteredRecipeIDs); filtered=true
    end
    -- Never clear a good snapshot because the native list is still empty/loading.
    if not plainTable(ids) or #ids==0 or #ids>10000 then return false end
    local copy,seen={},{}
    for _,recipe in ipairs(ids) do
        if not number(recipe) then return false end
        if not seen[recipe] then copy[#copy+1]=recipe; seen[recipe]=true end
    end
    -- The native filtered list is a partial view. Recheck remembered IDs in
    -- this open profession too, without changing any of the player's filters.
    local profile=C.Profile()
    local prior=profile and profile.professions[id]
    if filtered and type(prior)=="table" and type(prior.recipes)=="table" then
        for recipe in pairs(prior.recipes) do
            if number(recipe) and not seen[recipe] then copy[#copy+1]=recipe; seen[recipe]=true end
        end
    end
    C.job={profession=id,active=active,ids=copy,pos=1,recipes={},removed={},generation=C.generation,
        guid=R.Session.Character(),partial=filtered,pending=false}
    return true
end
function C.Commit(job)
    local active=C.Active()
    if job.generation~=C.generation or job.guid~=R.Session.Character() or not active
        or C.OpenProfession(active)~=job.profession then return false end
    local profile=C.Profile(); if not profile then return false end
    local old=profile.professions[job.profession]
    if job.partial and type(old)=="table" and type(old.recipes)=="table" then
        for id,recipe in pairs(old.recipes) do
            if not job.removed[id] and not job.recipes[id] then job.recipes[id]=recipe end
        end
    end
    profile.professions[job.profession]={name=active[job.profession],recipes=job.recipes,
        at=R.Session.Clock(),partial=job.partial,stale=false}
    C.Invalidate()
    return true
end
function C.Update()
    local native=ProfessionsFrame
    if type(native)=="table" and type(native.IsShown)=="function" then
        local shown=R.Call(native.IsShown,native)
        if shown==true and not C.open then C.open=true; C.Schedule()
        elseif shown==false and C.open then
            C.open=false; C.job,C.pendingAt=nil,nil; C.generation=C.generation+1
        end
    end
    if not C.open then return end
    if C.pendingAt and R.Now()>=C.pendingAt then
        C.pendingAt=nil
        if not C.Start() and (C.retries or 0)<4 then C.retries=(C.retries or 0)+1; C.Schedule(false,true) end
    end
    local job=C.job
    if not job then return end
    local active=C.Active()
    if job.generation~=C.generation or not active or C.OpenProfession(active)~=job.profession then
        C.job=nil; C.Schedule(); return
    end
    -- Bounded work keeps gathering alerts responsive while a profession opens.
    for i=job.pos,math.min(job.pos+24,#job.ids) do
        local id=job.ids[i]
        local ok,recipe,reason=pcall(C.ReadRecipe,id,job)
        if ok and recipe then job.recipes[id]=recipe
        elseif ok and reason=="remove" then job.removed[id]=true
        elseif ok and reason=="foreign" then -- Other professions in the native list are not part of this snapshot.
        else job.partial=true; job.pending=true end
    end
    job.pos=job.pos+25
    if job.pos>#job.ids then
        C.job=nil; C.Commit(job)
        if job.pending and (C.retries or 0)<4 then C.retries=(C.retries or 0)+1; C.Schedule(false,true) end
    end
end
local function validRecipe(r,id)
    if type(r)~="table" or r.unsupported or r.id~=id or not number(r.id) or not number(r.outputItemID) or not number(r.quantityMin)
        or type(r.reagents)~="table" or #r.reagents==0 then return false end
    for _,v in ipairs(r.reagents) do if type(v)~="table" or not number(v.itemID) or not number(v.quantity) then return false end end
    return true
end
function C.Recipes(force)
    if not force and C.recipes and R.Now()<(C.nextRead or 0) then return C.recipes,C.index end
    C.recipes,C.index,C.matches,C.nextRead={},{},{},R.Now()+1
    local profile,active=C.Profile(),C.Active()
    if not profile or not active then return C.recipes,C.index end
    for line,name in pairs(active) do
        local p=profile.professions[line]
        if type(p)=="table" and type(p.recipes)=="table" then
            for id,recipe in pairs(p.recipes) do
                if validRecipe(recipe,id) then
                    recipe.profession,recipe.professionID=name,line
                    C.recipes[#C.recipes+1]=recipe
                    C.index[recipe.outputItemID]=C.index[recipe.outputItemID] or {}
                    table.insert(C.index[recipe.outputItemID],recipe)
                end
            end
        end
    end
    table.sort(C.recipes,function(a,b) return a.id<b.id end)
    return C.recipes,C.index
end
function C.Rows()
    local rows,total={},0
    for id,stored in pairs(R.Session.db and R.Session.db.items or {}) do
        local name,icon=C.Item(id)
        rows[#rows+1]={id=id,name=name,icon=icon,kind=stored.kind,quantity=stored.quantity}
        total=total+stored.quantity
    end
    table.sort(rows,function(a,b) if a.kind~=b.kind then return a.kind<b.kind end if a.name~=b.name then return a.name<b.name end return a.id<b.id end)
    return rows,{quantity=total,types=#rows}
end
-- Skill APIs can still be empty at ADDON_LOADED. Initialization must not
-- interpret that transient state as unlearning every remembered profession.
function C.Initialize() C.Profile(); C.Invalidate() end
local f=CreateFrame("Frame"); C.frame=f
for _,event in ipairs({"PLAYER_LOGIN","PLAYER_ENTERING_WORLD","SKILL_LINES_CHANGED","TRADE_SKILL_SHOW","TRADE_SKILL_LIST_UPDATE","TRADE_SKILL_DATA_SOURCE_CHANGED","TRADE_SKILL_CLOSE","NEW_RECIPE_LEARNED"}) do pcall(f.RegisterEvent,f,event) end
f:SetScript("OnEvent",function(_,event)
    if event=="TRADE_SKILL_SHOW" then C.open=true; C.Schedule()
    elseif event=="TRADE_SKILL_CLOSE" then C.open=false; C.job,C.pendingAt=nil,nil; C.generation=C.generation+1
    elseif event=="TRADE_SKILL_LIST_UPDATE" or event=="TRADE_SKILL_DATA_SOURCE_CHANGED" then C.Schedule()
    elseif event=="NEW_RECIPE_LEARNED" then
        local p=C.Profile()
        if p then for _,prof in pairs(p.professions) do if type(prof)=="table" then prof.stale=true end end end
        C.Invalidate(); C.Schedule()
    elseif event=="SKILL_LINES_CHANGED" then C.Prune(); C.Schedule()
    else C.Initialize(); C.Schedule() end
end)
f:SetScript("OnUpdate",function() C.Update() end)

function C.Item(id)
    local fn=C_Item and C_Item.GetItemInfo or GetItemInfo
    if type(fn)=="function" then
        local ok,name,_,_,_,_,_,_,_,_,icon=pcall(fn,id)
        if ok and R.Plain(name) and type(name)=="string" then return name,R.Plain(icon) and icon or nil end
    end
    if C_Item and type(C_Item.RequestLoadItemDataByID)=="function" then
        C.requested=C.requested or {}
        if not C.requested[id] then C.requested[id]=true; pcall(C_Item.RequestLoadItemDataByID,id) end
    end
    return string.format(R.L.SESSION_ITEM,id)
end
function C.Uses(recipe,itemID,index,path,depth,budget)
    if depth>6 or path[recipe.id] or budget.left<=0 then return end
    budget.left=budget.left-1
    path[recipe.id]=true
    local found
    for _,v in ipairs(recipe.reagents) do
        if v.itemID==itemID then found="direct"; break end
        for _,child in ipairs(index[v.itemID] or {}) do if C.Uses(child,itemID,index,path,depth+1,budget) then found=found or "chain" end end
    end
    path[recipe.id]=nil
    return found
end
function C.ForItem(id)
    local recipes,index=C.Recipes()
    if C.matches[id] then return C.matches[id] end
    local matches={}
    for _,r in ipairs(recipes) do
        local route=C.Uses(r,id,index,{},0,{left=256})
        if route then matches[#matches+1]={recipe=r,route=route} end
    end
    C.matches[id]=matches
    return matches
end
function C.BagCrafts(recipe)
    local max
    for _,v in ipairs(recipe.reagents) do
        local n=R.Call(C_Item and C_Item.GetItemCount or GetItemCount,v.itemID,false,false,false,false)
        if not R.Number(n) or n<0 then return nil end
        local count=math.floor(n/v.quantity); max=max and math.min(max,count) or count
    end
    return max
end
