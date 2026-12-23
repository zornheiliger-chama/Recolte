local _, R = ...
local G = { skills = {}, complete = false, nextRead = 0 }
R.Growth = G
G.lines = { ["Herb Gathering"] = 182, Mining = 186 }

-- Required ranks for catalogued original-world GatherMate nodes. The colour
-- bands are estimates from known gathering thresholds, not a server guarantee.
G.required = {
    ["Herb Gathering"] = {
        [401]=1, [402]=1, [403]=15, [404]=50, [405]=70, [407]=85,
        [408]=100, [409]=115, [410]=120, [411]=125, [412]=150,
        [413]=160, [414]=170, [415]=185, [416]=195, [417]=205,
        [418]=210, [420]=220, [421]=230, [422]=235, [423]=245,
        [424]=250, [425]=260, [426]=270, [427]=280, [428]=285,
        [429]=290, [431]=300,
    },
    Mining = {
        [201]=1, [202]=65, [203]=125, [204]=75, [205]=155,
        [206]=175, [207]=175, [208]=230, [209]=75, [210]=155,
        [211]=230, [212]=275, [213]=245, [214]=245, [215]=275,
        [217]=230, [218]=75, [219]=65, [220]=150,
    },
}
G.colors = {
    ORANGE={1,.5,.1}, YELLOW={1,.86,.12}, GREEN={.25,.85,.25}, GRAY={.64,.66,.69},
    CAPPED={.64,.66,.69}, BLOCKED={1,.3,.3}, UNLEARNED={1,.3,.3}, UNKNOWN={.64,.66,.69},
}
local order = {ORANGE=3,YELLOW=2,GREEN=1,GRAY=0,CAPPED=0,UNKNOWN=-1,BLOCKED=-2,UNLEARNED=-2}

function G.Invalidate() G.nextRead = 0 end

function G.Refresh()
    local now = R.Now()
    if now < G.nextRead then return end
    G.nextRead, G.skills, G.complete = now + 1, {}, false
    if type(GetProfessions) ~= "function" or type(GetProfessionInfo) ~= "function" then return end
    local ok, first, second = pcall(GetProfessions)
    if not ok or not R.Plain(first) or not R.Plain(second) then return end
    G.complete = true
    -- pairs preserves a second profession when the first slot is nil.
    for _, index in pairs({first, second}) do
        if R.Number(index) then
            local read, _, _, rank, cap, _, _, line, bonus = pcall(GetProfessionInfo, index)
            if read and R.Number(line) and R.Number(rank) and rank >= 0 and R.Number(cap) and cap > 0
                and R.Plain(bonus) and (bonus == nil or R.Number(bonus)) then
                G.skills[line] = {rank=rank,cap=cap,bonus=bonus or 0}
            else G.complete = false end
        else G.complete = false end
    end
end

function G.Assess(node, preview)
    G.Refresh()
    local kind = node and node.kind
    local need = node and R.Number(node.nodeID) and G.required[kind] and G.required[kind][node.nodeID]
    local line = G.lines[kind]
    local skill = line and G.skills[line]
    if preview and node and node.gainDemo then skill = node.gainDemo end
    local result = {kind=kind,required=need,status="UNKNOWN"}
    if not need then result.reason="NODE"
    elseif not skill then result.status=G.complete and "UNLEARNED" or "UNKNOWN"; result.reason="PROFESSION"
    else
        result.rank, result.cap, result.bonus = skill.rank, skill.cap, skill.bonus or 0
        local effective = skill.rank + (skill.bonus or 0)
        if effective < need then result.status="BLOCKED"
        elseif skill.rank >= skill.cap then result.status="CAPPED"
        else
            -- Starting nodes use the known 1 / 25 / 50 / 100 boundaries.
            local base = need == 1 and 0 or need
            if skill.rank >= base + 100 then result.status="GRAY"
            elseif skill.rank >= base + 50 then result.status="GREEN"
            elseif skill.rank >= base + 25 then result.status="YELLOW"
            else result.status="ORANGE" end
        end
    end
    result.order = order[result.status]
    return result
end

function G.Rank(node) return G.Assess(node).order end

function G.Allowed(node)
    return not R.settings.gainOnly or G.Rank(node) > 0
end

function G.Title(result)
    if result.order > 0 then return R.L.GAIN_POSSIBLE end
    return R.L["GAIN_" .. result.status] or R.L.GAIN_UNKNOWN
end

function G.Summary(result)
    if result.rank and result.cap then
        if result.status == "BLOCKED" then return string.format(R.L.GAIN_REQUIRED, result.required) end
        return string.format(R.L.GAIN_SUMMARY, R.L["GAIN_COLOR_" .. result.status] or R.L.GAIN_COLOR_GRAY, result.rank, result.cap)
    end
    return result.reason == "NODE" and R.L.GAIN_NODE_UNKNOWN or R.L.GAIN_SKILL_UNKNOWN
end

function G.Progress(result)
    if result.rank and result.cap then return string.format(R.L.GAIN_PROGRESS, result.rank, result.cap) end
    return R.L.GAIN_PROGRESS_UNKNOWN
end

function G.Profession(kind)
    return kind == "Mining" and R.L.MINING or kind == "Herb Gathering" and R.L.HERBALISM or R.L.GAIN_PROFESSION
end
