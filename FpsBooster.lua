--[[
╔══════════════════════════════════════════════╗
║              THE TEAM OF !X                  ║
║          PRISON LIFE HUB — OBSIDIAN           ║
╠══════════════════════════════════════════════╣
║ Build: XNOCTIS-2027                           ║
║ Version: No Version                            ║
║ Original credits: The Team of !X              ║
║                                              ║
║ DO NOT CLAIM AS YOUR OWN.                     ║
║ DO NOT REUPLOAD WITHOUT PERMISSION.           ║
║                                              ║
║ Official source: NonbyteDevs/XnoctisHub       ║
╚══════════════════════════════════════════════╝
]]

local function bootXnoctisHub()
    local Players = game:GetService("Players")
    local RunService = game:GetService("RunService")
    local Lighting = game:GetService("Lighting")
    local Workspace = game:GetService("Workspace")
    local TweenService = game:GetService("TweenService")
    local TeleportService = game:GetService("TeleportService")

    local LocalPlayer = Players.LocalPlayer
    local Camera = Workspace.CurrentCamera

    local Config = {
        KeyEnabled = true,
        DiscordUrl = "https://discord.gg/hjqwkNYNB",
        KeySource = "https://raw.githubusercontent.com/NonbyteDevs/XnoctisHub/refs/heads/main/active_key.txt",
        FallbackKey = "Devs-7R4K-9M2X-P8Q5-W3N6-J4T9-H2V7-K6D8-B5Z3",
        HeaderTag = "THE TEAM OF !X • XNOCTIS-2027",
    }

    local function resolveActiveKey()
        local ok, body = pcall(function()
            return game:HttpGet(Config.KeySource)
        end)
        if ok and type(body) == "string" then
            local cleaned = body:gsub("%s+", "")
            if #cleaned > 0 then
                return cleaned
            end
        end
        return Config.FallbackKey
    end

    local function authorizeUser(expectedKey)
        if not Config.KeyEnabled then
            return true
        end

        local approved = false
        local playerGui = LocalPlayer:WaitForChild("PlayerGui")

        local existing = playerGui:FindFirstChild("XnoctisAuthGate")
        if existing then existing:Destroy() end

        local screenGui = Instance.new("ScreenGui")
        screenGui.Name = "XnoctisAuthGate"
        screenGui.ResetOnSpawn = false
        screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        screenGui.Parent = playerGui

        local card = Instance.new("Frame")
        card.Size = UDim2.fromOffset(360, 224)
        card.Position = UDim2.new(0.5, -180, 0.5, -112)
        card.BackgroundColor3 = Color3.fromRGB(16, 18, 24)
        card.BorderSizePixel = 0
        card.Parent = screenGui
        Instance.new("UICorner", card).CornerRadius = UDim.new(0, 12)

        local stroke = Instance.new("UIStroke")
        stroke.Color = Color3.fromRGB(52, 60, 78)
        stroke.Thickness = 1
        stroke.Parent = card

        local title = Instance.new("TextLabel")
        title.Size = UDim2.new(1, -24, 0, 26)
        title.Position = UDim2.fromOffset(12, 12)
        title.BackgroundTransparency = 1
        title.Text = "XNOCTIS ACCESS GATE"
        title.TextColor3 = Color3.fromRGB(240, 245, 255)
        title.Font = Enum.Font.GothamBold
        title.TextSize = 16
        title.TextXAlignment = Enum.TextXAlignment.Left
        title.Parent = card

        local subtitle = Instance.new("TextLabel")
        subtitle.Size = UDim2.new(1, -24, 0, 16)
        subtitle.Position = UDim2.fromOffset(12, 36)
        subtitle.BackgroundTransparency = 1
        subtitle.Text = Config.HeaderTag
        subtitle.TextColor3 = Color3.fromRGB(125, 140, 170)
        subtitle.Font = Enum.Font.GothamMedium
        subtitle.TextSize = 11
        subtitle.TextXAlignment = Enum.TextXAlignment.Left
        subtitle.Parent = card

        local prompt = Instance.new("TextLabel")
        prompt.Size = UDim2.new(1, -24, 0, 36)
        prompt.Position = UDim2.fromOffset(12, 56)
        prompt.BackgroundTransparency = 1
        prompt.Text = "Join Our Discord To access the key!\n" .. Config.DiscordUrl
        prompt.TextColor3 = Color3.fromRGB(190, 204, 228)
        prompt.Font = Enum.Font.Gotham
        prompt.TextSize = 12
        prompt.TextXAlignment = Enum.TextXAlignment.Left
        prompt.TextWrapped = true
        prompt.Parent = card

        local keyInput = Instance.new("TextBox")
        keyInput.Size = UDim2.new(1, -24, 0, 36)
        keyInput.Position = UDim2.fromOffset(12, 100)
        keyInput.BackgroundColor3 = Color3.fromRGB(26, 30, 40)
        keyInput.TextColor3 = Color3.fromRGB(255, 255, 255)
        keyInput.PlaceholderText = "Enter Devs- key..."
        keyInput.Text = ""
        keyInput.ClearTextOnFocus = false
        keyInput.Font = Enum.Font.Gotham
        keyInput.TextSize = 13
        keyInput.Parent = card
        Instance.new("UICorner", keyInput).CornerRadius = UDim.new(0, 7)

        local copyBtn = Instance.new("TextButton")
        copyBtn.Size = UDim2.new(0.5, -16, 0, 38)
        copyBtn.Position = UDim2.fromOffset(12, 148)
        copyBtn.BackgroundColor3 = Color3.fromRGB(88, 101, 242)
        copyBtn.Text = "Copy Discord Invite"
        copyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
        copyBtn.Font = Enum.Font.GothamSemibold
        copyBtn.TextSize = 12
        copyBtn.Parent = card
        Instance.new("UICorner", copyBtn).CornerRadius = UDim.new(0, 7)

        local verifyBtn = Instance.new("TextButton")
        verifyBtn.Size = UDim2.new(0.5, -16, 0, 38)
        verifyBtn.Position = UDim2.new(0.5, 4, 0, 148)
        verifyBtn.BackgroundColor3 = Color3.fromRGB(46, 204, 113)
        verifyBtn.Text = "Verify Key"
        verifyBtn.TextColor3 = Color3.fromRGB(14, 20, 16)
        verifyBtn.Font = Enum.Font.GothamBold
        verifyBtn.TextSize = 13
        verifyBtn.Parent = card
        Instance.new("UICorner", verifyBtn).CornerRadius = UDim.new(0, 7)

        local feedback = Instance.new("TextLabel")
        feedback.Size = UDim2.new(1, -24, 0, 20)
        feedback.Position = UDim2.fromOffset(12, 194)
        feedback.BackgroundTransparency = 1
        feedback.Text = ""
        feedback.TextColor3 = Color3.fromRGB(255, 115, 115)
        feedback.Font = Enum.Font.Gotham
        feedback.TextSize = 12
        feedback.TextXAlignment = Enum.TextXAlignment.Left
        feedback.Parent = card

        copyBtn.MouseButton1Click:Connect(function()
            if setclipboard then
                setclipboard(Config.DiscordUrl)
                feedback.TextColor3 = Color3.fromRGB(120, 240, 160)
                feedback.Text = "Discord invite copied."
            else
                feedback.TextColor3 = Color3.fromRGB(255, 205, 110)
                feedback.Text = "Clipboard unavailable: " .. Config.DiscordUrl
            end
        end)

        verifyBtn.MouseButton1Click:Connect(function()
            local submitted = (keyInput.Text or ""):gsub("%s+", "")
            if submitted == expectedKey then
                approved = true
                screenGui:Destroy()
            else
                feedback.TextColor3 = Color3.fromRGB(255, 115, 115)
                feedback.Text = "Invalid key. Copy the Discord invite for access."
            end
        end)

        repeat task.wait(0.1) until approved or not screenGui.Parent
        return approved
    end

    local activeKey = resolveActiveKey()
    if not authorizeUser(activeKey) then
        return
    end

    local okWind, WindUI = pcall(function()
        return loadstring(game:HttpGet("https://github.com/Footagesus/WindUI/releases/latest/download/main.lua"))()
    end)
    if not okWind or not WindUI then
        warn("[XnoctisHub] Failed to load WindUI.")
        return
    end

    local Defaults = {
        GlobalShadows = Lighting.GlobalShadows,
        Ambient = Lighting.Ambient,
        OutdoorAmbient = Lighting.OutdoorAmbient,
        Brightness = Lighting.Brightness,
        ClockTime = Lighting.ClockTime,
        ExposureCompensation = Lighting.ExposureCompensation,
        FogStart = Lighting.FogStart,
        FogEnd = Lighting.FogEnd,
        FOV = Camera.FieldOfView,
        WaterWaveSize = Workspace.Terrain.WaterWaveSize,
        WaterWaveSpeed = Workspace.Terrain.WaterWaveSpeed,
        WaterReflectance = Workspace.Terrain.WaterReflectance,
    }

    local State = {
        SoftAnimations = true,
        CleanNewFX = false,
        KeepOnRespawn = true,
        SelectedPlayer = nil,
    }

    local Connections = {}
    local FpsGui = nil
    local SavedPos = nil

    local function disconnect(key)
        if Connections[key] then
            Connections[key]:Disconnect()
            Connections[key] = nil
        end
    end

    local function tweenProp(obj, props, time)
        if not State.SoftAnimations then
            for k, v in pairs(props) do
                pcall(function() obj[k] = v end)
            end
            return
        end
        local info = TweenInfo.new(time or 0.55, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        local ok, tw = pcall(function() return TweenService:Create(obj, info, props) end)
        if ok and tw then tw:Play() end
    end

    local function safeQuality(level)
        pcall(function() settings().Rendering.QualityLevel = level end)
    end

    local function safeFpsCap(cap)
        if setfpscap then
            pcall(function() setfpscap(cap) end)
            WindUI:Notify({
                Title = "FPS Cap",
                Content = cap == 0 and "Unlocked FPS cap (hardware/client limited)." or ("FPS cap set to " .. tostring(cap) .. "."),
                Icon = "gauge",
                Duration = 3,
            })
        else
            WindUI:Notify({
                Title = "FPS Cap",
                Content = "Executor does not expose setfpscap; adjust in Roblox Settings.",
                Icon = "info",
                Duration = 4,
            })
        end
    end

    local function getOrCreateEffect(className, name)
        local inst = Lighting:FindFirstChild(name)
        if not inst then
            inst = Instance.new(className)
            inst.Name = name
            inst.Parent = Lighting
        end
        return inst
    end

    local function clearEffect(name)
        local inst = Lighting:FindFirstChild(name)
        if inst then inst:Destroy() end
    end

    local function getChar()
        local char = LocalPlayer.Character
        if not char then return nil, nil, nil end
        return char, char:FindFirstChildOfClass("Humanoid"), char:FindFirstChild("HumanoidRootPart")
    end

    local function getOtherPlayerNames()
        local names = {}
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer then
                table.insert(names, plr.Name)
            end
        end
        if #names == 0 then table.insert(names, "None") end
        return names
    end

    local Window = WindUI:CreateWindow({
        Title = "Soft FPS & Graphics Hub",
        Icon = "gauge",
        Author = "WindUI • 2-Tab Edition",
        Folder = "SoftFPSGraphicsHub",
        Size = UDim2.fromOffset(640, 500),
        Theme = "Dark",
        Resizable = true,
        SideBarWidth = 195,
        Transparent = true,
        KeySystem = {
            Enabled = false,
        },
    })

    local TabUniversal = Window:Tab({ Title = "FPS & Graphics", Icon = "zap" })
    local TabGames     = Window:Tab({ Title = "Any Game / BF",  Icon = "compass" })

    TabUniversal:Toggle({
        Title = "Soft Smooth Animations",
        Desc = "Tween lighting, fog, and camera changes gently",
        Icon = "sparkles",
        Value = true,
        Callback = function(s) State.SoftAnimations = s end,
    })

    TabUniversal:Button({
        Title = "Max FPS Boost (Smooth)",
        Desc = "Strips heavy shadows, decals & particles safely",
        Icon = "rocket",
        Callback = function()
            Lighting.GlobalShadows = false
            tweenProp(Lighting, { FogEnd = 1e9, Brightness = 1.6 }, 0.5)
            safeQuality(Enum.QualityLevel.Level01)
            for _, o in ipairs(Workspace:GetDescendants()) do
                if o:IsA("BasePart") then
                    o.Material = Enum.Material.SmoothPlastic
                    o.Reflectance = 0
                    o.CastShadow = false
                elseif o:IsA("Decal") or o:IsA("Texture") then
                    o.Transparency = 1
                elseif o:IsA("ParticleEmitter") or o:IsA("Trail") or o:IsA("Beam") then
                    o.Enabled = false
                end
            end
            WindUI:Notify({ Title = "FPS Boost", Content = "Applied smooth FPS boost.", Icon = "zap", Duration = 3 })
        end,
    })

    TabUniversal:Button({
        Title = "Soft Graphics+ Preset",
        Desc = "Warm bloom, subtle sun rays & balanced contrast",
        Icon = "wand-2",
        Callback = function()
            Lighting.GlobalShadows = true
            tweenProp(Lighting, { Brightness = 2.4, ExposureCompensation = 0.18 }, 0.7)
            local b = getOrCreateEffect("BloomEffect", "HubBloom"); b.Intensity = 0.4; b.Size = 24; b.Threshold = 1.05
            local sr = getOrCreateEffect("SunRaysEffect", "HubSunRays"); sr.Intensity = 0.1; sr.Spread = 0.7
            local cc = getOrCreateEffect("ColorCorrectionEffect", "HubColor"); cc.Contrast = 0.12; cc.Saturation = 0.16
        end,
    })

    TabUniversal:Button({
        Title = "Target 500+ FPS (Unlock Cap)",
        Desc = "Requests unthrottled cap (hardware & client dependent)",
        Icon = "gauge",
        Callback = function()
            safeQuality(Enum.QualityLevel.Level01)
            safeFpsCap(0)
        end,
    })

    TabUniversal:Button({ Title = "FPS Cap: 120", Icon = "monitor", Callback = function() safeFpsCap(120) end })
    TabUniversal:Button({ Title = "FPS Cap: 240", Icon = "monitor", Callback = function() safeFpsCap(240) end })

    TabUniversal:Toggle({
        Title = "Soft Bloom & Color",
        Desc = "Toggle gentle post-processing",
        Icon = "palette",
        Value = false,
        Callback = function(s)
            if s then
                local b = getOrCreateEffect("BloomEffect", "HubBloom"); b.Intensity = 0.35; b.Threshold = 1.1
                local cc = getOrCreateEffect("ColorCorrectionEffect", "HubColor"); cc.Contrast = 0.1; cc.Saturation = 0.12
            else
                clearEffect("HubBloom")
                clearEffect("HubColor")
            end
        end,
    })

    TabUniversal:Toggle({
        Title = "Clean New Effects",
        Desc = "Auto-disable newly spawned particles/lights",
        Icon = "shield-check",
        Value = false,
        Callback = function(s)
            State.CleanNewFX = s
            disconnect("CleanFX")
            if s then
                Connections.CleanFX = Workspace.DescendantAdded:Connect(function(o)
                    if o:IsA("ParticleEmitter") or o:IsA("Trail") or o:IsA("Beam") then
                        o.Enabled = false
                    elseif o:IsA("PointLight") or o:IsA("SpotLight") or o:IsA("SurfaceLight") then
                        o.Enabled = false
                    end
                end)
            end
        end,
    })

    TabUniversal:Slider({
        Title = "Smooth FOV",
        Desc = "Ease camera field of view",
        Icon = "eye",
        Step = 1,
        Value = { Min = 55, Max = 115, Default = math.floor(Defaults.FOV) },
        Callback = function(v) tweenProp(Camera, { FieldOfView = v }, 0.35) end,
    })

    TabUniversal:Slider({
        Title = "Clock Time",
        Desc = "Smoothly shift lighting time",
        Icon = "clock",
        Step = 0.5,
        Value = { Min = 0, Max = 24, Default = Defaults.ClockTime },
        Callback = function(v) tweenProp(Lighting, { ClockTime = v }, 0.6) end,
    })

    TabUniversal:Toggle({
        Title = "Soft FPS Counter",
        Desc = "Clean corner framerate readout",
        Icon = "activity",
        Value = false,
        Callback = function(s)
            disconnect("FpsLoop")
            if FpsGui then FpsGui:Destroy(); FpsGui = nil end
            if s then
                FpsGui = Instance.new("ScreenGui")
                FpsGui.Name = "SoftFpsGui"
                FpsGui.ResetOnSpawn = false
                FpsGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

                local lbl = Instance.new("TextLabel")
                lbl.Size = UDim2.fromOffset(132, 34)
                lbl.Position = UDim2.fromOffset(16, 16)
                lbl.BackgroundColor3 = Color3.fromRGB(18, 20, 26)
                lbl.BackgroundTransparency = 0.25
                lbl.TextColor3 = Color3.fromRGB(165, 245, 205)
                lbl.Font = Enum.Font.GothamMedium
                lbl.TextSize = 14
                lbl.Parent = FpsGui

                Instance.new("UICorner", lbl).CornerRadius = UDim.new(0, 8)

                local frames, acc = 0, 0
                Connections.FpsLoop = RunService.RenderStepped:Connect(function(dt)
                    frames += 1; acc += dt
                    if acc >= 0.5 then
                        lbl.Text = string.format("FPS: %d", math.round(frames / acc))
                        frames = 0; acc = 0
                    end
                end)
            end
        end,
    })

    TabUniversal:Button({
        Title = "Restore Default Graphics",
        Desc = "Smoothly reset lighting, fog, FOV & FX",
        Icon = "rotate-ccw",
        Callback = function()
            for _, n in ipairs({ "HubBloom", "HubSunRays", "HubColor" }) do clearEffect(n) end
            Lighting.GlobalShadows = Defaults.GlobalShadows
            tweenProp(Lighting, {
                Ambient = Defaults.Ambient,
                OutdoorAmbient = Defaults.OutdoorAmbient,
                Brightness = Defaults.Brightness,
                ClockTime = Defaults.ClockTime,
                ExposureCompensation = Defaults.ExposureCompensation,
                FogStart = Defaults.FogStart,
                FogEnd = Defaults.FogEnd,
            }, 0.6)
            tweenProp(Camera, { FieldOfView = Defaults.FOV }, 0.4)
            Workspace.Terrain.WaterWaveSize = Defaults.WaterWaveSize
            Workspace.Terrain.WaterWaveSpeed = Defaults.WaterWaveSpeed
            Workspace.Terrain.WaterReflectance = Defaults.WaterReflectance
        end,
    })

    TabGames:Button({
        Title = "Blox Fruits / Sea FPS Mode",
        Desc = "Keeps islands readable while trimming sea foam & FX",
        Icon = "waves",
        Callback = function()
            Workspace.Terrain.WaterWaveSize = 0.05
            Workspace.Terrain.WaterWaveSpeed = 0
            Workspace.Terrain.WaterReflectance = 0.1
            Lighting.GlobalShadows = false
            for _, o in ipairs(Workspace:GetDescendants()) do
                if o:IsA("ParticleEmitter") or o:IsA("Trail") then
                    o.Enabled = false
                end
            end
            WindUI:Notify({ Title = "Sea FPS Mode", Content = "Optimized water & skill FX safely.", Icon = "waves", Duration = 3 })
        end,
    })

    TabGames:Button({
        Title = "Hide Distant Player FX",
        Desc = "Reduces accessories/trails on other players",
        Icon = "users",
        Callback = function()
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= LocalPlayer and plr.Character then
                    for _, o in ipairs(plr.Character:GetDescendants()) do
                        if o:IsA("ParticleEmitter") or o:IsA("Trail") then
                            o.Enabled = false
                        elseif o:IsA("BasePart") and o.Parent ~= plr.Character then
                            o.Transparency = 1
                        end
                    end
                end
            end
        end,
    })

    TabGames:Button({
        Title = "Soft Camera Zoom Reset",
        Desc = "Ease camera back to your character",
        Icon = "camera",
        Callback = function()
            local _, hum = getChar()
            if hum then
                Camera.CameraType = Enum.CameraType.Custom
                Camera.CameraSubject = hum
                tweenProp(Camera, { FieldOfView = Defaults.FOV }, 0.35)
            end
        end,
    })

    TabGames:Button({
        Title = "Save Safe Spot",
        Desc = "Bookmark current coordinates",
        Icon = "bookmark",
        Callback = function()
            local _, _, hrp = getChar()
            if hrp then
                SavedPos = hrp.CFrame
                WindUI:Notify({ Title = "Checkpoint", Content = "Saved current spot.", Icon = "check", Duration = 2 })
            end
        end,
    })

    TabGames:Button({
        Title = "Return to Saved Spot",
        Desc = "Teleport back to bookmark",
        Icon = "corner-up-left",
        Callback = function()
            local _, _, hrp = getChar()
            if hrp and SavedPos then hrp.CFrame = SavedPos end
        end,
    })

    local PlayerDropdown = TabGames:Dropdown({
        Title = "Select Player",
        Icon = "user",
        Values = getOtherPlayerNames(),
        Callback = function(v) State.SelectedPlayer = v end,
    })

    TabGames:Button({
        Title = "Refresh Player List",
        Icon = "refresh-ccw",
        Callback = function() PlayerDropdown:Refresh(getOtherPlayerNames(), true) end,
    })

    TabGames:Button({
        Title = "Safe Hop Near Player",
        Desc = "Move beside selected player if in range",
        Icon = "navigation",
        Callback = function()
            local target = Players:FindFirstChild(State.SelectedPlayer or "")
            local _, _, hrp = getChar()
            if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") and hrp then
                hrp.CFrame = target.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, -5)
            end
        end,
    })

    TabGames:Toggle({
        Title = "Re-Apply on Respawn",
        Desc = "Keep FX cleanup active after dying",
        Icon = "refresh-cw",
        Value = true,
        Callback = function(s) State.KeepOnRespawn = s end,
    })

    TabGames:Button({
        Title = "Garbage Collect (RAM)",
        Desc = "Gentle Lua memory cleanup",
        Icon = "cpu",
        Callback = function()
            collectgarbage("collect")
            WindUI:Notify({ Title = "Memory", Content = string.format("Heap: %.1f MB", collectgarbage("count") / 1024), Icon = "cpu", Duration = 2 })
        end,
    })

    TabGames:Button({
        Title = "Rejoin Server",
        Desc = "Re-enter current server",
        Icon = "repeat",
        Callback = function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer) end,
    })

    TabGames:Button({
        Title = "Server Hop",
        Desc = "Find a fresher server",
        Icon = "shuffle",
        Callback = function() TeleportService:Teleport(game.PlaceId, LocalPlayer) end,
    })

    TabGames:Button({
        Title = "Copy Discord Invite",
        Desc = "Copy Discord invite to clipboard",
        Icon = "key",
        Callback = function()
            if setclipboard then setclipboard(Config.DiscordUrl) end
            WindUI:Notify({ Title = "Discord", Content = "Copied invite link!", Icon = "check", Duration = 2 })
        end,
    })

    TabUniversal:Button({
        Title = "Unload Hub UI",
        Desc = "Cleanly disconnect loops & close",
        Icon = "x-circle",
        Callback = function()
            for k in pairs(Connections) do disconnect(k) end
            if FpsGui then FpsGui:Destroy() end
            pcall(function() Window:Destroy() end)
        end,
    })

    Connections.Respawn = LocalPlayer.CharacterAdded:Connect(function()
        if not State.KeepOnRespawn then return end
        task.wait(0.6)
        if State.CleanNewFX then
            for _, o in ipairs(Workspace:GetDescendants()) do
                if o:IsA("ParticleEmitter") or o:IsA("Trail") or o:IsA("Beam") then
                    o.Enabled = false
                end
            end
        end
    end)

    WindUI:Notify({
        Title = "Soft FPS & Graphics Hub",
        Content = "2 tabs ready • Key verified",
        Icon = "sparkles",
        Duration = 4,
    })
end

local guardKey = "__XNOCTIS_FPS_BOOTED__"
if not _G[guardKey] then
    _G[guardKey] = true
    local ok, err = pcall(bootXnoctisHub)
    if not ok then
        _G[guardKey] = nil
        warn("[XnoctisHub] Boot error: " .. tostring(err))
    end
end
