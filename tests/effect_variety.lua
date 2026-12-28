return function(R,eq,yes,near)
    local G,U=R.Effects,R.EffectsUI
    local previous=R.settings
    R.settings=R.Validate({glowOpacity=.65,glowStyle="beam"})
    near(R.settings.glowIntensity,1.8,"older settings receive stronger light without changing opacity")
    near(R.settings.glowOpacity,.65,"old transparency preference preserved")
    eq(R.settings.glowStyle,"beam","new style survives validation")
    local invalid=R.Validate({glowIntensity=0/0})
    near(invalid.glowIntensity,1.8,"invalid intensity defaults safely")
    near(R.Validate({glowIntensity=1000}).glowIntensity,3,"intensity upper bound")
    near(R.Validate({glowIntensity=-1}).glowIntensity,.5,"intensity lower bound")
    local f=G.CreateRenderer(UIParent); f.reveal=1
    local function snapshot(frame)
        local parts,total,valid={},0,true
        for i,layer in ipairs(frame.layers) do
            if layer:IsShown() then
                local a=layer.alpha
                valid=valid and R.Number(a) and a>=0 and a<=1 and R.Number(layer.width) and layer.width>0 and R.Number(layer.height) and layer.height>0
                total=total+a
                parts[#parts+1]=string.format("%d:%.6f:%.6f:%.6f:%.6f:%.6f:%.6f",i,a,layer.width,layer.height,layer.point[4],layer.point[5],layer.rotation)
            end
        end
        return table.concat(parts,"|"),total,valid
    end
    local distinct={}
    for _,style in ipairs(R.effectStyles) do
        R.settings.glowIntensity=3
        G.Draw(f,style,"Mining",.9)
        local first,bright,valid=snapshot(f)
        yes(valid,style.." has finite geometry and native-safe alpha at maximum intensity")
        yes(bright>0,style.." has visible content")
        yes(not distinct[first],style.." has a distinct composition")
        distinct[first]=true
        G.Draw(f,style,"Mining",1.4)
        local second=snapshot(f)
        yes(first~=second,style.." changes smoothly over time")
        R.settings.glowIntensity=.5
        G.Draw(f,style,"Mining",.9)
        local _,dim,dimValid=snapshot(f)
        yes(dimValid and bright>dim,style.." responds to intensity independently of alpha limits")
        local fresh=G.CreateRenderer(UIParent); fresh.reveal=1
        G.Draw(fresh,style,"Mining",.9)
        eq(snapshot(f),snapshot(fresh),style.." transition leaves no layer from the prior style")
        G.Draw(f,style,"Herb Gathering",.9)
        local hasGreen=false
        for _,layer in ipairs(f.layers) do
            if layer:IsShown() and layer.vertexColor[2]>layer.vertexColor[1] then hasGreen=true end
        end
        yes(hasGreen,style.." retains a green herb tint")
    end
    R.Options.SetTab("effects")
    local count=0
    for style,card in pairs(U.cards) do
        count=count+1
        eq(card.effect.scripts.OnUpdate,nil,"thumbnail is static for "..style)
        card.scripts.OnClick()
        eq(R.settings.glowStyle,style,"grid saves "..style)
        eq(U.preview.previewStyle,style,"large preview follows "..style)
        eq(U.previewTitle:GetText(),G.Title(style),"selected style title follows "..style)
    end
    eq(count,9,"all nine effects are selectable")
    local age=U.preview.age
    U.preview.scripts.OnUpdate(U.preview,.05)
    yes(U.preview.age>age,"selected large preview animates")
    U.sliders.glowIntensity:SetValue(2.3)
    near(R.settings.glowIntensity,2.3,"intensity slider persists")
    U.reset.scripts.OnClick()
    near(R.settings.glowIntensity,1.8,"reset restores recommended brightness")
    R.settings=previous; R.Options.SetTab("general"); R.Options.frame:Hide()
end
