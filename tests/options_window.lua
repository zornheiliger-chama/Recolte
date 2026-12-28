return function(R,eq,yes,near)
    local O=R.Options
    local enabled=R.settings.enabled
    for _,tab in ipairs({"general","session","effects"}) do
        O.SetTab(tab); O.frame:Show()
        O.closeButton.scripts.OnClick()
        eq(O.frame:IsShown(),false,"close button closes the entire window from "..tab)
        eq(R.settings.enabled,enabled,"closing settings does not change alert preference")
        O.Toggle(); yes(O.frame:IsShown(),"options can reopen after closing "..tab)
        eq(O.tab,tab,"reopening retains selected tab")
        O.frame:Hide()
    end
    local w,h=UIParent:GetWidth(),UIParent:GetHeight()
    UIParent:SetSize(1000,600)
    O.frame:Show()
    near(O.frame:GetScale(),576/824,"small-screen scale is applied to the entire options window")
    near(O.general:GetScale(),1,"general content has no extra independent scale")
    O.frame:Hide(); UIParent:SetSize(w,h); O.frame:Show()
    near(O.frame:GetScale(),math.min(1,(w-24)/780,(h-24)/824),"normal screen restores window scale")
    if not R.Alert.unlocked then R.Alert.ToggleMove() end
    O.closeButton.scripts.OnClick()
    eq(R.Alert.unlocked,false,"closing options also locks the movable preview")
    eq(O.frame:IsShown(),false,"preview cleanup leaves options closed")
    O.SetTab("general")
end
