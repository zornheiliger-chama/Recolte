local _, R = ...
local E = { states = {}, lastAlert = -math.huge }
R.Engine = E

function E.LeaveAll()
    for _, s in pairs(E.states) do s.inside, s.announced = false, false end
end

-- Selection and cooldowns are independent of UI and game APIs.
function E.Evaluate(nodes, now, canShow)
    local settings, chosen, seen, eligible = R.settings, nil, {}, {}
    for _, node in ipairs(nodes) do
        if type(node.key) == "string" and R.Number(node.distance) and node.distance >= 0 then
            seen[node.key] = true
            local s = E.states[node.key] or { last = -math.huge }
            E.states[node.key], s.seen = s, now
            if node.distance <= settings.radius then s.inside = true
            elseif node.distance > settings.radius + 12 then s.inside, s.announced = false, false end
            if node.distance <= settings.radius and not s.announced and now - s.last >= settings.cooldown then
                eligible[#eligible + 1] = node
                if not chosen or node.distance < chosen.distance or (node.distance == chosen.distance and node.key < chosen.key) then chosen = node end
            end
        end
    end
    for key, s in pairs(E.states) do
        if not seen[key] then s.inside, s.announced = false, false end
        if now - (s.seen or now) > math.max(1800, settings.cooldown * 2) then E.states[key] = nil end
    end
    if not chosen then return nil end
    if canShow and now - E.lastAlert < (R.alertSpacing or .35) then return nil end
    -- One wave, one nearest-location alert. Never build a multi-second backlog
    -- behind another banner, a preview, or a confirmed close-range detection.
    for _, node in ipairs(eligible) do
        local state = E.states[node.key]
        state.last, state.announced = now, true
    end
    if not canShow then return nil end
    E.lastAlert = now
    return chosen
end
