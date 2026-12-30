--[[
	Prison Life Hub — Obsidian UI Edition (Complete Safe Build)
	Credits: Made by The Team of !X
	Discord: https://discord.gg/hjqwkNYNB
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GuiService = game:GetService("GuiService")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")

local DISCORD_INVITE = "https://discord.gg/hjqwkNYNB"

local Player = Players.LocalPlayer
while not Player do
	task.wait()
	Player = Players.LocalPlayer
end

local PlayerGui = Player:WaitForChild("PlayerGui")
local Camera = workspace.CurrentCamera
local DefaultFOV = Camera and Camera.FieldOfView or 70

local function safeFetch(url)
	local ok, src = pcall(function()
		return game:HttpGet(url, true)
	end)
	if not ok or type(src) ~= "string" or #src == 0 then
		return nil
	end
	local fn, err = loadstring(src)
	if not fn then
		warn("[!X Hub] Compile error:", err)
		return nil
	end
	local ran, mod = pcall(fn)
	if not ran then
		warn("[!X Hub] Runtime error:", mod)
		return nil
	end
	return mod
end

local repo = "https://raw.githubusercontent.com/deividcomsono/Obsidian/main/"
local Library = safeFetch(repo .. "Library.lua")
if not Library then
	warn("[!X Hub] Failed to load Obsidian UI Library.")
	return
end

local ThemeManager = safeFetch(repo .. "addons/ThemeManager.lua")
local SaveManager = safeFetch(repo .. "addons/SaveManager.lua")

local Options = Library.Options
local Toggles = Library.Toggles

Library.ForceCheckbox = false
Library.ShowToggleFrameInKeybinds = true

local Window = Library:CreateWindow({
	Title = "Prison Life Hub",
	Footer = "By The Team of !X • Complete Safe Build",
	Icon = 95816097006870,
	NotifySide = "Right",
	ShowCustomCursor = true,
	Center = true,
	AutoShow = true,
	Resizable = true,
})

local Tabs = {
	Combat = Window:AddTab("Combat", "crosshair"),
	Guns = Window:AddTab("Guns", "zap"),
	Visuals = Window:AddTab("Visuals", "eye"),
	Player = Window:AddTab("Player", "user"),
	Teleports = Window:AddTab("Teleports", "map-pin"),
	Credits = Window:AddTab("Credits", "award"),
	["UI Settings"] = Window:AddTab("UI Settings", "settings"),
}

local Settings = {
	Enabled = true,
	FOVEnabled = true,
	FOVRadius = 120,
	MaxRange = 4000,
	TeamCheck = true,
	VisibleCheck = false,
	ForceFieldCheck = true,

	HitboxEnabled = false,
	HitboxSize = 6,
	HitboxShape = "Box",
	HitboxTeamCheck = true,

	NoRecoil = true,
	NoRapidFire = false,
	NoSpread = false,
	NoReloadDelay = false,
	NoSway = false,
	AutoReload = true,
	GunMod = false,
	AutoFire = false,
	AutoFireAlways = false,
	AutoFire360 = true,
	AutoFireOnlyOnTarget = true,
	AutoShoot = false,
	AutoShootOnlyVisible = true,
	AutoShootDelay = 0.08,
	FastFireRate = false,
	FireRate = 0.05,

	ESP = false,
	ESPNames = true,
	ESPTracers = false,
	TracerCriminals = true,
	TracerInmates = true,
	TracerGuards = true,
	Fullbright = false,
	NoFog = false,
	CameraFOVEnabled = false,
	CameraFOV = 70,

	Noclip = false,
	InfJump = false,
	SpinbotSpeed = 0,
	SpeedEnabled = false,
	WalkSpeed = 24,
	JumpEnabled = false,
	JumpPower = 65,
	VehicleMaxSpeedEnabled = false,
	VehicleMaxSpeed = 130,
	AutoJoinTeam = "None",
}

local Connections = {}
local Running = true
local CurrentTarget = nil
local SavedCollisions = {}
local EvilAdornments = {}
local TracerLines = {}
local OriginalToolData = setmetatable({}, { __mode = "k" })
local PatchedGunTables = {}
local ReloadingTools = setmetatable({}, { __mode = "k" })
local IsReloading = false
local LastShotTime = 0
local LastGrabTime = 0
local LastLightingState = nil
local LastFOVState = nil

local HasDrawing = pcall(function()
	if not Drawing or type(Drawing.new) ~= "function" then
		error("No Drawing API")
	end
	local line = Drawing.new("Line")
	line:Remove()
end)

local DefaultLighting = {
	Brightness = Lighting.Brightness,
	ClockTime = Lighting.ClockTime,
	GlobalShadows = Lighting.GlobalShadows,
	FogEnd = Lighting.FogEnd,
	FogStart = Lighting.FogStart,
}

task.defer(function()
	local ok, root = pcall(function()
		return (gethui and gethui()) or CoreGui
	end)
	if not ok or not root then return end
	for _, gui in ipairs(root:GetChildren()) do
		if gui:IsA("ScreenGui") then
			for _, obj in ipairs(gui:GetDescendants()) do
				if obj:IsA("ScrollingFrame") then
					pcall(function()
						obj.ScrollingEnabled = true
						obj.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
						obj.ScrollBarThickness = math.max(obj.ScrollBarThickness, 4)
					end)
				end
			end
		end
	end
end)

-- ============ UI ============
local AimBox = Tabs.Combat:AddLeftGroupbox("Silent Aim", "target")
AimBox:AddToggle("SilentAim", { Text = "Silent Aim", Default = true })
AimBox:AddToggle("FOVEnabled", { Text = "Show FOV Circle", Default = true })
AimBox:AddSlider("FOVRadius", { Text = "FOV Radius", Default = 120, Min = 20, Max = 400, Rounding = 0, Suffix = "px" })
AimBox:AddSlider("MaxRange", { Text = "Max Range (360 / Aim)", Default = 4000, Min = 250, Max = 5000, Rounding = 0, Suffix = "st" })
AimBox:AddToggle("TeamCheck", { Text = "Team Check", Default = true })
AimBox:AddToggle("VisibleCheck", { Text = "Visible Check", Default = false })
AimBox:AddToggle("ForceFieldCheck", { Text = "ForceField Check", Default = true })

local HitboxBox = Tabs.Combat:AddRightGroupbox("Evil Hitbox Expander", "box")
HitboxBox:AddToggle("HitboxEnabled", { Text = "Enable Evil Hitbox", Default = false })
HitboxBox:AddToggle("HitboxTeamCheck", { Text = "Ignore Teammates", Default = true })
HitboxBox:AddSlider("HitboxSize", { Text = "Hitbox Size", Default = 6, Min = 2, Max = 24, Rounding = 0 })
HitboxBox:AddDropdown("HitboxShape", { Text = "Shape", Values = { "Box", "Ball" }, Default = "Box" })

local NoModsBox = Tabs.Guns:AddLeftGroupbox("No Mods (Camera Safe)", "shield-off")
NoModsBox:AddToggle("NoRecoil", { Text = "No Recoil", Default = true })
NoModsBox:AddToggle("NoRapidFire", { Text = "No Rapid Fire", Default = false })
NoModsBox:AddToggle("NoSpread", { Text = "No Spread", Default = false })
NoModsBox:AddToggle("NoReloadDelay", { Text = "No Reload Delay", Default = false })
NoModsBox:AddToggle("NoSway", { Text = "No Sway", Default = false })

local GunModBox = Tabs.Guns:AddRightGroupbox("Gun Mods & Auto Shoot", "wrench")
GunModBox:AddToggle("AutoReload", { Text = "Auto Reload", Default = true })
GunModBox:AddToggle("GunMod", { Text = "Enable Gun Mod", Default = false })
GunModBox:AddToggle("AutoShoot", { Text = "Auto Shoot (Precise)", Default = false })
GunModBox:AddToggle("AutoShootOnlyVisible", { Text = "Only Shoot Visible Targets", Default = true })
GunModBox:AddSlider("AutoShootDelay", { Text = "Auto Shoot Delay", Default = 0.08, Min = 0.03, Max = 0.35, Rounding = 2, Suffix = "s" })
GunModBox:AddToggle("AutoFire", { Text = "Auto Fire", Default = false })
GunModBox:AddToggle("AutoFireAlways", { Text = "Auto Fire Anytime / Always", Default = false })
GunModBox:AddToggle("AutoFire360", { Text = "360° Target Scan (Front/Back/Long)", Default = true })
GunModBox:AddToggle("AutoFireOnlyOnTarget", { Text = "Only Fire When Target Locked", Default = true })
GunModBox:AddToggle("FastFireRate", { Text = "Fast Fire Rate", Default = false })
GunModBox:AddSlider("FireRate", { Text = "Fire Rate Delay", Default = 0.05, Min = 0.03, Max = 0.35, Rounding = 2, Suffix = "s" })

local GrabBox = Tabs.Guns:AddLeftGroupbox("Weapon Grabber", "shopping-bag")
local function findTouchGiver(toolName)
	for _, v in ipairs(workspace:GetDescendants()) do
		if v.Name == "TouchGiver" and v:GetAttribute("ToolName") == toolName then
			return v:FindFirstChildWhichIsA("BasePart")
		end
	end
	return nil
end

local function grabWeapon(toolName)
	local now = os.clock()
	if now - LastGrabTime < 0.5 then return end
	LastGrabTime = now

	local char = Player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return end

	local giver = findTouchGiver(toolName)
	if not giver then
		Library:Notify("Could not find " .. toolName, 3)
		return
	end

	local oldCF, oldGCF = root.CFrame, giver.CFrame
	local oldCanTouch = giver.CanTouch
	local oldAnchored = root.Anchored
	local under = oldGCF - Vector3.new(0, 15.5, 0)

	local ok = pcall(function()
		giver.CanTouch = true
		giver.CFrame = under
		root.Anchored = true
		char:PivotTo(under + Vector3.new(0, 5, 0))
		task.wait(0.22)
		if firetouchinterest then
			firetouchinterest(giver, root, 0)
			task.wait(0.15)
			firetouchinterest(giver, root, 1)
		end
	end)

	pcall(function()
		giver.CFrame = oldGCF
		giver.CanTouch = oldCanTouch
		root.Anchored = oldAnchored
		if Player.Character == char and char:FindFirstChild("HumanoidRootPart") then
			char:PivotTo(oldCF)
		end
	end)

	Library:Notify(ok and ("Grabbed " .. toolName) or ("Failed grabbing " .. toolName), 2)
end

for _, gun in ipairs({ "Remington 870", "M9", "AK-47", "M4A1", "FAL", "MP5", "Revolver", "M700" }) do
	GrabBox:AddButton({ Text = "Grab " .. gun, Func = function() grabWeapon(gun) end })
end

local EspBox = Tabs.Visuals:AddLeftGroupbox("ESP & Tracers", "eye")
EspBox:AddToggle("ESPEnabled", { Text = "Highlight ESP", Default = false })
EspBox:AddToggle("ESPNames", { Text = "Name Tags", Default = true })
EspBox:AddToggle("ESPTracers", { Text = "Tracers (Lines)", Default = false })
EspBox:AddToggle("TracerCriminals", { Text = "Trace Criminals", Default = true })
EspBox:AddToggle("TracerInmates", { Text = "Trace Inmates", Default = true })
EspBox:AddToggle("TracerGuards", { Text = "Trace Police / Guards", Default = true })

local CamBox = Tabs.Visuals:AddRightGroupbox("Camera & World", "sun")
CamBox:AddToggle("Fullbright", { Text = "Fullbright", Default = false })
CamBox:AddToggle("NoFog", { Text = "No Fog", Default = false })
CamBox:AddToggle("CameraFOVEnabled", { Text = "Custom Camera FOV", Default = false })
CamBox:AddSlider("CameraFOV", { Text = "Camera FOV", Default = 70, Min = 50, Max = 120, Rounding = 0, Suffix = "°" })

local MoveBox = Tabs.Player:AddLeftGroupbox("Movement", "footprints")
MoveBox:AddToggle("Noclip", { Text = "Noclip", Default = false })
MoveBox:AddToggle("InfJump", { Text = "Infinite Jump", Default = false })
MoveBox:AddToggle("SpeedEnabled", { Text = "Custom WalkSpeed", Default = false })
MoveBox:AddSlider("WalkSpeed", { Text = "WalkSpeed", Default = 24, Min = 16, Max = 100, Rounding = 0 })
MoveBox:AddToggle("JumpEnabled", { Text = "Custom JumpPower", Default = false })
MoveBox:AddSlider("JumpPower", { Text = "JumpPower", Default = 65, Min = 50, Max = 180, Rounding = 0 })
MoveBox:AddSlider("SpinbotSpeed", { Text = "Spinbot Speed", Default = 0, Min = 0, Max = 45, Rounding = 0 })
MoveBox:AddButton({
	Text = "Quick Respawn",
	Func = function()
		local hum = Player.Character and Player.Character:FindFirstChildOfClass("Humanoid")
		if hum then hum.Health = 0 end
	end,
})

local VehBox = Tabs.Player:AddLeftGroupbox("Vehicle", "car")
VehBox:AddToggle("VehicleMaxSpeedEnabled", { Text = "Vehicle Max Speed", Default = false })
VehBox:AddSlider("VehicleMaxSpeed", { Text = "Max Speed", Default = 130, Min = 40, Max = 260, Rounding = 0 })
VehBox:AddButton({
	Text = "Flip Current Car",
	Func = function()
		local hum = Player.Character and Player.Character:FindFirstChildOfClass("Humanoid")
		local seat = hum and hum.SeatPart
		local car = seat and seat:FindFirstAncestorOfClass("Model")
		local main = car and car:FindFirstChild("Body") and car.Body:FindFirstChild("Main")
		if main then
			local x, y, z = main.CFrame:ToEulerAnglesYXZ()
			car:PivotTo(CFrame.new(main.Position) * CFrame.Angles(x + math.pi, y, z))
			Library:Notify("Car flipped", 2)
		end
	end,
})

local TeamColors = {
	Inmates = "Bright orange",
	Guards = "Bright blue",
	Criminals = "Really red",
	Neutral = "Medium stone grey",
}

local function joinTeam(teamName)
	if teamName == "None" then return end
	local remote = (workspace:FindFirstChild("Remote") and workspace.Remote:FindFirstChild("TeamEvent"))
		or ReplicatedStorage:FindFirstChild("TeamEvent", true)
	if remote and remote:IsA("RemoteEvent") then
		pcall(function() remote:FireServer(TeamColors[teamName] or teamName) end)
	end
end

local TeamBox = Tabs.Player:AddRightGroupbox("Auto Join Team", "users")
TeamBox:AddDropdown("AutoJoinTeam", {
	Text = "Auto Join On Respawn",
	Values = { "None", "Inmates", "Guards", "Criminals", "Neutral" },
	Default = "None",
})
for _, tName in ipairs({ "Inmates", "Guards", "Criminals", "Neutral" }) do
	TeamBox:AddButton({
		Text = "Join " .. tName,
		Func = function()
			Options.AutoJoinTeam:SetValue(tName)
			joinTeam(tName)
			Library:Notify("Auto Join set: " .. tName, 2)
		end,
	})
end

local TpLeft = Tabs.Teleports:AddLeftGroupbox("Prison Zones", "map")
local TpRight = Tabs.Teleports:AddRightGroupbox("Bases & Extras", "compass")

local LeftZones = {
	["Yard"] = CFrame.new(784, 98, 2480),
	["Guard Armory"] = CFrame.new(833, 99, 2248),
	["Nexus"] = CFrame.new(916, 99, 2386),
	["Cafeteria"] = CFrame.new(918, 99, 2285),
	["Cells"] = CFrame.new(919, 99, 2441),
}
local RightZones = {
	["Criminal Base"] = CFrame.new(-943, 94, 2063),
	["Warehouse"] = CFrame.new(-942, 94, 1966),
	["Roof"] = CFrame.new(828, 136, 2350),
}

for name, cf in pairs(LeftZones) do
	TpLeft:AddButton({
		Text = "TP: " .. name,
		Func = function()
			local hrp = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
			if hrp then
				hrp.CFrame = cf
				Library:Notify("TP -> " .. name, 2)
			end
		end,
	})
end

for name, cf in pairs(RightZones) do
	TpRight:AddButton({
		Text = "TP: " .. name,
		Func = function()
			local hrp = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
			if hrp then
				hrp.CFrame = cf
				Library:Notify("TP -> " .. name, 2)
			end
		end,
	})
end

local CreditsBox = Tabs.Credits:AddLeftGroupbox("Credits", "sparkles")
CreditsBox:AddLabel("Made by The Team of !X", true)
CreditsBox:AddLabel("UI Library: Obsidian (deividcomsono)", true)
CreditsBox:AddLabel("Join our Discord!", true)
CreditsBox:AddButton({
	Text = "Copy Discord Invite",
	Func = function()
		if setclipboard then
			pcall(setclipboard, DISCORD_INVITE)
			Library:Notify("Discord invite copied!", 3)
		else
			Library:Notify(DISCORD_INVITE, 5)
		end
	end,
})
CreditsBox:AddButton({
	Text = "Copy Team Tag (!X)",
	Func = function()
		if setclipboard then
			pcall(setclipboard, "The Team of !X")
			Library:Notify("Copied: The Team of !X", 2)
		else
			Library:Notify("Clipboard not supported by executor", 3)
		end
	end,
})

local InfoBox = Tabs.Credits:AddRightGroupbox("Notes", "info")
InfoBox:AddLabel("• Zero Camera.CFrame override for glitch-free camera.", true)
InfoBox:AddLabel("• Team Tracers support Criminals, Inmates, and Guards.", true)
InfoBox:AddLabel("• Unload restores collisions, lighting, FOV, ESP, tracers, and guns.", true)

local MenuGroup = Tabs["UI Settings"]:AddLeftGroupbox("Menu", "wrench")
MenuGroup:AddToggle("KeybindMenuOpen", {
	Default = Library.KeybindFrame.Visible,
	Text = "Open Keybind Menu",
	Callback = function(v) Library.KeybindFrame.Visible = v end,
})
MenuGroup:AddToggle("ShowCustomCursor", {
	Default = true,
	Text = "Custom Cursor",
	Callback = function(v) Library.ShowCustomCursor = v end,
})
MenuGroup:AddDropdown("NotificationSide", {
	Values = { "Left", "Right" },
	Default = "Right",
	Text = "Notification Side",
	Callback = function(v) Library:SetNotifySide(v) end,
})
MenuGroup:AddDivider()
MenuGroup:AddLabel("Menu bind"):AddKeyPicker("MenuKeybind", { Default = "RightShift", NoUI = true, Text = "Menu keybind" })
MenuGroup:AddButton("Unload", function() Library:Unload() end)
Library.ToggleKeybind = Options.MenuKeybind

local function bindToggle(id, key)
	if Toggles[id] then
		Toggles[id]:OnChanged(function(v) Settings[key] = v end)
	end
end
local function bindOption(id, key)
	if Options[id] then
		Options[id]:OnChanged(function(v) Settings[key] = v end)
	end
end

bindToggle("SilentAim", "Enabled")
bindToggle("FOVEnabled", "FOVEnabled")
bindOption("FOVRadius", "FOVRadius")
bindOption("MaxRange", "MaxRange")
bindToggle("TeamCheck", "TeamCheck")
bindToggle("VisibleCheck", "VisibleCheck")
bindToggle("ForceFieldCheck", "ForceFieldCheck")

bindToggle("HitboxEnabled", "HitboxEnabled")
bindToggle("HitboxTeamCheck", "HitboxTeamCheck")
bindOption("HitboxSize", "HitboxSize")
bindOption("HitboxShape", "HitboxShape")

bindToggle("NoRecoil", "NoRecoil")
bindToggle("NoRapidFire", "NoRapidFire")
bindToggle("NoSpread", "NoSpread")
bindToggle("NoReloadDelay", "NoReloadDelay")
bindToggle("NoSway", "NoSway")
bindToggle("AutoReload", "AutoReload")
bindToggle("GunMod", "GunMod")
bindToggle("AutoShoot", "AutoShoot")
bindToggle("AutoShootOnlyVisible", "AutoShootOnlyVisible")
bindOption("AutoShootDelay", "AutoShootDelay")
bindToggle("AutoFire", "AutoFire")
bindToggle("AutoFireAlways", "AutoFireAlways")
bindToggle("AutoFire360", "AutoFire360")
bindToggle("AutoFireOnlyOnTarget", "AutoFireOnlyOnTarget")
bindToggle("FastFireRate", "FastFireRate")
bindOption("FireRate", "FireRate")

bindToggle("ESPEnabled", "ESP")
bindToggle("ESPNames", "ESPNames")
bindToggle("ESPTracers", "ESPTracers")
bindToggle("TracerCriminals", "TracerCriminals")
bindToggle("TracerInmates", "TracerInmates")
bindToggle("TracerGuards", "TracerGuards")
bindToggle("Fullbright", "Fullbright")
bindToggle("NoFog", "NoFog")
bindToggle("CameraFOVEnabled", "CameraFOVEnabled")
bindOption("CameraFOV", "CameraFOV")

bindToggle("Noclip", "Noclip")
bindToggle("InfJump", "InfJump")
bindToggle("SpeedEnabled", "SpeedEnabled")
bindOption("WalkSpeed", "WalkSpeed")
bindToggle("JumpEnabled", "JumpEnabled")
bindOption("JumpPower", "JumpPower")
bindOption("SpinbotSpeed", "SpinbotSpeed")
bindToggle("VehicleMaxSpeedEnabled", "VehicleMaxSpeedEnabled")
bindOption("VehicleMaxSpeed", "VehicleMaxSpeed")
bindOption("AutoJoinTeam", "AutoJoinTeam")

-- ============ FOV OVERLAY ============
local FOVGui = Instance.new("ScreenGui")
FOVGui.Name = "PLH_FOVGui"
FOVGui.ResetOnSpawn = false
FOVGui.Parent = PlayerGui

local FOVCircle = Instance.new("Frame")
FOVCircle.AnchorPoint = Vector2.new(0.5, 0.5)
FOVCircle.Position = UDim2.new(0.5, 0, 0.5, 0)
FOVCircle.BackgroundTransparency = 1
FOVCircle.Parent = FOVGui
Instance.new("UICorner", FOVCircle).CornerRadius = UDim.new(1, 0)
local FOVStroke = Instance.new("UIStroke", FOVCircle)
FOVStroke.Color = Color3.fromRGB(239, 68, 68)
FOVStroke.Thickness = 1.5
FOVStroke.Transparency = 0.2

-- ============ HELPERS ============
local function restoreCollisions()
	for part, orig in pairs(SavedCollisions) do
		if part and part.Parent then
			pcall(function() part.CanCollide = orig end)
		end
	end
	table.clear(SavedCollisions)
end

local function clearHitbox(plr)
	local d = EvilAdornments[plr]
	if d then
		pcall(function()
			if d.Adorn then d.Adorn:Destroy() end
			if d.Highlight then d.Highlight:Destroy() end
		end)
		EvilAdornments[plr] = nil
	end
end

local function clearTracer(plr)
	local line = TracerLines[plr]
	if line then
		pcall(function() line:Remove() end)
		TracerLines[plr] = nil
	end
end

local function shouldTraceTeam(plr)
	local tName = plr.Team and plr.Team.Name or ""
	if tName == "Criminals" then return Settings.TracerCriminals end
	if tName == "Inmates" then return Settings.TracerInmates end
	if tName == "Guards" or tName == "Police" then return Settings.TracerGuards end
	return false
end

local function getTracerColor(plr)
	local tName = plr.Team and plr.Team.Name or ""
	if tName == "Criminals" then return Color3.fromRGB(220, 38, 38) end
	if tName == "Inmates" then return Color3.fromRGB(251, 146, 60) end
	if tName == "Guards" or tName == "Police" then return Color3.fromRGB(59, 130, 246) end
	return (plr.Team and plr.Team.TeamColor and plr.Team.TeamColor.Color) or Color3.fromRGB(248, 250, 252)
end

local function updateTracers()
	if not HasDrawing then return end
	Camera = workspace.CurrentCamera
	if not Camera then return end

	local origin = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
	for plr in pairs(TracerLines) do
		if not plr or not plr.Parent then
			clearTracer(plr)
		end
	end

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr == Player then continue end
		local char = plr.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local hrp = char and char:FindFirstChild("HumanoidRootPart")

		if not Running or not Settings.ESPTracers or not hum or hum.Health <= 0 or not hrp or not shouldTraceTeam(plr) then
			clearTracer(plr)
		else
			local sp, onScreen = Camera:WorldToViewportPoint(hrp.Position)
			if not onScreen then
				clearTracer(plr)
			else
				local line = TracerLines[plr]
				if not line then
					local ok, created = pcall(function()
						local l = Drawing.new("Line")
						l.Thickness = 1.5
						l.Transparency = 0.85
						return l
					end)
					if ok and created then
						line = created
						TracerLines[plr] = line
					else
						HasDrawing = false
						return
					end
				end
				line.Color = getTracerColor(plr)
				line.From = origin
				line.To = Vector2.new(sp.X, sp.Y)
				line.Visible = true
			end
		end
	end
end

local function syncHitboxesAndESP()
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr == Player then continue end
		local char = plr.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		local head = char and char:FindFirstChild("Head")

		if char then
			local hl = char:FindFirstChild("PLH_ESP")
			if Settings.ESP and hum and hum.Health > 0 then
				hl = hl or Instance.new("Highlight", char)
				hl.Name = "PLH_ESP"
				local col = getTracerColor(plr)
				hl.FillColor, hl.OutlineColor = col, col
				hl.FillTransparency, hl.OutlineTransparency = 0.85, 0.1
			elseif hl then
				hl:Destroy()
			end

			if head then
				local tag = head:FindFirstChild("PLH_Tag")
				if Settings.ESP and Settings.ESPNames and hum and hum.Health > 0 then
					if not tag then
						tag = Instance.new("BillboardGui", head)
						tag.Name, tag.Size, tag.StudsOffset, tag.AlwaysOnTop = "PLH_Tag", UDim2.new(0, 180, 0, 22), Vector3.new(0, 2.4, 0), true
						local lbl = Instance.new("TextLabel", tag)
						lbl.Size, lbl.BackgroundTransparency, lbl.Text = UDim2.new(1, 0, 1, 0), 1, plr.DisplayName
						lbl.TextColor3, lbl.Font, lbl.TextSize, lbl.TextStrokeTransparency = Color3.fromRGB(248, 250, 252), Enum.Font.GothamBold, 12, 0
					end
				elseif tag then
					tag:Destroy()
				end
			end
		end

		local sameTeam = Settings.HitboxTeamCheck and Player.Team and plr.Team == Player.Team
		if not Settings.HitboxEnabled or not hum or hum.Health <= 0 or not hrp or not char or sameTeam then
			clearHitbox(plr)
		else
			local wantClass = (Settings.HitboxShape == "Ball") and "SphereHandleAdornment" or "BoxHandleAdornment"
			local d = EvilAdornments[plr]
			if not d or not d.Adorn or not d.Adorn.Parent or d.Adorn.Adornee ~= hrp or d.Adorn.ClassName ~= wantClass then
				clearHitbox(plr)
				local adorn = Instance.new(wantClass)
				adorn.Name, adorn.Adornee, adorn.AlwaysOnTop, adorn.ZIndex = "PLH_EvilHitbox", hrp, true, 5
				adorn.Color3, adorn.Transparency, adorn.Parent = Color3.fromRGB(220, 38, 38), 0.55, CoreGui

				local hl = Instance.new("Highlight", char)
				hl.Name, hl.FillColor, hl.OutlineColor = "PLH_EvilOutline", Color3.fromRGB(220, 38, 38), Color3.fromRGB(127, 29, 29)
				hl.FillTransparency, hl.OutlineTransparency = 0.78, 0.1
				d = { Adorn = adorn, Highlight = hl }
				EvilAdornments[plr] = d
			end
			if d.Adorn:IsA("BoxHandleAdornment") then
				d.Adorn.Size = Vector3.new(Settings.HitboxSize, Settings.HitboxSize * 1.15, Settings.HitboxSize)
			else
				d.Adorn.Radius = Settings.HitboxSize * 0.65
			end
		end
	end
end

local function isVisible(char)
	local tHRP = char and char:FindFirstChild("HumanoidRootPart")
	local lHRP = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
	if not tHRP or not lHRP then return false end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { Player.Character, char }
	return workspace:Raycast(tHRP.Position, lHRP.Position - tHRP.Position, params) == nil
end

local function getClosestTarget360()
	local char = Player.Character
	local lHRP = char and char:FindFirstChild("HumanoidRootPart")
	if not lHRP then return nil end

	local bestHRP, bestDist = nil, math.huge
	local maxDist = Settings.MaxRange or 4000

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr == Player or not plr.Character then continue end
		local tChar = plr.Character
		local hum = tChar:FindFirstChildOfClass("Humanoid")
		local hrp = tChar:FindFirstChild("HumanoidRootPart")
		if not hum or hum.Health <= 0 or not hrp then continue end
		if Settings.TeamCheck and Player.Team and plr.Team == Player.Team then continue end
		if Settings.ForceFieldCheck and tChar:FindFirstChildOfClass("ForceField") then continue end

		local dist = (hrp.Position - lHRP.Position).Magnitude
		if dist <= maxDist then
			if Settings.VisibleCheck and not isVisible(tChar) then continue end
			if dist < bestDist then
				bestDist = dist
				bestHRP = hrp
			end
		end
	end
	return bestHRP
end

local function getClosestTargetFOV()
	Camera = workspace.CurrentCamera
	local lHRP = Player.Character and Player.Character:FindFirstChild("HumanoidRootPart")
	if not lHRP or not Camera then return nil end

	local m = UserInputService:GetMouseLocation()
	local ins = GuiService:GetGuiInset()
	local pt = UserInputService.TouchEnabled
		and Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
		or Vector2.new(m.X - ins.X, m.Y - ins.Y)
	local best, bestDist = nil, math.huge

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr == Player or not plr.Character then continue end
		local tChar = plr.Character
		local hum = tChar:FindFirstChildOfClass("Humanoid")
		local hrp = tChar:FindFirstChild("HumanoidRootPart")
		if hum and hum.Health > 0 and hrp and (hrp.Position - lHRP.Position).Magnitude <= Settings.MaxRange then
			if not (Settings.TeamCheck and Player.Team and plr.Team == Player.Team)
				and not (Settings.ForceFieldCheck and tChar:FindFirstChildOfClass("ForceField"))
				and not (Settings.VisibleCheck and not isVisible(tChar)) then
				local sp, onScreen = Camera:WorldToViewportPoint(hrp.Position)
				if onScreen then
					local dist = (Vector2.new(sp.X, sp.Y) - pt).Magnitude
					if dist <= Settings.FOVRadius and dist < bestDist then
						best, bestDist = hrp, dist
					end
				end
			end
		end
	end
	return best
end

local function snapshotTool(tool)
	if OriginalToolData[tool] then return OriginalToolData[tool] end
	local attrs = {}
	for _, key in ipairs({
		"FireRate", "Cooldown", "AutoFire",
		"Recoil", "RecoilX", "RecoilY", "CameraRecoil", "Kickback",
		"Spread", "MaxSpread", "MinSpread", "HipSpread",
		"Sway", "CameraSway", "Bob", "WeaponBob",
		"ReloadTime", "ReloadDelay", "EquipTime",
	}) do
		attrs[key] = tool:GetAttribute(key)
	end

	local values = {}
	for _, obj in ipairs(tool:GetDescendants()) do
		if obj:IsA("NumberValue") or obj:IsA("IntValue") then
			values[obj] = obj.Value
		end
	end

	local snap = { attrs = attrs, values = values }
	OriginalToolData[tool] = snap
	return snap
end

local function restoreTool(tool)
	local snap = OriginalToolData[tool]
	if not snap then return end
	for key, val in pairs(snap.attrs) do
		if val ~= nil then
			pcall(function() tool:SetAttribute(key, val) end)
		end
	end
	for obj, val in pairs(snap.values) do
		if obj and obj.Parent then
			pcall(function() obj.Value = val end)
		end
	end
end

local function isGunConfigTable(tbl)
	return (type(tbl.FireRate) == "number" or type(tbl.Cooldown) == "number")
		and (type(tbl.Recoil) == "number" or type(tbl.Spread) == "number" or type(tbl.ReloadTime) == "number")
end

local function patchGunModuleTables()
	if not getgc then return end
	local ok, gc = pcall(getgc, true)
	if not ok or type(gc) ~= "table" then return end

	for _, item in ipairs(gc) do
		if type(item) == "table" and not table.isfrozen(item) and isGunConfigTable(item) then
			local entry = PatchedGunTables[item]
			if not entry then
				entry = {
					tbl = item,
					orig = {
						FireRate = item.FireRate,
						Cooldown = item.Cooldown,
						Recoil = item.Recoil,
						RecoilX = item.RecoilX,
						RecoilY = item.RecoilY,
						CameraRecoil = item.CameraRecoil,
						Kickback = item.Kickback,
						Spread = item.Spread,
						MaxSpread = item.MaxSpread,
						MinSpread = item.MinSpread,
						HipSpread = item.HipSpread,
					},
				}
				PatchedGunTables[item] = entry
			end
			local orig = entry.orig

			pcall(function()
				if Settings.NoRecoil then
					if item.Recoil ~= nil then item.Recoil = 0 end
					if item.RecoilX ~= nil then item.RecoilX = 0 end
					if item.RecoilY ~= nil then item.RecoilY = 0 end
					if item.CameraRecoil ~= nil then item.CameraRecoil = 0 end
					if item.Kickback ~= nil then item.Kickback = 0 end
				else
					for k, v in pairs({ Recoil = orig.Recoil, RecoilX = orig.RecoilX, RecoilY = orig.RecoilY, CameraRecoil = orig.CameraRecoil, Kickback = orig.Kickback }) do
						if v ~= nil then item[k] = v end
					end
				end

				if Settings.NoSpread then
					if item.Spread ~= nil then item.Spread = 0 end
					if item.MaxSpread ~= nil then item.MaxSpread = 0 end
					if item.MinSpread ~= nil then item.MinSpread = 0 end
					if item.HipSpread ~= nil then item.HipSpread = 0 end
				else
					for k, v in pairs({ Spread = orig.Spread, MaxSpread = orig.MaxSpread, MinSpread = orig.MinSpread, HipSpread = orig.HipSpread }) do
						if v ~= nil then item[k] = v end
					end
				end

				if Settings.NoRapidFire then
					if orig.FireRate ~= nil then item.FireRate = math.max(orig.FireRate, 0.14) end
					if orig.Cooldown ~= nil then item.Cooldown = math.max(orig.Cooldown, 0.14) end
				elseif Settings.FastFireRate then
					local rate = math.clamp(Settings.FireRate, 0.03, 0.5)
					if item.FireRate ~= nil then item.FireRate = rate end
					if item.Cooldown ~= nil then item.Cooldown = rate end
				else
					if orig.FireRate ~= nil then item.FireRate = orig.FireRate end
					if orig.Cooldown ~= nil then item.Cooldown = orig.Cooldown end
				end
			end)
		end
	end
end

local function applyGunMods(tool)
	if not tool or not tool:IsA("Tool") then return end
	local snap = snapshotTool(tool)

	local function setAttrIfPresent(keys, value)
		for _, k in ipairs(keys) do
			if tool:GetAttribute(k) ~= nil then
				pcall(function() tool:SetAttribute(k, value) end)
			end
		end
	end

	if Settings.NoRecoil then
		setAttrIfPresent({ "Recoil", "RecoilX", "RecoilY", "CameraRecoil", "Kickback" }, 0)
	elseif snap.attrs.Recoil ~= nil then
		pcall(function() tool:SetAttribute("Recoil", snap.attrs.Recoil) end)
	end

	if Settings.NoSpread then
		setAttrIfPresent({ "Spread", "MaxSpread", "MinSpread", "HipSpread" }, 0)
	elseif snap.attrs.Spread ~= nil then
		pcall(function() tool:SetAttribute("Spread", snap.attrs.Spread) end)
	end

	if Settings.NoSway then
		setAttrIfPresent({ "Sway", "CameraSway", "Bob", "WeaponBob" }, 0)
	elseif snap.attrs.Sway ~= nil then
		pcall(function() tool:SetAttribute("Sway", snap.attrs.Sway) end)
	end

	if Settings.NoReloadDelay then
		setAttrIfPresent({ "ReloadTime", "ReloadDelay", "EquipTime" }, 0)
	elseif snap.attrs.ReloadTime ~= nil then
		pcall(function() tool:SetAttribute("ReloadTime", snap.attrs.ReloadTime) end)
	end

	if Settings.NoRapidFire then
		local safeRate = math.max(snap.attrs.FireRate or 0.14, 0.14)
		pcall(function()
			tool:SetAttribute("FireRate", safeRate)
			tool:SetAttribute("Cooldown", safeRate)
			if tool:GetAttribute("AutoFire") ~= nil then tool:SetAttribute("AutoFire", false) end
		end)
	elseif Settings.FastFireRate then
		local rate = math.clamp(Settings.FireRate, 0.03, 0.5)
		pcall(function()
			tool:SetAttribute("FireRate", rate)
			tool:SetAttribute("Cooldown", rate)
		end)
	elseif snap.attrs.FireRate ~= nil then
		pcall(function()
			tool:SetAttribute("FireRate", snap.attrs.FireRate)
			if snap.attrs.Cooldown ~= nil then tool:SetAttribute("Cooldown", snap.attrs.Cooldown) end
		end)
	end

	if Settings.GunMod and Settings.AutoFire and not Settings.NoRapidFire then
		pcall(function() tool:SetAttribute("AutoFire", true) end)
	end

	for _, obj in ipairs(tool:GetDescendants()) do
		if obj:IsA("NumberValue") or obj:IsA("IntValue") then
			local n = obj.Name:lower()
			local origVal = snap.values[obj]
			if n:find("recoil") or n:find("kick") then
				pcall(function() obj.Value = Settings.NoRecoil and 0 or (origVal or obj.Value) end)
			elseif n:find("spread") then
				pcall(function() obj.Value = Settings.NoSpread and 0 or (origVal or obj.Value) end)
			elseif n:find("sway") or n:find("bob") then
				pcall(function() obj.Value = Settings.NoSway and 0 or (origVal or obj.Value) end)
			elseif n:find("reload") then
				pcall(function() obj.Value = Settings.NoReloadDelay and 0 or (origVal or obj.Value) end)
			end
		end
	end
end

local function canAutoFire360(tool)
	if not Running or not Settings.AutoFire or IsReloading then return false end
	if not Settings.AutoFireAlways and UserInputService:GetFocusedTextBox() ~= nil then return false end

	local char = Player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return false end
	if not tool or not tool:IsA("Tool") or tool.Parent ~= char then return false end

	local ammo = tool:GetAttribute("Local_CurrentAmmo")
	if typeof(ammo) == "number" and ammo <= 0 then return false end
	if tool:GetAttribute("Reloading") == true then return false end

	if Settings.AutoFireOnlyOnTarget then
		return CurrentTarget ~= nil and CurrentTarget.Parent ~= nil
	end
	return true
end

local function canAutoShoot(tool)
	if not Running or not Settings.AutoShoot or IsReloading then return false end
	if UserInputService:GetFocusedTextBox() ~= nil then return false end

	local char = Player.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return false end
	if not tool or not tool:IsA("Tool") or tool.Parent ~= char then return false end

	local ammo = tool:GetAttribute("Local_CurrentAmmo")
	if typeof(ammo) == "number" and ammo <= 0 then return false end
	if tool:GetAttribute("Reloading") == true then return false end

	if not CurrentTarget or not CurrentTarget.Parent then return false end
	local tChar = CurrentTarget.Parent
	local tHum = tChar:FindFirstChildOfClass("Humanoid")
	if not tHum or tHum.Health <= 0 then return false end
	if Settings.ForceFieldCheck and tChar:FindFirstChildOfClass("ForceField") then return false end
	if Settings.AutoShootOnlyVisible and not isVisible(tChar) then return false end
	return true
end

local function triggerToolFire(tool)
	pcall(function()
		if typeof(tool.Activate) == "function" then
			tool:Activate()
		end
	end)
end

-- ============ SILENT AIM HOOK ============
if hookmetamethod and newcclosure and getnamecallmethod then
	pcall(function()
		local oldNamecall
		oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
			local method = getnamecallmethod()
			if Running and self == workspace and method == "Raycast" and Settings.Enabled and CurrentTarget and CurrentTarget.Parent then
				local fromCaller = not checkcaller or not checkcaller()
				if fromCaller then
					local args = { ... }
					local origin, dir = args[1], args[2]
					if typeof(origin) == "Vector3" and typeof(dir) == "Vector3" then
						local delta = CurrentTarget.Position - origin
						if delta.Magnitude > 1e-3 then
							args[2] = delta.Unit * math.max(dir.Magnitude, delta.Magnitude)
							return oldNamecall(self, table.unpack(args))
						end
					end
				end
			end
			return oldNamecall(self, ...)
		end))
	end)
end

-- ============ CONNECTIONS & LOOPS ============
table.insert(Connections, Players.PlayerRemoving:Connect(function(plr)
	clearHitbox(plr)
	clearTracer(plr)
end))

table.insert(Connections, Player.CharacterAdded:Connect(function()
	table.clear(SavedCollisions)
	IsReloading = false
	if Settings.AutoJoinTeam ~= "None" then
		task.wait(0.6)
		joinTeam(Settings.AutoJoinTeam)
	end
end))

table.insert(Connections, UserInputService.JumpRequest:Connect(function()
	if Settings.InfJump then
		local hum = Player.Character and Player.Character:FindFirstChildOfClass("Humanoid")
		if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
	end
end))

table.insert(Connections, RunService.Stepped:Connect(function()
	if Settings.Noclip and Player.Character then
		for _, p in ipairs(Player.Character:GetDescendants()) do
			if p:IsA("BasePart") then
				if SavedCollisions[p] == nil then SavedCollisions[p] = p.CanCollide end
				p.CanCollide = false
			end
		end
	elseif next(SavedCollisions) ~= nil then
		restoreCollisions()
	end
end))

local lastGCScan = 0
table.insert(Connections, RunService.Heartbeat:Connect(function()
	if not Running then return end
	local now = os.clock()
	if now - lastGCScan >= 3 then
		lastGCScan = now
		patchGunModuleTables()
	end

	local char = Player.Character
	local tool = char and char:FindFirstChildOfClass("Tool")
	if tool then
		applyGunMods(tool)

		if canAutoShoot(tool) then
			local delaySec = math.clamp(Settings.AutoShootDelay, 0.03, 0.5)
			if (now - LastShotTime) >= delaySec then
				LastShotTime = now
				triggerToolFire(tool)
			end
		elseif Settings.AutoFire and canAutoFire360(tool) then
			local cooldown = Settings.NoRapidFire
				and math.max(tonumber(tool:GetAttribute("FireRate")) or 0.14, 0.14)
				or (Settings.FastFireRate and math.clamp(Settings.FireRate, 0.03, 0.5) or math.clamp(tonumber(tool:GetAttribute("FireRate")) or 0.08, 0.03, 1))
			if (now - LastShotTime) >= cooldown then
				LastShotTime = now
				triggerToolFire(tool)
			end
		end
	end
end))

table.insert(Connections, RunService.RenderStepped:Connect(function()
	Camera = workspace.CurrentCamera
	if not Camera then return end

	local targetFOV = Settings.CameraFOVEnabled and Settings.CameraFOV or DefaultFOV
	if LastFOVState ~= targetFOV then
		LastFOVState = targetFOV
		Camera.FieldOfView = targetFOV
	end

	local lightKey = tostring(Settings.Fullbright) .. "|" .. tostring(Settings.NoFog)
	if LastLightingState ~= lightKey then
		LastLightingState = lightKey
		if Settings.Fullbright then
			Lighting.Brightness = 2
			Lighting.ClockTime = 14
			Lighting.GlobalShadows = false
		else
			Lighting.Brightness = DefaultLighting.Brightness
			Lighting.ClockTime = DefaultLighting.ClockTime
			Lighting.GlobalShadows = DefaultLighting.GlobalShadows
		end
		if Settings.NoFog then
			Lighting.FogEnd = 1e6
			Lighting.FogStart = 1e6
		else
			Lighting.FogEnd = DefaultLighting.FogEnd
			Lighting.FogStart = DefaultLighting.FogStart
		end
	end

	local hum = Player.Character and Player.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		if Settings.SpeedEnabled then hum.WalkSpeed = Settings.WalkSpeed end
		if Settings.JumpEnabled then
			hum.UseJumpPower = true
			hum.JumpPower = Settings.JumpPower
		end
		if Settings.VehicleMaxSpeedEnabled and hum.SeatPart and hum.SeatPart:IsA("VehicleSeat") then
			hum.SeatPart.MaxSpeed = Settings.VehicleMaxSpeed
		end
	end

	FOVCircle.Visible = Settings.Enabled and Settings.FOVEnabled
	FOVCircle.Size = UDim2.fromOffset(Settings.FOVRadius * 2, Settings.FOVRadius * 2)
	FOVCircle.Position = UserInputService.TouchEnabled
		and UDim2.new(0.5, 0, 0.5, 0)
		or UDim2.fromOffset(UserInputService:GetMouseLocation().X - GuiService:GetGuiInset().X, UserInputService:GetMouseLocation().Y - GuiService:GetGuiInset().Y)

	if Settings.SpinbotSpeed > 0 and Player.Character and Player.Character:FindFirstChild("HumanoidRootPart") then
		local hrp = Player.Character.HumanoidRootPart
		hrp.CFrame = hrp.CFrame * CFrame.Angles(0, math.rad(Settings.SpinbotSpeed), 0)
	end

	updateTracers()
end))

task.spawn(function()
	while Running do
		if Settings.Enabled or Settings.AutoFire or Settings.AutoShoot then
			CurrentTarget = Settings.AutoFire360 and getClosestTarget360() or getClosestTargetFOV()
		else
			CurrentTarget = nil
		end

		syncHitboxesAndESP()

		if Settings.AutoReload then
			local tool = Player.Character and Player.Character:FindFirstChildOfClass("Tool")
			if tool and not ReloadingTools[tool] then
				local ammo = tool:GetAttribute("Local_CurrentAmmo")
				if typeof(ammo) == "number" and ammo <= 0 then
					ReloadingTools[tool] = true
					IsReloading = true
					local rem = ReplicatedStorage:FindFirstChild("GunRemotes") and ReplicatedStorage.GunRemotes:FindFirstChild("FuncReload")
					if rem then
						pcall(function()
							if rem:IsA("RemoteFunction") then rem:InvokeServer()
							elseif rem:IsA("RemoteEvent") then rem:FireServer() end
						end)
					end
					local rt = Settings.NoReloadDelay and 0.25 or math.clamp(tonumber(tool:GetAttribute("ReloadTime")) or 1.2, 0.4, 3.5)
					task.delay(rt, function()
						ReloadingTools[tool] = nil
						IsReloading = false
					end)
				end
			end
		end
		task.wait(0.08)
	end
end)

Library:OnUnload(function()
	Running = false
	IsReloading = false
	for _, c in ipairs(Connections) do pcall(function() c:Disconnect() end) end
	restoreCollisions()
	for plr in pairs(EvilAdornments) do clearHitbox(plr) end
	for plr in pairs(TracerLines) do clearTracer(plr) end
	for tool in pairs(OriginalToolData) do restoreTool(tool) end
	for tbl, entry in pairs(PatchedGunTables) do
		pcall(function()
			for k, v in pairs(entry.orig) do
				if v ~= nil then tbl[k] = v end
			end
		end)
	end
	table.clear(PatchedGunTables)
	if FOVGui then FOVGui:Destroy() end
	Lighting.Brightness = DefaultLighting.Brightness
	Lighting.ClockTime = DefaultLighting.ClockTime
	Lighting.GlobalShadows = DefaultLighting.GlobalShadows
	Lighting.FogEnd = DefaultLighting.FogEnd
	Lighting.FogStart = DefaultLighting.FogStart
	if workspace.CurrentCamera then workspace.CurrentCamera.FieldOfView = DefaultFOV end
end)

if ThemeManager then
	pcall(function()
		ThemeManager:SetLibrary(Library)
		ThemeManager:SetFolder("PrisonLifeHub_TeamX")
		ThemeManager:ApplyToTab(Tabs["UI Settings"])
	end)
end

if SaveManager then
	pcall(function()
		SaveManager:SetLibrary(Library)
		SaveManager:IgnoreThemeSettings()
		SaveManager:SetIgnoreIndexes({ "MenuKeybind" })
		SaveManager:SetFolder("PrisonLifeHub_TeamX/prison-life")
		SaveManager:BuildConfigSection(Tabs["UI Settings"])
		SaveManager:LoadAutoloadConfig()
	end)
end
