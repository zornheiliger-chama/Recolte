local _, R = ...
local E = { states = {}, lastAlert = -math.huge }
R.Engine = E

function E.LeaveAll()
    for _, s in pairs(E.states) do s.inside, s.announced = false, false end
end

function E.Arrive(key, now)
    local s = E.states[key] or {}
    E.states[key] = s
    s.arrived, s.announced, s.last, s.seen = true, true, now, now
end

function E.Skip(key, now)
    if type(key) ~= "string" then return end
    local s = E.states[key] or {}
    E.states[key] = s
    s.announced, s.last, s.seen = true, now, now
end

-- Selection and cooldowns are independent of UI and game APIs.
function E.Evaluate(nodes, now, canShow, manual)
    local settings, chosen, seen = R.settings, nil, {}
    for _, node in ipairs(nodes) do
        if type(node.key) == "string" and R.Number(node.distance) and node.distance >= 0 then
            seen[node.key] = true
            local s = E.states[node.key] or { last = -math.huge }
            E.states[node.key], s.seen = s, now
            if node.distance <= R.arrivalRadius then
                if not s.arrived then E.Arrive(node.key, now) end
            elseif s.arrived and node.distance > R.arrivalRelease then
                s.arrived, s.announced = false, false
            end
            if node.distance <= settings.radius then s.inside = true
            elseif node.distance > settings.radius + 12 then s.inside, s.announced = false, false end
            if node.distance <= settings.radius and not s.arrived and not s.announced and now - s.last >= settings.cooldown then
                if not chosen or node.distance < chosen.distance or (node.distance == chosen.distance and node.key < chosen.key) then chosen = node end
            end
        end
    end
    for key, s in pairs(E.states) do
        if not seen[key] then s.inside, s.announced = false, false end
        if now - (s.seen or now) > math.max(1800, settings.cooldown * 2) then E.states[key] = nil end
    end
    if not chosen or not canShow or (not manual and now - E.lastAlert < (R.alertSpacing or .35)) then return nil end
    -- Only the displayed target is consumed. Every handoff selects from the
    -- current snapshot, so departed or filtered points cannot form a stale queue.
    local state = E.states[chosen.key]
    state.last, state.announced = now, true
    E.lastAlert = now
    return chosen
end
