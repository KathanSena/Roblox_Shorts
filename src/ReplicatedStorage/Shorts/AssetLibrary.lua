-- Reusable, code-authored assets for Roblox frame-by-frame story shorts.
-- All asset geometry is original and local to the project; no catalog inserts.
local Assets = {}

local function part(parent, name, size, cf, color, material, shape, smooth)
    local p = Instance.new("Part")
    p.Name, p.Size, p.CFrame = name, size, cf
    p.Color, p.Material = color, material or Enum.Material.SmoothPlastic
    p.Anchored, p.CanCollide, p.CastShadow = true, false, true
    p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
    if shape then p.Shape = shape end
    if smooth then p.Shape = Enum.PartType.Ball end
    p.Parent = parent
    return p
end

local function model(parent, name, pivot)
    local m = Instance.new("Model")
    m.Name = name
    m.Parent = parent
    local root = part(m, "Root", Vector3.new(.2,.2,.2), pivot, Color3.new(1,1,1))
    root.Transparency = 1
    m.PrimaryPart = root
    return m
end

local function weldToRoot(m, p)
    local w = Instance.new("WeldConstraint")
    w.Part0, w.Part1, w.Parent = m.PrimaryPart, p, p
    p.Anchored = false
    p.CFrame = p.CFrame
end

local PALETTE = {
    skin=Color3.fromRGB(165,104,72), skinLight=Color3.fromRGB(195,137,99),
    hair=Color3.fromRGB(39,27,24), hairSilver=Color3.fromRGB(178,168,147),
    shirt=Color3.fromRGB(225,214,187), trousers=Color3.fromRGB(71,87,78),
    shoe=Color3.fromRGB(83,54,34), eye=Color3.fromRGB(248,243,224),
    ink=Color3.fromRGB(27,22,20), accent=Color3.fromRGB(47,127,111),
    stone=Color3.fromRGB(120,91,64), stoneLight=Color3.fromRGB(166,128,87),
    wood=Color3.fromRGB(105,67,39), metal=Color3.fromRGB(92,105,111),
    plaster=Color3.fromRGB(222,198,155), roof=Color3.fromRGB(143,77,51),
}
Assets.Palette = PALETTE

-- A simple articulated stylized human. Joint pivots are exposed for deterministic posing.
function Assets.Character(parent, name, pivot, options)
    options = options or {}
    local m = model(parent, name, pivot)
    local c = options.palette or {}
    local function col(key) return c[key] or PALETTE[key] end
    local joints = {}
    local function cube(n, size, offset, color, material)
        local p=part(m,n,size,pivot*CFrame.new(offset),color,material)
        weldToRoot(m,p); return p
    end
    local function ball(n,size,offset,color)
        local p=part(m,n,size,pivot*CFrame.new(offset),color,Enum.Material.SmoothPlastic,Enum.PartType.Ball)
        weldToRoot(m,p); return p
    end
    cube("Torso",Vector3.new(1.45,1.55,.72),Vector3.new(0,3.05,0),col("shirt"))
    cube("Waist",Vector3.new(1.35,.28,.7),Vector3.new(0,2.18,0),col("accent"))
    for _,side in ipairs({-1,1}) do
        local hip=Instance.new("Part"); hip.Name=side<0 and "LeftHip" or "RightHip"
        hip.Size=Vector3.new(.01,.01,.01);hip.Transparency=1;hip.Anchored=true;hip.CanCollide=false;hip.CFrame=pivot*CFrame.new(side*.34,2.04,0);hip.Parent=m
        local leg=cube(side<0 and "LeftLeg" or "RightLeg",Vector3.new(.51,1.75,.61),Vector3.new(side*.34,1.24,0),col("trousers"))
        local foot=cube(side<0 and "LeftShoe" or "RightShoe",Vector3.new(.56,.32,.84),Vector3.new(side*.34,.25,-.11),col("shoe"))
        joints[side<0 and "LeftLeg" or "RightLeg"]={pivot=hip,part=leg,foot=foot,base=leg.CFrame}
        local shoulder=Instance.new("Part");shoulder.Name=side<0 and "LeftShoulder" or "RightShoulder"
        shoulder.Size=Vector3.new(.01,.01,.01);shoulder.Transparency=1;shoulder.Anchored=true;shoulder.CanCollide=false
        shoulder.CFrame=pivot*CFrame.new(side*.88,3.58,0);shoulder.Parent=m
        local arm=cube(side<0 and "LeftArm" or "RightArm",Vector3.new(.48,1.45,.52),Vector3.new(side*1.04,2.8,0),col("shirt"))
        joints[side<0 and "LeftArm" or "RightArm"]={pivot=shoulder,part=arm,base=arm.CFrame}
    end
    local neck=cube("Neck",Vector3.new(.42,.3,.42),Vector3.new(0,3.92,0),col("skin"))
    local head=Instance.new("Part");head.Name="Head";head.Size=Vector3.new(1.12,1.12,.88);head.Color=col("skin");head.Material=Enum.Material.SmoothPlastic
    head.Anchored=true;head.CanCollide=false;head.CFrame=pivot*CFrame.new(0,4.72,0);head.Parent=m
    joints.Head={pivot=head,part=head,base=head.CFrame}
    local function facePart(n,size,offset,color)
        local p=part(m,n,size,head.CFrame*CFrame.new(offset),color)
        weldToRoot(m,p); return p
    end
    for _,side in ipairs({-1,1}) do
        facePart("EyeWhite",Vector3.new(.20,.28,.07),Vector3.new(side*.24,.04,-.46),col("eye"))
        facePart("Pupil",Vector3.new(.09,.15,.035),Vector3.new(side*.24,.02,-.505),col("ink"))
        facePart("Brow",Vector3.new(.28,.065,.06),Vector3.new(side*.24,.25,-.47),col("hair"))
    end
    facePart("Mouth",Vector3.new(.28,.045,.04),Vector3.new(0,-.24,-.48),col("ink"))
    local cap=part(m,"HairCap",Vector3.new(1.18,.32,.94),head.CFrame*CFrame.new(0,.53,.04),col(options.elder and "hairSilver" or "hair"))
    weldToRoot(m,cap)
    for _,side in ipairs({-1,1}) do
        local lock=part(m,"HairLock",Vector3.new(.22,.66,.93),head.CFrame*CFrame.new(side*.48,.30,.03),col(options.elder and "hairSilver" or "hair"))
        weldToRoot(m,lock)
    end
    local expressions={}
    local function makeFace(name, mouthSize, browY, eyeY)
        local f=Instance.new("Folder");f.Name=name;f.Parent=m
        for _,o in ipairs(m:GetChildren()) do
            if o.Name=="EyeWhite" or o.Name=="Pupil" or o.Name=="Brow" or o.Name=="Mouth" then
                local clone=o:Clone();clone.Parent=f;clone.Anchored=true;clone.CanCollide=false
                if clone.Name=="Mouth" then clone.Size=mouthSize end
                if clone.Name=="Brow" then clone.Position=clone.Position+Vector3.new(0,browY,0) end
                if clone.Name=="EyeWhite" then clone.Position=clone.Position+Vector3.new(0,eyeY,0) end
                clone.Transparency=1
            end
        end
        expressions[name]=f
    end
    makeFace("Face_Neutral",Vector3.new(.28,.045,.04),0,0)
    makeFace("Face_Shocked",Vector3.new(.22,.30,.06),.08,.04)
    makeFace("Face_Happy",Vector3.new(.38,.16,.055),-.04,0)
    makeFace("Face_Angry",Vector3.new(.32,.07,.045),-.05,0)
    makeFace("Face_Sad",Vector3.new(.3,.06,.045),.04,-.02)
    for _,o in ipairs(m:GetChildren()) do
        if o.Name=="EyeWhite" or o.Name=="Pupil" or o.Name=="Brow" or o.Name=="Mouth" then o.Transparency=1 end
    end
    local actor={model=m,joints=joints,expressions=expressions}
    Assets.SetExpression(actor,"Neutral")
    m:SetAttribute("RigType","CodeArticulated")
    m:SetAttribute("Expression","Neutral")
    return actor
end

function Assets.SetExpression(actor, expression)
    for name,folder in pairs(actor.expressions) do
        local on=name=="Face_"..expression
        for _,p in ipairs(folder:GetChildren()) do p.Transparency=on and 0 or 1 end
    end
    actor.model:SetAttribute("Expression",expression)
end

function Assets.Pose(actor, pose)
    local j=actor.joints
    for _,item in pairs(j) do
        if item.pivot and item.base then item.part.CFrame=item.base end
    end
    if pose=="HammerUp" then
        j.RightArm.part.CFrame=j.RightArm.base*CFrame.Angles(math.rad(-58),0,math.rad(-20))
        j.LeftArm.part.CFrame=j.LeftArm.base*CFrame.Angles(math.rad(-24),0,math.rad(10))
    elseif pose=="HammerDown" then
        j.RightArm.part.CFrame=j.RightArm.base*CFrame.Angles(math.rad(38),0,math.rad(12))
        j.LeftArm.part.CFrame=j.LeftArm.base*CFrame.Angles(math.rad(-22),0,math.rad(8))
    elseif pose=="Point" then
        j.RightArm.part.CFrame=j.RightArm.base*CFrame.Angles(math.rad(-76),0,math.rad(-18))
    elseif pose=="WalkA" then
        j.LeftLeg.part.CFrame=j.LeftLeg.base*CFrame.Angles(math.rad(-24),0,0)
        j.RightLeg.part.CFrame=j.RightLeg.base*CFrame.Angles(math.rad(24),0,0)
    elseif pose=="WalkB" then
        j.LeftLeg.part.CFrame=j.LeftLeg.base*CFrame.Angles(math.rad(24),0,0)
        j.RightLeg.part.CFrame=j.RightLeg.base*CFrame.Angles(math.rad(-24),0,0)
    end
end

function Assets.Hammer(parent, pivot)
    local m=model(parent,"Hammer",pivot)
    local h=part(m,"Wooden handle",Vector3.new(.16,.16,1.45),pivot*CFrame.new(0,0,.20),PALETTE.wood)
    local head=part(m,"Forged iron head",Vector3.new(.92,.35,.38),pivot*CFrame.new(0,0,-.60),PALETTE.metal,Enum.Material.Metal)
    weldToRoot(m,h);weldToRoot(m,head);return m
end

function Assets.Chisel(parent,pivot)
    local m=model(parent,"Chisel",pivot)
    local shaft=part(m,"Iron shaft",Vector3.new(.15,.15,1.05),pivot*CFrame.new(0,0,0),PALETTE.metal,Enum.Material.Metal)
    local tip=part(m,"Cutting tip",Vector3.new(.28,.22,.22),pivot*CFrame.new(0,0,-.59),PALETTE.metal,Enum.Material.Metal)
    weldToRoot(m,shaft);weldToRoot(m,tip);return m
end

function Assets.Rock(parent,pivot,scale,seed)
    local rng=Random.new(seed or 1);local m=model(parent,"Rock",pivot)
    local base=part(m,"Main stone",scale,pivot,PALETTE.stone,Enum.Material.Slate)
    base.Shape=Enum.PartType.Block
    for i=1,4 do
        local offset=Vector3.new(rng:NextNumber(-.4,.4)*scale.X,rng:NextNumber(-.2,.45)*scale.Y,rng:NextNumber(-.4,.4)*scale.Z)
        local chunk=part(m,"Facet "..i,scale*Vector3.new(.48,.45,.48),pivot*CFrame.new(offset)*CFrame.Angles(rng:NextNumber(-.2,.2),rng:NextNumber(-3,3),rng:NextNumber(-.2,.2)),i%2==0 and PALETTE.stoneLight or PALETTE.stone,Enum.Material.Slate)
        chunk.Shape=Enum.PartType.Block
    end
    return m
end

function Assets.HouseFacade(parent,pivot,options)
    options=options or {};local m=model(parent,options.name or "HouseFacade",pivot)
    part(m,"Stucco",Vector3.new(12,9,1),pivot*CFrame.new(0,4.5,0),options.wallColor or PALETTE.plaster,Enum.Material.Plaster)
    part(m,"Door",Vector3.new(2.3,4.8,.12),pivot*CFrame.new(-3,2.4,-.58),PALETTE.wood,Enum.Material.Wood)
    for _,x in ipairs({1.5,4.5}) do
        part(m,"Window",Vector3.new(2.0,2.1,.14),pivot*CFrame.new(x,5.7,-.60),PALETTE.accent,Enum.Material.Glass)
        part(m,"Window lintel",Vector3.new(2.3,.18,.22),pivot*CFrame.new(x,6.85,-.68),PALETTE.wood,Enum.Material.Wood)
    end
    part(m,"Terracotta awning",Vector3.new(13,.32,2.5),pivot*CFrame.new(0,8.9,-.55),PALETTE.roof,Enum.Material.Slate)
    return m
end

function Assets.LampPost(parent,pivot)
    local m=model(parent,"StreetLamp",pivot)
    part(m,"Post",Vector3.new(.22,7,.22),pivot*CFrame.new(0,3.5,0),PALETTE.ink,Enum.Material.Metal)
    part(m,"Lantern",Vector3.new(1.1,.8,1.1),pivot*CFrame.new(0,7.1,0),Color3.fromRGB(255,218,145),Enum.Material.Glass)
    local light=Instance.new("PointLight");light.Color=Color3.fromRGB(255,198,123);light.Brightness=1.1;light.Range=16;light.Parent=m:FindFirstChild("Lantern")
    return m
end

return Assets
