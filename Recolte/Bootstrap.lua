local addonName, R = ...
local frame = CreateFrame("Frame")
R.eventFrame = frame

local function present(node, current)
    if current and current.key ~= node.key then
        local betterGain = R.Growth.Rank(node) > R.Growth.Rank(current)
        if current.live then
            if betterGain then R.Live.Defer(current) end
        elseif not node.live or betterGain then R.Engine.Defer(current.key) end
    end
    R.Alert.ShowNode(node)
    if node.live then R.Live.Mark(node) end
end

function R.Scan(manual)
    if not R.settings then return end
    -- Independent of banner duration, arrival, next-target selection and cooldown.
    R.Effects.Refresh()
    R.Alert.sourcePresent = false
    local s = R.settings
    if not s.enabled then R.Alert.Hide(); R.SetStatus("PAUSED"); return end
    if s.pauseCombat and R.Call(InCombatLockdown) then R.Alert.Hide(); R.SetStatus("PAUSED_COMBAT"); return end
    if s.pauseInstance and R.Call(IsInInstance) then R.Alert.Hide(); R.SetStatus("PAUSED_INSTANCE"); return end
    if s.pauseFlight and (R.Call(UnitOnTaxi, "player") == true or R.Call(IsFlying) == true) then
        R.Alert.Hide(); R.SetStatus("PAUSED_FLIGHT"); return
    end
    if R.Call(UnitIsDeadOrGhost, "player") then R.Alert.Hide(); R.SetStatus("PAUSED_DEAD"); return end
    if R.Alert.unlocked then return end
    R.Growth.Refresh()
    R.Alert.ClearFiltered()
    local liveOK, live = pcall(R.Live.Pending)
    if not liveOK then R.lastLiveError = type(live) == "string" and R.Plain(live) and live or "Unavailable live data"
    else
        R.lastLiveError = nil
    end
    local ok, nodes, status, count = pcall(R.Source.Snapshot)
    R.Alert.RefreshPresence(ok and nodes or nil, liveOK and R.Live.lastRead or nil)
    local ready, current = R.Alert.CanShowKnown(), R.Alert.PriorityTarget()
    local candidateLive = liveOK and live and (ready or current and R.Priority.Promotes(live, current)) and live or nil
    if not ok then
        R.lastError = R.Plain(nodes) and type(nodes) == "string" and nodes or "Restricted or unknown source error"
        R.SetStatus("ERROR")
        if candidateLive then present(candidateLive, current) end
        return
    end
    R.lastError = nil
    if not nodes then
        R.SetStatus(status)
        if candidateLive then present(candidateLive, current) end
        return
    end
    local nearby = 0
    for _, node in ipairs(nodes) do
        if node.distance <= s.radius and R.Growth.Allowed(node) then nearby = nearby + 1 end
    end
    R.SetStatus(status, count, nearby)
    -- Decide before displaying either candidate: a scan produces one sound.
    -- Progression outranks source confidence; live wins at equal progression.
    local chosen = R.Engine.Evaluate(nodes, R.Now(), ready and not candidateLive, manual == true, candidateLive or current)
    if chosen then present(chosen, current)
    elseif candidateLive then present(candidateLive, current) end
end

function R.Diagnostic()
    local gm, build = R.Source.GetGatherMate(), { R.Call(GetBuildInfo) }
    R.Print("v" .. R.version .. " | client " .. tostring(build[1]) .. " | interface " .. tostring(build[4]))
    R.Print("GatherMate2: " .. tostring(gm ~= nil) .. " | " .. R.StatusText())
    R.Print("radius=" .. tostring(R.settings.radius) .. " m | tracking=" .. tostring(R.settings.trackingOnly)
        .. " | filters=" .. tostring(R.settings.respectFilters) .. " | enabled=" .. tostring(R.settings.enabled)
        .. " | linked=" .. tostring(R.settings.linkTracking))
    if R.lastError then R.Print(R.lastError) end
    local interact = C_CVar and R.Call(C_CVar.GetCVar, "SoftTargetInteract")
    R.Print("live=" .. tostring(R.settings.liveEnabled) .. " | interaction=" .. tostring(interact) .. " | interval=" .. tostring(R.scanInterval))
    if R.lastLiveError then R.Print(R.lastLiveError) end
    R.Print("glow=" .. tostring(R.settings.worldGlow) .. " | style=" .. R.settings.glowStyle .. " | " .. R.L[R.Effects.status or "GLOW_WAITING"])
    for _, key in ipairs({ "SoftTargetInteract", "SoftTargetInteractOnlyInRange", "SoftTargetInteractRange",
        "SoftTargetNameplateInteract", "SoftTargetIconGameObject", "nameplateGameObjectMaxDistance" }) do
        R.Print(key .. "=" .. tostring(C_CVar and R.Call(C_CVar.GetCVar, key)))
    end
    local ok, node = pcall(R.Live.Read)
    local rawName = R.Call(UnitName, "softinteract")
    R.Print("native=" .. (type(rawName) == "string" and rawName or "?") .. " | display=" .. (ok and node and node.name or "?"))
    if R.Effects.lastError then R.Print(R.Effects.lastError) end
end

function R.Initialize()
    if R.initialized then return end
    RecolteDB = type(RecolteDB) == "table" and RecolteDB or {}
    RecolteDB.schema = 1; RecolteDB.settings = R.Validate(RecolteDB.settings)
    R.settings, R.initialized = RecolteDB.settings, true
    R.Session.Initialize()
    R.Crafting.Initialize()
    R.Theme.Initialize()
    R.Minimap.Create()
    R.scanElapsed = 1
    R.Print(R.L.READY)
end

frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("PLAYER_LOGIN")
frame:RegisterEvent("PLAYER_ENTERING_WORLD")
frame:RegisterEvent("ZONE_CHANGED_NEW_AREA")
frame:RegisterEvent("DISPLAY_SIZE_CHANGED")
frame:RegisterEvent("UI_SCALE_CHANGED")
frame:RegisterEvent("MINIMAP_UPDATE_TRACKING")
frame:RegisterEvent("PLAYER_SOFT_INTERACT_CHANGED")
frame:RegisterEvent("GET_ITEM_INFO_RECEIVED")
frame:RegisterEvent("ITEM_DATA_LOAD_RESULT")
frame:RegisterEvent("PLAYER_CONTROL_LOST")
frame:RegisterEvent("PLAYER_CONTROL_GAINED")
frame:RegisterEvent("SKILL_LINES_CHANGED")
-- Some clients omit nameplate events; polling remains available.
pcall(frame.RegisterEvent, frame, "NAME_PLATE_UNIT_ADDED")
pcall(frame.RegisterEvent, frame, "NAME_PLATE_UNIT_REMOVED")
frame:SetScript("OnEvent", function(_, event, name, success)
    if event == "ADDON_LOADED" then
        if name == addonName then R.Initialize() end
    elseif event == "PLAYER_LOGIN" then R.Initialize(); R.Minimap.Create()
    elseif R.initialized then
        if event == "SKILL_LINES_CHANGED" then
            R.Growth.Invalidate(); R.scanElapsed = 1
        elseif event == "GET_ITEM_INFO_RECEIVED" or event == "ITEM_DATA_LOAD_RESULT" then
            if R.Priority.Loaded(name, success) then R.scanElapsed = 1 end
        elseif event == "NAME_PLATE_UNIT_REMOVED" then R.Effects.Refresh(); R.scanElapsed = 1
        elseif event == "NAME_PLATE_UNIT_ADDED" or event == "PLAYER_SOFT_INTERACT_CHANGED" or event == "PLAYER_CONTROL_LOST" or event == "PLAYER_CONTROL_GAINED" then R.Scan()
        elseif event == "MINIMAP_UPDATE_TRACKING" then
            R.Tracking.Active(); R.Scan(); R.Minimap.Update()
            if R.status.key == "NO_TRACKING" then R.Alert.Hide(true) end
        elseif event == "DISPLAY_SIZE_CHANGED" or event == "UI_SCALE_CHANGED" then R.Alert.Place(); R.Minimap.Place()
        else R.Engine.LeaveAll(); R.Alert.Hide(true); R.Effects.Hide("GLOW_WAITING"); R.Minimap.Create(); R.scanElapsed = 1 end
    end
end)
frame:SetScript("OnUpdate", function(_, elapsed)
    if not R.initialized then return end
    R.scanElapsed = (R.scanElapsed or 0) + elapsed
    if R.scanElapsed >= R.scanInterval then R.scanElapsed = 0; R.Scan() end
end)

SLASH_RECOLTE1, SLASH_RECOLTE2 = "/recolte", "/rcl"
SlashCmdList.RECOLTE = function(text)
    if not R.initialized then R.Initialize() end
    local command = (text or ""):lower():match("^%s*(%S+)") or ""
    if command == "effets" or command == "effects" then R.Options.Create(); R.Options.frame:Show(); R.Options.SetTab("effects")
    elseif command == "session" or command == "rapport" then R.Options.Create(); R.Options.frame:Show(); R.Options.SetTab("session")
    elseif command == "test" then R.Alert.Test()
    elseif command == "move" or command == "deplacer" then R.Alert.ToggleMove()
    elseif command == "diag" then R.Scan(); R.Diagnostic()
    elseif command == "interact" or command == "proximite" then R.Live.Setup()
    elseif command == "on" or command == "off" then
        R.SetEnabled(command == "on"); R.Print(R.StatusText())
    else R.Options.Toggle() end
end
function Recolte_OnAddonCompartmentClick() R.Options.Toggle() end
