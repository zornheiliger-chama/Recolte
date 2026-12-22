local _, R = ...
local T = { widgets = setmetatable({}, { __mode = "k" }), colors = {}, current = "Alliance" }
R.Theme = T
T.assetRoot = "Interface\\AddOns\\" .. R.name .. "\\Media\\"

T.icons = {
    Alliance = "Interface\\ICONS\\INV_SideTab_Honor_Alliance_c60",
    Horde = "Interface\\ICONS\\INV_SideTab_Honor_Horde_c60",
}
T.media = {
    stone = "Interface\\FrameGeneral\\UI-Background-Marble",
    leather = "Interface\\DialogFrame\\UI-DialogBox-Background",
    parchment = "Interface\\AchievementFrame\\UI-Achievement-Parchment-Horizontal",
    goldBorder = "Interface\\DialogFrame\\UI-DialogBox-Gold-Border",
    smallBorder = "Interface\\Tooltips\\UI-Tooltip-Border",
    button = "Interface\\Buttons\\UI-Panel-Button-Up",
    slider = "Interface\\Buttons\\UI-SliderBar-Button-Horizontal",
    bar = "Interface\\TargetingFrame\\UI-StatusBar",
}
T.palettes = {
    ["Sobre"] = {
        bg = { .035, .047, .064, .99 }, panel = { .060, .077, .099, 1 }, field = { .035, .047, .064, .99 },
        line = { .14, .18, .22, 1 }, text = { .89, .92, .94, 1 }, muted = { .53, .61, .67, 1 },
        gold = { .91, .73, .40, 1 }, teal = { .30, .84, .71, 1 }, red = { .96, .43, .43, 1 },
        button = { .09, .12, .15, 1 }, primary = { .13, .33, .29, 1 }, selected = { .10, .18, .19, 1 },
        subtle = { .075, .095, .119, 1 }, header = { .035, .047, .064, 1 }, accent = { .30, .84, .71, 1 },
        track = { .14, .18, .22, 1 }, logo = { .17, .14, .09, 1 },
    },
    Alliance = {
        bg = { .16, .17, .20, 1 }, panel = { .24, .26, .32, 1 }, field = { .10, .11, .14, 1 },
        line = { .62, .47, .24, 1 }, text = { .96, .91, .78, 1 }, muted = { .73, .71, .61, 1 },
        gold = { .96, .78, .39, 1 }, teal = { .48, .85, .43, 1 }, red = { 1, .41, .32, 1 },
        button = { .33, .42, .65, 1 }, primary = { .20, .40, .80, 1 }, selected = { .11, .22, .40, 1 },
        subtle = { .21, .24, .29, 1 }, header = { .17, .29, .48, 1 }, accent = { .43, .65, 1, 1 }, track = { .16, .13, .09, 1 },
        logo = { .13, .23, .38, 1 },
    },
    Horde = {
        bg = { .19, .13, .10, 1 }, panel = { .32, .22, .16, 1 }, field = { .13, .08, .05, 1 },
        line = { .59, .36, .19, 1 }, text = { .96, .88, .72, 1 }, muted = { .76, .64, .50, 1 },
        gold = { .91, .69, .37, 1 }, teal = { .48, .85, .43, 1 }, red = { 1, .41, .32, 1 },
        button = { .51, .22, .16, 1 }, primary = { .76, .18, .10, 1 }, selected = { .39, .13, .08, 1 },
        subtle = { .28, .18, .12, 1 }, header = { .53, .13, .08, 1 }, accent = { 1, .36, .18, 1 }, track = { .18, .11, .06, 1 },
        logo = { .40, .12, .07, 1 },
    },
}
for role, color in pairs(T.palettes.Alliance) do T.colors[role] = { unpack(color) } end

function T.Role(color, fallback)
    for role, value in pairs(T.colors) do if value == color then return role end end
    return fallback or "panel"
end

local function Backdrop(style)
    if T.current == "Sobre" then
        return { bgFile = "Interface\\Buttons\\WHITE8X8", edgeFile = "Interface\\Buttons\\WHITE8X8", edgeSize = 1 }
    end
    local edge = style == "window" and 32 or style == "row" and 8 or style == "track" and 4 or style == "field" and 10 or 14
    local inset = style == "window" and 9 or style == "track" and 1 or 3
    return { bgFile = style == "window" and T.media.stone or style == "panel" and T.media.parchment or T.media.leather,
        edgeFile = style == "window" and T.media.goldBorder or T.media.smallBorder,
        tile = true, tileSize = style == "panel" and 256 or 64, edgeSize = edge,
        insets = { left = inset, right = inset, top = inset, bottom = inset } }
end

local function Paint(widget, entry)
    if entry.kind == "frame" then
        widget:SetBackdrop(Backdrop(entry.style))
        widget:SetBackdropColor(unpack(T.colors[entry.role]))
        widget:SetBackdropBorderColor(unpack(T.colors[entry.border]))
    elseif entry.kind == "text" then
        local role = entry.role
        if entry.button and T.current == "Sobre" then role = entry.primary and "teal" or "text" end
        widget:SetTextColor(unpack(T.colors[role]))
        if R.Number(widget._recolteFontSize) then T.Font(widget, widget._recolteFontSize) end
    elseif entry.kind == "texture" then
        widget:SetVertexColor(unpack(T.colors[entry.role]))
        if entry.factionOnly then widget:SetShown(T.current ~= "Sobre") end
    elseif entry.kind == "bar" then
        widget:SetStatusBarColor(unpack(T.colors[entry.role]))
        widget:SetStatusBarTexture(T.current == "Sobre" and "Interface\\Buttons\\WHITE8X8" or T.media.bar)
        widget:SetHeight(T.current == "Sobre" and 3 or 5)
    elseif entry.kind == "thumb" then
        local modern = T.current == "Sobre"
        widget:SetTexture(entry.horizontal and not modern and T.media.slider or "Interface\\Buttons\\WHITE8X8")
        widget:SetSize(entry.horizontal and (modern and 12 or 28) or 10, entry.horizontal and (modern and 18 or 22) or 28)
        widget:SetVertexColor(unpack(T.colors.gold))
    elseif entry.kind == "asset" then
        widget:SetTexture(T.assetRoot .. entry.name .. (entry.themed and T.current or "") .. ".tga", "CLAMP", "CLAMP", "TRILINEAR")
        widget:SetVertexColor(1, 1, 1, 1)
    end
end
function T.Asset(widget, name, themed)
    local entry = { kind = "asset", name = name, themed = not not themed }
    T.widgets[widget] = entry; Paint(widget, entry)
end

function T.Frame(widget, role, style, border)
    local entry = { kind = "frame", role = role or "panel", style = style or "panel", border = border or "line" }
    T.widgets[widget] = entry; Paint(widget, entry)
end
function T.Text(widget, role, primary)
    local entry = { kind = "text", role = role or "text", button = primary ~= nil, primary = primary }
    T.widgets[widget] = entry; Paint(widget, entry)
end
function T.Texture(widget, role, factionOnly)
    local entry = { kind = "texture", role = role or "gold", factionOnly = factionOnly }
    T.widgets[widget] = entry; Paint(widget, entry)
end
function T.Thumb(widget, horizontal)
    local entry = { kind = "thumb", horizontal = horizontal }
    T.widgets[widget] = entry; Paint(widget, entry)
end
function T.Bar(widget, role)
    local entry = { kind = "bar", role = role or "accent" }
    T.widgets[widget] = entry; Paint(widget, entry)
end

function T.Font(widget, size)
    local locale = GetLocale and GetLocale() or "frFR"
    local title = T.current ~= "Sobre" and size >= 18 and locale ~= "koKR" and locale ~= "zhCN" and locale ~= "zhTW"
    local font = title and (locale == "ruRU" and "Fonts\\MORPHEUS_CYR.TTF" or "Fonts\\MORPHEUS.TTF") or STANDARD_TEXT_FONT
    local ok, applied = pcall(widget.SetFont, widget, font, size, "")
    if not ok or applied == false then widget:SetFont(STANDARD_TEXT_FONT, size, "") end
    local modern = T.current == "Sobre"
    widget:SetShadowColor(0, 0, 0, modern and 0 or 1); widget:SetShadowOffset(modern and 0 or 1, modern and 0 or -1)
    widget._recolteFontSize = size
end

function T.Apply(theme)
    local palette = T.palettes[theme]
    if not palette then return false end
    T.current = theme
    -- Mutate existing tables so every label/closure retains a live semantic color.
    for role, color in pairs(palette) do for i = 1, 4 do T.colors[role][i] = color[i] end end
    for widget, entry in pairs(T.widgets) do Paint(widget, entry) end
    return true
end

function T.Initialize()
    T.Apply(R.settings.theme)
end

function T.Select(theme)
    if not T.Apply(theme) then return false end
    R.settings.theme = theme
    if R.Alert then R.Alert.ApplySettings() end
    if R.Options then R.Options.Refresh() end
    return true
end
