local SceneBuilder={}
local Workspace=game:GetService("Workspace")
local CollectionService=game:GetService("CollectionService")
local C={rock=Color3.fromRGB(115,86,60),light=Color3.fromRGB(151,119,82),earth=Color3.fromRGB(128,103,70),path=Color3.fromRGB(185,151,102),plaster=Color3.fromRGB(218,195,153),roof=Color3.fromRGB(128,72,48),teal=Color3.fromRGB(34,92,83),wood=Color3.fromRGB(91,56,34)}
local function part(parent,name,size,cf,color,material)
 local p=Instance.new("Part");p.Name=name;p.Size=size;p.CFrame=cf;p.Color=color;p.Material=material or Enum.Material.SmoothPlastic;p.TopSurface=Enum.SurfaceType.Smooth;p.BottomSurface=Enum.SurfaceType.Smooth;p.Anchored=true;p.CastShadow=true;p.Parent=parent;return p
end
local function mark(parent,name,pos,target,fov)
 local p=Instance.new("Part");p.Name=name;p.Size=Vector3.new(.2,.2,.2);p.Transparency=1;p.Anchored=true;p.CanCollide=false;p.CFrame=CFrame.lookAt(pos,target);p:SetAttribute("FOV",fov);p.Parent=parent;CollectionService:AddTag(p,"ShortCameraMark")
end
function SceneBuilder.Build()
 local Lighting=game:GetService("Lighting")
 Lighting.ClockTime=16.3;Lighting.Brightness=2.1;Lighting.EnvironmentDiffuseScale=.45;Lighting.EnvironmentSpecularScale=.55
 Lighting.Ambient=Color3.fromRGB(126,104,82);Lighting.OutdoorAmbient=Color3.fromRGB(168,152,130)
 for _,n in ipairs({"ShortsColor","ShortsAtmosphere"}) do local oldFx=Lighting:FindFirstChild(n);if oldFx then oldFx:Destroy() end end
 local cc=Instance.new("ColorCorrectionEffect");cc.Name="ShortsColor";cc.TintColor=Color3.fromRGB(255,226,190);cc.Contrast=.12;cc.Saturation=.08;cc.Parent=Lighting
 local atmosphere=Instance.new("Atmosphere");atmosphere.Name="ShortsAtmosphere";atmosphere.Color=Color3.fromRGB(216,199,168);atmosphere.Decay=Color3.fromRGB(120,101,79);atmosphere.Density=.22;atmosphere.Haze=1.2;atmosphere.Glare=.08;atmosphere.Parent=Lighting
 local old=Workspace:FindFirstChild("ShortFilmSet");if old then old:Destroy() end
 local root=Instance.new("Model");root.Name="ShortFilmSet";root.Parent=Workspace
 local geo=Instance.new("Folder");geo.Name="MountainVillage";geo.Parent=root
 part(geo,"Terrain",Vector3.new(180,2,180),CFrame.new(0,-1,20),C.earth,Enum.Material.Ground)
 part(geo,"Carved road",Vector3.new(7,.18,48),CFrame.new(0,.1,8),C.path,Enum.Material.Ground)
 local rng=Random.new(811)
 for _,side in ipairs({-1,1}) do for row=0,8 do for level=0,3 do
  local w=rng:NextNumber(5,9);local h=rng:NextNumber(4,8);local x=side*(7+level*3+w*.45);local z=-9+row*6.2
  part(geo,"Cliff rock",Vector3.new(w,h,rng:NextNumber(5,9)),CFrame.new(x,h/2-.1,z)*CFrame.Angles(0,rng:NextNumber(-.3,.3),rng:NextNumber(-.12,.12)),(level+row)%3==0 and C.light or C.rock,Enum.Material.Slate)
 end end end
 for i=1,12 do local b=part(geo,"Loose stone",Vector3.new(rng:NextNumber(1,2.6),rng:NextNumber(.6,1.8),rng:NextNumber(1,2)),CFrame.new(rng:NextNumber(-5,5),.45,rng:NextNumber(-3,13))*CFrame.Angles(0,rng:NextNumber(0,6),0),C.light,Enum.Material.Slate);b:SetAttribute("RevealIndex",i) end
 for i=1,5 do
  local x=(i%2==0 and -1 or 1)*(17+math.floor(i/2)*9);local z=12+i*8;local house=Instance.new("Model");house.Name="Village house "..i;house.Parent=geo
  part(house,"Plaster walls",Vector3.new(9,6,8),CFrame.new(x,3,z),C.plaster,Enum.Material.Plaster)
  part(house,"Terracotta roof",Vector3.new(10,.8,9),CFrame.new(x,6.35,z),C.roof,Enum.Material.Slate)
  part(house,"Door",Vector3.new(1.6,3.4,.15),CFrame.new(x,1.7,z-4.08),C.wood,Enum.Material.Wood)
  for _,dx in ipairs({-2.7,2.7}) do part(house,"Window",Vector3.new(1.5,1.6,.18),CFrame.new(x+dx,3.7,z-4.1),C.teal,Enum.Material.Glass) end
 end
 local slots=Instance.new("Folder");slots.Name="ActorSlots";slots.Parent=root
 for _,record in ipairs({{"Dashrath",CFrame.new(0,2.5,1),1},{"VillagerA",CFrame.new(-4,2.5,19),.88},{"VillagerB",CFrame.new(4,2.5,22),.88}}) do local p=Instance.new("Part");p.Name=record[1];p.Size=Vector3.new(2,5,2);p.CFrame=record[2];p.Transparency=1;p.Anchored=true;p.CanCollide=false;p:SetAttribute("SuggestedScale",record[3]);p.Parent=slots end
 local cams=Instance.new("Folder");cams.Name="Cameras";cams.Parent=root
 local defs={
  {"HammerWide",Vector3.new(5,5,-9),Vector3.new(0,3,1),39},{"DashrathClose",Vector3.new(2,4,-4),Vector3.new(0,3,1),50},
  {"BlockedRoad",Vector3.new(13,9,3),Vector3.new(0,3,8),36},{"ToolInsert",Vector3.new(2,2.8,-.2),Vector3.new(0,2.8,1.3),54},
  {"ImpactClose",Vector3.new(3,3,0),Vector3.new(0,3,2),48},{"HammerSide",Vector3.new(7,4,5),Vector3.new(0,3,4),40},
  {"TiredClose",Vector3.new(1.5,3.7,-3.5),Vector3.new(0,3.2,1),56},{"PathProgress",Vector3.new(6,7,12),Vector3.new(0,2,8),38},
  {"PathReveal",Vector3.new(0,6,26),Vector3.new(0,2,2),34},{"HeroEnd",Vector3.new(3,4,-6),Vector3.new(0,3,1),43}}
 for _,d in ipairs(defs) do mark(cams,d[1],d[2],d[3],d[4]) end
 return root
end
return SceneBuilder
