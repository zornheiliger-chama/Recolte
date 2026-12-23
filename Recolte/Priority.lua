local _, R = ...
local P = { cache = {}, attempted = {}, requested = {} }
R.Priority = P

-- Primary gathered items for Forever's original-world nodes. Bonus loot does
-- not raise a node's quality: a rare gem does not make every ore vein rare.
P.items = {
    ["Herb Gathering"] = {
        [401]=2447, [402]=765, [403]=2449, [404]=785, [405]=2450,
        [407]=3820, [408]=2453, [409]=3355, [410]=3369, [411]=3356,
        [412]=3357, [413]=3818, [414]=3821, [415]=3358, [416]=3819,
        [417]=4625, [418]=8831, [420]=8836, [421]=8838, [422]=8839,
        [423]=8845, [424]=8846, [425]=13464, [426]=13463,
        [427]=13465, [428]=13466, [429]=13467, [431]=13468,
    },
    Mining = {
        [201]=2770, [202]=2771, [203]=2772, [204]=2775, [205]=2776,
        [206]=3858, [207]=3858, [208]=7911, [209]=2775, [210]=2776,
        [211]=7911, [212]=10620, [213]=10620, [214]=10620, [215]=10620,
        [217]=11370, [218]=4278, [219]=3340, [220]=5833,
    },
}
-- Known uncommon primary materials keep the intended order while the client
-- item cache is loading. Readable client metadata always takes precedence.
local uncommon = { [13468]=true, [2775]=true, [2776]=true, [7911]=true }
local colors = {
    [0]={.62,.62,.62}, [1]={1,1,1}, [2]={.12,1,0},
    [3]={0,.44,.87}, [4]={.64,.21,.93}, [5]={1,.5,0},
}

function P.Valid(quality)
    return R.Number(quality) and quality >= 0 and quality <= 5 and quality == math.floor(quality)
end

function P.Quality(kind, nodeID)
    local itemID = R.Number(nodeID) and P.items[kind] and P.items[kind][nodeID]
    if not itemID then return 1, nil end
    if P.cache[itemID] ~= nil then return P.cache[itemID], itemID end
    local now = R.Now()
    if not P.attempted[itemID] or now - P.attempted[itemID] >= 5 then
        P.attempted[itemID] = now
        local _, _, quality = R.Call(C_Item and C_Item.GetItemInfo or GetItemInfo, itemID)
        if P.Valid(quality) then P.cache[itemID] = quality; return quality, itemID end
        if not P.requested[itemID] and C_Item and type(C_Item.RequestLoadItemDataByID) == "function" then
            P.requested[itemID] = true
            R.Call(C_Item.RequestLoadItemDataByID, itemID)
        end
    end
    return uncommon[itemID] and 2 or 1, itemID
end

function P.Loaded(itemID, success)
    if not R.Number(itemID) or not R.Plain(success) or success ~= true then return false end
    if not P.requested[itemID] and not P.attempted[itemID] then return false end
    P.cache[itemID], P.attempted[itemID] = nil, nil
    return true
end

function P.Rank(node)
    if P.Valid(node.quality) then return node.quality end
    return P.Quality(node.kind, node.nodeID)
end

function P.Before(node, other)
    if not other then return true end
    local ga, gb = R.Growth.Rank(node), R.Growth.Rank(other)
    if ga ~= gb then return ga > gb end
    if not not node.live ~= not not other.live then return not not node.live end
    local a, b = P.Rank(node), P.Rank(other)
    if a ~= b then return a > b end
    if node.distance ~= other.distance then return node.distance < other.distance end
    return node.key < other.key
end

function P.Promotes(node, current)
    if not current or node.key == current.key then return false end
    local a, b = R.Growth.Rank(node), R.Growth.Rank(current)
    if a ~= b then return a > b end
    if not not node.live ~= not not current.live then return not not node.live end
    if node.live and current.live then return true end
    return not current.live and P.Rank(node) > P.Rank(current)
end

function P.Color(node)
    return unpack(colors[P.Rank(node)] or colors[1])
end
