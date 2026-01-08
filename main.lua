--==================================================
-- NOXIOUS HUB (MODELO ORIGINAL)
-- + XENO PVP PLAYER (FULL)
--==================================================

-- Anti double load
if getgenv().NOXIOUS_XENO_LOADED then return end
getgenv().NOXIOUS_XENO_LOADED = true

--================ CARREGA O HUB =================--
pcall(function()
    loadstring(game:HttpGet(
        "https://raw.githubusercontent.com/Boxten-Keyes/box-01/refs/heads/main/box%23%5Bnoxious%20hub%3A%20dandy's%20world%5D/box%23%5Bmain%5D.lua"
    ))()
end)

repeat task.wait() until game:IsLoaded()
task.wait(2)

--================ SERVICES =================--
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera
local LP = Players.LocalPlayer

--================ CONFIG =================--
local CFG = {
    Aimbot = false,
    SilentAim = false,
    Fly = false,
    ESP = false,
    Hitbox = false,
    FOV = math.huge
}

--================ GUI =================--
local GUI = Instance.new("ScreenGui", game.CoreGui)
GUI.Name = "XenoPvP_Player"

local Main = Instance.new("Frame", GUI)
Main.Size = UDim2.new(0,300,0,220)
Main.Position = UDim2.new(0.3,0,0.3,0)
Main.BackgroundColor3 = Color3.fromRGB(15,15,15)
Main.Active = true
Main.Draggable = true

local Title = Instance.new("TextLabel", Main)
Title.Size = UDim2.new(1,0,0,35)
Title.Text = "PVP PLAYER"
Title.TextColor3 = Color3.new(1,1,1)
Title.BackgroundTransparency = 1
Title.TextScaled = true

local function Button(txt,y,cb)
    local b = Instance.new("TextButton", Main)
    b.Size = UDim2.new(0.9,0,0,28)
    b.Position = UDim2.new(0.05,0,0,y)
    b.Text = txt
    b.BackgroundColor3 = Color3.fromRGB(55,55,55)
    b.TextColor3 = Color3.new(1,1,1)
    b.MouseButton1Click:Connect(cb)
end

Button("AIMBOT (E)",45,function() CFG.Aimbot = not CFG.Aimbot end)
Button("SILENT AIM",75,function() CFG.SilentAim = not CFG.SilentAim end)
Button("FLY (F)",105,function() CFG.Fly = not CFG.Fly end)
Button("ESP",135,function() CFG.ESP = not CFG.ESP end)
Button("HITBOX",165,function() CFG.Hitbox = not CFG.Hitbox end)

--================ TARGET =================--
local function GetClosest()
    local best,dist=nil,CFG.FOV
    for _,p in ipairs(Players:GetPlayers()) do
        if p~=LP and p.Character and p.Character:FindFirstChild("Head") then
            local d=(Camera.CFrame.Position-p.Character.Head.Position).Magnitude
            if d<dist then
                dist=d
                best=p
            end
        end
    end
    return best
end

--================ AIMBOT =================--
RunService.RenderStepped:Connect(function()
    if CFG.Aimbot and UIS:IsKeyDown(Enum.KeyCode.E) then
        local t = GetClosest()
        if t then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, t.Character.Head.Position)
        end
    end
end)

--================ SILENT AIM =================--
local mt = getrawmetatable(game)
setreadonly(mt,false)
local old = mt.__namecall

mt.__namecall = newcclosure(function(self,...)
    local args={...}
    if CFG.SilentAim and tostring(getnamecallmethod())=="FireServer" then
        local t=GetClosest()
        if t and t.Character and t.Character:FindFirstChild("Head") then
            args[1]=t.Character.Head.Position
            return old(self,unpack(args))
        end
    end
    return old(self,...)
end)

--================ FLY =================--
local BV,BG
RunService.Heartbeat:Connect(function()
    local c=LP.Character
    if CFG.Fly and c and c:FindFirstChild("HumanoidRootPart") then
        if not BV then
            BV=Instance.new("BodyVelocity",c.HumanoidRootPart)
            BG=Instance.new("BodyGyro",c.HumanoidRootPart)
            BV.MaxForce=Vector3.new(9e9,9e9,9e9)
            BG.MaxTorque=Vector3.new(9e9,9e9,9e9)
        end
        BV.Velocity=Camera.CFrame.LookVector*60
        BG.CFrame=Camera.CFrame
    elseif BV then
        BV:Destroy()
        BG:Destroy()
        BV=nil
        BG=nil
    end
end)

--================ HITBOX =================--
RunService.RenderStepped:Connect(function()
    if CFG.Hitbox then
        for _,p in ipairs(Players:GetPlayers()) do
            if p~=LP and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                local h=p.Character.HumanoidRootPart
                h.Size=Vector3.new(14,14,14)
                h.CanCollide=false
                h.Transparency=0.6
            end
        end
    end
end)

print("✅ Noxious Hub + PvP Player carregado (Xeno)")
