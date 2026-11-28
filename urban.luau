-- ============================================================
-- LISHSCRIPT v3 | FULL BYPASS (ESP LINE + AIM FIX)
-- ============================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")

local LP = Players.LocalPlayer
local Cam = Workspace.CurrentCamera

Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    Cam = Workspace.CurrentCamera
end)

local S = {
    AimAssist = false, AimStrength = 35, AimPart = "Head", 
    ShowFOV = false, FOVSize = 200, 
    ESPBox = false, ESPHealth = false, ESPName = false, ESPDist = false, ESPLine = false,
    ESPMaxDist = 1000, ESPColor = Color3.fromRGB(255, 255, 255),
    PotatoMode = false
}

-- State untuk detect bila skrin disentuh (tembak)
local isDragging = false
UserInputService.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        isDragging = true
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        isDragging = false
    end
end)

local UI_BG = Color3.fromRGB(24, 25, 28)
local UI_PANEL = Color3.fromRGB(32, 34, 38)
local UI_DEEP = Color3.fromRGB(16, 17, 20)
local UI_TEXT = Color3.fromRGB(210, 210, 210)
local UI_SUBTEXT = Color3.fromRGB(120, 125, 135)
local UI_ACCENT = Color3.fromRGB(0, 255, 100)

local function GetRoot(c) return c and c:FindFirstChild("HumanoidRootPart") end
local function GetHum(c) return c and c:FindFirstChildOfClass("Humanoid") end
local function Alive(c) local h=GetHum(c) return h~=nil and h.Health>0 end

local myRoot = nil
RunService.Heartbeat:Connect(function()
    myRoot = LP.Character and GetRoot(LP.Character)
end)

local PlayerSet = {}
local function WatchPlayer(p)
    if p.Character then PlayerSet[p.Character] = true end
    p.CharacterAdded:Connect(function(c) PlayerSet[c] = true end)
    p.CharacterRemoving:Connect(function(c) PlayerSet[c] = nil end)
end
for _, p in pairs(Players:GetPlayers()) do WatchPlayer(p) end
Players.PlayerAdded:Connect(WatchPlayer)

local function IsInSafeZone(char)
    if not char then return false end
    if char:FindFirstChildOfClass("ForceField") then return true end
    local ok, isSafe = pcall(function() return char:GetAttribute("InSafeZone") end)
    return ok and isSafe or false
end

local function HasClearLOS(from, to, ignoreList)
    local rp = RaycastParams.new()
    rp.FilterType = Enum.RaycastFilterType.Exclude
    rp.FilterDescendantsInstances = ignoreList or {}
    local ok, result = pcall(function() return Workspace:Raycast(from, to - from, rp) end)
    if not ok or not result then return true end
    if not result.Instance.CanCollide then return true end
    return false
end

pcall(function()
    local old = LP.PlayerGui:FindFirstChild("LISH_GUI")
    if old then old:Destroy() end
    local oldC = game:GetService("CoreGui"):FindFirstChild("LISH_GUI")
    if oldC then oldC:Destroy() end
end)

local Gui = Instance.new("ScreenGui")
Gui.Name = "LISH_GUI"
Gui.ResetOnSpawn = false
Gui.IgnoreGuiInset = true
Gui.Parent = LP:WaitForChild("PlayerGui")

local F = Instance.new("Frame")
F.Size = UDim2.new(0.9, 0, 0.8, 0) 
F.Position = UDim2.new(0.5, 0, 0.5, 0)
F.AnchorPoint = Vector2.new(0.5, 0.5)
F.BackgroundColor3 = UI_BG
F.BackgroundTransparency = 0.05
F.BorderSizePixel = 0
F.Parent = Gui
Instance.new("UICorner", F).CornerRadius = UDim.new(0, 10)

local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 40)
TopBar.BackgroundColor3 = UI_PANEL
TopBar.Parent = F
Instance.new("UICorner", TopBar).CornerRadius = UDim.new(0, 10)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -50, 1, 0)
title.Position = UDim2.new(0, 15, 0, 0)
title.BackgroundTransparency = 1
title.Text = "LishScript v3 | BYPASS"
title.TextColor3 = UI_TEXT
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = TopBar

local hideBtn = Instance.new("TextButton")
hideBtn.Size = UDim2.new(0, 30, 0, 30)
hideBtn.Position = UDim2.new(1, -35, 0.5, -15)
hideBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
hideBtn.Text = "X"
hideBtn.TextColor3 = Color3.fromRGB(255,255,255)
hideBtn.Font = Enum.Font.GothamBold
hideBtn.Parent = TopBar
Instance.new("UICorner", hideBtn).CornerRadius = UDim.new(0, 6)

local Page = Instance.new("ScrollingFrame")
Page.Size = UDim2.new(1, -10, 1, -50)
Page.Position = UDim2.new(0, 5, 0, 45)
Page.BackgroundTransparency = 1
Page.ScrollBarThickness = 3
Page.AutomaticCanvasSize = Enum.AutomaticSize.Y
Page.Parent = F

local yPos = 0

local function CreateToggle(text, stateKey)
    local bg = Instance.new("Frame")
    bg.Size = UDim2.new(1, 0, 0, 40)
    bg.Position = UDim2.new(0, 0, 0, yPos)
    bg.BackgroundColor3 = UI_PANEL
    bg.Parent = Page
    Instance.new("UICorner", bg).CornerRadius = UDim.new(0, 6)
    
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -40, 1, 0)
    lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = UI_SUBTEXT
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = bg

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.Parent = bg

    local function updateUI()
        if S[stateKey] then
            lbl.TextColor3 = UI_ACCENT
            bg.BackgroundColor3 = Color3.fromRGB(40, 44, 48)
        else
            lbl.TextColor3 = UI_SUBTEXT
            bg.BackgroundColor3 = UI_PANEL
        end
    end

    btn.MouseButton1Click:Connect(function()
        S[stateKey] = not S[stateKey]
        updateUI()
    end)
    updateUI()
    yPos = yPos + 45
end

local function CreateSlider(text, min, max, stateKey)
    local bg = Instance.new("Frame")
    bg.Size = UDim2.new(1, 0, 0, 60)
    bg.Position = UDim2.new(0, 0, 0, yPos)
    bg.BackgroundColor3 = UI_PANEL
    bg.Parent = Page
    Instance.new("UICorner", bg).CornerRadius = UDim.new(0, 6)
    
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -20, 0, 20)
    lbl.Position = UDim2.new(0, 10, 0, 5)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = UI_TEXT
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 12
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = bg

    local valLbl = Instance.new("TextLabel")
    valLbl.Size = UDim2.new(0, 40, 0, 20)
    valLbl.Position = UDim2.new(1, -50, 0, 5)
    valLbl.BackgroundTransparency = 1
    valLbl.Text = tostring(S[stateKey])
    valLbl.TextColor3 = UI_ACCENT
    valLbl.Font = Enum.Font.GothamBold
    valLbl.TextSize = 12
    valLbl.TextXAlignment = Enum.TextXAlignment.Right
    valLbl.Parent = bg

    local track = Instance.new("Frame")
    track.Size = UDim2.new(1, -20, 0, 6)
    track.Position = UDim2.new(0, 10, 0, 35)
    track.BackgroundColor3 = UI_DEEP
    track.Parent = bg
    Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

    local fill = Instance.new("Frame")
    local initialPct = (S[stateKey] - min) / (max - min)
    fill.Size = UDim2.new(initialPct, 0, 1, 0)
    fill.BackgroundColor3 = UI_ACCENT
    fill.Parent = track
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

    local hit = Instance.new("TextButton")
    hit.Size = UDim2.new(1, 0, 1, 0)
    hit.BackgroundTransparency = 1
    hit.Text = ""
    hit.Parent = bg

    local dragging = false
    hit.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if not dragging then return end
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            local mx = input.Position.X - hit.AbsolutePosition.X
            local pct = math.clamp(mx / hit.AbsoluteSize.X, 0, 1)
            local v = math.floor(min + (pct * (max - min)))
            
            S[stateKey] = v
            valLbl.Text = tostring(v)
            fill.Size = UDim2.new(pct, 0, 1, 0)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    yPos = yPos + 65
end

local function CreateSelector(text, stateKey, options)
    local bg = Instance.new("Frame")
    bg.Size = UDim2.new(1, 0, 0, 40)
    bg.Position = UDim2.new(0, 0, 0, yPos)
    bg.BackgroundColor3 = UI_PANEL
    bg.Parent = Page
    Instance.new("UICorner", bg).CornerRadius = UDim.new(0, 6)
    
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(0.5, -10, 1, 0)
    lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = UI_TEXT
    lbl.Font = Enum.Font.GothamMedium
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = bg

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.5, -10, 0, 28)
    btn.Position = UDim2.new(0.5, 0, 0.5, -14)
    btn.BackgroundColor3 = UI_DEEP
    btn.Text = tostring(S[stateKey])
    btn.TextColor3 = UI_ACCENT
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 12
    btn.Parent = bg
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

    local optIndex = 1
    for i, v in ipairs(options) do if v == S[stateKey] then optIndex = i break end end

    btn.MouseButton1Click:Connect(function()
        optIndex = optIndex + 1
        if optIndex > #options then optIndex = 1 end
        S[stateKey] = options[optIndex]
        btn.Text = tostring(S[stateKey])
    end)
    yPos = yPos + 45
end

-- BINA MENU
CreateToggle("Aim Assist (Hold Screen)", "AimAssist")
CreateSlider("Aim Strength", 0, 100, "AimStrength")
CreateSelector("Target Part", "AimPart", {"Head", "Torso", "Neck", "Random"})
CreateToggle("Show FOV", "ShowFOV")
CreateSlider("FOV Radius", 50, 500, "FOVSize")
CreateToggle("ESP Box", "ESPBox")
CreateToggle("ESP Health", "ESPHealth")
CreateToggle("ESP Name", "ESPName")
CreateToggle("ESP Distance", "ESPDist")
CreateToggle("ESP Tracer Line", "ESPLine")
CreateSelector("ESP Color", "ESPColor", {Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 0, 0), Color3.fromRGB(0, 255, 0), Color3.fromRGB(0, 255, 255)})
CreateToggle("Potato Graphics", "PotatoMode")

local FloatBtn = Instance.new("TextButton")
FloatBtn.Size = UDim2.new(0, 45, 0, 45)
FloatBtn.Position = UDim2.new(1, -60, 0.5, 0)
FloatBtn.BackgroundColor3 = UI_PANEL
FloatBtn.Text = "L"
FloatBtn.TextColor3 = UI_ACCENT
FloatBtn.Font = Enum.Font.GothamBold
FloatBtn.TextSize = 16
FloatBtn.Active = true
FloatBtn.Draggable = true
FloatBtn.Parent = Gui
Instance.new("UICorner", FloatBtn).CornerRadius = UDim.new(1, 0)

hideBtn.MouseButton1Click:Connect(function() F.Visible = false FloatBtn.Visible = true end)
FloatBtn.MouseButton1Click:Connect(function() F.Visible = true FloatBtn.Visible = false end)

-- FOV CIRCLE
local fovFrame = Instance.new("Frame")
fovFrame.AnchorPoint = Vector2.new(0.5, 0.5)
fovFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
fovFrame.BackgroundTransparency = 1
fovFrame.Visible = false
fovFrame.Parent = Gui
Instance.new("UICorner", fovFrame).CornerRadius = UDim.new(1, 0)
local fovStroke = Instance.new("UIStroke", fovFrame)
fovStroke.Color = UI_TEXT
fovStroke.Thickness = 1

-- POTATO MODE
local ogLighting = {}
local function TogglePotato()
    if S.PotatoMode then
        ogLighting.Shadows = Lighting.GlobalShadows
        ogLighting.Fog = Lighting.FogEnd
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 1000
        for _, v in pairs(Workspace:GetDescendants()) do
            if v:IsA("BasePart") and v.Material ~= Enum.Material.SmoothPlastic then
                pcall(function() v.Material = Enum.Material.SmoothPlastic end)
            end
        end
    else
        if ogLighting.Shadows ~= nil then
            Lighting.GlobalShadows = ogLighting.Shadows
            Lighting.FogEnd = ogLighting.Fog
        end
    end
end

-- ESP SYSTEM
local ESPFolder = Instance.new("Folder", Gui)
local ESPObjects = {}

local function CreateESP(char)
    if ESPObjects[char] then return ESPObjects[char] end
    
    -- Billboard untuk Text
    local bbg = Instance.new("BillboardGui", char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart"))
    bbg.Size = UDim2.new(0, 200, 0, 60)
    bbg.StudsOffset = Vector3.new(0, 2.5, 0)
    bbg.AlwaysOnTop = true
    bbg.Parent = ESPFolder
    
    local nameLbl = Instance.new("TextLabel", bbg)
    nameLbl.Size = UDim2.new(1, 0, 0.35, 0)
    nameLbl.BackgroundTransparency = 1
    nameLbl.Text = char.Name
    nameLbl.TextStrokeTransparency = 0
    nameLbl.Font = Enum.Font.GothamBold
    nameLbl.TextSize = 14

    local distLbl = Instance.new("TextLabel", bbg)
    distLbl.Size = UDim2.new(1, 0, 0.3, 0)
    distLbl.Position = UDim2.new(0, 0, 0.7, 0)
    distLbl.BackgroundTransparency = 1
    distLbl.TextStrokeTransparency = 0
    distLbl.Font = Enum.Font.GothamMedium
    distLbl.TextSize = 11

    local box = Instance.new("Frame", bbg)
    box.Size = UDim2.new(1, 0, 1, 0)
    box.BackgroundTransparency = 1
    box.BorderSizePixel = 2
    box.Visible = false
    
    -- Tracer Line (Guna Frame nipis)
    local line = Instance.new("Frame", Gui)
    line.AnchorPoint = Vector2.new(0.5, 0.5)
    line.BackgroundColor3 = S.ESPColor
    line.BorderSizePixel = 0
    line.Visible = false
    
    local data = {bbg=bbg, name=nameLbl, dist=distLbl, box=box, line=line}
    ESPObjects[char] = data
    return data
end

-- RENDER LOOP
RunService.RenderStepped:Connect(function()
    if not Cam then return end
    fovFrame.Visible = S.ShowFOV
    fovFrame.Size = UDim2.new(0, S.FOVSize * 2, 0, S.FOVSize * 2)
    if S.PotatoMode and tick() % 5 < 0.1 then TogglePotato() end
    
    local vpSize = Cam.ViewportSize
    for char, data in pairs(ESPObjects) do
        if not char.Parent or not Alive(char) or char == LP.Character or IsInSafeZone(char) then
            data.bbg:Destroy()
            if data.line then data.line:Destroy() end
            ESPObjects[char] = nil
        end
    end
    
    for char in pairs(PlayerSet) do
        if char.Parent and Alive(char) and char ~= LP.Character and not IsInSafeZone(char) then
            local root = GetRoot(char)
            if root and myRoot then
                local dist = (myRoot.Position - root.Position).Magnitude
                if dist <= S.ESPMaxDist then
                    local data = CreateESP(char)
                    data.name.Visible = S.ESPName
                    data.dist.Visible = S.ESPDist
                    data.box.Visible = S.ESPBox
                    
                    if S.ESPDist then data.dist.Text = "[" .. math.floor(dist) .. "m]" end
                    data.name.TextColor3 = S.ESPColor
                    data.dist.TextColor3 = S.ESPColor
                    data.box.BorderColor3 = S.ESPColor
                    
                    -- LINE TRACER LOGIC
                    if S.ESPLine then
                        local sp, onScreen = Cam:WorldToViewportPoint(root.Position)
                        if onScreen then
                            local startPos = Vector2.new(vpSize.X / 2, vpSize.Y)
                            local endPos = Vector2.new(sp.X, sp.Y)
                            local length = (startPos - endPos).Magnitude
                            local angle = math.deg(math.atan2(endPos.Y - startPos.Y, endPos.X - startPos.X))
                            
                            data.line.Visible = true
                            data.line.Size = UDim2.new(0, length, 0, 1)
                            data.line.Position = UDim2.new(0, startPos.X, 0, startPos.Y)
                            data.line.Rotation = angle
                            data.line.BackgroundColor3 = S.ESPColor
                        else
                            data.line.Visible = false
                        end
                    else
                        data.line.Visible = false
                    end
                elseif ESPObjects[char] then
                    ESPObjects[char].bbg.Enabled = false
                    if ESPObjects[char].line then ESPObjects[char].line.Visible = false end
                end
            end
        end
    end

    -- AIM ASSIST LOGIC (Aktif bila skrin disentuh/tembak)
    if S.AimAssist and myRoot and isDragging then
        local closest = nil
        local shortestDist = S.FOVSize
        local center = Cam.ViewportSize / 2
        
        for char in pairs(PlayerSet) do
            if char.Parent and Alive(char) and char ~= LP.Character and not IsInSafeZone(char) then
                local pName = S.AimPart == "Random" and ({"Head", "Torso", "Neck"})[math.random(1,3)] or S.AimPart
                local target = char:FindFirstChild(pName)
                local root = GetRoot(char)
                
                if target and root then
                    local dist = (myRoot.Position - root.Position).Magnitude
                    if dist <= S.ESPMaxDist then
                        local sp, on = Cam:WorldToViewportPoint(target.Position)
                        if on then
                            local dTC = (Vector2.new(sp.X, sp.Y) - center).Magnitude
                            if dTC < shortestDist then
                                local ignore = {LP.Character, char}
                                if HasClearLOS(Cam.CFrame.Position, target.Position, ignore) then
                                    shortestDist = dTC
                                    closest = target
                                end
                            end
                        end
                    end
                end
            end
        end
        
        if closest then
            local lookAt = CFrame.new(Cam.CFrame.Position, closest.Position)
            Cam.CFrame = Cam.CFrame:Lerp(lookAt, S.AimStrength / 100)
        end
    end
end)

print("[LISHSCRIPT v3] Loaded with ESP Lines.")
