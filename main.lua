-- // SERVICES
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")

local Player = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- ==============================================
-- GUI
-- ==============================================
local ScreenGui = Instance.new("ScreenGui", game:GetService("CoreGui"))

-- BOTÃO
local Btn = Instance.new("TextButton", ScreenGui)
Btn.Size = UDim2.new(0,60,0,60)
Btn.Position = UDim2.new(0,20,0.5,0)
Btn.Text = "MG"
Btn.BackgroundColor3 = Color3.new(0,0,0)
Btn.BorderColor3 = Color3.new(0,1,0)
Btn.TextColor3 = Color3.new(0,1,0)
Instance.new("UICorner", Btn).CornerRadius = UDim.new(1,0)

-- MENU
local Menu = Instance.new("Frame", ScreenGui)
Menu.Size = UDim2.new(0,650,0,320)
Menu.Position = UDim2.new(0.5,-325,0.5,-160)
Menu.BackgroundColor3 = Color3.new(0.05,0.05,0.05)
Menu.BorderColor3 = Color3.new(0,1,0)
Menu.Visible = false
Instance.new("UICorner", Menu)

-- DRAG MENU
local dragging, dragInput, startPos, startFramePos

Menu.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        startPos = input.Position
        startFramePos = Menu.Position
    end
end)

Menu.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - startPos
        Menu.Position = UDim2.new(startFramePos.X.Scale, startFramePos.X.Offset + delta.X, startFramePos.Y.Scale, startFramePos.Y.Offset + delta.Y)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

Btn.MouseButton1Click:Connect(function()
    Menu.Visible = not Menu.Visible
end)

-- ==============================================
-- VAR
-- ==============================================
local ESP_ON = false
local AIMBOT_ON = false
local FARM_ON = false
local FOV_RADIUS = 120

-- ==============================================
-- FOV CÍRCULO
-- ==============================================
local FOV = Drawing.new("Circle")
FOV.Visible = false
FOV.Radius = FOV_RADIUS
FOV.Color = Color3.fromRGB(0,255,0)
FOV.Thickness = 2
FOV.Filled = false

-- ==============================================
-- ROLE
-- ==============================================
local function GetRole(plr)
    if not plr.Character then return "Player" end
    for _,v in pairs(plr.Character:GetChildren()) do
        if v:IsA("Tool") then
            if v.Name:lower():find("knife") then return "Murder" end
            if v.Name:lower():find("gun") then return "Sheriff" end
        end
    end
    return "Player"
end

-- ==============================================
-- BOTÕES
-- ==============================================
local Y = 20
local function AddToggle(nome, func)
    local b = Instance.new("TextButton", Menu)
    b.Size = UDim2.new(0.9,0,0,40)
    b.Position = UDim2.new(0.05,0,0,Y)
    b.Text = nome
    
    local state = false
    b.MouseButton1Click:Connect(function()
        state = not state
        b.BackgroundColor3 = state and Color3.new(0,0.5,0) or Color3.new(0.1,0.1,0.1)
        func(state)
    end)
    
    Y = Y + 50
end

AddToggle("ESP PRO", function(v) ESP_ON = v end)
AddToggle("Aimbot FOV", function(v) 
    AIMBOT_ON = v
    FOV.Visible = v
end)
AddToggle("Auto Farm", function(v) FARM_ON = v end)

-- ==============================================
-- LOOP
-- ==============================================
RunService.RenderStepped:Connect(function()

    -- FOV SEGUE MOUSE
    FOV.Position = Vector2.new(Mouse.X, Mouse.Y)

    -- ESP
    for _,plr in pairs(Players:GetPlayers()) do
        if plr ~= Player and plr.Character and plr.Character:FindFirstChild("Head") then
            local hl = plr.Character:FindFirstChild("HL")

            if ESP_ON then
                if not hl then
                    hl = Instance.new("Highlight", plr.Character)
                    hl.Name = "HL"
                end

                local role = GetRole(plr)
                if role == "Murder" then
                    hl.FillColor = Color3.new(1,0,0)
                elseif role == "Sheriff" then
                    hl.FillColor = Color3.new(0,0,1)
                else
                    hl.FillColor = Color3.new(0,1,0)
                end
            else
                if hl then hl:Destroy() end
            end
        end
    end

    -- AIMBOT
    if AIMBOT_ON then
        local closest, dist = nil, FOV_RADIUS

        for _,plr in pairs(Players:GetPlayers()) do
            if plr ~= Player and plr.Character and plr.Character:FindFirstChild("Head") then
                local pos, visible = Camera:WorldToViewportPoint(plr.Character.Head.Position)
                if visible then
                    local mag = (Vector2.new(pos.X, pos.Y) - Vector2.new(Mouse.X, Mouse.Y)).Magnitude
                    if mag < dist and GetRole(plr) == "Murder" then
                        dist = mag
                        closest = plr
                    end
                end
            end
        end

        if closest then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, closest.Character.Head.Position)
        end
    end
end)

-- AUTO FARM
RunService.Heartbeat:Connect(function()
    if FARM_ON then
        for _,v in pairs(Workspace:GetDescendants()) do
            if v:IsA("BasePart") and v.Name:lower():find("coin") then
                Player.Character.HumanoidRootPart.CFrame = v.CFrame
                task.wait()
            end
        end
    end
end)

print("🔥 MG ULTRA ATIVO")
