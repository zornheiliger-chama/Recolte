local _, R = ...
local M = { elapsed = 0 }
R.Minimap = M

function M.Offset(angle, width, height, shape)
    local radians = angle * math.pi / 180
    local x, y = math.cos(radians), math.sin(radians)
    if shape == "SQUARE" then
        local edge = math.max(math.abs(x), math.abs(y))
        x, y = x / edge, y / edge
    end
    return x * (width / 2 + 5), y * (height / 2 + 5)
end

function M.Place()
    local b = M.button
    -- Let minimap-button collectors control a button they have reparented.
    if not b or b:GetParent() ~= Minimap then return end
    local w, h = Minimap:GetWidth(), Minimap:GetHeight()
    if not R.Number(w) or not R.Number(h) or w <= 0 or h <= 0 then return end
    local shape = R.Call(GetMinimapShape) or "ROUND"
    local x, y = M.Offset(R.settings.minimapAngle, w, h, shape)
    b:ClearAllPoints(); b:SetPoint("CENTER", Minimap, "CENTER", x, y)
end

function M.Drag()
    if not M.button or M.button:GetParent() ~= Minimap then return end
    local x, y = R.Call(GetCursorPosition)
    local cx, cy = Minimap:GetCenter()
    local scale = Minimap:GetEffectiveScale()
    if not R.Number(x) or not R.Number(y) or not R.Number(cx) or not R.Number(cy) or not R.Number(scale) or scale <= 0 then return end
    local dx, dy = x / scale - cx, y / scale - cy
    if dx == 0 and dy == 0 then return end
    R.settings.minimapAngle = (math.atan2(dy, dx) * 180 / math.pi) % 360
    M.Place()
end

function M.Tooltip()
    if not M.button or not GameTooltip then return end
    GameTooltip:SetOwner(M.button, "ANCHOR_LEFT")
    GameTooltip:SetText(R.L.NAME .. " · " .. R.version)
    GameTooltip:AddLine(R.StatusText(), .85, .85, .85, true)
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine(R.settings.enabled and R.L.MINIMAP_DISABLE or R.L.MINIMAP_ENABLE, 1, .82, .35)
    GameTooltip:AddLine(R.L.MINIMAP_OPTIONS, 1, 1, 1)
    GameTooltip:AddLine(R.L.MINIMAP_DRAG, .7, .8, .8)
    if R.settings.linkTracking then GameTooltip:AddLine(R.L.MINIMAP_LINKED, .5, .85, .7, true) end
    GameTooltip:Show()
end

function M.Update()
    local b = M.button
    if not b or not R.settings then return end
    local active = R.Tracking.Active()
    local scanning = R.settings.enabled and R.status.key == "ACTIVE"
    b.icon:SetTexture(active and active.Mining and "Interface\\Icons\\Trade_Mining" or "Interface\\Icons\\Trade_Herbalism")
    b.icon:SetDesaturated(not scanning)
    local r, g, blue = .95, .7, .25
    local text = "..."
    if not R.settings.enabled then r, g, blue, text = .95, .35, .3, "OFF"
    elseif scanning then r, g, blue, text = .35, .9, .65, "ON" end
    b.badge:SetText(text); b.badge:SetTextColor(r, g, blue)
    b.icon:SetVertexColor(R.settings.enabled and 1 or .6, R.settings.enabled and 1 or .6, R.settings.enabled and 1 or .6)
    if R.Alert then R.Alert.UpdateControls() end
    if M.hovered then M.Tooltip() end
end

function M.Create()
    if M.button then return M.button end
    if not Minimap or not R.settings then return nil end
    local b = CreateFrame("Button", "RecolteMinimapButton", Minimap)
    M.button = b
    b:SetSize(32, 32); b:SetFrameStrata("MEDIUM"); b:SetFrameLevel(Minimap:GetFrameLevel() + 8)
    b:EnableMouse(true); b:SetClampedToScreen(true)
    b:RegisterForClicks("LeftButtonUp", "RightButtonUp"); b:RegisterForDrag("LeftButton")
    b:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight", "ADD")
    b.background = b:CreateTexture(nil, "BACKGROUND")
    b.background:SetColorTexture(0, 0, 0, .9); b.background:SetSize(22, 22); b.background:SetPoint("TOPLEFT", 6, -4)
    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetSize(20, 20); b.icon:SetPoint("TOPLEFT", 7, -5); b.icon:SetTexCoord(.07, .93, .07, .93)
    b.border = b:CreateTexture(nil, "OVERLAY")
    b.border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder"); b.border:SetSize(54, 54); b.border:SetPoint("TOPLEFT")
    b.badge = b:CreateFontString(nil, "OVERLAY")
    b.badge:SetFont(STANDARD_TEXT_FONT, 9, "OUTLINE"); b.badge:SetPoint("BOTTOM", b, "BOTTOM", 1, -3)
    b:SetScript("OnEnter", function() M.hovered = true; M.Tooltip() end)
    b:SetScript("OnLeave", function() M.hovered = false; if GameTooltip then GameTooltip:Hide() end end)
    b:SetScript("OnHide", function()
        if M.hovered and GameTooltip then GameTooltip:Hide() end
        M.hovered, M.dragging = false, false
    end)
    b:SetScript("OnClick", function(_, mouseButton)
        if M.dragging or R.Now() < (M.ignoreClickUntil or -1) then return end
        R.HandleControlClick(mouseButton)
    end)
    b:SetScript("OnDragStart", function()
        M.dragging = true; M.hovered = false; if GameTooltip then GameTooltip:Hide() end; M.Drag()
    end)
    b:SetScript("OnDragStop", function()
        M.dragging = false; M.ignoreClickUntil = R.Now() + .2; R.Validate(R.settings)
    end)
    b:SetScript("OnUpdate", function(_, elapsed)
        if M.dragging then M.Drag(); return end
        M.elapsed = M.elapsed + elapsed
        if M.elapsed >= 1 then M.elapsed = 0; M.Place() end
    end)
    M.Place(); M.Update()
    return b
end
