return function(R,eq,yes,near,setClock,secret)
    local S,E,U,O=R.Session,R.Economy,R.SessionUI,R.Options
    local old={}
    for _,k in ipairs({"time","UnitGUID","GetCurrentRegion","GetRealmName","UnitFactionGroup","GetProfessions","GetProfessionInfo","GetNumLootItems","GetLootSlotLink","GetLootSlotInfo","GetLootSourceInfo","GetItemCount","GetItemInfo","AtelierDB","LOOT_ITEM_SELF","LOOT_ITEM_SELF_MULTIPLE","C_Item"}) do old[k]={_G[k]} end
    local epoch=100000
    time=function() return epoch end
    UnitGUID=function() return "Player-session" end
    GetCurrentRegion=function() return 1 end
    GetRealmName=function() return "TestRealm" end
    UnitFactionGroup=function() return "Alliance" end
    LOOT_ITEM_SELF="You receive loot: %s."
    LOOT_ITEM_SELF_MULTIPLE="You receive loot: %sx%d."
    S.Initialize(); S.Reset(); setClock(9000)
    local function event(name,...) S.frame.scripts.OnEvent(S.frame,name,...) end
    local function msg(id,n,line)
        S.Loot(string.format(LOOT_ITEM_SELF_MULTIPLE,"|Hitem:"..id..":0|h[Resource]|h",n),line)
    end
    local slots={{id=2770,n=3,source="GameObject-node1"},{id=2835,n=1,source="GameObject-node1"}}
    GetNumLootItems=function() return #slots end
    GetLootSlotLink=function(i) return "|Hitem:"..slots[i].id..":0|h[Resource]|h" end
    GetLootSlotInfo=function(i) return "icon","Resource",slots[i].n end
    GetLootSourceInfo=function(i) return slots[i].source,slots[i].n end
    msg(2770,3,1); eq(next(S.db.items),nil,"loot without source context is excluded")
    S.Open(); msg(2770,3,2); eq(next(S.db.items),nil,"ordinary GameObject loot without gathering is excluded")
    event("LOOT_CLOSED"); S.Spell("player","cast",2575); S.Open()
    eq(next(S.db.items),nil,"opening a mining loot window alone does not count anything")
    msg(2770,2,3); eq(S.db.items[2770].quantity,2,"only actually received partial stack is recorded")
    S.Open(); msg(2770,2,3); eq(S.db.items[2770].quantity,2,"repeated LOOT_READY and duplicate chat cannot double count")
    msg(2770,9,4); eq(S.db.items[2770].quantity,2,"chat quantity cannot exceed remaining loot")
    msg(2770,1,5); eq(S.db.items[2770].quantity,3,"remaining stack adds to the same item row")
    msg(2835,1,6); eq(S.db.items[2835].kind,"Mining","bonus stones retain harvest category")
    S.Loot("Other receives loot: |Hitem:2770:0|h[Resource]|hx3.",7)
    eq(S.db.items[2770].quantity,3,"another player's loot is excluded")
    S.Loot(secret,8); eq(S.db.items[2770].quantity,3,"restricted loot text is ignored")
    S.Loot("You create: |Hitem:2770:0|h[Resource]|hx3.",9)
    eq(S.db.items[2770].quantity,3,"craft messages are excluded")
    event("LOOT_CLOSED"); slots={{id=2770,n=2,source="GameObject-node1"}}
    S.Open(); msg(2770,2,10); eq(S.db.items[2770].quantity,5,"reopening the same harvested source records newly received items")
    event("LOOT_CLOSED"); slots={{id=2770,n=3,source="Creature-corpse"}}
    S.Spell("player","cast",2575); S.Open(); msg(2770,3,11)
    eq(S.db.items[2770].quantity,5,"mob loot cannot pass the gather correlation")
    event("LOOT_CLOSED"); slots={{id=2770,n=3,source="GameObject-mixed"}}
    GetLootSourceInfo=function() return "GameObject-mixed",2,"Creature-corpse",1 end
    S.Spell("player","cast",2575); S.Open(); msg(2770,3,12)
    eq(S.db.items[2770].quantity,5,"mixed provenance is conservatively excluded")
    event("LOOT_CLOSED"); GetLootSourceInfo=function(i) return slots[i].source,slots[i].n end
    S.Spell("player","cast",2575); setClock(9011); S.Open(); msg(2770,3,13)
    eq(S.db.items[2770].quantity,5,"old gather spell cannot label a later chest")
    event("LOOT_CLOSED"); S.Spell("party1","cast",2575); S.Open(); msg(2770,3,14)
    eq(S.db.items[2770].quantity,5,"another unit's spell is excluded")
    event("LOOT_CLOSED"); slots={{id=765,n=2,source="GameObject-herb"}}
    S.Spell("player","cast",2366); S.Open()
    LOOT_ITEM_SELF_MULTIPLE="Vous recevez %1$s x%2$d."
    S.Loot("Vous recevez |Hitem:765:0|h[Feuillargent]|h x2.",15)
    eq(S.db.items[765].quantity,2,"positional French self-loot format is recognized")
    eq(S.db.items[765].kind,"Herb Gathering","herbs retain their own category")
    LOOT_ITEM_SELF_MULTIPLE="You receive loot: %sx%d."
    event("LOOT_CLOSED"); setClock(9014); msg(765,1,16)
    eq(S.db.items[765].quantity,2,"expired closed window cannot accept delayed unrelated loot")
    epoch=epoch+60; near(S.Seconds(),60,"session duration starts automatically")
    S.Pause(); epoch=epoch+40; near(S.Seconds(),60,"paused time is excluded")
    event("LOOT_CLOSED"); S.Spell("player","cast",2366); S.Open(); msg(765,2,17)
    eq(S.db.items[765].quantity,2,"paused report does not collect loot")
    S.Pause(); epoch=epoch+20; near(S.Seconds(),80,"resuming continues the same session")
    event("PLAYER_LOGOUT"); S.Initialize(); near(S.Seconds(),80,"reload resumes saved duration")
    eq(S.db.items[2770].quantity,5,"reload preserves harvested quantities")
    event("PLAYER_ENTERING_WORLD",false,true); eq(S.db.items[2770].quantity,5,"reload world event does not reset session")
    local other="Player-other"
    UnitGUID=function() return other end; S.Initialize()
    eq(next(S.db.items),nil,"characters have separate reports")
    UnitGUID=function() return "Player-session" end; S.Initialize()
    eq(S.db.items[2770].quantity,5,"returning to character restores its own report")
    GetProfessions=function() return 1,2 end
    GetProfessionInfo=function(i) return "Profession",1,100,150,0,0,i==1 and 186 or 202,0 end
    local bar={id=1,name="Copper bar",outputItemID=2840,quantityMin=1,profession="Mining",reagents={{itemID=2770,quantity=1}}}
    local gadget={id=2,name="Gadget",outputItemID=4357,quantityMin=2,profession="Engineering",reagents={{itemID=2840,quantity=2},{itemID=2835,quantity=1}}}
    local wrong={id=3,name="Other character",outputItemID=99,quantityMin=1,reagents={{itemID=2770,quantity=1}}}
    AtelierDB={schema=1,characters={['Player-session']={professions={[186]={recipes={bar}},[202]={recipes={gadget}},[171]={recipes={wrong}}}},['Player-other']={professions={[186]={recipes={wrong}}}}},markets={['1:TestRealm:Alliance']={items={[2770]={levels={{unit=120,qty=3},{unit=100,qty=9}},at=epoch-120},[2835]={levels={},at=epoch}},overrides={}}}}
    local unit,source,at=E.Price(2770)
    eq(unit,100,"lowest recorded unit price is used")
    eq(source,R.L.SESSION_AH,"AH origin is explicit")
    eq(at,epoch-120,"price timestamp is retained")
    eq(E.Price(2835),nil,"empty market is unknown, never zero")
    AtelierDB.markets['1:TestRealm:Alliance'].overrides[2770]={sell={unit=75,at=epoch}}
    eq(E.Price(2770),75,"Atelier manual sell override is respected")
    eq(AtelierDB.markets['1:TestRealm:Alliance'].items[2770].levels[1].unit,120,"bridge leaves Atelier data untouched")
    UnitFactionGroup=function() return "Horde" end; eq(E.Price(2770),nil,"prices cannot leak across factions")
    UnitFactionGroup=function() return "Alliance" end
    GetRealmName=function() return "OtherRealm" end; eq(E.Price(2770),nil,"prices cannot leak across realms")
    GetRealmName=function() return "TestRealm" end
    GetItemInfo=function(id) return "Item "..id,"item:"..id,1,1,1,"","",20,"","icon" end
    C_Item=nil
    E.Recipes(true)
    eq(#E.ForItem(2770),2,"ore links to smelting and engineering through a learned intermediate")
    eq(E.ForItem(2770)[1].route,"direct","smelting is a direct use")
    eq(E.ForItem(2770)[2].route,"chain","engineering identifies its intermediate")
    eq(#E.ForItem(765),0,"unrelated herbs have no invented recipe")
    GetProfessions=function() return 2 end; E.Recipes(true)
    eq(#E.ForItem(2770),0,"unlearned intermediate and stale professions cannot produce a craft path")
    GetProfessions=function() return 1,2 end
    bar.unsupported="unsupported"; E.Recipes(true); eq(#E.ForItem(2770),0,"unsupported recipes are excluded")
    bar.unsupported=nil
    local cyclic={id=4,name="Loop",outputItemID=2770,quantityMin=1,reagents={{itemID=2840,quantity=1}}}
    AtelierDB.characters['Player-session'].professions[186].recipes[2]=cyclic
    E.Recipes(true); eq(#E.ForItem(765),0,"cyclic recipe graph terminates")
    GetItemCount=function(id) return id==2840 and 5 or 2 end
    eq(E.BagCrafts(gadget),2,"bag craft count uses all required components")
    GetItemCount=function() return secret end
    eq(E.BagCrafts(gadget),nil,"restricted bag counts never imply craftability")
    GetItemCount=function(id) return id==2840 and 5 or 2 end
    local rows,stats=E.Rows()
    eq(#rows,3,"report aggregates each item into one row")
    eq(stats.quantity,8,"report retains actual total units")
    eq(stats.known,1,"valuation coverage excludes unknown prices")
    eq(stats.value,375,"estimated gross total only sums known prices")
    local generalCheck=O.checks.enabled
    O.SetTab("session")
    eq(O.general:IsShown(),false,"session tab hides general content")
    yes(U.frame:IsShown(),"session tab shows report")
    eq(O.checks.enabled,generalCheck,"existing settings controls are preserved")
    eq(U.rows[1].data.kind,"Herb Gathering","resource rows are grouped by harvest category")
    eq(U.rows[2].data.id,2770,"resource identity is retained in table rows")
    U.rows[2].scripts.OnClick(); eq(U.selected,2770,"selecting a resource changes linked recipes")
    yes(U.recipeRows[1]:IsShown(),"linked recipes appear in report")
    U.rows[2].scripts.OnEnter(); eq(GameTooltip:GetOwner(),U.rows[2],"resource tooltip exposes price context")
    U.rows[2].scripts.OnLeave()
    -- Sort through the real header callbacks and pagination, including numeric
    -- values that would be misordered as text and missing versus zero quotes.
    local original={rows=E.Rows,context=E.Context,forItem=E.ForItem,item=E.Item,items=S.db.items,
        key=U.sortKey,ascending=U.sortAscending,page=U.page,selected=U.selected,recipePage=U.recipePage}
    local fixture={
        {id=1,name="Zinc",quantity=2,price=10,count=1},
        {id=3,name="beta",quantity=10,price=100,count=2},
        {id=4,name="Gamma",quantity=5,price=0,count=0},
        {id=5,name="Delta",quantity=1,count=0},
        {id=10,name="Equal",quantity=7,price=10,count=1},
        {id=9,name="Equal",quantity=7,price=10,count=1},
        {id=8,name="Equal",quantity=7,price=10,count=1},
        {id=7,name="Equal",quantity=7,price=10,count=1},
        {id=6,name="Equal",quantity=7,price=10,count=1},
        {id=2,name="Alpha",quantity=100,price=2,count=10},
    }
    local byID,available,empty={},true,false
    S.db.items={}
    for _,d in ipairs(fixture) do byID[d.id]=d; S.db.items[d.id]={quantity=d.quantity,kind="Mining"} end
    E.Context=function() if available then return {},{} end end
    E.Item=function(id) return byID[id] and byID[id].name or original.item(id) end
    E.ForItem=function(id)
        local matches={}
        for i=1,byID[id] and byID[id].count or 0 do matches[i]={recipe=bar,route="direct"} end
        return matches
    end
    E.Rows=function()
        local result,totals={},{quantity=0,types=0,known=0,value=0}
        if not empty then
            for _,d in ipairs(fixture) do
                local v=d.price and d.price*d.quantity
                result[#result+1]={id=d.id,name=d.name,kind="Mining",quantity=d.quantity,price=d.price,value=v}
                totals.quantity=totals.quantity+d.quantity; totals.types=totals.types+1
                if v then totals.known=totals.known+1; totals.value=totals.value+v end
            end
        end
        return result,totals
    end
    local function click(key) U.headers[key].scripts.OnClick() end
    local function ids()
        local result={}
        for page=1,U.pages do
            U.page=page; U.Refresh()
            for _,b in ipairs(U.rows) do local d=rawget(b,"data"); if d then result[#result+1]=d.id end end
        end
        return result
    end
    U.selected,U.recipePage=2,2; U.page=2
    click("resource"); local sorted=ids()
    eq(sorted[1],2,"resource header sorts names across all pages, ignoring ASCII case")
    eq(sorted[#sorted],1,"alphabetic sort includes the original last-page candidate")
    yes(U.headers.resource.arrow:IsShown(),"active header shows its direction indicator")
    eq(U.headers.quantity.arrow:IsShown(),false,"inactive headers do not claim the active sort")
    click("resource"); eq(U.rows[1].data.id,1,"second resource click reverses name order")
    eq(U.page,1,"changing sort returns to the first page")
    click("quantity"); sorted=ids()
    eq(sorted[1],2,"quantity sorts numerically, with 100 before 10 and 2")
    eq(sorted[2],3,"numeric quantity sort does not use rendered strings")
    eq(table.concat(sorted,","),"2,3,6,7,8,9,10,4,1,5","numeric ties keep deterministic item identity order across pages")
    click("quantity"); eq(U.rows[1].data.id,5,"second quantity click selects ascending order")
    click("unit"); sorted=ids()
    eq(sorted[1],3,"unit quote sorts by raw currency amount descending")
    eq(sorted[#sorted],5,"missing quote stays last in descending order")
    click("unit"); sorted=ids()
    eq(sorted[1],4,"a known zero quote precedes positive quotes ascending")
    eq(sorted[#sorted],5,"unknown quote is not treated as zero ascending")
    click("value"); eq(U.rows[1].data.id,3,"gross value sorts by quantity times quote")
    eq(U.rows[2].data.id,2,"gross value ordering differs from unit-price ordering")
    click("value"); sorted=ids()
    eq(sorted[1],4,"known zero gross value remains eligible for ascending order")
    eq(sorted[#sorted],5,"missing gross value stays last ascending")
    click("recipes"); eq(U.rows[1].data.id,2,"recipes sort numerically with ten ahead of two")
    click("recipes"); eq(U.rows[1].data.id,5,"known zero recipe count sorts ahead of positive counts")
    eq(U.selected,2,"sorting preserves the selected resource identity")
    eq(U.recipePage,2,"sorting preserves the selected recipe page")
    click("quantity"); fixture[1].quantity=200; U.Refresh()
    eq(U.rows[1].data.id,1,"periodic refresh applies the chosen sort to new quantities")
    eq(U.sortKey,"quantity","periodic refresh retains the active column")
    U.headers.quantity.scripts.OnEnter()
    eq(GameTooltip:GetOwner(),U.headers.quantity,"header tooltip belongs to the clicked column")
    eq(GameTooltip:GetText(),R.L.SESSION_QUANTITY,"header tooltip is localized")
    O.SetTab("general"); eq(GameTooltip:IsShown(),false,"leaving report hides header tooltip")
    O.SetTab("session"); eq(U.sortKey,"quantity","tab changes preserve the chosen column")
    eq(U.sortAscending,false,"tab changes preserve the chosen direction")
    available=false; click("recipes")
    eq(U.rows[1].recipes:GetText(),R.L.SESSION_UNKNOWN,"missing Atelier recipes stay unknown instead of becoming zero")
    click("recipes"); yes(U.rows[1].data~=nil,"unknown recipe data sorts safely in both directions")
    empty=true; click("unit"); yes(U.empty:IsShown(),"sorting an empty session is safe")
    E.Rows,E.Context,E.ForItem,E.Item=original.rows,original.context,original.forItem,original.item
    S.db.items=original.items
    U.sortKey,U.sortAscending,U.page,U.selected,U.recipePage=original.key,original.ascending,original.page,original.selected,original.recipePage
    U.Refresh()
    U.reset.scripts.OnClick(); eq(S.db.items[2770].quantity,5,"new session needs a second deliberate click")
    U.reset.scripts.OnClick(); eq(next(S.db.items),nil,"confirmed new session clears quantities")
    U.Refresh(); yes(U.empty:IsShown(),"empty report explains how collection starts")
    O.SetTab("general"); yes(O.general:IsShown(),"general tab restores current settings")
    eq(U.frame:IsShown(),false,"general tab hides report")
    local priorEnabled=R.settings.enabled
    R.settings.enabled=false
    slots={{id=2771,n=2,source="GameObject-tin"}}
    S.Spell("player","cast",2575); S.Open(); msg(2771,2,0)
    eq(S.db.items[2771].quantity,2,"recording works independently of the alert master switch")
    eq(E.Price(2771),nil,"missing quote stays unknown for a new resource")
    event("LOOT_CLOSED"); slots={{id=2771,n=1,source="GameObject-tin2"}}
    S.Spell("player","cast",2575); S.Open(); msg(2771,1,0)
    eq(S.db.items[2771].quantity,3,"zero chat line IDs cannot suppress later valid loot")
    R.settings.enabled=priorEnabled
    for id=1,12 do S.db.items[90000+id]={quantity=1,kind="Mining"} end
    O.SetTab("session"); eq(U.pages,2,"larger reports paginate without dropping rows")
    U.page=2; U.Refresh(); yes(U.rows[1].data~=nil,"second page contains harvested resources")
    AtelierDB=nil; E.Recipes(true); U.Refresh()
    eq(U.bridge:GetText(),R.L.SESSION_NO_ATELIER,"standalone report explains optional Atelier integration")
    eq(E.Price(2770),nil,"disabled Atelier never invents a price")
    eq(#E.ForItem(2770),0,"disabled Atelier never invents recipes")
    eq(S.db.items[2771].quantity,3,"missing economy data does not lose harvested quantities")
    O.SetTab("general")
    S.db.items[2770]={quantity=1,kind="Mining"}
    event("PLAYER_ENTERING_WORLD",true,false); eq(next(S.db.items),nil,"fresh login starts a new session")
    slots={{id=2770,n=2,source="GameObject-delayed"}}
    local validLink=GetLootSlotLink
    GetLootSlotLink=function() return nil end
    S.Spell("player","cast",2575); event("LOOT_READY")
    eq(next(S.db.items),nil,"incomplete auto-loot snapshot does not invent an item")
    GetLootSlotLink=validLink; event("LOOT_OPENED"); msg(2770,2,100)
    eq(S.db.items[2770].quantity,2,"later loot-open event fills a delayed item link")
    event("LOOT_READY"); msg(2770,2,101)
    eq(S.db.items[2770].quantity,2,"later ready event cannot refill an already counted stack")
    for k,v in pairs(old) do _G[k]=v[1] end
    S.db,S.window,S.cast,S.sources,S.seen=nil,nil,nil,{},{}
    E.recipes,E.index,E.matches,E.nextRead=nil,nil,nil,0
end
