-- San Juan Dev — Blox Fruits Suite
-- WindUI | Aimbot • ESP • Hitbox Extender • Fruit ESP

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local ContentProvider = game:GetService("ContentProvider")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- Decal ID -> rbxthumb so it loads automatically
local LOGO = "rbxthumb://type=Asset&id=84239024676617&w=420&h=420"

-- Preload so it renders instantly
task.spawn(function()
    local img = Instance.new("ImageLabel")
    img.Image = LOGO
    pcall(function() ContentProvider:PreloadAsync({img}) end)
    img:Destroy()
end)

-- WindUI
local WindUI = loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()

WindUI:AddTheme({
    Name = "Sunshine",
    Accent = "#FFD700",
    Outline = "#FFE55C",
    Text = "#FFFFFF",
    Placeholder = "#D4C46A",
    Background = "#1C1A12",
    Button = "#332E14",
    Icon = "#FFD700",
})

local Window = WindUI:CreateWindow({
    Title = "San Juan Dev",
    Icon = LOGO,
    Author = "San Juan Dev",
    Folder = "SanJuanDevConfig",
    Size = UDim2.fromOffset(580, 460),
    Transparent = true,
    Theme = "Sunshine",
    SideBarWidth = 200,
    HasOutline = true,
})

Window:Tag({ Title = "v1.0", Color = Color3.fromHex("#FFD700") })

-- ============================================================
-- STATE
-- ============================================================
local State = {
    Aimbot = false,
    AimbotFOV = 180,
    AimbotSmooth = 0.25,
    AimbotPrediction = 0.12,
    AimbotKey = Enum.KeyCode.E,
    TeamCheck = true,

    ESPPlayers = false,
    ESPTracers = false,
    TraceTeammates = false,
    TraceEnemies = true,

    Hitbox = false,
    HitboxSize = 12,

    FruitESP = false,
}

-- ============================================================
-- ESP STORAGE
-- ============================================================
local ESPData = {}
local FruitData = {}

local function clearESP(player)
    if ESPData[player] then
        for _, obj in pairs(ESPData[player]) do
            if typeof(obj) == "Instance" then
                obj:Destroy()
            elseif obj.Remove then
                obj:Remove()
            end
        end
        ESPData[player] = nil
    end
end

local function clearAllESP()
    for p in pairs(ESPData) do clearESP(p) end
end

local function clearFruitESP()
    for fruit, data in pairs(FruitData) do
        if data.Highlight then data.Highlight:Destroy() end
        if data.Name and data.Name.Remove then data.Name:Remove() end
    end
    table.clear(FruitData)
end

-- ============================================================
-- TEAM CHECK
-- ============================================================
local function isSameTeam(player)
    if not State.TeamCheck then return false end
    if not LocalPlayer.Team or not player.Team then return false end
    return LocalPlayer.Team == player.Team
end

-- ============================================================
-- ESP: PLAYERS
-- ============================================================
local function createESP(player)
    if player == LocalPlayer then return end
    if ESPData[player] then return end

    local highlight = Instance.new("Highlight")
    highlight.Name = "SanJuanESP"
    highlight.FillTransparency = 0.65
    highlight.OutlineTransparency = 0
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Adornee = player.Character
    highlight.Parent = player.Character

    local tracer = Drawing.new("Line")
    tracer.Thickness = 1.5
    tracer.Transparency = 1
    tracer.Visible = false

    local nameText = Drawing.new("Text")
    nameText.Size = 14
    nameText.Center = true
    nameText.Outline = true
    nameText.OutlineColor = Color3.new(0, 0, 0)
    nameText.Visible = false

    local distText = Drawing.new("Text")
    distText.Size = 12
    distText.Center = true
    distText.Outline = true
    distText.OutlineColor = Color3.new(0, 0, 0)
    distText.Visible = false

    ESPData[player] = {
        Highlight = highlight,
        Tracer = tracer,
        Name = nameText,
        Distance = distText,
    }
end

local function updateESP()
    if not State.ESPPlayers and not State.ESPTracers then
        for _, data in pairs(ESPData) do
            if data.Highlight then data.Highlight.Enabled = false end
            if data.Tracer then data.Tracer.Visible = false end
            if data.Name then data.Name.Visible = false end
            if data.Distance then data.Distance.Visible = false end
        end
        return
    end

    for player, data in pairs(ESPData) do
        local char = player.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local head = char and char:FindFirstChild("Head")

        if not char or not hrp or not head or not player.Parent then
            if data.Highlight then data.Highlight.Enabled = false end
            if data.Tracer then data.Tracer.Visible = false end
            if data.Name then data.Name.Visible = false end
            if data.Distance then data.Distance.Visible = false end
            continue
        end

        local sameTeam = isSameTeam(player)
        local color = sameTeam and Color3.fromRGB(0, 255, 100) or Color3.fromRGB(255, 60, 60)

        if State.ESPPlayers then
            data.Highlight.Enabled = true
            data.Highlight.Adornee = char
            data.Highlight.FillColor = color
            data.Highlight.OutlineColor = color
        else
            data.Highlight.Enabled = false
        end

        local screenPos, onScreen = Camera:WorldToViewportPoint(head.Position)

        local traceAllowed = sameTeam and State.TraceTeammates or (not sameTeam and State.TraceEnemies)

        if State.ESPTracers and onScreen and traceAllowed then
            data.Tracer.Visible = true
            data.Tracer.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
            data.Tracer.To = Vector2.new(screenPos.X, screenPos.Y)
            data.Tracer.Color = color
        else
            data.Tracer.Visible = false
        end

        if State.ESPPlayers and onScreen then
            local dist = (Camera.CFrame.Position - head.Position).Magnitude
            data.Name.Visible = true
            data.Name.Text = player.DisplayName
            data.Name.Color = color
            data.Name.Position = Vector2.new(screenPos.X, screenPos.Y - 22)

            data.Distance.Visible = true
            data.Distance.Text = string.format("[%d studs]", math.floor(dist))
            data.Distance.Color = color
            data.Distance.Position = Vector2.new(screenPos.X, screenPos.Y + 22)
        else
            data.Name.Visible = false
            data.Distance.Visible = false
        end
    end
end

-- ============================================================
-- ESP: FRUITS
-- ============================================================
local function isFruit(obj)
    if obj:IsA("Tool") and obj:FindFirstChild("Handle") then
        return obj.Name:find("Fruit") ~= nil
    end
    if obj:IsA("Model") then
        return obj.Name:find("Fruit") ~= nil
    end
    return false
end

local function createFruitESP(fruit)
    if FruitData[fruit] then return end

    local highlight = Instance.new("Highlight")
    highlight.Name = "SanJuanFruitESP"
    highlight.FillColor = Color3.fromRGB(255, 215, 0)
    highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
    highlight.FillTransparency = 0.5
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Adornee = fruit
    highlight.Parent = fruit

    local nameText = Drawing.new("Text")
    nameText.Size = 14
    nameText.Center = true
    nameText.Outline = true
    nameText.OutlineColor = Color3.new(0, 0, 0)
    nameText.Color = Color3.fromRGB(255, 215, 0)
    nameText.Text = fruit.Name
    nameText.Visible = false

    FruitData[fruit] = { Highlight = highlight, Name = nameText }
end

local function updateFruitESP()
    if not State.FruitESP then
        for _, data in pairs(FruitData) do
            if data.Highlight then data.Highlight.Enabled = false end
            if data.Name then data.Name.Visible = false end
        end
        return
    end

    for fruit, data in pairs(FruitData) do
        if not fruit or not fruit.Parent then
            if data.Highlight then data.Highlight:Destroy() end
            if data.Name and data.Name.Remove then data.Name:Remove() end
            FruitData[fruit] = nil
            continue
        end

        data.Highlight.Enabled = true
        data.Highlight.Adornee = fruit

        local pos = fruit:IsA("Tool") and fruit.Handle.Position or fruit:GetPivot().Position
        local screenPos, onScreen = Camera:WorldToViewportPoint(pos)

        if onScreen then
            data.Name.Visible = true
            data.Name.Position = Vector2.new(screenPos.X, screenPos.Y - 20)
            data.Name.Text = fruit.Name
        else
            data.Name.Visible = false
        end
    end

    for _, obj in ipairs(Workspace:GetChildren()) do
        if isFruit(obj) and not FruitData[obj] then
            createFruitESP(obj)
        end
    end
end

-- ============================================================
-- AIMBOT
-- ============================================================
local function getTarget()
    local closest, closestDist = nil, math.huge
    local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)

    for _, player in ipairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        if State.TeamCheck and isSameTeam(player) then continue end

        local char = player.Character
        local head = char and char:FindFirstChild("Head")
        if not head then continue end

        local screenPos, onScreen = Camera:WorldToViewportPoint(head.Position)
        if not onScreen then continue end

        local dist = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
        if dist > State.AimbotFOV then continue end

        if dist < closestDist then
            closest = player
            closestDist = dist
        end
    end

    return closest
end

local function aimbotStep()
    if not State.Aimbot then return end
    if not UserInputService:IsKeyDown(State.AimbotKey) then return end

    local target = getTarget()
    if not target then return end

    local char = target.Character
    local head = char and char:FindFirstChild("Head")
    if not head then return end

    local root = char:FindFirstChild("HumanoidRootPart")
    local velocity = root and root.Velocity or Vector3.zero
    local targetPos = head.Position + velocity * State.AimbotPrediction

    local camPos = Camera.CFrame.Position
    local desired = CFrame.lookAt(camPos, targetPos)
    Camera.CFrame = Camera.CFrame:Lerp(desired, State.AimbotSmooth)
end

-- ============================================================
-- HITBOX EXTENDER
-- ============================================================
local function resizeHitbox()
    if not State.Hitbox then return end

    local char = LocalPlayer.Character
    if not char then return end

    local size = State.HitboxSize

    for _, desc in ipairs(char:GetDescendants()) do
        if desc:IsA("BasePart") and desc.Name:lower():find("hitbox") then
            desc.Size = Vector3.new(size, size, size)
            desc.Transparency = 1
            desc.CanCollide = false
        end
    end

    local tool = char:FindFirstChildOfClass("Tool")
    if tool then
        for _, desc in ipairs(tool:GetDescendants()) do
            if desc:IsA("BasePart") and desc.Name:lower():find("hitbox") then
                desc.Size = Vector3.new(size, size, size)
                desc.Transparency = 1
                desc.CanCollide = false
            end
        end
    end
end

-- ============================================================
-- LOOPS
-- ============================================================
RunService.RenderStepped:Connect(function()
    updateESP()
    updateFruitESP()
    aimbotStep()
    resizeHitbox()
end)

-- ============================================================
-- PLAYER MANAGEMENT
-- ============================================================
Players.PlayerAdded:Connect(function(p)
    p.CharacterAdded:Connect(function()
        task.wait(0.5)
        createESP(p)
    end)
end)

Players.PlayerRemoving:Connect(function(p)
    clearESP(p)
end)

for _, p in ipairs(Players:GetPlayers()) do
    if p ~= LocalPlayer then
        p.CharacterAdded:Connect(function()
            task.wait(0.5)
            createESP(p)
        end)
        if p.Character then createESP(p) end
    end
end

-- ============================================================
-- UI: MAIN
-- ============================================================
local MainTab = Window:Tab({ Title = "Main", Icon = "sun" })

MainTab:Section({ Title = "San Juan Dev — Blox Fruits" })

MainTab:Button({
    Title = "Send Notification",
    Desc = "Test notification with logo.",
    Callback = function()
        WindUI:Notify({
            Title = "San Juan Dev",
            Content = "Blox Fruits suite loaded.",
            Icon = LOGO,
            Duration = 3,
        })
    end,
})

MainTab:Toggle({
    Title = "Team Check",
    Desc = "Ignore teammates in aimbot and ESP.",
    Value = State.TeamCheck,
    Callback = function(v) State.TeamCheck = v end,
})

-- ============================================================
-- UI: COMBAT
-- ============================================================
local CombatTab = Window:Tab({ Title = "Combat", Icon = "crosshair" })

CombatTab:Section({ Title = "Aimbot" })

CombatTab:Toggle({
    Title = "Aimbot",
    Desc = "Camera aim with smoothing and prediction.",
    Value = State.Aimbot,
    Callback = function(v) State.Aimbot = v end,
})

CombatTab:Slider({
    Title = "FOV",
    Desc = "Aimbot field of view (pixels).",
    Step = 1,
    Value = { Min = 40, Max = 600, Default = State.AimbotFOV },
    Callback = function(v) State.AimbotFOV = v end,
})

CombatTab:Slider({
    Title = "Smoothing",
    Desc = "Lower = faster lock.",
    Step = 0.01,
    Value = { Min = 0.05, Max = 1, Default = State.AimbotSmooth },
    Callback = function(v) State.AimbotSmooth = v end,
})

CombatTab:Slider({
    Title = "Prediction",
    Desc = "Velocity lead in seconds.",
    Step = 0.01,
    Value = { Min = 0, Max = 1, Default = State.AimbotPrediction },
    Callback = function(v) State.AimbotPrediction = v end,
})

CombatTab:Keybind({
    Title = "Aimbot Key",
    Value = State.AimbotKey,
    Callback = function(key) State.AimbotKey = key end,
})

CombatTab:Section({ Title = "Hitbox Extender" })

CombatTab:Toggle({
    Title = "Big Hitbox",
    Desc = "Resize attack hitboxes (swords, styles, guns).",
    Value = State.Hitbox,
    Callback = function(v) State.Hitbox = v end,
})

CombatTab:Slider({
    Title = "Hitbox Size",
    Desc = "Studs.",
    Step = 1,
    Value = { Min = 4, Max = 60, Default = State.HitboxSize },
    Callback = function(v) State.HitboxSize = v end,
})

-- ============================================================
-- UI: ESP
-- ============================================================
local ESPTab = Window:Tab({ Title = "ESP", Icon = "eye" })

ESPTab:Section({ Title = "Player ESP" })

ESPTab:Toggle({
    Title = "ESP Players",
    Desc = "Highlight and name/distance.",
    Value = State.ESPPlayers,
    Callback = function(v) State.ESPPlayers = v end,
})

ESPTab:Toggle({
    Title = "ESP Tracers",
    Desc = "Lines from screen bottom to target.",
    Value = State.ESPTracers,
    Callback = function(v) State.ESPTracers = v end,
})

ESPTab:Section({ Title = "Tracer Filters" })

ESPTab:Toggle({
    Title = "Trace Teammates",
    Desc = "Green tracers on teammates.",
    Value = State.TraceTeammates,
    Callback = function(v) State.TraceTeammates = v end,
})

ESPTab:Toggle({
    Title = "Trace Enemies",
    Desc = "Red tracers on enemies.",
    Value = State.TraceEnemies,
    Callback = function(v) State.TraceEnemies = v end,
})

-- ============================================================
-- UI: EXTRA
-- ============================================================
local ExtraTab = Window:Tab({ Title = "Extra", Icon = "star" })

ExtraTab:Section({ Title = "Fruit ESP" })

ExtraTab:Button({
    Title = "Esp Fruits",
    Desc = "Toggle fruit ESP on/off.",
    Callback = function()
        State.FruitESP = not State.FruitESP
        if not State.FruitESP then clearFruitESP() end
        WindUI:Notify({
            Title = "Fruit ESP",
            Content = State.FruitESP and "Enabled" or "Disabled",
            Icon = LOGO,
            Duration = 2,
        })
    end,
})

Window:SelectTab(1)

WindUI:Notify({
    Title = "San Juan Dev",
    Content = "Loaded. Press E to aim.",
    Icon = LOGO,
    Duration = 3,
})
