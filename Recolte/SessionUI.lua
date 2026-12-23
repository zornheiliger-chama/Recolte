local _,R=...
local U={page=1,recipePage=1,rows={},recipeRows={},headers={}}
R.SessionUI=U
local sortFields={resource="name",quantity="quantity",unit="price",value="value",recipes="recipeCount"}
local function text(parent,value,x,y,width,size,role)
    local t=parent:CreateFontString(nil,"OVERLAY")
    R.Theme.Font(t,size or 12); R.Theme.Text(t,role or "text")
    t:SetPoint("TOPLEFT",x,y); t:SetWidth(width); t:SetJustifyH("LEFT"); t:SetWordWrap(false); t:SetText(value)
    return t
end
local function button(parent,value,x,y,width,fn)
    local b=CreateFrame("Button",nil,parent,"BackdropTemplate")
    b:SetPoint("TOPLEFT",x,y); b:SetSize(width,28); R.Theme.Frame(b,"button","button")
    b.text=text(b,value,6,-7,width-12,11); b.text:SetJustifyH("CENTER"); b:SetScript("OnClick",fn)
    return b
end
local function tooltip(owner,title)
    if not GameTooltip then return false end
    GameTooltip:SetOwner(owner,"ANCHOR_RIGHT"); GameTooltip:SetText(title); U.hover=owner
    return true
end
local function leave() if GameTooltip then GameTooltip:Hide() end; U.hover=nil end
function U.SortRows(rows)
    local field=sortFields[U.sortKey]
    if not field then return end
    table.sort(rows,function(a,b)
        local av,bv=a[field],b[field]
        if field=="name" then av,bv=av:lower(),bv:lower() end
        if av~=bv then
            -- Missing prices/recipe data are unknown, not zero, in either direction.
            if av==nil then return false end
            if bv==nil then return true end
            if U.sortAscending then return av<bv else return av>bv end
        end
        local an,bn=a.name:lower(),b.name:lower()
        if an~=bn then return an<bn end
        if a.kind~=b.kind then return a.kind<b.kind end
        return a.id<b.id
    end)
end
function U.SetSort(key)
    if not sortFields[key] then return end
    if U.sortKey==key then U.sortAscending=not U.sortAscending
    else U.sortKey,U.sortAscending=key,key=="resource" end
    U.page=1; U.Refresh()
end
function U.HeaderTooltip(b)
    if not tooltip(b,b.label) then return end
    local ascending=b.key==U.sortKey and not U.sortAscending or b.key~=U.sortKey and b.key=="resource"
    local L=R.L
    if b.key==U.sortKey then GameTooltip:AddLine(string.format(L.SESSION_SORT_CURRENT,U.sortAscending and L.SESSION_SORT_ASC or L.SESSION_SORT_DESC),1,.82,.4) end
    GameTooltip:AddLine(string.format(L.SESSION_SORT_ACTION,ascending and L.SESSION_SORT_ASC or L.SESSION_SORT_DESC),.8,.85,.85,true)
    if b.key=="resource" then GameTooltip:AddLine(L.SESSION_SORT_NAME,.7,.75,.8,true)
    elseif b.key~="quantity" then GameTooltip:AddLine(L.SESSION_SORT_MISSING,.7,.75,.8,true) end
    GameTooltip:Show()
end
function U.RefreshHeaders()
    for key,b in pairs(U.headers) do
        b.arrow:SetShown(key==U.sortKey)
        local y=U.sortAscending and 2 or -2
        for i,line in ipairs(b.lines) do
            line:SetStartPoint("CENTER",b.arrow,i==1 and -3 or 3,-y)
            line:SetEndPoint("CENTER",b.arrow,0,y)
            line:SetColorTexture(unpack(R.Theme.colors.gold))
        end
        if U.hover==b and GameTooltip and GameTooltip:GetOwner()==b then U.HeaderTooltip(b) end
    end
end
function U.Create(parent)
    if U.frame then return end
    local L=R.L
    local f=CreateFrame("Frame",nil,parent); U.frame=f
    f:SetPoint("TOPLEFT",30,-137); f:SetSize(720,657)
    U.duration=text(f,"",0,0,390,16,"gold")
    U.pause=button(f,"",400,0,142,function() R.Session.Pause(); U.Refresh() end)
    U.reset=button(f,L.SESSION_NEW,550,0,170,function()
        if U.confirmUntil and R.Now()<U.confirmUntil then
            R.Session.Reset(); U.page,U.recipePage,U.selected=1,1,nil; U.confirmUntil=nil
        else U.confirmUntil=R.Now()+5 end
        U.Refresh()
    end)
    U.summary=text(f,"",0,-36,720,13,"accent")
    U.bridge=text(f,"",0,-61,720,11,"muted"); U.bridge:SetWordWrap(true); U.bridge:SetHeight(42)
    for _,col in ipairs({{"resource",L.SESSION_RESOURCE,32,260},{"quantity",L.SESSION_QUANTITY,300,55},{"unit",L.SESSION_UNIT,360,100},{"value",L.SESSION_VALUE,470,110},{"recipes",L.SESSION_RECIPES,590,125}}) do
        local key,label,x,width=unpack(col)
        local b=CreateFrame("Button",nil,f,"BackdropTemplate"); U.headers[key]=b
        b.key,b.label=key,label; b:SetPoint("TOPLEFT",x-4,-105); b:SetSize(width+4,24)
        R.Theme.Frame(b,"panel","row"); b.text=text(b,label,4,-7,width-16,11,"gold")
        b.arrow=CreateFrame("Frame",nil,b); b.arrow:SetPoint("RIGHT",-4,0); b.arrow:SetSize(8,8)
        b.lines={b.arrow:CreateLine(nil,"OVERLAY"),b.arrow:CreateLine(nil,"OVERLAY")}
        for _,line in ipairs(b.lines) do line:SetThickness(1.5) end
        b:SetScript("OnClick",function() U.SetSort(key) end)
        b:SetScript("OnEnter",function() U.HeaderTooltip(b) end); b:SetScript("OnLeave",leave)
    end
    U.RefreshHeaders()
    for i=1,8 do
        local b=CreateFrame("Button",nil,f,"BackdropTemplate")
        U.rows[i]=b; b:SetPoint("TOPLEFT",0,-132-(i-1)*34); b:SetSize(720,32)
        R.Theme.Frame(b,i%2==0 and "panel" or "subtle","row")
        b.icon=b:CreateTexture(nil,"ARTWORK"); b.icon:SetPoint("TOPLEFT",5,-4); b.icon:SetSize(24,24)
        b.name=text(b,"",34,-3,255,12); b.category=text(b,"",34,-18,255,9,"muted")
        b.quantity=text(b,"",300,-9,55,12); b.unit=text(b,"",360,-9,100,11)
        b.value=text(b,"",470,-9,110,11,"gold"); b.recipes=text(b,"",590,-9,125,11)
        b:SetScript("OnClick",function() if b.data then U.selected=b.data.id; U.recipePage=1; U.Refresh() end end)
        b:SetScript("OnEnter",function()
            local d=b.data
            if not d or not tooltip(b,d.name) then return end
            GameTooltip:AddLine(R.Growth.Profession(d.kind).." · "..d.quantity,1,1,1)
            if d.price then
                local age=R.Number(d.at) and math.max(0,math.floor((R.Session.Clock()-d.at)/60))
                GameTooltip:AddLine((d.source or "").." · "..R.Economy.Money(d.price),1,.82,.4)
                GameTooltip:AddLine(age and string.format(L.SESSION_AGE,age) or L.SESSION_UNDATED,.7,.75,.8)
                if d.partial then GameTooltip:AddLine(L.SESSION_PARTIAL,1,.65,.3,true) end
            else GameTooltip:AddLine(L.SESSION_NO_PRICE,.8,.8,.8,true) end
            GameTooltip:AddLine(L.SESSION_SELECT,.7,.75,.8,true); GameTooltip:Show()
        end)
        b:SetScript("OnLeave",leave)
    end
    U.empty=text(f,L.SESSION_EMPTY,10,-175,700,13,"muted"); U.empty:SetWordWrap(true); U.empty:SetHeight(80)
    button(f,"<",0,-413,36,function() U.page=math.max(1,U.page-1); U.Refresh() end)
    U.pageText=text(f,"",48,-420,570,11,"muted")
    button(f,">",684,-413,36,function() U.page=math.min(U.pages or 1,U.page+1); U.Refresh() end)
    U.craftTitle=text(f,L.SESSION_PICK,0,-453,620,13,"gold")
    button(f,"<",638,-450,36,function() U.recipePage=math.max(1,U.recipePage-1); U.Refresh() end)
    button(f,">",684,-450,36,function() U.recipePage=math.min(U.recipePages or 1,U.recipePage+1); U.Refresh() end)
    for i=1,4 do
        local b=CreateFrame("Button",nil,f,"BackdropTemplate"); U.recipeRows[i]=b
        b:SetPoint("TOPLEFT",0,-484-(i-1)*28); b:SetSize(720,26); R.Theme.Frame(b,"subtle","row")
        b.name=text(b,"",8,-6,350,11); b.profession=text(b,"",370,-6,155,10,"muted"); b.ready=text(b,"",535,-6,175,10,"accent")
        b:SetScript("OnEnter",function()
            local d=b.data; if not d or not tooltip(b,d.recipe.name or R.Economy.Item(d.recipe.outputItemID)) then return end
            GameTooltip:AddLine(d.route=="chain" and L.SESSION_CHAIN or L.SESSION_DIRECT,.8,.85,.85,true)
            for _,v in ipairs(d.recipe.reagents) do GameTooltip:AddLine(v.quantity.." × "..R.Economy.Item(v.itemID),1,1,1) end
            local price=R.Economy.Price(d.recipe.outputItemID)
            GameTooltip:AddLine(string.format(L.SESSION_OUTPUT,d.recipe.quantityMin),.8,.85,.85)
            GameTooltip:AddLine(L.SESSION_UNIT.." : "..R.Economy.Money(price),1,.82,.4)
            GameTooltip:AddLine(L.SESSION_CRAFT_LIMIT,.7,.75,.8,true); GameTooltip:Show()
        end)
        b:SetScript("OnLeave",leave)
    end
    U.noCraft=text(f,"",8,-491,700,12,"muted"); U.noCraft:SetWordWrap(true); U.noCraft:SetHeight(90)
    local help=text(f,L.SESSION_HELP,0,-608,720,11,"muted"); help:SetWordWrap(true); help:SetHeight(48)
    f:SetScript("OnUpdate",function(_,dt)
        if not R.Options.frame:IsShown() or R.Options.tab~="session" then return end
        U.elapsed=(U.elapsed or 0)+dt
        if U.elapsed>=1 or U.dirty then U.elapsed,U.dirty=0,false; U.Refresh() end
    end)
    f:SetScript("OnHide",function() if U.hover and GameTooltip and GameTooltip:GetOwner()==U.hover then leave() end end)
    f:Hide()
end
function U.Refresh()
    if not U.frame then return end
    local L,E,S=R.L,R.Economy,R.Session
    local rows,stats=E.Rows()
    local character,market=E.Context()
    if U.sortKey=="recipes" and character then
        for _,d in ipairs(rows) do d.recipeCount=#E.ForItem(d.id) end
    end
    U.SortRows(rows); U.RefreshHeaders()
    U.pages=math.max(1,math.ceil(#rows/8)); U.page=math.min(U.page,U.pages)
    local seconds=math.floor(S.Seconds())
    U.duration:SetText(string.format(L.SESSION_DURATION,math.floor(seconds/3600),math.floor(seconds/60)%60,seconds%60))
    U.pause.text:SetText(S.db and S.db.paused and L.SESSION_RESUME or L.SESSION_PAUSE)
    U.reset.text:SetText(U.confirmUntil and R.Now()<U.confirmUntil and L.SESSION_CONFIRM or L.SESSION_NEW)
    U.summary:SetText(string.format(L.SESSION_TOTAL,stats.quantity,stats.types,E.Money(stats.value),stats.known,stats.types))
    U.bridge:SetText(not character and L.SESSION_NO_ATELIER or not market and L.SESSION_NO_MARKET or L.SESSION_BRIDGE)
    if not U.selected or not (S.db and S.db.items[U.selected]) then U.selected=rows[1] and rows[1].id end
    for i,b in ipairs(U.rows) do
        local d=rows[(U.page-1)*8+i]; b.data=d; b:SetShown(d~=nil)
        if d then
            if d.recipeCount==nil and character then d.recipeCount=#E.ForItem(d.id) end
            b.name:SetText(d.name); b.category:SetText(R.Growth.Profession(d.kind))
            b.icon:SetTexture(d.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
            b.quantity:SetText(d.quantity); b.unit:SetText(E.Money(d.price)); b.value:SetText(E.Money(d.value))
            b.recipes:SetText(d.recipeCount~=nil and tostring(d.recipeCount) or L.SESSION_UNKNOWN)
            R.Theme.Frame(b,U.selected==d.id and "selected" or i%2==0 and "panel" or "subtle","row")
        end
    end
    U.empty:SetShown(#rows==0); U.pageText:SetText(string.format(L.SESSION_PAGE,U.page,U.pages))
    local matches=U.selected and E.ForItem(U.selected) or {}
    U.recipePages=math.max(1,math.ceil(#matches/4)); U.recipePage=math.min(U.recipePage,U.recipePages)
    U.craftTitle:SetText(U.selected and string.format(L.SESSION_CRAFTS,E.Item(U.selected),#matches,U.recipePage,U.recipePages) or L.SESSION_PICK)
    for i,b in ipairs(U.recipeRows) do
        local d=matches[(U.recipePage-1)*4+i]; b.data=d; b:SetShown(d~=nil)
        if d then
            b.name:SetText(d.recipe.name or E.Item(d.recipe.outputItemID)); b.profession:SetText(d.recipe.profession or "")
            local n=E.BagCrafts(d.recipe)
            b.ready:SetText(n==nil and L.SESSION_BAGS_UNKNOWN or n>0 and string.format(L.SESSION_BAGS,n) or d.route=="chain" and L.SESSION_CHAIN_SHORT or L.SESSION_MISSING)
        end
    end
    U.noCraft:SetShown(#matches==0)
    U.noCraft:SetText(not character and L.SESSION_NO_ATELIER or L.SESSION_NO_RECIPES)
end
