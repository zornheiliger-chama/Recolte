return function(R, eq, yes, near, setClock, secret, gm)
    local P, E, A = R.Priority, R.Engine, R.Alert
    local oldAPI, oldGlobal = C_Item, GetItemInfo
    local cache, attempts, requests = P.cache, P.attempted, P.requested
    P.cache, P.attempted, P.requested = {}, {}, {}
    C_Item, GetItemInfo = nil, nil
    setClock(5000)
    eq(P.Quality("Herb Gathering", 431), 2, "Black Lotus is uncommon while metadata loads")
    eq(P.Quality("Herb Gathering", 426), 1, "Dreamfoil is common")
    eq(P.Quality("Mining", 204), 2, "Silver Vein uses uncommon ore")
    eq(P.Quality("Mining", 209), 2, "ooze-covered Silver Vein has the same priority")
    eq(P.Quality("Mining", 203), 1, "Iron Deposit is not confused with Silver Vein")
    eq(P.Quality("Mining", 207), 1, "ooze-covered Mithril is not confused with Truesilver")
    eq(P.Quality("Mining", 208), 2, "Truesilver primary item is uncommon")
    eq(P.Quality("Herb Gathering", 418), 1, "possible Wildvine bonus does not promote Purple Lotus")
    eq(P.Quality("Mining", 215), 1, "possible gem drops do not promote ordinary Thorium Ore")
    eq(P.Quality("Herb Gathering", 99999), 1, "uncatalogued nodes keep neutral priority")
    eq(P.Quality("Mining", secret), 1, "restricted identifier is ignored")
    eq(P.Valid(secret), false, "restricted quality rejected")
    eq(P.Valid(2.5), false, "fractional quality rejected")

    local loads, quality = 0, nil
    C_Item = {GetItemInfo = function(id) return "Resource", "item:" .. id, quality end,
        RequestLoadItemDataByID = function() loads = loads + 1 end}
    P.cache, P.attempted, P.requested = {}, {}, {}
    P.Quality("Herb Gathering", 431); P.Quality("Herb Gathering", 431)
    eq(loads, 1, "uncached item is requested once")
    quality = 1
    R.eventFrame.scripts.OnEvent(R.eventFrame, "ITEM_DATA_LOAD_RESULT", 13468, true)
    eq(P.Quality("Herb Gathering", 431), 1, "actual client quality overrides the fallback")
    quality = 4
    eq(P.Quality("Herb Gathering", 431), 1, "loaded metadata is cached rather than queried each scan")
    R.eventFrame.scripts.OnEvent(R.eventFrame, "GET_ITEM_INFO_RECEIVED", 13468, true)
    eq(P.Quality("Herb Gathering", 431), 4, "item-info event refreshes a cached quality")
    eq(R.scanElapsed, 1, "metadata completion requests a fresh scan")
    eq(P.Loaded(13468, secret), false, "restricted event payload is ignored")
    eq(P.Loaded(13468, false), false, "failed item load is ignored")
    P.cache, P.attempted = {}, {}; quality = secret
    eq(P.Quality("Herb Gathering", 431), 2, "restricted item metadata uses the safe known fallback")
    C_Item, GetItemInfo = nil, nil
    P.cache, P.attempted, P.requested = {}, {}, {}

    R.settings = R.Validate({sound=false, trackingOnly=false, linkTracking=false, radius=120, duration=60})
    E.states, E.lastAlert = {}, -math.huge
    local white = {key="priority:white", kind="Herb Gathering", nodeID=426, name="Dreamfoil", distance=20}
    local green = {key="priority:green", kind="Herb Gathering", nodeID=431, name="Black Lotus", distance=100}
    eq(E.Evaluate({white,green},5000,true), green, "uncommon Lotus wins over a closer common herb")
    E.states, E.lastAlert = {}, -math.huge
    local silver = {key="priority:silver",kind="Mining",nodeID=204,name="Silver",distance=30}
    eq(E.Evaluate({green,silver},5001,true), silver, "equal quality uses nearest distance across both professions")
    E.states, E.lastAlert = {}, -math.huge
    local twin = {key="priority:aaa",quality=2,distance=30}
    eq(E.Evaluate({silver,twin},5002,true), twin, "equal quality and distance have a stable identity tie-break")
    E.states, E.lastAlert = {}, -math.huge
    green.distance = 121
    eq(E.Evaluate({white,green},5003,true), white, "rarity cannot bypass configured radius")
    E.states, E.lastAlert = {}, -math.huge
    green.distance = 8
    eq(E.Evaluate({white,green},5004,true), white, "an already-reached rare point is not reannounced")
    green.distance = 100

    local oldSnapshot, oldPending, oldRead = R.Source.Snapshot, R.Live.Pending, R.Live.lastRead
    local nodes, live = {white}, nil
    R.Source.Snapshot = function() return nodes,"ACTIVE",#nodes end
    R.Live.Pending = function() R.Live.lastRead = live; return nil end
    E.states, E.lastAlert = {}, -math.huge
    A.Dismiss(); setClock(5100); R.Scan()
    eq(A.currentNode.key, white.key, "common route starts when it is the only candidate")
    nodes = {white,green}; setClock(5100.1); R.Scan()
    eq(A.currentNode.key, white.key, "promotion respects automatic alert spacing")
    setClock(5100.4); R.Scan()
    eq(A.currentNode.key, green.key, "rare resource promotes over a maintained common route")
    eq(E.states[white.key].announced, false, "interrupted common route is deferred rather than discarded")
    near(A.frame.name.textColor[1], .12, "uncommon name uses green")
    near(A.frame.name.textColor[2], 1, "uncommon name remains legible")
    A.Next()
    eq(A.currentNode.key, white.key, "Next falls back to the interrupted common route")
    local confirmed = {key="live:priority", name="Confirmed", live=true, quality=1, kind="Mining"}
    live = confirmed; A.ShowNode(confirmed,false,true)
    E.states, E.lastAlert = {}, -math.huge
    setClock(5101); R.Scan()
    eq(A.currentNode.key, confirmed.key, "known rare location never displaces a confirmed live resource")
    A.Test(true); setClock(5102); R.Scan()
    eq(A.isTest, true, "rarity cannot interrupt a fictional preview")
    A.Dismiss()
    R.Source.Snapshot, R.Live.Pending, R.Live.lastRead = oldSnapshot, oldPending, oldRead

    -- Check quality propagation through the actual GatherMate iterator path.
    local herbDB = gm.gmdbs["Herb Gathering"][1426]
    local coordinate = 5600500000
    local oldNode, oldFilter = herbDB[coordinate], R.settings.respectFilters
    herbDB[coordinate], R.settings.respectFilters = 431, false
    local found
    for _, node in ipairs(R.Source.Snapshot()) do if node.nodeID == 431 then found = node end end
    yes(found, "catalogued rare node reaches the actual source snapshot")
    eq(found.quality, 2, "snapshot carries primary resource quality")
    eq(found.itemID, 13468, "snapshot carries the correct gathered item")
    herbDB[coordinate], R.settings.respectFilters = oldNode, oldFilter
    local oldVector, oldFacing = R.Direction.Vector, GetPlayerFacing
    local dx, dy = 0, -100
    R.Direction.Vector = function() return dx,dy end
    GetPlayerFacing = function() return 0 end
    R.settings.direction = true
    local pointer = A.frame.direction
    R.Direction.Update(pointer, {})
    near(pointer.needle.rotation, 0, "HD needle points forward for a northward target")
    dx,dy=100,0; R.Direction.Update(pointer,{})
    near(pointer.needle.rotation, -math.pi/2, "HD needle points right for an eastward target")
    dx,dy=-100,0; R.Direction.Update(pointer,{})
    near(pointer.needle.rotation, math.pi/2, "HD needle points left for a westward target")
    dx,dy=0,100; R.Direction.Update(pointer,{})
    near(math.abs(pointer.needle.rotation), math.pi, "HD needle points behind for a southward target")
    eq(pointer.needle:GetTexture(), R.Theme.assetRoot .. "Arrow.tga", "needle uses one full HD texture")
    R.Direction.Vector, GetPlayerFacing = oldVector, oldFacing
    P.cache, P.attempted, P.requested = cache, attempts, requests
    C_Item, GetItemInfo = oldAPI, oldGlobal
end
