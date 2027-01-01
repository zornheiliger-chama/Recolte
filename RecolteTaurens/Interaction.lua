local _, R = ...
local I = {}
R.Interaction = I

function I.Same(a, b)
    return a == b or (type(a) == "string" and type(b) == "string" and tonumber(a) ~= nil and tonumber(a) == tonumber(b))
end
local function available()
    return C_CVar and type(C_CVar.GetCVar) == "function" and type(C_CVar.SetCVar) == "function"
end
local function copy(t)
    local result = {}
    if type(t) == "table" then for k, v in pairs(t) do result[k] = v end end
    return result
end
local function write(key, value)
    local ok = pcall(C_CVar.SetCVar, key, value)
    return ok and I.Same(R.Call(C_CVar.GetCVar, key), value)
end

-- Explicit user actions only. Preflight every group before the first write;
-- repair can add a missing CVar to an old backup without losing the originals.
function I.Apply(groups)
    if R.Call(InCombatLockdown) or not available() then return false end
    local operations, backups, applied = {}, {}, {}
    for _, group in ipairs(groups) do
        local saved = RecolteTaurensDB[group.backup]
        local oldApplied = RecolteTaurensDB[group.backup .. "Applied"]
        if saved ~= nil and type(saved) ~= "table" or oldApplied ~= nil and type(oldApplied) ~= "table" then return false end
        backups[group.backup], applied[group.backup] = copy(saved), copy(oldApplied)
        for key, desired in pairs(group.values) do
            local current = R.Call(C_CVar.GetCVar, key)
            if type(current) ~= "string" or current == "" then return false end
            local old = backups[group.backup][key]
            if old ~= nil and type(old) ~= "string" then return false end
            backups[group.backup][key] = old or current
            applied[group.backup][key] = desired
            operations[#operations + 1] = { key = key, value = desired, before = current, backup = group.backup }
        end
    end
    table.sort(operations, function(a, b) return a.key < b.key end)
    local attempted, success = {}, true
    for _, op in ipairs(operations) do
        if not I.Same(op.before, op.value) then
            attempted[#attempted + 1] = op
            if not write(op.key, op.value) then success = false; break end
        end
    end
    if not success then
        local restored = true
        for i = #attempted, 1, -1 do
            local op = attempted[i]
            if not I.Same(R.Call(C_CVar.GetCVar, op.key), op.before) and not write(op.key, op.before) then restored = false end
        end
        if restored then return false end -- The prior metadata has not changed.
        -- Keep a recovery backup if even rollback was refused by the client.
        for _, op in ipairs(attempted) do
            applied[op.backup][op.key] = R.Call(C_CVar.GetCVar, op.key) or op.value
        end
    end
    for key, backup in pairs(backups) do
        RecolteTaurensDB[key], RecolteTaurensDB[key .. "Applied"] = backup, applied[key]
    end
    return success
end

function I.Restore(key, expected, legacy)
    if R.Call(InCombatLockdown) or not available() then return false end
    local saved, applied = RecolteTaurensDB[key], RecolteTaurensDB[key .. "Applied"]
    if type(saved) ~= "table" then return false end
    if applied ~= nil and type(applied) ~= "table" then return false end
    local success = true
    for cvar, desired in pairs(expected) do
        local old = saved[cvar]
        if type(old) == "string" then
            local current = R.Call(C_CVar.GetCVar, cvar)
            local ours = applied and applied[cvar] or desired
            local matches = I.Same(current, ours) or (not applied and legacy and I.Same(current, legacy[cvar]))
            if type(current) ~= "string" then success = false
            elseif matches and not I.Same(current, old) and not write(cvar, old) then success = false end
        end
    end
    if success then RecolteTaurensDB[key], RecolteTaurensDB[key .. "Applied"] = nil, nil end
    return success
end
