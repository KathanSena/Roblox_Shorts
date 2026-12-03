local V,C,F=Vector3.new,Color3.fromRGB,CFrame.new
local cam=workspace.CurrentCamera
local L=game.Lighting
L.ClockTime=16;L.Brightness=2.8;L.Ambient=C(127,112,136);L.OutdoorAmbient=C(166,151,157)
pcall(function() game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.All,false) end)
local stage=Instance.new("Folder",workspace);stage.Name="MarbleFilm"
local function block(parent,name,pos,size,col,shape,mat)
 local p=Instance.new("Part");p.Name=name;p.Anchored=true;p.CanCollide=false;p.Size=size;p.CFrame=F(pos);p.Color=col;p.Material=mat or Enum.Material.SmoothPlastic;p.Shape=shape or Enum.PartType.Block;p.Parent=parent;return p
end
local ball=Enum.PartType.Ball
local function sign(p,str)
 local g=Instance.new("SurfaceGui",p);g.Face=Enum.NormalId.Front;g.CanvasSize=Vector2.new(600,180)
 local t=Instance.new("TextLabel",g);t.Size=UDim2.fromScale(1,1);t.BackgroundTransparency=1;t.Text=str;t.TextScaled=true;t.Font=Enum.Font.GothamBlack;t.TextColor3=C(255,230,180)
end
local function actor(name,shirt,female)
 local m=Instance.new("Model",stage);m.Name=name
 local function b(n,x,y,z,w,h,d,c,s) return block(m,n,V(x,y,z),V(w,h,d),c,s) end
 local skin=female and C(185,120,83) or C(217,159,116);local hair=female and C(43,27,41) or C(91,52,39)
 b("coat",0,2.15,0,1.65,1.5,.88,shirt)
 for _,k in {-1,1} do
 b("leg",k*.42,.76,0,.74,1.45,.75,C(45,57,79));b("sneaker",k*.42,.18,-.1,.8,.36,1,C(238,222,194))
 b("sleeve",k*1.03,2.34,0,.49,.96,.7,shirt);b("hand",k*1.03,1.69,-.03,.5,.55,.67,skin)
 end
 b("head",0,3.52,0,1.43,1.28,1.05,skin)
 b("hair",0,4.13,.02,1.52,.43,1.1,hair)
 for _,k in {-1,1} do
 b("lock",k*.65,3.72,.09,.27,female and 1.35 or .65,1.04,hair)
 b("eye",k*.32,3.57,-.539,.33,.28,.065,C(255,251,230),ball)
 b("iris",k*.31,3.56,-.574,.145,.2,.045,C(44,31,40),ball)
 b("brow",k*.32,3.82,-.544,.35,.075,.055,hair).Orientation=V(0,0,k*8)
 end
 for i=1,5 do b("fringe",(i-3)*.25,4.01+math.sin(i)*.06,-.42,.48,.38,.36,hair,ball) end
 b("mouth",0,3.2,-.54,.33,.075,.06,C(110,49,50),ball)
 b("collar",0,2.83,-.09,.92,.23,.82,female and C(246,220,153) or C(41,121,119))
 if female then b("bracelet",1.03,1.9,-.03,.53,.13,.69,C(195,38,50)) end
 m.WorldPivot=F(0,0,0);return m
end
local mara=actor("Mara",C(222,162,50),true);local eli=actor("Eli",C(45,158,154),false)
local marble=block(stage,"Red glass marble",V(0,.4,0),V(.57,.57,.57),C(235,21,48),ball,Enum.Material.Glass)
marble.Reflectance=.16
local function env(n,x,y,z,w,h,d,c,mat) return block(stage,n,V(x,y,z),V(w,h,d),c,nil,mat) end
for idx=0,3 do
 local x=idx*60
 env("floor",x,-.2,0,49,.4,39,idx==3 and C(180,154,128) or C(91,79,89),Enum.Material.Brick)
 env("back",x,4,7,36,8,.5,({C(92,92,139),C(107,157,155),C(54,62,83),C(214,163,119)})[idx+1])
 for k=-2,2 do
 env("window trim",x+k*6,4.8,6.6,3.9,3.5,.25,C(237,214,169))
 env("window",x+k*6,4.8,6.4,3.55,3.12,.12,idx==3 and C(117,180,199) or C(45,68,105),Enum.Material.Glass)
 env("mullion",x+k*6,4.8,6.25,.12,3.12,.1,C(231,207,162))
 end
end
env("bed",-.5,.75,2,6,1.5,3.5,C(104,122,162));env("blanket",1,1.55,2,3,.18,3.5,C(214,155,95))
sign(env("clinic sign",60,4.5,3.8,5.8,1.3,.25,C(28,81,87)),"+  TOWN CLINIC")
env("clinic bench",57,1,2,5,.35,1.5,C(151,92,65))
env("cabinet",122,2.5,1.5,3.7,5,2.1,C(83,57,65),Enum.Material.Wood)
sign(env("brass plate",122,4.25,.39,3.35,1.12,.1,C(119,85,42)),"WISH EXCHANGE")
env("memory port",122,2.85,.36,2.65,1.15,.22,C(77,227,208),Enum.Material.Neon)
env("lever",122.9,1.8,.05,.18,.9,.2,C(216,176,96),Enum.Material.Metal)
for k=-2,2 do local x=180+k*7;env("trunk",x,2,4,1,4,1,C(118,76,54));block(stage,"canopy",V(x,5,4),V(5,4,4),C(101,147,100),ball) end
local times={3.7,3.4,3.2,3.7,3,3.5,3,3.5,3,3.2,3,3,3,3.3,3.2,3,3.4,3.3,3.4,3}
local sets={2,0,2,1,1,2,3,3,2,1,3,3,3,3,3,3,3,3,3,3}
local function frame(time)
 local i=1;local tt=time%(68);while i<20 and tt>=times[i]*68/64.8 do tt-=times[i]*68/64.8;i+=1 end
 local u=tt/(times[i]*68/64.8);local x=sets[i]*60
 local a=V(x-1.1,0,0);local b=V(x+1.35,0,.2);if i==11 then a+=V(-2.5*(1-u),0,0) elseif i==15 then a+=V(-u*2.5,0,0) end
 local alone=i==1 or (i>=3 and i<=6) or i==9
 mara:PivotTo(F(a+V(0,.035*math.sin(tt*3),0))*CFrame.Angles(0,alone and -.2 or -.55,0))
 eli:PivotTo(F(alone and V(x,0,45) or b)*CFrame.Angles(0,.53,0))
 local mp=a+V(.95,1.7,-.53)
 if i==1 or i==8 or i==16 or i==17 or i==20 then mp=V(x+1.2-2*u,.3,-.9) elseif i>=12 then mp=b+V(-.95,1.7,-.5) end
 marble.CFrame=F(mp);local aim=V(x,2.65,0);local eye=aim+V(.5,1,-9)
 if i==1 or i==16 or i==17 or i==20 then aim=mp;eye=mp+V(.55,1.05,-2.6)
 elseif i==3 or i==9 then aim=V(x+2,3.5,.35);eye=aim+V(-1,.2,-5)
 elseif i==5 or i==14 or i==15 then aim=a+V(0,3.45,0);eye=aim+V(1,.2,-3.8)
 elseif i==12 or i==13 or i==18 then aim=b+V(0,3.45,0);eye=aim+V(-.85,.18,-4)
 elseif i==6 then aim=V(x+.65,2.95,.55);eye=aim+V(-.6,.25,-8) end
 cam.CameraType=Enum.CameraType.Scriptable;cam.FieldOfView=43;cam.CFrame=CFrame.lookAt(eye:Lerp(aim,.09*u),aim);cam.Focus=F(aim)
end
local began=os.clock()
game:GetService("RunService"):BindToRenderStep("Film",999,function() frame(os.clock()-began) end)

