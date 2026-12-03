local UIS=game:GetService("UserInputService")
local RunService=game:GetService("RunService")
local ReplicatedStorage=game:GetService("ReplicatedStorage")
local story=require(ReplicatedStorage.Shorts.Story)
local root=workspace:WaitForChild("ShortFilmSet",20);local marks=root and root:WaitForChild("Cameras",10)
if not marks then warn("Build ShortFilmSet with SceneBuilder first");return end
local camera=workspace.CurrentCamera;local gui=Instance.new("ScreenGui");gui.Name="ShortsDirectorOverlay";gui.IgnoreGuiInset=true;gui.ResetOnSpawn=false;gui.Parent=game.Players.LocalPlayer:WaitForChild("PlayerGui")
local function label(name,size,pos,anchor,font,color)
 local t=Instance.new("TextLabel");t.Name=name;t.Size=size;t.Position=pos;t.AnchorPoint=anchor;t.BackgroundTransparency=1;t.Font=font;t.TextColor3=color;t.TextStrokeColor3=Color3.fromRGB(18,13,12);t.TextStrokeTransparency=.08;t.TextScaled=true;t.Parent=gui
 local c=Instance.new("UITextSizeConstraint");c.MaxTextSize=68;c.MinTextSize=16;c.Parent=t;return t
end
local cap=label("Caption",UDim2.fromScale(.9,.16),UDim2.fromScale(.5,.75),Vector2.new(.5,.5),Enum.Font.GothamBlack,Color3.new(1,1,1))
local slug=label("ShotLabel",UDim2.fromScale(.8,.05),UDim2.fromScale(.5,.09),Vector2.new(.5,.5),Enum.Font.GothamBold,Color3.fromRGB(250,194,111))
local counter=label("Counter",UDim2.fromScale(.16,.04),UDim2.fromScale(.92,.04),Vector2.new(1,0),Enum.Font.Gotham,Color3.new(1,1,1))
local index=0;local serial=0
local function play(i)
 local shot=story.Shots[i];local marker=shot and marks:FindFirstChild(shot.camera);if not marker then return end
 serial+=1;local this=serial;index=i;camera.CameraType=Enum.CameraType.Scriptable
 local goal=marker.CFrame;local from=goal*CFrame.new(.18,.04,-.75)*CFrame.Angles(0,math.rad(-1.6),0)
 camera.CFrame=from;camera.FieldOfView=(marker:GetAttribute("FOV") or 42)+2
 cap.Text=shot.line;slug.Text=string.upper(shot.set).."  /  "..string.upper(shot.cue);counter.Text=string.format("%02d / %02d",i,#story.Shots)
 local began=os.clock();local conn;conn=RunService.RenderStepped:Connect(function()
  if serial~=this then conn:Disconnect();return end
  local t=math.clamp((os.clock()-began)/shot.duration,0,1);local e=t*t*(3-2*t);camera.CFrame=from:Lerp(goal,e);camera.FieldOfView=(marker:GetAttribute("FOV") or 42)+2-2*e
  if t>=1 then conn:Disconnect();task.delay(.15,function()if serial==this then play(i%#story.Shots+1)end end)end
 end)
end
UIS.InputBegan:Connect(function(input,processed)if processed then return end
 if input.KeyCode==Enum.KeyCode.F6 then play(index%#story.Shots+1)
 elseif input.KeyCode==Enum.KeyCode.F7 then play(math.max(index,1))
 elseif input.KeyCode==Enum.KeyCode.F8 then serial+=1;camera.CameraType=Enum.CameraType.Custom end
end)
print("Shorts director ready: F6 next, F7 replay, F8 release camera")
