local _, R = ...
local A = { unlocked = false }
R.Alert = A
local WHITE = "Interface\\Buttons\\WHITE8X8"

function A.PlaySound()
    if not R.settings.sound then return end
    local kits = SOUNDKIT or {}
    local sounds = { ping=kits.MAP_PING or 3175, raid=kits.RAID_WARNING or 8959, ready=kits.READY_CHECK or 8960 }
    local played = R.Call(PlaySound, sounds[R.settings.soundChoice], "Master")
    if played == false and not A.soundWarning then A.soundWarning = true; R.Print(R.L.SOUND_FAIL) end
end

function A.Place()
    local f = A.frame
    if not f then return end
    local w, h = UIParent:GetWidth(), UIParent:GetHeight()
    local scale = f:GetScale()
    local x, y = (R.settings.posX or .5) * w, (R.settings.posY or .84) * h
    local halfHeight = f:GetHeight() / 2
    local bottom = (halfHeight + (R.settings.direction and 230 or 0)) * scale + 12
    local halfWidth=f:GetWidth()/2
    x = math.max(halfWidth * scale + 12, math.min(w - halfWidth * scale - 12, x))
    y = math.max(bottom, math.min(h - halfHeight * scale - 12, y))
    -- SetPoint offsets are measured in the alert's local units, not its parent's.
    f:ClearAllPoints(); f:SetPoint("CENTER", UIParent, "BOTTOMLEFT", x / scale, y / scale)
end

function A.SavePosition()
    local cx, cy = A.frame:GetCenter()
    local ratio = A.frame:GetEffectiveScale() / UIParent:GetEffectiveScale()
    if not R.Number(cx) or not R.Number(cy) then return end
    R.settings.posX = cx * ratio / UIParent:GetWidth()
    R.settings.posY = cy * ratio / UIParent:GetHeight()
    R.settings=R.Validate(R.settings); RecolteTaurensDB.settings=R.settings; A.Place()
end

function A.ExpiresAt()
    if R.settings.keepVisible and A.sourcePresent and A.currentNode and not A.isTest then return math.huge end
    return math.max(A.started or R.Now(),A.arrivedAt or 0)+R.settings.duration
end
function A.RefreshPresence(nodes)
    local current=A.currentNode
    A.sourcePresent=false
    if not current or A.isTest then return end
    for _,node in ipairs(nodes or {}) do
        if node.key==current.key and node.distance<=R.settings.radius+12 then
            current.distance=node.distance;A.sourcePresent=true
            if node.distance<=R.settings.arrivalRadius then
                R.Engine.Arrive(node.key,R.Now())
                -- Leave time to press Collected after reaching the plant.
                if R.settings.pauseAfterCollect then A.arrivedAt=A.arrivedAt or R.Now()
                else A.Dismiss() end
            end
            return
        end
    end
    -- An imported point disappearing (or leaving range) is not a despawn claim.
    A.Hide(true)
end

function A.Dismiss()
    local node = A.currentNode
    if node and not A.isTest then
        R.Engine.Skip(node.key, R.Now())
    end
    if A.unlocked then
        A.unlocked = false; A.frame:StopMovingOrSizing(); A.frame:EnableMouse(false)
    end
    A.controlsPinned, A.holdUntil, A.currentNode, A.arrivedAt = false, nil, nil, nil
    if A.frame then A.frame:Hide() end
    A.UpdateControls()
    if R.Options then R.Options.Refresh() end
end

function A.Next()
    if not A.frame or not A.frame:IsShown() then return false end
    if A.isTest then A.Test(true); return true end
    if not R.settings.enabled then return false end
    A.Dismiss()
    -- This is a deliberate user action: use a fresh snapshot and bypass only
    -- automatic alert spacing, never tracking, category or pause filters.
    R.Scan(true)
    local shown = A.frame:IsShown()
    if not shown and (R.status.key == "ACTIVE" or R.status.key == "EMPTY") then R.Print(R.L.NEXT_EMPTY) end
    return shown
end

function A.CreateNext(parent)
    local b = CreateFrame("Button", nil, parent, "BackdropTemplate")
    A.nextButton = b
    b:SetPoint("BOTTOMRIGHT", -58, 16); b:SetSize(128, 32)
    b.art = b:CreateTexture(nil, "BACKGROUND"); b.art:SetAllPoints(b)
    R.Theme.Asset(b.art, "Button")
    b.text = b:CreateFontString(nil, "OVERLAY")
    R.Theme.Font(b.text, 12); R.Theme.Text(b.text, "text")
    b.text:SetPoint("CENTER", -9, 0); b.text:SetText(R.L.NEXT)
    b.chevrons = {}
    for i, p in ipairs({{-4, -4, 0, 0}, {-4, 4, 0, 0}, {1, -4, 5, 0}, {1, 4, 5, 0}}) do
        local line = b:CreateLine(nil, "OVERLAY")
        line:SetThickness(2); line:SetStartPoint("RIGHT", b, p[1] - 13, p[2]); line:SetEndPoint("RIGHT", b, p[3] - 13, p[4])
        b.chevrons[i] = line
    end
    b:SetScript("OnClick", A.Next)
    b:SetScript("OnEnter", function(self)
        if not GameTooltip then return end
        GameTooltip:SetOwner(self, "ANCHOR_NONE")
        GameTooltip:ClearAllPoints(); GameTooltip:SetPoint("TOP", self, "BOTTOM", 0, -8)
        GameTooltip:SetText(R.L.NEXT_TITLE)
        GameTooltip:AddLine(R.L.NEXT_HELP, .8, .85, .85, true); GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    b:SetScript("OnHide", function() if GameTooltip and GameTooltip:GetOwner() == b then GameTooltip:Hide() end end)
end

function A.ControlTooltip(owner, eye)
    if not GameTooltip then return end
    GameTooltip:SetOwner(owner, "ANCHOR_TOP")
    GameTooltip:SetText(eye and R.L.EYE_TITLE or R.L.CLOSE_ALERT)
    if eye then
        GameTooltip:AddLine(R.settings.enabled and R.L.EYE_DISABLE or R.L.EYE_ENABLE, 1, .82, .35)
        GameTooltip:AddLine(R.L.EYE_HELP, .8, .85, .85, true)
        GameTooltip:AddLine(R.StatusText(), .7, .8, .8, true)
    else GameTooltip:AddLine(R.L.CLOSE_HELP, .8, .85, .85, true) end
    GameTooltip:Show()
end

function A.CreateControls()
    -- This parent remains visible independently of the banner, allowing the eye
    -- to re-enable alerts after it has hidden the resource notification.
    local controls = CreateFrame("Frame", nil, UIParent)
    A.controls = controls
    controls:SetSize(54, 24)
    local function button(x, eye)
        local b = CreateFrame("Button", nil, controls, "BackdropTemplate")
        b:SetPoint("TOPLEFT", x, 0); b:SetSize(24, 24); b:EnableMouse(true)
        b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
        b.art = b:CreateTexture(nil, "BACKGROUND"); b.art:SetAllPoints(b)
        R.Theme.Asset(b.art, "Control")
        b.lines = {}
        local points = eye and {
            { -7, 0, -4, 4 }, { -4, 4, 0, 5 }, { 0, 5, 4, 4 }, { 4, 4, 7, 0 },
            { 7, 0, 4, -4 }, { 4, -4, 0, -5 }, { 0, -5, -4, -4 }, { -4, -4, -7, 0 },
            { 0, -2, 0, 2 },
        } or { { -5, -5, 5, 5 }, { -5, 5, 5, -5 } }
        for i, p in ipairs(points) do
            local line = b:CreateLine(nil, "OVERLAY")
            line:SetThickness(eye and i == 9 and 4 or 2)
            line:SetStartPoint("CENTER", b, p[1], p[2]); line:SetEndPoint("CENTER", b, p[3], p[4])
            b.lines[#b.lines + 1] = line
        end
        if eye then
            b.slash = b:CreateLine(nil, "OVERLAY")
            b.slash:SetThickness(2); b.slash:SetStartPoint("CENTER", b, -7, -7); b.slash:SetEndPoint("CENTER", b, 7, 7)
        end
        b:SetScript("OnClick", function(_, mouseButton)
            if eye then
                if mouseButton == "LeftButton" then A.controlsPinned = true end
                R.HandleControlClick(mouseButton)
                if mouseButton == "LeftButton" and R.settings.enabled and A.sourcePresent and A.currentNode and not A.frame:IsShown() then
                    A.ShowNode(A.currentNode, false, true)
                end
                A.UpdateControls()
            elseif mouseButton == "LeftButton" then A.Dismiss() end
        end)
        b:SetScript("OnEnter", function(self) A.controlHover = self; A.ControlTooltip(self, eye) end)
        b:SetScript("OnLeave", function()
            A.controlHover = nil; if GameTooltip then GameTooltip:Hide() end
        end)
        return b
    end
    A.eyeButton, A.closeButton = button(0, true), button(30, false)
    controls:SetScript("OnHide", function()
        if A.controlHover and GameTooltip then GameTooltip:Hide() end
        A.controlHover = nil
    end)
    controls:Hide()
end

function A.UpdateControls()
    if not A.controls or not A.frame or not R.settings then return end
    local f, controls = A.frame, A.controls
    controls:SetScale(f:GetScale())
    controls:SetFrameStrata(f:GetFrameStrata()); controls:SetFrameLevel(f:GetFrameLevel() + 10)
    controls:ClearAllPoints(); controls:SetPoint("TOPRIGHT", f, "TOPRIGHT", -58, -40)
    local eyeColor = R.settings.enabled and R.Theme.colors.gold or R.Theme.colors.muted
    for _, line in ipairs(A.eyeButton.lines) do line:SetColorTexture(unpack(eyeColor)) end
    A.eyeButton.slash:SetColorTexture(unpack(R.Theme.colors.red)); A.eyeButton.slash:SetShown(not R.settings.enabled)
    for _, line in ipairs(A.closeButton.lines) do line:SetColorTexture(unpack(R.Theme.colors.text)) end
    controls:SetShown(f:IsShown() or A.controlsPinned)
    if A.controlHover and controls:IsShown() then A.ControlTooltip(A.controlHover, A.controlHover == A.eyeButton) end
end

function A.Create()
    if A.frame then return A.frame end
    local T = R.Theme
    local f = CreateFrame("Frame", "RecolteTaurensAlertFrame", UIParent, "BackdropTemplate")
    A.frame = f
    f:SetSize(600, 186); f:SetFrameStrata("HIGH"); f:SetClampedToScreen(true)
    f:SetMovable(true); f:EnableMouse(false); f:RegisterForDrag("LeftButton")
    -- Preserve the upper/lower ornaments, extending only the central leather.
    -- Every line and both action buttons remain above the lower wooden rail.
    f.backgroundSegments={}
    local offset=0
    for _,slice in ipairs({{0,.22,46},{.22,.58,150},{.58,1,88}}) do
        local texture=f:CreateTexture(nil,"BACKGROUND")
        texture:SetPoint("TOPLEFT",-20,12-offset);texture:SetSize(640,slice[3])
        T.Asset(texture,"Banner",true);texture:SetTexCoord(0,1,slice[1],slice[2])
        f.backgroundSegments[#f.backgroundSegments+1]=texture;offset=offset+slice[3]
    end
    f.skinMark = f:CreateTexture(nil, "ARTWORK")
    f.skinMark:SetPoint("LEFT", 21, 4); f.skinMark:SetSize(38, 48)
    f.soberMark = f:CreateFontString(nil, "OVERLAY"); T.Font(f.soberMark, 32); T.Text(f.soberMark, "gold")
    f.soberMark:SetPoint("LEFT", 29, 4); f.soberMark:SetText("R")
    f.iconFrame = CreateFrame("Frame", nil, f, "BackdropTemplate")
    f.iconFrame:SetPoint("LEFT",32,0); f.iconFrame:SetSize(70, 70)
    f.icon = f.iconFrame:CreateTexture(nil, "ARTWORK")
    f.icon:SetPoint("TOPLEFT", 6, -6); f.icon:SetPoint("BOTTOMRIGHT", -6, 6); f.icon:SetTexCoord(.04, .96, .04, .96)
    f.iconBorder = f.iconFrame:CreateTexture(nil, "OVERLAY"); f.iconBorder:SetAllPoints(f.iconFrame)
    T.Asset(f.iconBorder, "IconFrame")
    local function label(size, role)
        local text = f:CreateFontString(nil, "OVERLAY"); T.Font(text, size); T.Text(text, role)
        text:SetJustifyH("LEFT"); text:SetWordWrap(false)
        return text
    end
    f.name = label(26, "text"); f.name:SetPoint("TOPLEFT", 166, -40); f.name:SetSize(320, 32)
    f.detail = label(12, "muted"); f.detail:SetPoint("TOPLEFT", 166, -82); f.detail:SetSize(374, 18)
    f.presence=label(11,"accent"); f.presence:SetPoint("TOPLEFT",166,-108); f.presence:SetSize(230,20)
    f.presence:SetText(R.L.UNVERIFIED)
    f.direction = R.Direction.Create(f)
    A.CreateControls()
    A.CreateNext(f)
    A.collectButton=CreateFrame("Button",nil,f,"BackdropTemplate")
    local collect=A.collectButton
    collect:SetPoint("BOTTOMLEFT",120,16);collect:SetSize(214,32)
    collect.art=collect:CreateTexture(nil,"BACKGROUND");collect.art:SetAllPoints(collect);T.Asset(collect.art,"Button")
    collect.text=collect:CreateFontString(nil,"OVERLAY");T.Font(collect.text,12);T.Text(collect.text,"accent")
    collect.text:SetPoint("CENTER");collect.text:SetText(R.L.COLLECTED)
    collect:SetScript("OnClick",function()
        if A.isTest then R.Print(R.L.COLLECT_PREVIEW) else R.MarkCollected() end
    end)
    collect:SetScript("OnEnter",function(self)
        if not GameTooltip then return end
        GameTooltip:SetOwner(self,"ANCHOR_BOTTOM");GameTooltip:SetText(R.L.COLLECTED)
        GameTooltip:AddLine(R.L.COLLECT_HELP,.8,.85,.85,true);GameTooltip:Show()
    end)
    collect:SetScript("OnLeave",function() if GameTooltip then GameTooltip:Hide() end end)
    f.progress = f:CreateTexture(nil, "OVERLAY"); f.progress:SetColorTexture(1, 1, 1, 1)
    T.Texture(f.progress, "gold"); f.progress:SetPoint("BOTTOMLEFT", 74, 3); f.progress:SetHeight(1.5)
    f:SetScript("OnDragStart", function(self) if A.unlocked then self:StartMoving() end end)
    f:SetScript("OnDragStop", function(self) self:StopMovingOrSizing(); A.SavePosition() end)
    f:SetScript("OnShow", A.UpdateControls)
    f:SetScript("OnHide", function()
        if GameTooltip and (GameTooltip:GetOwner()==A.nextButton or GameTooltip:GetOwner()==A.collectButton) then GameTooltip:Hide() end
        A.UpdateControls()
    end)
    f:SetScript("OnUpdate", function(self, elapsed)
        A.directionElapsed = (A.directionElapsed or 0) + (elapsed or .05)
        if A.directionElapsed >= .05 then A.directionElapsed = 0; A.UpdateDynamic() end
        if A.unlocked then self:SetAlpha(1); f.progress:SetWidth(512); return end
        local now, duration = R.Now(), R.settings.duration
        local t, remaining = now - (A.started or 0), A.ExpiresAt() - now
        if remaining <= 0 then self:Hide(); return end
        local alpha = A.VisualAlpha(t, remaining)
        self:SetAlpha(alpha)
        f.progress:SetWidth(math.max(1, 512 * math.min(1, remaining / duration)))
    end)
    f:Hide(); A.ApplySettings()
    return f
end

function A.VisualAlpha(elapsed, remaining)
    local alpha = math.min(1, math.max(0, elapsed / .18), math.max(0, remaining / .45))
    return alpha
end

function A.ApplySettings()
    if not A.frame then return end
    local f, icon = A.frame, true
    f:SetScale(R.settings.scale); A.Place()
    local crest = R.Theme.icons[R.Theme.current]
    f.skinMark:SetTexture(crest);f.skinMark:Hide();f.soberMark:Hide()
    f.iconFrame:SetShown(icon)
    local start = 120
    local width = 542 - start
    for _, text in ipairs({ f.name, f.detail }) do
        local _, _, _, _, y = text:GetPoint(1)
        text:ClearAllPoints(); text:SetPoint("TOPLEFT", start, y)
    end
    local nameWidth = width - 74
    local presenceWidth = width - A.nextButton:GetWidth() - 16
    f.name:SetWidth(nameWidth); f.detail:SetWidth(width)
    f.presence:ClearAllPoints(); f.presence:SetPoint("TOPLEFT",start,-108)
    f.presence:SetSize(presenceWidth,20)
    R.Theme.Font(f.presence,11)
    if f.presence:GetStringWidth()>presenceWidth then R.Theme.Font(f.presence,10) end
    f.name:SetHeight(32)
    f.name:SetWordWrap(false)
    R.Theme.Font(f.name,26)
    if f.name:GetStringWidth() > nameWidth then R.Theme.Font(f.name,19) end
    if f.name:GetStringWidth() > nameWidth then R.Theme.Font(f.name,16) end
    if f.name:GetStringWidth() > nameWidth then f.name:SetWordWrap(true); f.name:SetHeight(38) end
    f.name:SetTextColor(unpack(R.Theme.colors.text))
    for _, line in ipairs(A.nextButton.chevrons) do line:SetColorTexture(unpack(R.Theme.colors.gold)) end
    A.UpdateDynamic()
    A.UpdateControls()
end

function A.UpdateDynamic()
    if not A.frame or not A.currentNode then return end
    local node, f = A.currentNode, A.frame
    f.name:SetTextColor(unpack(R.Theme.colors.text))
    local distance = R.Direction.Update(f.direction, node)
    if A.unlocked then f.detail:SetText(R.L.DRAG)
    elseif A.isTest then f.detail:SetText(R.L.DEMO_DETAIL)
    else
        distance = distance or node.distance
        f.detail:SetText(R.Number(distance) and string.format(R.L.DISTANCE, math.floor(distance + .5)) or R.L.UNVERIFIED)
    end
    R.Theme.Font(f.detail, 12)
    if f.detail:GetStringWidth() > f.detail:GetWidth() then R.Theme.Font(f.detail, 11) end
    if f.detail:GetStringWidth() > f.detail:GetWidth() then R.Theme.Font(f.detail, 10) end
end

function A.ShowNode(node, test, silent)
    if not test and (node.kind~="Herb Gathering" or not R.Eligibility.Check()) then return false end
    local f = A.Create()
    -- Keep tests and the movable preview visible above the settings window.
    f:SetFrameStrata(test and "TOOLTIP" or "HIGH")
    A.currentNode, A.controlsPinned, A.isTest, A.arrivedAt = node, false, test, nil
    f.name:SetText(node.name or R.L.RESOURCE)
    f.icon:SetTexture(node.icon or "Interface\\Icons\\Trade_Herbalism")
    f.detail:SetText(A.unlocked and R.L.DRAG or test and R.L.DEMO_DETAIL
        or R.Number(node.distance) and string.format(R.L.DISTANCE, math.floor(node.distance + .5)) or R.L.UNVERIFIED)
    A.ApplySettings()
    A.started, A.isTest = R.Now(), test
    A.sourcePresent = not test
    A.holdUntil = not test and R.Now() + 1.5 or nil
    A.UpdateDynamic()
    f:SetAlpha(A.unlocked and 1 or 0); f:Show()
    A.UpdateControls()
    if not silent then A.PlaySound() end
    return true
end

function A.Test(silent)
    A.ShowNode({ name=R.L.LOTUS, icon="Interface\\Icons\\INV_Misc_Herb_BlackLotus", directionDemo=true,
        kind="Herb Gathering",nodeID=431,distance=65 },true,silent)
end
function A.IsBusy() return A.unlocked or A.frame and A.frame:IsShown() end
function A.CanShowKnown()
    if A.unlocked then return false end
    if not A.frame or not A.frame:IsShown() then return true end
    if R.Now() >= A.ExpiresAt() then A.frame:Hide(); return true end
    return false
end
function A.Hide(force)
    if A.frame and not A.unlocked and (force or not A.isTest) then A.frame:Hide() end
end
function A.ResetPosition()
    R.settings.posX,R.settings.posY=nil,nil
    R.SettingsChanged(); A.Test(true)
end
function A.ToggleMove()
    A.Create(); A.unlocked = not A.unlocked
    A.frame:EnableMouse(A.unlocked)
    if A.unlocked then A.Test(true) else A.frame:StopMovingOrSizing(); A.frame:Hide() end
    if R.Options then R.Options.Refresh() end
end
