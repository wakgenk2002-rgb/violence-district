-- ============================================================
--  CheatGUI.lua  |  Speed + ESP + Fly LocalScript
--  Author  : You
--  Version : 2.0.0
--  GitHub  : https://github.com/wakgenk2002-rgb/violence-district
-- ============================================================

local Players        = game:GetService("Players")
local RunService     = game:GetService("RunService")
local UIS            = game:GetService("UserInputService")
local TweenService   = game:GetService("TweenService")
local LocalPlayer    = Players.LocalPlayer

-- ============================================================
--  SETTINGS
-- ============================================================
local SPEED          = 20
local DEFAULT_SPEED  = 16
local FLY_SPEED      = 50
local SPEED_ENABLED  = false
local ESP_ENABLED    = false
local FLY_ENABLED    = false

local highlights     = {}
local billboards     = {}

-- ============================================================
--  SPEED
-- ============================================================
local function applySpeed()
    local char = LocalPlayer.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.WalkSpeed = SPEED_ENABLED and SPEED or DEFAULT_SPEED
        end
    end
end

LocalPlayer.CharacterAdded:Connect(function()
    task.wait(1)
    applySpeed()
end)

-- ============================================================
--  FLY
-- ============================================================
local flyConn  = nil
local bodyVel  = nil
local bodyGyro = nil

local function stopFly()
    if flyConn  then flyConn:Disconnect();  flyConn  = nil end
    if bodyVel  then bodyVel:Destroy();     bodyVel  = nil end
    if bodyGyro then bodyGyro:Destroy();    bodyGyro = nil end

    local char = LocalPlayer.Character
    if char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then hum.PlatformStand = false end
    end
end

local function startFly()
    local char = LocalPlayer.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum then return end

    hum.PlatformStand = true

    bodyVel            = Instance.new("BodyVelocity")
    bodyVel.Velocity   = Vector3.zero
    bodyVel.MaxForce   = Vector3.new(1e5, 1e5, 1e5)
    bodyVel.P          = 1e4
    bodyVel.Parent     = hrp

    bodyGyro           = Instance.new("BodyGyro")
    bodyGyro.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
    bodyGyro.P         = 1e4
    bodyGyro.D         = 500
    bodyGyro.CFrame    = hrp.CFrame
    bodyGyro.Parent    = hrp

    local cam        = workspace.CurrentCamera
    local currentVel = Vector3.zero

    flyConn = RunService.Heartbeat:Connect(function(dt)
        if not FLY_ENABLED then stopFly(); return end

        local moveDir = Vector3.zero
        if UIS:IsKeyDown(Enum.KeyCode.W) then moveDir += cam.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.S) then moveDir -= cam.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.A) then moveDir -= cam.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) then moveDir += cam.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.Space)       then moveDir += Vector3.new(0,1,0) end
        if UIS:IsKeyDown(Enum.KeyCode.LeftControl)
        or UIS:IsKeyDown(Enum.KeyCode.C)           then moveDir -= Vector3.new(0,1,0) end

        local targetVel = moveDir.Magnitude > 0 and moveDir.Unit * FLY_SPEED or Vector3.zero
        currentVel      = currentVel:Lerp(targetVel, math.clamp(dt * 10, 0, 1))
        bodyVel.Velocity = currentVel

        local lookDir = Vector3.new(cam.CFrame.LookVector.X, 0, cam.CFrame.LookVector.Z)
        if lookDir.Magnitude > 0.01 then
            bodyGyro.CFrame = CFrame.new(Vector3.zero, lookDir)
        end
    end)
end

local function toggleFly()
    if FLY_ENABLED then stopFly() else startFly() end
end

LocalPlayer.CharacterAdded:Connect(function()
    task.wait(1)
    applySpeed()
    if FLY_ENABLED then startFly() end
end)

-- ============================================================
--  ESP
-- ============================================================
local function createESP(player)
    if player == LocalPlayer then return end
    local function buildESP(char)
        if highlights[player] then highlights[player]:Destroy(); highlights[player] = nil end
        if billboards[player] then billboards[player]:Destroy(); billboards[player] = nil end

        local hl = Instance.new("Highlight")
        hl.FillColor           = Color3.fromRGB(255, 50, 50)
        hl.OutlineColor        = Color3.fromRGB(255, 255, 255)
        hl.FillTransparency    = 0.5
        hl.OutlineTransparency = 0
        hl.Adornee             = char
        hl.Enabled             = ESP_ENABLED
        hl.Parent              = char
        highlights[player]     = hl

        local bb = Instance.new("BillboardGui")
        bb.Size         = UDim2.new(0, 120, 0, 30)
        bb.StudsOffset  = Vector3.new(0, 3, 0)
        bb.AlwaysOnTop  = true
        bb.Adornee      = char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart
        bb.Parent       = char
        bb.Enabled      = ESP_ENABLED
        billboards[player] = bb

        local lbl = Instance.new("TextLabel")
        lbl.Size                   = UDim2.new(1,0,1,0)
        lbl.BackgroundTransparency = 1
        lbl.TextColor3             = Color3.fromRGB(255,255,255)
        lbl.TextStrokeTransparency = 0
        lbl.TextStrokeColor3       = Color3.fromRGB(0,0,0)
        lbl.Font                   = Enum.Font.GothamBold
        lbl.TextScaled             = true
        lbl.Text                   = player.Name
        lbl.Parent                 = bb
    end
    if player.Character then buildESP(player.Character) end
    player.CharacterAdded:Connect(buildESP)
end

local function removeESP(player)
    if highlights[player] then highlights[player]:Destroy(); highlights[player] = nil end
    if billboards[player] then billboards[player]:Destroy(); billboards[player] = nil end
end

local function refreshESP()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            if highlights[p] then highlights[p].Enabled = ESP_ENABLED end
            if billboards[p] then billboards[p].Enabled = ESP_ENABLED end
        end
    end
end

for _, p in ipairs(Players:GetPlayers()) do createESP(p) end
Players.PlayerAdded:Connect(createESP)
Players.PlayerRemoving:Connect(removeESP)

-- ============================================================
--  GUI
-- ============================================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name           = "CheatGUI"
ScreenGui.ResetOnSpawn   = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent         = LocalPlayer:WaitForChild("PlayerGui")

local MainFrame = Instance.new("Frame")
MainFrame.Name             = "MainFrame"
MainFrame.Size             = UDim2.new(0, 280, 0, 390)
MainFrame.Position         = UDim2.new(0, 20, 0.5, -195)
MainFrame.BackgroundColor3 = Color3.fromRGB(12, 12, 18)
MainFrame.BorderSizePixel  = 0
MainFrame.ClipsDescendants = true
MainFrame.Parent           = ScreenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent       = MainFrame

local topBar = Instance.new("Frame")
topBar.Size            = UDim2.new(1, 0, 0, 4)
topBar.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
topBar.BorderSizePixel = 0
topBar.ZIndex          = 5
topBar.Parent          = MainFrame
local topGrad = Instance.new("UIGradient")
topGrad.Color = ColorSequence.new{
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255,60,60)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(255,140,60)),
}
topGrad.Parent = topBar

local stroke = Instance.new("UIStroke")
stroke.Color        = Color3.fromRGB(255,60,60)
stroke.Thickness    = 1
stroke.Transparency = 0.7
stroke.Parent       = MainFrame

-- Header
local Header = Instance.new("Frame")
Header.Size                 = UDim2.new(1,0,0,44)
Header.Position             = UDim2.new(0,0,0,4)
Header.BackgroundTransparency = 1
Header.Parent               = MainFrame

local Title = Instance.new("TextLabel")
Title.Size             = UDim2.new(1,-50,1,0)
Title.Position         = UDim2.new(0,14,0,0)
Title.BackgroundTransparency = 1
Title.Font             = Enum.Font.GothamBold
Title.TextSize         = 15
Title.TextColor3       = Color3.fromRGB(255,255,255)
Title.TextXAlignment   = Enum.TextXAlignment.Left
Title.Text             = "⚡  CheatGUI  v2.0"
Title.Parent           = Header

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size            = UDim2.new(0,28,0,28)
CloseBtn.Position        = UDim2.new(1,-36,0.5,-14)
CloseBtn.BackgroundColor3 = Color3.fromRGB(200,40,40)
CloseBtn.Font            = Enum.Font.GothamBold
CloseBtn.TextSize        = 14
CloseBtn.TextColor3      = Color3.fromRGB(255,255,255)
CloseBtn.Text            = "✕"
CloseBtn.BorderSizePixel = 0
CloseBtn.Parent          = Header
local closeCr = Instance.new("UICorner")
closeCr.CornerRadius = UDim.new(0,6)
closeCr.Parent       = CloseBtn

local Divider = Instance.new("Frame")
Divider.Size            = UDim2.new(1,-28,0,1)
Divider.Position        = UDim2.new(0,14,0,48)
Divider.BackgroundColor3 = Color3.fromRGB(255,60,60)
Divider.BackgroundTransparency = 0.7
Divider.BorderSizePixel = 0
Divider.Parent          = MainFrame

-- ── Helper: Toggle ───────────────────────────────────────────
local function makeToggle(parent, yPos, label, startState, onToggle)
    local row = Instance.new("Frame")
    row.Size             = UDim2.new(1,-28,0,44)
    row.Position         = UDim2.new(0,14,0,yPos)
    row.BackgroundTransparency = 1
    row.Parent           = parent

    local lbl = Instance.new("TextLabel")
    lbl.Size             = UDim2.new(1,-60,1,0)
    lbl.BackgroundTransparency = 1
    lbl.Font             = Enum.Font.Gotham
    lbl.TextSize         = 13
    lbl.TextColor3       = Color3.fromRGB(200,200,210)
    lbl.TextXAlignment   = Enum.TextXAlignment.Left
    lbl.Text             = label
    lbl.Parent           = row

    local pill = Instance.new("Frame")
    pill.Size            = UDim2.new(0,48,0,26)
    pill.Position        = UDim2.new(1,-48,0.5,-13)
    pill.BackgroundColor3 = startState and Color3.fromRGB(255,60,60) or Color3.fromRGB(50,50,60)
    pill.BorderSizePixel = 0
    pill.Parent          = row
    local pillCr = Instance.new("UICorner")
    pillCr.CornerRadius  = UDim.new(1,0)
    pillCr.Parent        = pill

    local knob = Instance.new("Frame")
    knob.Size            = UDim2.new(0,20,0,20)
    knob.Position        = startState and UDim2.new(1,-23,0.5,-10) or UDim2.new(0,3,0.5,-10)
    knob.BackgroundColor3 = Color3.fromRGB(255,255,255)
    knob.BorderSizePixel = 0
    knob.Parent          = pill
    local knobCr = Instance.new("UICorner")
    knobCr.CornerRadius  = UDim.new(1,0)
    knobCr.Parent        = knob

    local state = startState
    local ti    = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

    local btn = Instance.new("TextButton")
    btn.Size             = UDim2.new(1,0,1,0)
    btn.BackgroundTransparency = 1
    btn.Text             = ""
    btn.Parent           = row

    btn.MouseButton1Click:Connect(function()
        state = not state
        TweenService:Create(pill, ti, {BackgroundColor3 = state and Color3.fromRGB(255,60,60) or Color3.fromRGB(50,50,60)}):Play()
        TweenService:Create(knob, ti, {Position = state and UDim2.new(1,-23,0.5,-10) or UDim2.new(0,3,0.5,-10)}):Play()
        onToggle(state)
    end)
end

-- ── Helper: Slider ───────────────────────────────────────────
local function makeSlider(parent, yPos, label, minVal, maxVal, defaultVal, onChange)
    local row = Instance.new("Frame")
    row.Size             = UDim2.new(1,-28,0,56)
    row.Position         = UDim2.new(0,14,0,yPos)
    row.BackgroundTransparency = 1
    row.Parent           = parent

    local lbl = Instance.new("TextLabel")
    lbl.Size             = UDim2.new(1,-50,0,20)
    lbl.BackgroundTransparency = 1
    lbl.Font             = Enum.Font.Gotham
    lbl.TextSize         = 13
    lbl.TextColor3       = Color3.fromRGB(200,200,210)
    lbl.TextXAlignment   = Enum.TextXAlignment.Left
    lbl.Text             = label
    lbl.Parent           = row

    local valLabel = Instance.new("TextLabel")
    valLabel.Size        = UDim2.new(0,46,0,20)
    valLabel.Position    = UDim2.new(1,-46,0,0)
    valLabel.BackgroundTransparency = 1
    valLabel.Font        = Enum.Font.GothamBold
    valLabel.TextSize    = 13
    valLabel.TextColor3  = Color3.fromRGB(255,100,100)
    valLabel.TextXAlignment = Enum.TextXAlignment.Right
    valLabel.Text        = tostring(defaultVal)
    valLabel.Parent      = row

    local track = Instance.new("Frame")
    track.Size           = UDim2.new(1,0,0,6)
    track.Position       = UDim2.new(0,0,0,30)
    track.BackgroundColor3 = Color3.fromRGB(50,50,60)
    track.BorderSizePixel = 0
    track.Parent         = row
    local trackCr = Instance.new("UICorner")
    trackCr.CornerRadius = UDim.new(1,0)
    trackCr.Parent       = track

    local fill = Instance.new("Frame")
    fill.Size            = UDim2.new((defaultVal-minVal)/(maxVal-minVal),0,1,0)
    fill.BackgroundColor3 = Color3.fromRGB(255,60,60)
    fill.BorderSizePixel = 0
    fill.Parent          = track
    local fillCr = Instance.new("UICorner")
    fillCr.CornerRadius  = UDim.new(1,0)
    fillCr.Parent        = fill

    local thumb = Instance.new("Frame")
    thumb.Size           = UDim2.new(0,14,0,14)
    thumb.AnchorPoint    = Vector2.new(0.5,0.5)
    thumb.Position       = UDim2.new((defaultVal-minVal)/(maxVal-minVal),0,0.5,0)
    thumb.BackgroundColor3 = Color3.fromRGB(255,255,255)
    thumb.BorderSizePixel = 0
    thumb.ZIndex         = 3
    thumb.Parent         = track
    local thumbCr = Instance.new("UICorner")
    thumbCr.CornerRadius = UDim.new(1,0)
    thumbCr.Parent       = thumb

    local dragging = false
    local dragBtn  = Instance.new("TextButton")
    dragBtn.Size   = UDim2.new(1,0,0,20)
    dragBtn.Position = UDim2.new(0,0,0,22)
    dragBtn.BackgroundTransparency = 1
    dragBtn.Text   = ""
    dragBtn.ZIndex = 4
    dragBtn.Parent = row

    local function updateSlider(inputX)
        local abs   = track.AbsolutePosition.X
        local width = track.AbsoluteSize.X
        local ratio = math.clamp((inputX-abs)/width, 0, 1)
        local value = math.floor(minVal + ratio*(maxVal-minVal))
        fill.Size      = UDim2.new(ratio,0,1,0)
        thumb.Position = UDim2.new(ratio,0,0.5,0)
        valLabel.Text  = tostring(value)
        onChange(value)
    end

    dragBtn.MouseButton1Down:Connect(function() dragging = true end)
    UIS.InputChanged:Connect(function(inp)
        if dragging and inp.UserInputType == Enum.UserInputType.MouseMovement then
            updateSlider(inp.Position.X)
        end
    end)
    UIS.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
    end)
    dragBtn.MouseButton1Up:Connect(function() dragging = false end)
end

-- ── Content ──────────────────────────────────────────────────
local content = Instance.new("Frame")
content.Size             = UDim2.new(1,0,1,-54)
content.Position         = UDim2.new(0,0,0,54)
content.BackgroundTransparency = 1
content.Parent           = MainFrame

local function makeSep(yPos)
    local s = Instance.new("Frame")
    s.Size            = UDim2.new(1,-28,0,1)
    s.Position        = UDim2.new(0,14,0,yPos)
    s.BackgroundColor3 = Color3.fromRGB(255,255,255)
    s.BackgroundTransparency = 0.9
    s.BorderSizePixel = 0
    s.Parent          = content
end

-- Speed
makeToggle(content, 4, "⚡  Speed Hack", SPEED_ENABLED, function(state)
    SPEED_ENABLED = state; applySpeed()
end)
makeSlider(content, 48, "   Walk Speed", 16, 100, SPEED, function(val)
    SPEED = val; if SPEED_ENABLED then applySpeed() end
end)

makeSep(110)

-- ESP
makeToggle(content, 118, "👁  ESP / Player Highlight", ESP_ENABLED, function(state)
    ESP_ENABLED = state; refreshESP()
end)

makeSep(168)

-- Fly
makeToggle(content, 176, "🕊  Fly (Smooth)", FLY_ENABLED, function(state)
    FLY_ENABLED = state; toggleFly()
end)
makeSlider(content, 220, "   Fly Speed", 10, 200, FLY_SPEED, function(val)
    FLY_SPEED = val
end)

local flyHint = Instance.new("TextLabel")
flyHint.Size             = UDim2.new(1,-28,0,18)
flyHint.Position         = UDim2.new(0,14,0,282)
flyHint.BackgroundTransparency = 1
flyHint.Font             = Enum.Font.Gotham
flyHint.TextSize         = 10
flyHint.TextColor3       = Color3.fromRGB(90,90,110)
flyHint.TextXAlignment   = Enum.TextXAlignment.Left
flyHint.Text             = "   WASD terbang  •  Space naik  •  C / Ctrl turun"
flyHint.Parent           = content

-- Status bar
local statusBar = Instance.new("Frame")
statusBar.Size           = UDim2.new(1,0,0,26)
statusBar.Position       = UDim2.new(0,0,1,-26)
statusBar.BackgroundColor3 = Color3.fromRGB(8,8,14)
statusBar.BorderSizePixel = 0
statusBar.Parent         = MainFrame

local statusLbl = Instance.new("TextLabel")
statusLbl.Size           = UDim2.new(1,-14,1,0)
statusLbl.Position       = UDim2.new(0,14,0,0)
statusLbl.BackgroundTransparency = 1
statusLbl.Font           = Enum.Font.Gotham
statusLbl.TextSize       = 11
statusLbl.TextColor3     = Color3.fromRGB(120,120,140)
statusLbl.TextXAlignment = Enum.TextXAlignment.Left
statusLbl.Text           = "Ready  •  RightShift to hide"
statusLbl.Parent         = statusBar

-- ── Drag ────────────────────────────────────────────────────
local draggingGui, dragStart, frameStart
Header.InputBegan:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 then
        draggingGui = true
        dragStart   = inp.Position
        frameStart  = MainFrame.Position
    end
end)
UIS.InputChanged:Connect(function(inp)
    if draggingGui and inp.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = inp.Position - dragStart
        MainFrame.Position = UDim2.new(
            frameStart.X.Scale, frameStart.X.Offset + delta.X,
            frameStart.Y.Scale, frameStart.Y.Offset + delta.Y
        )
    end
end)
UIS.InputEnded:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 then draggingGui = false end
end)

-- Close
CloseBtn.MouseButton1Click:Connect(function()
    TweenService:Create(MainFrame, TweenInfo.new(0.25), {Size = UDim2.new(0,280,0,0)}):Play()
    task.wait(0.26)
    MainFrame.Visible = false
end)

-- RightShift — tanpa gp check agar tetap jalan walau shiftlock dimatiin
UIS.InputBegan:Connect(function(inp)
    if inp.KeyCode == Enum.KeyCode.RightShift then
        MainFrame.Visible = not MainFrame.Visible
        if MainFrame.Visible then
            MainFrame.Size = UDim2.new(0,280,0,0)
            TweenService:Create(MainFrame, TweenInfo.new(0.25), {Size = UDim2.new(0,280,0,390)}):Play()
        end
    end
end)

-- Open animation
MainFrame.Size = UDim2.new(0,280,0,0)
TweenService:Create(MainFrame, TweenInfo.new(0.35, Enum.EasingStyle.Back), {Size = UDim2.new(0,280,0,390)}):Play()

print("[CheatGUI] v2.0 Loaded! RightShift to toggle.")
