-- REBRANDED TO M7 HUB | ALL BLACK + WHITE TEXT, WIDER FRAME, BIGGER PROGRESS
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local lp = Players.LocalPlayer

local STEAL_RADIUS = 60
local STEAL_DURATION = 1.3
local isStealing = false
local autoStealEnabled = true
local StealData = {}

-- UI Elements
local mainFrame = nil
local stealLabel = nil
local percentLabel = nil
local fpsLabel = nil
local pingLabel = nil
local progressBarBg = nil
local progressFill = nil
local toggleButton = nil

local WHITE = Color3.fromRGB(255, 255, 255)
local DARK_GRAY = Color3.fromRGB(40, 40, 40)
local BLACK = Color3.fromRGB(0, 0, 0)

-- Update FPS & Ping
local function updateTopBar()
    local fps = 60
    local ping = 0
    local framesCount = 0
    local last = tick()
    
    RunService.RenderStepped:Connect(function()
        framesCount = framesCount + 1
        if tick() - last >= 1 then
            fps = framesCount
            framesCount = 0
            last = tick()
        end
        local network = Stats:FindFirstChild("Network")
        if network and network:FindFirstChild("ServerStatsItem") then
            local dataPing = network.ServerStatsItem:FindFirstChild("Data Ping")
            if dataPing then ping = math.floor(dataPing:GetValue()) end
        end
        if fpsLabel then fpsLabel.Text = "FPS: " .. fps end
        if pingLabel then pingLabel.Text = ping .. "ms" end
    end)
end

local function updateProgressBar(p)
    if progressFill then
        progressFill.Size = UDim2.new(p, 0, 1, 0)
    end
    if percentLabel then
        percentLabel.Text = math.floor(p * 100) .. "%"
    end
end

local function setupUI()
    local sg = lp.PlayerGui:FindFirstChild("M7HubGui")
    if not sg then
        sg = Instance.new("ScreenGui")
        sg.Name = "M7HubGui"
        sg.ResetOnSpawn = false
        sg.Parent = lp.PlayerGui
        sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    end

    if not mainFrame then
        -- Main container – wider (big left/right), shorter height, pure black, radius 63
        mainFrame = Instance.new("Frame")
        mainFrame.Size = UDim2.new(0, 260, 0, 65)   -- wider, small height
        mainFrame.Position = UDim2.new(0.5, -130, 1, -75)  -- bottom center
        mainFrame.BackgroundColor3 = BLACK
        mainFrame.BackgroundTransparency = 0
        mainFrame.BorderSizePixel = 0
        mainFrame.Parent = sg
        
        -- Corner radius = 63 (very rounded)
        local corner = Instance.new("UICorner", mainFrame)
        corner.CornerRadius = UDim.new(0, 63)
        
        -- "STEAL" text (white)
        stealLabel = Instance.new("TextLabel")
        stealLabel.Size = UDim2.new(0, 50, 0, 20)
        stealLabel.Position = UDim2.new(0, 8, 0, 5)
        stealLabel.BackgroundTransparency = 1
        stealLabel.Font = Enum.Font.SourceSansBold
        stealLabel.TextSize = 15
        stealLabel.TextColor3 = WHITE
        stealLabel.Text = "STEAL"
        stealLabel.TextXAlignment = Enum.TextXAlignment.Left
        stealLabel.Parent = mainFrame
        
        -- Percent label (white)
        percentLabel = Instance.new("TextLabel")
        percentLabel.Size = UDim2.new(0, 40, 0, 20)
        percentLabel.Position = UDim2.new(0, 58, 0, 5)
        percentLabel.BackgroundTransparency = 1
        percentLabel.Font = Enum.Font.SourceSansBold
        percentLabel.TextSize = 15
        percentLabel.TextColor3 = WHITE
        percentLabel.Text = "0%"
        percentLabel.TextXAlignment = Enum.TextXAlignment.Left
        percentLabel.Parent = mainFrame
        
        -- Toggle button (ON/OFF) – white background, black text
        toggleButton = Instance.new("TextButton")
        toggleButton.Size = UDim2.new(0, 42, 0, 20)
        toggleButton.Position = UDim2.new(1, -50, 0, 5)
        toggleButton.BackgroundColor3 = WHITE
        toggleButton.BackgroundTransparency = 0
        toggleButton.BorderSizePixel = 0
        toggleButton.Font = Enum.Font.SourceSansBold
        toggleButton.TextSize = 12
        toggleButton.TextColor3 = BLACK
        toggleButton.Text = "ON"
        toggleButton.Parent = mainFrame
        local btnCorner = Instance.new("UICorner", toggleButton)
        btnCorner.CornerRadius = UDim.new(0, 8)
        
        -- FPS label (white)
        fpsLabel = Instance.new("TextLabel")
        fpsLabel.Size = UDim2.new(0, 55, 0, 18)
        fpsLabel.Position = UDim2.new(0, 8, 0, 28)
        fpsLabel.BackgroundTransparency = 1
        fpsLabel.Font = Enum.Font.SourceSansBold
        fpsLabel.TextSize = 12
        fpsLabel.TextColor3 = WHITE
        fpsLabel.Text = "FPS: 60"
        fpsLabel.TextXAlignment = Enum.TextXAlignment.Left
        fpsLabel.Parent = mainFrame
        
        -- Ping label (white)
        pingLabel = Instance.new("TextLabel")
        pingLabel.Size = UDim2.new(0, 45, 0, 18)
        pingLabel.Position = UDim2.new(0, 65, 0, 28)
        pingLabel.BackgroundTransparency = 1
        pingLabel.Font = Enum.Font.SourceSansBold
        pingLabel.TextSize = 12
        pingLabel.TextColor3 = WHITE
        pingLabel.Text = "0ms"
        pingLabel.TextXAlignment = Enum.TextXAlignment.Left
        pingLabel.Parent = mainFrame
        
        -- Progress bar background (slightly bigger height)
        progressBarBg = Instance.new("Frame")
        progressBarBg.Size = UDim2.new(1, -16, 0, 6)   -- 6px tall (bigger than before)
        progressBarBg.Position = UDim2.new(0, 8, 0, 52)
        progressBarBg.BackgroundColor3 = DARK_GRAY
        progressBarBg.BackgroundTransparency = 0
        progressBarBg.BorderSizePixel = 0
        progressBarBg.Parent = mainFrame
        local bgCorner = Instance.new("UICorner", progressBarBg)
        bgCorner.CornerRadius = UDim.new(0, 3)
        
        -- Progress fill (white)
        progressFill = Instance.new("Frame")
        progressFill.Size = UDim2.new(0, 0, 1, 0)
        progressFill.BackgroundColor3 = WHITE
        progressFill.BorderSizePixel = 0
        progressFill.Parent = progressBarBg
        local fillCorner = Instance.new("UICorner", progressFill)
        fillCorner.CornerRadius = UDim.new(0, 3)
        
        -- Toggle logic
        local function updateToggleVisuals()
            if autoStealEnabled then
                toggleButton.Text = "ON"
                toggleButton.BackgroundColor3 = WHITE
                toggleButton.TextColor3 = BLACK
            else
                toggleButton.Text = "OFF"
                toggleButton.BackgroundColor3 = DARK_GRAY
                toggleButton.TextColor3 = WHITE
                updateProgressBar(0)
            end
        end
        
        updateToggleVisuals()
        
        toggleButton.MouseButton1Click:Connect(function()
            autoStealEnabled = not autoStealEnabled
            updateToggleVisuals()
        end)
        
        updateTopBar()
    end
end

-- ========== STEALING LOGIC (unchanged, duration 1.3) ==========
local function getHRP()
    local c = lp.Character
    if c then return c:FindFirstChild("HumanoidRootPart") or c:FindFirstChild("Torso") or c:FindFirstChild("UpperTorso") end
    return nil
end

local function isMyPlotByName(pn)
    local plots = workspace:FindFirstChild("Plots")
    if not plots then return false end
    local plot = plots:FindFirstChild(pn)
    if not plot then return false end
    local sign = plot:FindFirstChild("PlotSign")
    if sign then
        local yb = sign:FindFirstChild("YourBase")
        if yb and yb:IsA("BillboardGui") then return yb.Enabled == true end
    end
    return false
end

local function findNearestPrompt()
    if not autoStealEnabled then return nil end
    local hrp = getHRP()
    if not hrp then return nil end
    local plots = workspace:FindFirstChild("Plots")
    if not plots then return nil end
    local nearest, dist = nil, math.huge
    for _, plot in ipairs(plots:GetChildren()) do
        if isMyPlotByName(plot.Name) then continue end
        local pods = plot:FindFirstChild("AnimalPodiums")
        if not pods then continue end
        for _, pod in ipairs(pods:GetChildren()) do
            local base = pod:FindFirstChild("Base")
            if not base then continue end
            local spawn = base:FindFirstChild("Spawn")
            if not spawn then continue end
            local d = (spawn.Position - hrp.Position).Magnitude
            if d <= STEAL_RADIUS and d < dist then
                local att = spawn:FindFirstChild("PromptAttachment")
                if att then
                    for _, p in ipairs(att:GetChildren()) do
                        if p:IsA("ProximityPrompt") and p.ActionText and p.ActionText:find("Steal") then
                            nearest, dist = p, d
                        end
                    end
                end
            end
        end
    end
    return nearest
end

local function executeSteal(prompt)
    if isStealing or not autoStealEnabled then return end
    if not StealData[prompt] then
        StealData[prompt] = {hold = {}, trigger = {}, ready = true}
        if getconnections then
            for _, c in ipairs(getconnections(prompt.PromptButtonHoldBegan)) do
                if c.Function then table.insert(StealData[prompt].hold, c.Function) end
            end
            for _, c in ipairs(getconnections(prompt.Triggered)) do
                if c.Function then table.insert(StealData[prompt].trigger, c.Function) end
            end
        end
    end
    local data = StealData[prompt]
    if not data.ready then return end
    data.ready = false
    isStealing = true
    local startTime = tick()
    task.spawn(function()
        for _, f in ipairs(data.hold) do 
            if not autoStealEnabled then break end
            pcall(f) 
        end
        while tick() - startTime < STEAL_DURATION do
            if not autoStealEnabled then break end
            local elapsed = tick() - startTime
            local p = math.clamp(elapsed / STEAL_DURATION, 0, 1)
            updateProgressBar(p)
            task.wait()
        end
        if autoStealEnabled then
            updateProgressBar(1)
            for _, f in ipairs(data.trigger) do pcall(f) end
            task.wait(0.05)
        end
        updateProgressBar(0)
        data.ready = true
        isStealing = false
    end)
end

local heartbeatConn
local function startAutoSteal()
    setupUI()
    if heartbeatConn then return end
    heartbeatConn = RunService.Heartbeat:Connect(function()
        if isStealing or not autoStealEnabled then return end
        local success, prompt = pcall(findNearestPrompt)
        if success and prompt then pcall(executeSteal, prompt) end
    end)
end

startAutoSteal()
