return function(R,eq,yes,near,setClock,secret)
    local C,U=R.Crafting,R.SessionUI
    local old={}
    for _,k in ipairs({"UnitGUID","GetProfessions","GetProfessionInfo","C_TradeSkillUI","IsNPCCrafting","ProfessionsFrame","GetItemInfo","C_Item","GetItemCount","AtelierDB","C_AuctionHouse"}) do old[k]={_G[k]} end
    local priorCache=RecolteDB.crafting
    RecolteDB.crafting=nil
    local clock,current,guid=12000,186,"Player-crafting"
    local linked,guild,member,npc,changing,ready=false,false,false,false,false,true
    local active={186,202,185}
    UnitGUID=function() return guid end
    GetProfessions=function() return active[1] and 1,active[2] and 2,nil,nil,active[3] and 3 end
    local names={[186]="Smelting",[202]="Engineering",[185]="Cooking"}
    GetProfessionInfo=function(i) return names[active[i]],1,100,150,0,0,active[i],0 end
    GetItemInfo=function(id) return "Item "..id,"item:"..id,1,1,1,"","",20,"","icon" end
    C_Item=nil
    GetItemCount=function(id) return id==2840 and 5 or 2 end
    IsNPCCrafting=nil
    AtelierDB=setmetatable({},{__index=function() error("obsolete integration accessed") end})
    C_AuctionHouse=setmetatable({},{__index=function() error("auction API accessed") end})
    local function recipe(id,owner,output,reagents)
        return {id=id,owner=owner,info={learned=true,name="Recipe "..id},schematic={outputItemID=output,quantityMin=1,reagentSlotSchematics=reagents}}
    end
    local function slot(id,n,required) return {required=required,reagentType=1,quantityRequired=n,reagents={{itemID=id}}} end
    local data={
        [101]=recipe(101,186,2840,{slot(2770,1,true)}),
        [201]=recipe(201,202,4357,{slot(2840,2,true),slot(2835,1,true)}),
        [202]=recipe(202,202,4358,{slot(2770,1,true),slot(2770,2,true),slot(999,1,false)}),
        [203]=recipe(203,202,999,{slot(765,1,true)}),
        [204]=recipe(204,202,999,{slot(765,1,true)}),
        [205]=recipe(205,202,999,{slot(765,1,true)}),
        [206]=recipe(206,202,999,{slot(765,1,true)}),
        [207]=recipe(207,202,999,{slot(765,1,true)}),
        [208]=recipe(208,202,999,{slot(765,1,true)}),
        [209]=recipe(209,202,nil,{slot(765,1,true)}),
        [301]=recipe(301,171,999,{slot(765,1,true)}),
        [401]=recipe(401,185,2681,{slot(769,1,true)}),
    }
    data[203].info.learned=false
    data[204].info.isDummyRecipe=true
    data[205].info.isRecraft=true
    data[206].info.maxQuality=3
    data[207].schematic.reagentSlotSchematics[1].reagents[2]={itemID=766}
    data[208].schematic.reagentSlotSchematics[1].reagents[1]={currencyID=1}
    data[209].schematic.recipeType=3
    local lists={[186]={101},[202]={201,202,203,204,205,206,207,208,209,301},[185]={401}}
    local reads=0
    C_TradeSkillUI={
        IsTradeSkillLinked=function() return linked end,IsTradeSkillGuild=function() return guild end,
        IsTradeSkillGuildMember=function() return member end,IsNPCCrafting=function() return npc end,
        IsTradeSkillReady=function() return ready end,IsDataSourceChanging=function() return changing end,
        GetBaseProfessionInfo=function() return {professionID=current,professionName=names[current]} end,
        GetAllRecipeIDs=function() return lists[current] end,
        GetProfessionInfoByRecipeID=function(id) return {professionID=data[id].owner==185 and 2939 or data[id].owner,parentProfessionID=data[id].owner==185 and 185 or nil} end,
        GetRecipeInfo=function(id) reads=reads+1; return data[id].info end,
        GetRecipeSchematic=function(id) return data[id].schematic end,
    }
    local function event(name) C.frame.scripts.OnEvent(C.frame,name) end
    local function tick() clock=clock+.4; setClock(clock); C.frame.scripts.OnUpdate(C.frame,.4) end
    local function sync(id)
        event("TRADE_SKILL_CLOSE"); current=id; event("TRADE_SKILL_SHOW"); tick()
        for _=1,20 do if not C.job then break end; tick() end
    end
    setClock(clock); C.Initialize()
    local done,total,available=C.Coverage()
    eq(done,0,"native recipe cache starts empty")
    eq(total,3,"primary and secondary crafting professions are discovered")
    yes(available,"own professions are available without another addon")
    eq(C.Complete(),false,"unopened recipe lists are not considered complete")
    eq(C.Schedule(true),false,"manual read needs an open native profession")
    sync(186)
    local profile=C.Profile()
    yes(profile.professions[186].recipes[101],"opening own Smelting records its learned recipe")
    eq(profile.professions[186].partial,false,"complete native snapshot is marked complete")
    sync(202)
    eq(#C.ForItem(2770),3,"harvested ore links to smelting and own engineering recipes")
    eq(C.ForItem(2770)[2].route,"chain","ore-to-bar-to-engineering route is recognized")
    eq(C.ForItem(2770)[3].route,"direct","direct second-profession use is retained")
    eq(#C.ForItem(765),0,"unlearned, dummy, recraft, variable and currency recipes are excluded")
    eq(#profile.professions[202].recipes[202].reagents,1,"optional reagent is excluded and duplicate inputs are combined")
    eq(profile.professions[202].recipes[202].reagents[1].quantity,3,"duplicate fixed input quantities are summed")
    eq(profile.professions[202].recipes[301],nil,"recipe from another profession cannot leak into the open profession")
    eq(profile.professions[202].partial,false,"foreign recipes do not make a complete own snapshot partial")
    sync(185)
    yes(profile.professions[185].recipes[401],"secondary Cooking recipes normalize to their learned base profession")
    yes(C.Complete(),"all three own snapshots are complete")
    eq(C.BagCrafts(profile.professions[202].recipes[201]),2,"bag estimate uses direct components, without auto-crafting intermediates")
    eq(C.Price,nil,"no auction valuation entry point remains")
    eq(C.Money,nil,"no financial formatting entry point remains")
    ready=false; sync(202)
    yes(profile.professions[202].recipes[201],"readable recipes do not depend on the native rank-bar readiness flag")
    ready=true
    local allIDs=C_TradeSkillUI.GetAllRecipeIDs
    C_TradeSkillUI.GetAllRecipeIDs=nil
    C_TradeSkillUI.GetFilteredRecipeIDs=function() return current==202 and {201} or lists[current] end
    sync(202)
    yes(profile.professions[202].recipes[201],"Forever's native filtered recipe list is supported without GetAllRecipeIDs")
    yes(profile.professions[202].recipes[202],"filtered views recheck and preserve earlier own learned recipes")
    yes(profile.professions[202].partial,"filtered list never claims exhaustive coverage")
    eq(C.Complete(),false,"filtered coverage does not invent an exact zero for unseen links")
    eq(C.pendingAt,nil,"a healthy filtered snapshot does not cause repeated load retries")
    done,total=C.Coverage(); eq(done,3,"remembered professions remain counted when their lists are filtered")
    C_TradeSkillUI.GetAllRecipeIDs=allIDs
    local owner=C_TradeSkillUI.GetProfessionInfoByRecipeID
    C_TradeSkillUI.GetProfessionInfoByRecipeID=nil
    C_TradeSkillUI.GetTradeSkillLineForRecipe=function(id) return data[id].owner end
    sync(202)
    yes(profile.professions[202].recipes[201],"legacy profession-owner resolver remains usable")
    C_TradeSkillUI.GetProfessionInfoByRecipeID=owner
    local nativeShown=true
    ProfessionsFrame={IsShown=function() return nativeShown end}
    event("TRADE_SKILL_CLOSE"); tick()
    yes(C.open,"a visible native profession is noticed even without a show event")
    tick(); yes(profile.professions[202].recipes[201],"native window visibility can drive recipe capture")
    nativeShown=false; tick(); eq(C.open,false,"native window hiding cancels recipe capture")
    ProfessionsFrame=nil
    -- Linked/guild/NPC/changing data sources are never imported.
    for _,which in ipairs({"linked","guild","guildmember","npc","changing"}) do
        linked,guild,member,npc,changing=which=="linked",which=="guild",which=="guildmember",which=="npc",which=="changing"
        local before=profile.professions[186]; sync(186)
        eq(profile.professions[186],before,"unsafe source leaves own cache untouched: "..which)
    end
    linked,guild,member,npc,changing,ready=false,false,false,false,false,true
    local before=profile.professions[186]
    lists[186]={}; sync(186)
    eq(profile.professions[186],before,"empty loading list does not erase remembered recipes")
    lists[186]={101}
    local savedInfo=data[101].info; data[101].info=nil; sync(186)
    yes(profile.professions[186].recipes[101],"partial native load preserves previously known recipe")
    yes(profile.professions[186].partial,"partial load remains explicit")
    eq(C.Complete(),false,"partial data do not promise a complete recipe count")
    data[101].info=savedInfo; data[101].schematic.outputItemID=nil; sync(186)
    yes(profile.professions[186].recipes[101],"a temporarily missing output item cannot erase a known recipe")
    yes(profile.professions[186].partial,"pending output data remain explicitly incomplete")
    data[101].schematic.outputItemID=2840
    data[101].info={learned=false}; sync(186)
    eq(profile.professions[186].recipes[101],nil,"an explicitly unlearned recipe is removed")
    data[101].info=savedInfo; sync(186)
    yes(profile.professions[186].recipes[101],"a newly learned recipe can be captured again")
    -- Saved recipes survive initialization and remain isolated by GUID.
    local loadingProfessions=GetProfessions
    GetProfessions=function() return nil end
    C.Initialize()
    yes(profile.professions[186].recipes[101],"empty early-login profession APIs cannot erase the saved cache")
    eq(#C.ForItem(2770),0,"an unavailable active profession is not used while the login data load")
    GetProfessions=loadingProfessions
    C.Initialize(); yes(C.Profile().professions[186].recipes[101],"reload preserves this character's own snapshot")
    guid="Player-crafting-other"; C.Initialize()
    eq(next(C.Profile().professions),nil,"another character cannot see the previous character's recipes")
    guid="Player-crafting"; C.Initialize()
    eq(#C.ForItem(2770),3,"returning to the owner restores remembered links")
    event("TRADE_SKILL_CLOSE"); event("NEW_RECIPE_LEARNED")
    yes(profile.professions[202].stale,"learning with the window closed requests a later refresh")
    eq(C.Complete(),false,"stale recipe coverage is not presented as complete")
    sync(186); sync(202); sync(185)
    yes(C.Complete(),"opening each profession refreshes stale coverage")
    -- Larger native lists are processed in bounded batches and committed atomically.
    local originalList=lists[202]
    lists[202]={}
    for i=1,31 do local id=500+i; data[id]=recipe(id,202,1000+i,{slot(2770,1,true)}); lists[202][i]=id end
    before=profile.professions[202]; reads=0
    event("TRADE_SKILL_CLOSE"); current=202; event("TRADE_SKILL_SHOW"); tick()
    eq(reads,25,"only twenty-five recipes are inspected in one update")
    eq(profile.professions[202],before,"in-progress batch is not published as a full snapshot")
    event("TRADE_SKILL_CLOSE"); tick()
    eq(profile.professions[202],before,"closing the profession cancels an unfinished scan")
    sync(202)
    local count=0; for _ in pairs(profile.professions[202].recipes) do count=count+1 end
    eq(count,31,"remaining batch completes and commits every recipe")
    before=profile.professions[202]
    event("TRADE_SKILL_CLOSE"); current=202; event("TRADE_SKILL_SHOW"); tick()
    current=186; tick()
    eq(profile.professions[202],before,"a data-source switch cannot commit a mixed profession snapshot")
    lists[202]=originalList; sync(202)
    active[2]=nil; event("SKILL_LINES_CHANGED")
    eq(profile.professions[202],nil,"unlearning the other profession prunes its saved recipes")
    eq(#C.ForItem(2770),1,"unlearned engineering chains no longer appear")
    active[2]=202; C.Prune()
    eq(C.Complete(),false,"relearning a profession cannot silently resurrect its old snapshot")
    sync(202)
    yes(profile.professions[202].recipes[201],"relearned profession is read from the native UI again")
    -- Restricted APIs fail closed without losing the saved data.
    local savedProfessions=GetProfessions
    GetProfessions=function() return secret end
    eq(C.Active(),nil,"restricted profession indices are not inspected")
    before=profile.professions[202]; sync(202)
    eq(profile.professions[202],before,"restricted data never erase a valid snapshot")
    GetProfessions=savedProfessions
    event("TRADE_SKILL_CLOSE"); C_TradeSkillUI=nil
    eq(C.Schedule(true),false,"missing native profession API leaves manual action safe")
    GetItemCount=function() return secret end
    eq(C.BagCrafts(before.recipes[201]),nil,"restricted bags stay unknown")
    event("TRADE_SKILL_CLOSE")
    for k,v in pairs(old) do _G[k]=v[1] end
    RecolteDB.crafting=priorCache; C.Invalidate()
end
