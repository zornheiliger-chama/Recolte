local _,R=...
-- Fixed Guardians of the Plains palette, selected by the project owner.
local T={current="Tauren",assetRoot="Interface\\AddOns\\"..R.name.."\\Media\\"}
R.Theme=T
T.colors={
 text={.97,.91,.78,1},muted={.76,.66,.51,1},gold={.90,.69,.37,1},
 accent={.39,.72,.66,1},red={.95,.42,.31,1},line={.46,.32,.18,1},
 bg={.10,.08,.055,.99},panel={.18,.12,.08,1},field={.07,.08,.05,1},
 selected={.22,.30,.18,1},button={.19,.15,.09,1},primary={.18,.30,.18,1},track={.13,.14,.08,1},
}
T.icons={Tauren=T.assetRoot.."Totem.tga"}
function T.Initialize() end
function T.Font(widget,size)
    local locale=GetLocale and GetLocale() or "enUS"
    local font=size>=20 and locale~="koKR" and locale~="zhCN" and locale~="zhTW"
        and (locale=="ruRU" and "Fonts\\MORPHEUS_CYR.TTF" or "Fonts\\MORPHEUS.TTF") or STANDARD_TEXT_FONT
    local ok,result=pcall(widget.SetFont,widget,font,size,"")
    if not ok or result==false then widget:SetFont(STANDARD_TEXT_FONT,size,"") end
    widget:SetShadowColor(0,0,0,.8);widget:SetShadowOffset(1,-1)
end
function T.Text(widget,role) widget:SetTextColor(unpack(T.colors[role or "text"])) end
function T.Texture(widget,role) widget:SetVertexColor(unpack(T.colors[role or "gold"])) end
function T.Asset(widget,name,themed)
    widget:SetTexture(T.assetRoot..name..(themed and "Tauren" or "")..".tga","CLAMP","CLAMP","TRILINEAR")
    widget:SetVertexColor(1,1,1,1)
end
function T.Frame(widget,role,style,border)
    local window=style=="window"
    widget:SetBackdrop({
        bgFile=window and T.assetRoot.."Window.tga" or "Interface\\DialogFrame\\UI-DialogBox-Background",
        edgeFile=not window and "Interface\\Tooltips\\UI-Tooltip-Border" or nil,
        edgeSize=window and 0 or 10,tile=not window,tileSize=64,
        insets={left=2,right=2,top=2,bottom=2},
    })
    if window then widget:SetBackdropColor(1,1,1,1) else widget:SetBackdropColor(unpack(T.colors[role or "panel"])) end
    widget:SetBackdropBorderColor(unpack(T.colors[border or "line"]))
end
function T.Thumb(widget)
    widget:SetTexture("Interface\\Buttons\\WHITE8X8");widget:SetSize(12,20)
    widget:SetVertexColor(unpack(T.colors.accent))
end
