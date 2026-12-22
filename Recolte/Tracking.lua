local _, R = ...
local T = {}
R.Tracking = T

function T.Read()
    local count = C_Minimap and R.Call(C_Minimap.GetNumTrackingTypes)
    if not R.Number(count) then return nil end
    local herbName = C_Spell and R.Call(C_Spell.GetSpellName, 2383)
    local oreName = C_Spell and R.Call(C_Spell.GetSpellName, 2580)
    local slots = {}
    for i = 1, math.min(count, 100) do
        local info = R.Call(C_Minimap.GetTrackingInfo, i)
        if type(info) ~= "table" then return nil end
        local id = R.Plain(info.spellID) and info.spellID
        local name = R.Plain(info.name) and info.name
        local kind
        if id == 2383 or (herbName and name == herbName) then kind, id = "Herb Gathering", 2383 end
        if id == 2580 or (oreName and name == oreName) then kind, id = "Mining", 2580 end
        if kind then
            if not R.Plain(info.active) or type(info.active) ~= "boolean" then return nil end
            slots[#slots + 1] = { index = i, kind = kind, spellID = id, active = info.active }
        end
    end
    return slots
end

function T.Allowed(kind)
    return kind == "Mining" and R.settings.ore or kind == "Herb Gathering" and R.settings.herbs
end

function T.Active()
    local slots = T.Read()
    if not slots then return nil end
    local active = {}
    for _, slot in ipairs(slots) do
        if slot.active then
            active[slot.kind] = true
            if T.Allowed(slot.kind) then T.lastSpell = slot.spellID end
        end
    end
    return active
end

function T.SetNative(on)
    -- Never queue a tracking change for later: the user's next click can retry.
    if R.Call(InCombatLockdown) then return false, "TRACKING_COMBAT" end
    if not C_Minimap or type(C_Minimap.SetTracking) ~= "function" then return false, "TRACKING_API" end
    local slots = T.Read()
    if not slots then return false, "TRACKING_API" end
    local preferred, first
    for _, slot in ipairs(slots) do
        if T.Allowed(slot.kind) then
            first = first or slot
            if slot.spellID == T.lastSpell then preferred = slot end
            if slot.active then
                T.lastSpell = slot.spellID
                if on then return true end -- Preserve the native selection, including both if the client allows it.
            end
        end
    end
    if on then
        local target = preferred or first
        if not target then return false, "TRACKING_NONE" end
        local ok = pcall(C_Minimap.SetTracking, target.index, true)
        if not ok then return false, "TRACKING_API" end
        T.lastSpell = target.spellID
    else
        for _, slot in ipairs(slots) do
            if T.Allowed(slot.kind) and slot.active then
                local ok = pcall(C_Minimap.SetTracking, slot.index, false)
                if not ok then return false, "TRACKING_API" end
            end
        end
    end
    return true
end
