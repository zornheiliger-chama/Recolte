local addonName, R = ...
R.name, R.version, R.author = addonName, "0.2.0-taurens-alpha", "Chamalla"
R.alertSpacing = .35
R.effectStyles = { "halo", "spiral", "runes", "beam", "beacon", "orbit", "vortex", "fountain", "ripples" }
R.effectStyleSet = {}
for _,key in ipairs(R.effectStyles) do R.effectStyleSet[key]=true end
R.defaults = { enabled=true, sound=true, direction=true, pauseFlight=true, pauseCombat=true, pauseInstance=true,
    radius=80, duration=6, scale=1, cooldown=180, minimapAngle=225, scanInterval=.15, arrivalRadius=8,
    pauseAfterCollect=true, keepVisible=false, soundChoice="ping", worldGlow=true, liveEnabled=true, glowStyle="halo",
    glowScale=1, glowOpacity=.65, glowIntensity=1.8, glowSpeed=1, glowOffset=-30 }
R.bounds = { radius={20,200}, duration={2,60}, scale={.6,1.6}, cooldown={30,600}, scanInterval={.05,1}, arrivalRadius={3,20},
    glowScale={.5,2}, glowOpacity={.1,1}, glowIntensity={.5,3}, glowSpeed={.5,2}, glowOffset={-100,100} }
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
function R.Epoch() return R.Call(GetServerTime) or R.Call(time) end
function R.RestRemaining()
    local ready=RecolteTaurensDB and RecolteTaurensDB.racialReadyAt
    local now=R.Epoch()
    if not R.Number(ready) or not R.Number(now) then return 0 end
    return math.max(0,math.min(900,ready-now))
end
function R.MarkCollected()
    if not R.settings.pauseAfterCollect then R.Alert.Dismiss();return end
    local now=R.Epoch()
    if not R.Number(now) then R.Print(R.L.CLOCK_UNAVAILABLE);return end
    RecolteTaurensDB.racialReadyAt=now+900
    R.Alert.Dismiss();R.Effects.Hide("GLOW_PAUSED");R.Scan()
end
function R.Resume()
    RecolteTaurensDB.racialReadyAt=nil
    R.Engine.states={};R.Engine.lastAlert=-math.huge
    R.scanElapsed=1;R.Scan();R.Options.Refresh()
end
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
        elseif type(v)=="string" then s[k]=type(old[k])=="string" and old[k] or v
        else s[k]=R.Number(old[k]) and old[k] or v end
    end
    if not R.effectStyleSet[s.glowStyle] then s.glowStyle=R.defaults.glowStyle end
    if s.soundChoice~="ping" and s.soundChoice~="raid" and s.soundChoice~="ready" then s.soundChoice="ping" end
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
    if R.status.key=="PAUSED_RACIAL" then
        local n=math.ceil(R.RestRemaining())
        return string.format(R.L.PAUSED_RACIAL,math.floor(n/60),n%60)
    end
    if R.status.key=="ACTIVE" then return string.format(R.L.ACTIVE,R.status.nearby or 0) end
    return R.L[R.status.key] or R.L.UNKNOWN
end
function R.SettingsChanged()
    R.settings=R.Validate(R.settings); RecolteTaurensDB.settings=R.settings
    if R.Alert then R.Alert.ApplySettings() end
    if R.Options then R.Options.Refresh() end
    if R.Effects then R.Effects.Refresh() end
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
