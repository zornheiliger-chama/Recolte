local addonName, R = ...
R.name, R.version, R.author = addonName, "0.1.0-taurens-alpha", "Chamalla"
R.scanInterval, R.alertSpacing = .15, .35
R.arrivalRadius, R.arrivalRelease = 8, 16
R.defaults = { enabled=true, sound=true, direction=true, pauseFlight=true, pauseCombat=true, pauseInstance=true,
    radius=80, duration=6, scale=1, cooldown=180, minimapAngle=225 }
R.bounds = { radius={20,200}, duration={2,60}, scale={.6,1.6}, cooldown={30,600} }
R.status = {key="POSITION"}
function R.Plain(v) return not (issecretvalue and issecretvalue(v)) end
function R.Number(v)
    return R.Plain(v) and type(v)=="number" and v==v and v>-math.huge and v<math.huge
end
function R.Call(fn, ...)
    if type(fn)~="function" then return nil end
    local ok,a,b,c,d,e=pcall(fn,...)
    if not ok or not R.Plain(a) or not R.Plain(b) or not R.Plain(c) or not R.Plain(d) or not R.Plain(e) then return nil end
    return a,b,c,d,e
end
function R.Now() return R.Call(GetTime) or 0 end
function R.Print(text)
    if DEFAULT_CHAT_FRAME then DEFAULT_CHAT_FRAME:AddMessage("|cff90c995Récolte for Taurens|r  "..text) end
end
function R.Validate(source)
    -- Copy this edition's own fields only; never import or mutate RecolteDB.
    local s,old={},type(source)=="table" and source or {}
    for k,v in pairs(R.defaults) do
        if type(v)=="boolean" then
            if type(old[k])=="boolean" then s[k]=old[k] else s[k]=v end
        elseif R.bounds[k] then
            local b=R.bounds[k]; s[k]=R.Number(old[k]) and math.max(b[1],math.min(b[2],old[k])) or v
        else s[k]=R.Number(old[k]) and old[k] or v end
    end
    s.minimapAngle=s.minimapAngle%360
    if R.Number(old.posX) and R.Number(old.posY) then
        s.posX=math.max(.05,math.min(.95,old.posX)); s.posY=math.max(.05,math.min(.95,old.posY))
    end
    return s
end
function R.SetStatus(key,count,nearby)
    local old=R.status
    if old.key==key and old.count==count and old.nearby==nearby then return end
    R.status={key=key,count=count,nearby=nearby}
    if R.Options then R.Options.UpdateStatus() end
    if R.Minimap then R.Minimap.Update() end
end
function R.StatusText()
    if R.status.key=="ACTIVE" then return string.format(R.L.ACTIVE,R.status.nearby or 0) end
    return R.L[R.status.key] or R.L.UNKNOWN
end
function R.SettingsChanged()
    R.settings=R.Validate(R.settings); RecolteTaurensDB.settings=R.settings
    if R.Alert then R.Alert.ApplySettings() end
    if R.Options then R.Options.Refresh() end
    if R.Minimap then R.Minimap.Update() end
    R.scanElapsed=1
end
function R.SetEnabled(value)
    R.settings.enabled=not not value
    if not value and R.Alert then
        if R.Alert.unlocked then R.Alert.ToggleMove() end
        R.Alert.Hide(true)
    end
    R.SettingsChanged(); if R.Scan then R.Scan() end
end
function R.HandleControlClick(mouseButton)
    if mouseButton=="RightButton" then R.Options.Toggle()
    elseif mouseButton=="LeftButton" then R.SetEnabled(not R.settings.enabled) end
end
