-- Ep30 "The 4:55 Release Train" cinematic (v2: office_base_v2.rbxl, LocalScript in StarterPlayer.StarterPlayerScripts)
-- Zones: dev_floor (primary), pantry (secondary) | Lighting Preset: dim_focus
-- Overhead device: Floating Locomotive Pressure Gauge above each head (calm white mist vs screaming red boiler).
-- Pure function of t = voiceover seconds. Workspace attributes: CineStartAt, Countdown, CineSpeed.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local Lighting = game:GetService("Lighting")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer
local cam = workspace.CurrentCamera
cam.FieldOfView = 54
local SPEED = workspace:GetAttribute("CineSpeed") or 1
local START_AT = workspace:GetAttribute("CineStartAt") or 0
local COUNTDOWN = workspace:GetAttribute("Countdown") or 3
local END_T = 54.245

-- Line starts (VO seconds, 16 locked lines)
local L = {0.00, 3.84, 7.68, 10.90, 13.94, 17.08, 20.76, 25.12, 28.44, 32.08, 35.34, 38.88, 42.32, 45.22, 48.20, 51.48}
local TRAIN_LOAD = L[6]   -- "At four fifty-five, the final Friday train loads"
local SHOVE_12 = L[7]     -- "Twelve engineers suddenly shove massive unmerged branches aboard"
local SNEAKY_DB = L[8]    -- "Ravi tosses in a sneaky database schema change"
local RED_BOILER = L[9]   -- "Instantly, every needle slams into screaming red pressure"
local BLACK_STEAM = L[10] -- "Black steam clouds erupt across the monitor wall"
local DERAIL = L[11]      -- "Merge trains derail straight through three neighboring cubicles"
local POINT_PANTRY = L[14]-- "Twelve fingers point straight toward the pantry door"
local SPLIT_BRAKE = L[15] -- "I pull the emergency brake and split trains"
local END_CARD = L[16]    -- "Small trains arrive; giant trains derail."

local WHITE = Color3.fromRGB(238, 245, 255)
local TEAL = Color3.fromRGB(40, 200, 200)
local AMBER = Color3.fromRGB(255, 195, 65)
local RED = Color3.fromRGB(240, 42, 52)
local DARK = Color3.fromRGB(24, 26, 34)
local ALL = {"Sam", "Leo", "Mia", "Ravi"}

pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false) end)
local char = player.Character or player.CharacterAdded:Wait()
char:WaitForChild("HumanoidRootPart").Anchored = true
char:PivotTo(CFrame.new(0, -400, 400))

----------------------------------------------------------------- helpers
local function clamp01(x) return math.clamp(x, 0, 1) end
local function smooth(x) x = clamp01(x) return x * x * (3 - 2 * x) end
local function easeOut(x) x = clamp01(x) return 1 - (1 - x) ^ 3 end
local function lerp(a, b, u) return a + (b - a) * u end
local function V(x, y, z) return Vector3.new(x, y, z) end
local function look(from, at) return CFrame.lookAt(from, at) end
local function nz(s) return math.noise(s, 0.37, 0.91) end
local function shake(cf, amp, t, f) f = f or 24 return cf * CFrame.new(nz(t * f) * amp, nz(t * f + 40) * amp, 0) end
local function camPath(p0, p1, a0, a1, u) return look(p0:Lerp(p1, u), a0:Lerp(a1, u)) end

----------------------------------------------------------------- v2 lighting & V2DepthOfField (dim_focus)
local function ensureEffect(className, name)
	local ex = Lighting:FindFirstChild(name)
	if not ex then ex = Instance.new(className); ex.Name = name; ex.Parent = Lighting end
	return ex
end

pcall(function() Lighting.Technology = Enum.Technology.Future end)
Lighting.ClockTime = 19.5
Lighting.Brightness = 1.4
Lighting.ExposureCompensation = -0.1
Lighting.Ambient = Color3.fromRGB(62, 72, 98)
Lighting.OutdoorAmbient = Color3.fromRGB(45, 55, 82)
local v2Bloom = ensureEffect("BloomEffect", "V2Bloom")
v2Bloom.Intensity = 0.35
local v2CC = ensureEffect("ColorCorrectionEffect", "V2ColorCorrection")
v2CC.TintColor = Color3.fromRGB(224, 236, 255)
local v2Dof = ensureEffect("DepthOfFieldEffect", "V2DepthOfField")
v2Dof.Enabled = true
local function setDof(focusDist, radius, farInt, nearInt)
	v2Dof.FocusDistance = focusDist
	v2Dof.InFocusRadius = radius
	v2Dof.FarIntensity = farInt
	v2Dof.NearIntensity = nearInt or 0
end
setDof(22, 12, 0.34, 0)

----------------------------------------------------------------- world + cast
local castF = workspace:WaitForChild("Cast")
local officeV2 = workspace:FindFirstChild("OfficeV2")
local officeBase = workspace:FindFirstChild("OfficeBase")
local C = {}
for _, n in ipairs(ALL) do
	C[n] = castF:WaitForChild(n)
	C[n]:WaitForChild("Humanoid"); C[n]:WaitForChild("HumanoidRootPart"); C[n]:WaitForChild("Head")
	pcall(function()
		for _, d in ipairs(C[n]:GetDescendants()) do
			if d.Name == "BugCounter" then d:Destroy() end
		end
	end)
end

local rpG = RaycastParams.new(); rpG.FilterType = Enum.RaycastFilterType.Include
local walk = {}
if officeV2 then
	for _, d in ipairs(officeV2:GetDescendants()) do
		if d:IsA("BasePart") and d.Name == "Floor" then table.insert(walk, d) end
	end
end
if officeBase and officeBase:FindFirstChild("Floor") then table.insert(walk, officeBase.Floor) end
rpG.FilterDescendantsInstances = walk
local function groundAt(x, z)
	if #walk == 0 then return 0 end
	local r = workspace:Raycast(V(x, 80, z), V(0, -200, 0), rpG)
	return r and r.Position.Y or 0
end

local HIP = {}
for n, m in pairs(C) do local h = m:FindFirstChildOfClass("Humanoid"); HIP[n] = h.HipHeight + m.HumanoidRootPart.Size.Y / 2 end
local function put(n, x, z, yaw)
	C[n]:PivotTo(CFrame.new(x, groundAt(x, z) + HIP[n], z) * CFrame.Angles(0, math.rad(yaw or 0), 0))
end
local function headPos(n) return C[n].Head.Position end

----------------------------------------------------------------- animation (pose_helpers)
local ANIM = {
	idle = "rbxassetid://507766388",
	walk = "rbxassetid://913402848",
	point = "rbxassetid://507770453",
	pointing = "rbxassetid://507770453",
	typing = "rbxassetid://507766388",
	sipping_coffee = "rbxassetid://507766388",
	facepalm = "rbxassetid://507766388",
	shocked_recoil = "rbxassetid://507770453",
}
local cache, tracks = {}, {}
local function track(n, key)
	cache[n] = cache[n] or {}
	if not cache[n][key] then
		local a = Instance.new("Animation"); a.AnimationId = ANIM[key] or ANIM.idle
		local h = C[n]:FindFirstChildOfClass("Humanoid")
		local animator = h:FindFirstChildOfClass("Animator"); if not animator then animator = Instance.new("Animator"); animator.Parent = h end
		local tr = animator:LoadAnimation(a); tr.Looped = true; cache[n][key] = tr
	end
	return cache[n][key]
end
local function play(n, key, speed)
	local cur = tracks[n]
	if cur and cur.key == key then return end
	if cur then cur.tr:Stop(0.15) end
	local tr = track(n, key)
	tr:Play(0.15); tr:AdjustSpeed((speed or 1) * SPEED)
	tracks[n] = {key = key, tr = tr}
end
do
	for n in pairs(C) do for k in pairs(ANIM) do track(n, k) end end
end

----------------------------------------------------------------- fx (runtime Workspace.CineFX)
local oldFx = workspace:FindFirstChild("CineFX")
if oldFx then oldFx:Destroy() end
local fx = Instance.new("Folder"); fx.Name = "CineFX"; fx.Parent = workspace

local function burst(pos, n, color, name)
	local p = Instance.new("Part"); p.Name = name or "TrainBurst"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false
	p.Transparency = 1; p.Size = V(1, 1, 1); p.Position = pos; p.Parent = fx
	local e = Instance.new("ParticleEmitter"); e.Rate = 0; e.TimeScale = SPEED; e.LightEmission = 0.85
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(color or RED)
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0)})
	e.Speed = NumberRange.new(5, 12); e.SpreadAngle = Vector2.new(180, 180); e.Lifetime = NumberRange.new(0.45, 0.95); e.Drag = 4
	e.Parent = p; e:Emit(n or 45); Debris:AddItem(p, 4 / SPEED)
end
local fired = {}
local function once(key, fn) if not fired[key] then fired[key] = true; fn() end end

----------------------------------------------------------------- overhead locomotive pressure gauges (BillboardGui)
local GAUGE = {}
local function makeGauge(n, col)
	local head = C[n]:WaitForChild("Head")
	local bb = Instance.new("BillboardGui"); bb.Name = "SteamGauge"; bb.Adornee = head; bb.Size = UDim2.fromOffset(132, 92)
	bb.StudsOffset = V(0, 2.9, 0); bb.AlwaysOnTop = true; bb.Parent = head

	local dial = Instance.new("Frame"); dial.AnchorPoint = Vector2.new(0.5, 0.5); dial.Position = UDim2.fromScale(0.5, 0.54)
	dial.Size = UDim2.fromOffset(72, 72); dial.BackgroundColor3 = DARK; dial.BorderSizePixel = 0; dial.Parent = bb
	Instance.new("UICorner", dial).CornerRadius = UDim.new(0.5, 0)
	local st = Instance.new("UIStroke"); st.Thickness = 6; st.Color = col; st.Parent = dial

	local needle = Instance.new("Frame"); needle.AnchorPoint = Vector2.new(0.5, 0.9); needle.Position = UDim2.fromScale(0.5, 0.55)
	needle.Size = UDim2.fromOffset(5, 28); needle.BackgroundColor3 = col; needle.BorderSizePixel = 0; needle.Rotation = -55; needle.Parent = dial

	local psi = Instance.new("TextLabel"); psi.Size = UDim2.fromScale(0.84, 0.34); psi.Position = UDim2.fromScale(0.05, 0.6)
	psi.BackgroundTransparency = 1; psi.Font = Enum.Font.GothamBlack; psi.TextScaled = true; TextWrapped = true; psi.TextColor3 = col; psi.Text = "20 PSI"; psi.Parent = dial

	GAUGE[n] = {gui = bb, dial = dial, stroke = st, needle = needle, psi = psi, col = col}
end
makeGauge("Sam", WHITE)
makeGauge("Leo", AMBER)
makeGauge("Mia", TEAL)
makeGauge("Ravi", AMBER)

local trainCar = Instance.new("Part"); trainCar.Name = "ReleaseTrainProp"; trainCar.Anchored = true; trainCar.CanCollide = false; trainCar.CanQuery = false
trainCar.Size = V(7.5, 3.2, 3.6); trainCar.Material = Enum.Material.SmoothPlastic; trainCar.Color = Color3.fromRGB(70, 82, 102); trainCar.Transparency = 1; trainCar.Parent = fx
local trainSG = Instance.new("SurfaceGui"); trainSG.Face = Enum.NormalId.Front; trainSG.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; trainSG.PixelsPerStud = 50; trainSG.Enabled = false; trainSG.Parent = trainCar
local trainLbl = Instance.new("TextLabel"); trainLbl.Size = UDim2.fromScale(1, 1); trainLbl.BackgroundColor3 = Color3.fromRGB(48, 12, 16); trainLbl.Font = Enum.Font.GothamBlack
trainLbl.TextScaled = true; TextWrapped = true; trainLbl.TextColor3 = Color3.fromRGB(255, 195, 95); trainLbl.Text = "4:55 RELEASE TRAIN\n40 CHANGES"; trainLbl.Parent = trainSG

local steamWall = Instance.new("Part"); steamWall.Name = "BlackSteamCloud"; steamWall.Anchored = true; steamWall.CanCollide = false; steamWall.CanQuery = false
steamWall.Transparency = 1; steamWall.Size = V(12, 4, 2); steamWall.Position = V(0, 6.5, -13); steamWall.Parent = fx
local steamEmit = Instance.new("ParticleEmitter"); steamEmit.Rate = 0; steamEmit.TimeScale = SPEED
steamEmit.Texture = "rbxasset://textures/particles/smoke_main.dds"; steamEmit.Color = ColorSequence.new(Color3.fromRGB(22, 22, 26))
steamEmit.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 2.2), NumberSequenceKeypoint.new(1, 5.5)})
steamEmit.Speed = NumberRange.new(3, 8); steamEmit.SpreadAngle = Vector2.new(45, 45); steamEmit.Lifetime = NumberRange.new(1.2, 2.4); steamEmit.Parent = steamWall

----------------------------------------------------------------- office props & monitor wall (enclosed v2 shell)
local MIA_CUBE = workspace:FindFirstChild("Cubicle_Mia", true) or workspace:FindFirstChild("Cubicle_Leo", true)
local SCREEN = MIA_CUBE and MIA_CUBE:FindFirstChild("MonScreen", true)
local TRAIN_GUIS = {}
if SCREEN then
	for _, face in ipairs({Enum.NormalId.Front, Enum.NormalId.Back}) do
		local sg = Instance.new("SurfaceGui"); sg.Face = face; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 60; sg.Enabled = false; sg.Parent = SCREEN
		local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundColor3 = DARK; t.Font = Enum.Font.GothamBlack
		t.TextScaled = true; TextWrapped = true; t.TextColor3 = TEAL; t.Text = "4:55 TRAIN\n2 COMMITS"; t.Parent = sg
		table.insert(TRAIN_GUIS, {sg = sg, lbl = t})
	end
end

local STATUS, STATUS_COL, WALL_GUIS = {}, {}, {}
for i = 1, 4 do
	local s = workspace:FindFirstChild("StatusScreen" .. i, true)
	if s and s:IsA("BasePart") then
		table.insert(STATUS, s); STATUS_COL[s] = s.Color
		local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Front; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 50; sg.Enabled = false; sg.Parent = s
		local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundColor3 = Color3.fromRGB(44, 10, 14); t.Font = Enum.Font.GothamBlack
		t.TextScaled = true; TextWrapped = true; t.TextColor3 = Color3.fromRGB(255, 120, 125); t.Text = "DERAILED!\n40 CHANGES"; t.Parent = sg
		table.insert(WALL_GUIS, sg)
	end
end

local wallFallback = Instance.new("Part"); wallFallback.Name = "DerailedTrainWallProp"; wallFallback.Anchored = true; wallFallback.CanCollide = false; wallFallback.CanQuery = false
wallFallback.Size = V(10, 5, 0.4); wallFallback.Position = V(0, 6.2, -14); wallFallback.Color = RED; wallFallback.Material = Enum.Material.Neon
wallFallback.Transparency = 1; wallFallback.Parent = fx
local wallSG = Instance.new("SurfaceGui"); wallSG.Face = Enum.NormalId.Front; wallSG.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; wallSG.PixelsPerStud = 45; wallSG.Enabled = false; wallSG.Parent = wallFallback
local wallLbl = Instance.new("TextLabel"); wallLbl.Size = UDim2.fromScale(1, 1); wallLbl.BackgroundColor3 = Color3.fromRGB(44, 10, 14); wallLbl.Font = Enum.Font.GothamBlack
wallLbl.TextScaled = true; TextWrapped = true; wallLbl.TextColor3 = Color3.fromRGB(255, 120, 125); wallLbl.Text = "4:55 TRAIN DERAILED  |  40 UNTRACED CHANGES"; wallLbl.Parent = wallSG

----------------------------------------------------------------- GUI (9:16 stage, upper-middle end-card safe band)
local gui = Instance.new("ScreenGui"); gui.IgnoreGuiInset = true; gui.ResetOnSpawn = false; gui.DisplayOrder = 10
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; gui.Parent = player.PlayerGui

local flash = Instance.new("Frame"); flash.Size = UDim2.fromScale(1, 1); flash.BackgroundColor3 = RED; flash.BackgroundTransparency = 1
flash.BorderSizePixel = 0; flash.ZIndex = 1; flash.Parent = gui

local card = Instance.new("Frame"); card.Size = UDim2.fromScale(1, 1); card.BackgroundColor3 = Color3.new(0, 0, 0); card.BackgroundTransparency = 1
card.BorderSizePixel = 0; card.ZIndex = 2; card.Parent = gui

local stage = Instance.new("Frame"); stage.AnchorPoint = Vector2.new(0.5, 0.5); stage.Position = UDim2.fromScale(0.5, 0.5)
stage.Size = UDim2.fromScale(1, 1); stage.BackgroundTransparency = 1; stage.ZIndex = 3; stage.Parent = gui
local ar = Instance.new("UIAspectRatioConstraint"); ar.AspectRatio = 9 / 16; ar.Parent = stage

local endLabel = Instance.new("TextLabel"); endLabel.Size = UDim2.fromScale(0.84, 0.2); endLabel.Position = UDim2.fromScale(0.08, 0.22); endLabel.BackgroundTransparency = 1
endLabel.Font = Enum.Font.GothamBlack; endLabel.TextScaled = true; TextWrapped = true; endLabel.TextColor3 = Color3.new(1, 1, 1); endLabel.Text = "SMALL TRAINS ARRIVE; GIANT TRAINS DERAIL."; endLabel.Visible = false; endLabel.Parent = stage

local banner = Instance.new("TextLabel"); banner.AnchorPoint = Vector2.new(0.5, 0); banner.Position = UDim2.fromScale(0.5, 0.08); banner.Size = UDim2.fromScale(0.84, 0.07)
banner.BackgroundColor3 = RED; banner.Font = Enum.Font.GothamBlack; banner.TextScaled = true; TextWrapped = true; banner.TextColor3 = Color3.new(1, 1, 1); banner.Text = "4:55 TRAIN DERAILED"; banner.Visible = false; banner.Parent = stage
Instance.new("UICorner", banner).CornerRadius = UDim.new(0.2, 0)

local badge = Instance.new("TextLabel"); badge.AnchorPoint = Vector2.new(0.5, 0.5); badge.Position = UDim2.fromScale(0.5, 0.22); badge.Size = UDim2.fromScale(0.76, 0.075)
badge.BackgroundColor3 = Color3.fromRGB(20, 42, 46); badge.Font = Enum.Font.GothamBlack; badge.TextScaled = true; TextWrapped = true; badge.TextColor3 = TEAL
badge.Text = "SMALL BATCHES ONLY"; badge.Visible = false; badge.Parent = stage
Instance.new("UICorner", badge).CornerRadius = UDim.new(0.2, 0)

local black = Instance.new("Frame"); black.Size = UDim2.fromScale(1, 1); black.BackgroundColor3 = Color3.new(0, 0, 0); black.BorderSizePixel = 0; black.ZIndex = 10; black.Visible = false; black.Parent = gui
local cd = Instance.new("TextLabel"); cd.Size = UDim2.fromScale(1, 0.25); cd.Position = UDim2.fromScale(0, 0.375); cd.BackgroundTransparency = 1; cd.Font = Enum.Font.GothamBlack
cd.TextScaled = true; TextWrapped = true; cd.TextColor3 = Color3.new(1, 1, 1); cd.Text = ""; cd.Parent = black

----------------------------------------------------------------- state (pure functions of t)
local function gaugeState(t)
	local overload = t >= RED_BOILER and t < SPLIT_BRAKE
	local rising = (t >= SHOVE_12 and t < RED_BOILER) and smooth((t - SHOVE_12) / (RED_BOILER - SHOVE_12)) or 0
	for _, n in ipairs(ALL) do
		local g = GAUGE[n]
		if overload then
			g.stroke.Color = RED; g.needle.BackgroundColor3 = RED
			g.needle.Rotation = 78 + math.sin(t * 28) * 9
			g.psi.Text = "999 PSI!"; g.psi.TextColor3 = RED
		elseif t >= SPLIT_BRAKE then
			g.stroke.Color = TEAL; g.needle.BackgroundColor3 = TEAL
			g.needle.Rotation = -45; g.psi.Text = "25 PSI"; g.psi.TextColor3 = TEAL
		elseif t >= TRAIN_LOAD then
			local col = (rising > 0.4) and AMBER or g.col
			g.stroke.Color = col; g.needle.BackgroundColor3 = col
			g.needle.Rotation = lerp(-40, 45, rising)
			g.psi.Text = string.format("%d PSI", math.floor(lerp(40, 180, rising)))
			g.psi.TextColor3 = col
		else
			g.stroke.Color = g.col; g.needle.BackgroundColor3 = g.col
			g.needle.Rotation = -55 + math.sin(t * 2.5) * 6
			g.psi.Text = "20 PSI"; g.psi.TextColor3 = g.col
		end
	end
end

local function events(t)
	-- Exact office_v2_zones.json cast_slots (dev_floor primary + pantry secondary)
	put("Sam", -10, -4, 0)
	put("Leo", 10, -4, 0)
	put("Mia", -10, 6, 180)
	put("Ravi", 6, 36, 180)

	gaugeState(t)

	local trainVis = t >= TRAIN_LOAD and t < END_CARD
	trainCar.Transparency = trainVis and 0.1 or 1
	trainSG.Enabled = trainVis
	if trainVis then
		if t >= DERAIL and t < SPLIT_BRAKE then
			local u = easeOut((t - DERAIL) / 1.5)
			trainCar.CFrame = CFrame.new(lerp(8, -10, u), groundAt(0, -4) + 2.0, lerp(-8, -2, u)) * CFrame.Angles(math.rad(12 * u), math.rad(-28 * u), math.rad(-18 * u))
		elseif t >= SPLIT_BRAKE then
			trainCar.CFrame = CFrame.new(-10, groundAt(-10, -4) + 1.8, -4)
		else
			trainCar.CFrame = CFrame.new(8, groundAt(8, -8) + 1.8, -8)
		end
	end

	steamEmit.Rate = (t >= BLACK_STEAM and t < SPLIT_BRAKE) and 38 or ((t < TRAIN_LOAD) and 4 or 0)
	steamEmit.Color = ColorSequence.new((t >= BLACK_STEAM and t < SPLIT_BRAKE) and Color3.fromRGB(22, 22, 26) or WHITE)

	for _, item in ipairs(TRAIN_GUIS) do
		item.sg.Enabled = t >= L[3] and t < END_CARD
		if t >= SPLIT_BRAKE then
			item.lbl.Text = "EMERGENCY BRAKE\nTRAINS SPLIT"; item.lbl.TextColor3 = TEAL
		elseif t >= RED_BOILER then
			item.lbl.Text = "40 CHANGES!\nCHECKOUT DOWN"; item.lbl.TextColor3 = RED
		elseif t >= SNEAKY_DB then
			item.lbl.Text = "+ SCHEMA CHANGE\nOVERLOAD!"; item.lbl.TextColor3 = AMBER
		elseif t >= TRAIN_LOAD then
			item.lbl.Text = "4:55 TRAIN\n12 BRANCHES!"; item.lbl.TextColor3 = AMBER
		else
			item.lbl.Text = "BOARDING PASS\n2 COMMITS OK"; item.lbl.TextColor3 = TEAL
		end
	end

	local wallAlert = t >= BLACK_STEAM and t < SPLIT_BRAKE
	for _, s in ipairs(STATUS) do s.Color = wallAlert and RED or STATUS_COL[s] end
	for _, sg in ipairs(WALL_GUIS) do sg.Enabled = wallAlert end
	wallFallback.Transparency = (#STATUS == 0 and wallAlert) and 0.15 or 1
	wallSG.Enabled = (#STATUS == 0 and wallAlert)

	local overload = t >= RED_BOILER and t < SPLIT_BRAKE
	v2Bloom.Intensity = overload and 0.52 or 0.35
	v2CC.TintColor = overload and Color3.fromRGB(255, 204, 208) or Color3.fromRGB(224, 236, 255)

	flash.BackgroundTransparency = overload and (0.7 + 0.22 * math.sin((t - RED_BOILER) * 11) ^ 2) or 1
	banner.Visible = (t >= DERAIL and t < SPLIT_BRAKE)
	badge.Visible = t >= SPLIT_BRAKE and t < END_CARD

	card.BackgroundTransparency = t >= END_CARD and (1 - 0.88 * easeOut((t - END_CARD) / 0.5)) or 1
	endLabel.Visible = t >= END_CARD
end

----------------------------------------------------------------- SHOTS (8 tight 9:16 v2 shots)
local shots = {}
local function shot(t0, enter, update) table.insert(shots, {t0 = t0, enter = enter, update = update}) end

-- Shot 1: 01_HOOK (L1-L4) dev_floor.wide -> dev_floor.medium_sam
shot(L[1], function()
	play("Mia", "pointing"); play("Sam", "typing"); play("Leo", "idle"); play("Ravi", "idle")
end, function(t, lt, d)
	local u = smooth(lt / d)
	cam.FieldOfView = lerp(54, 48, u)
	cam.CFrame = camPath(V(-10, 5.8, 17), V(-10, 5.2, 6), V(-10, 5.3, 6), V(-10, 4.2, -6), u)
	setDof(lerp(22, 11, u), lerp(12, 7, u), 0.34)
end)

-- Shot 2: 02_RULE (L5) pantry.wide -> pantry.reaction_cu (Ravi stalls)
shot(L[5], function()
	play("Ravi", "sipping_coffee")
end, function(t, lt, d)
	local u = smooth(lt / d)
	cam.FieldOfView = lerp(52, 48, u)
	cam.CFrame = camPath(V(-12, 6.0, 41), V(6, 5.0, 31), V(6, 4.2, 36), V(6, 4.2, 36), u)
	setDof(lerp(18, 7, u), 7, 0.38)
end)

-- Shot 3: 03_INCITING (L6-L8) dev_floor.medium_leo -> dev_floor.closeup_monitor
shot(L[6], function()
	play("Leo", "typing")
end, function(t, lt, d)
	local u = smooth(lt / d)
	cam.FieldOfView = lerp(50, 46, u)
	cam.CFrame = camPath(V(10, 5.2, 6), V(0, 4.8, -1), V(10, 4.2, -6), V(0, 4.6, -12), u)
	setDof(lerp(12, 9, u), 6, 0.38)
end)

-- Shot 4: 04_ESCALATE (L9-L12) boiler overload + black steam + derailment
shot(L[9], function()
	play("Leo", "shocked_recoil"); play("Sam", "facepalm"); play("Mia", "shocked_recoil")
end, function(t, lt, d)
	local lp = headPos("Leo")
	if t >= RED_BOILER then once("boiler_red", function() burst(lp + V(0, 3, 0), 50, RED, "RedBoilerBurst") end) end
	if t >= DERAIL then once("train_derail", function() burst(V(0, 3, -4), 65, AMBER, "TrainDerailBurst") end) end
	local u = smooth(lt / d)
	local amp = (t < BLACK_STEAM or (t >= DERAIL and t < L[12])) and 0.22 or 0
	cam.FieldOfView = lerp(52, 58, u)
	cam.CFrame = shake(camPath(V(0, 4.8, -1), V(-10, 5.8, 17), V(0, 4.6, -12), V(-10, 5.3, 6), u), amp, t)
	setDof(lerp(11, 20, u), 10, 0.34)
end)

-- Shot 5: 05_CLIMAX_A (L13) dev_floor.medium_leo (soot-covered Leo)
shot(L[13], function()
	play("Leo", "facepalm")
end, function(t, lt, d)
	local u = smooth(lt / d)
	cam.FieldOfView = 48
	cam.CFrame = camPath(V(10, 5.2, 6), V(8, 5.0, 3), V(10, 4.2, -4), V(10, 4.2, -4), u)
	setDof(lerp(10, 7.5, u), 5, 0.42)
end)

-- Shot 6: 05_CLIMAX_B (L14) pantry.wide -> pantry.reaction_cu (12 fingers point at pantry)
shot(L[14], function()
	play("Sam", "pointing"); play("Leo", "pointing"); play("Mia", "pointing"); play("Ravi", "shocked_recoil")
end, function(t, lt, d)
	local u = smooth(lt / d)
	cam.FieldOfView = lerp(52, 46, u)
	cam.CFrame = camPath(V(-12, 6.0, 41), V(6, 5.0, 31), V(6, 4.2, 36), V(6, 4.2, 36), u)
	setDof(lerp(18, 7, u), 6, 0.40)
end)

-- Shot 7: 05_CLIMAX_C (L15) dev_floor.medium_sam -> dev_floor.wide (Mia pulls emergency brake)
shot(L[15], function()
	play("Mia", "pointing"); play("Sam", "idle")
end, function(t, lt, d)
	local u = smooth(lt / d)
	cam.FieldOfView = lerp(48, 54, u)
	cam.CFrame = camPath(V(-10, 5.2, 6), V(-10, 5.8, 17), V(-10, 4.2, 6), V(-10, 5.3, 6), u)
	setDof(lerp(10, 20, u), 10, 0.34)
	if t >= SPLIT_BRAKE then once("split_brake", function() burst(headPos("Mia") + V(0, 2.8, 0), 50, TEAL, "BrakeSplitBurst") end) end
end)

-- Shot 8: 06_ENDCARD (L16) dev_floor.wide centered lockoff
shot(L[16], function()
	for _, n in ipairs(ALL) do play(n, "idle") end
end, function(t, lt, d)
	local u = smooth(lt / d)
	cam.FieldOfView = 56
	cam.CFrame = camPath(V(-10, 5.8, 17), V(0, 8.2, 22), V(-10, 5.3, 6), V(-10, 5.3, 6), u)
	setDof(24, 16, 0.32)
end)

----------------------------------------------------------------- main loop
table.sort(shots, function(a, b) return a.t0 < b.t0 end)
cam.CameraType = Enum.CameraType.Scriptable
cam.FieldOfView = 54
local cur = nil
local t0 = os.clock()
local startT = START_AT - (COUNTDOWN + 0.35)
local doneFlag = false

RunService.RenderStepped:Connect(function()
	local t = startT + (os.clock() - t0) * SPEED
	if t < START_AT then
		black.Visible = true
		cd.Text = (t < START_AT - 0.35) and tostring(math.ceil(START_AT - t - 0.35)) or ""
		return
	end
	black.Visible = false
	if t > END_T then if not doneFlag then doneFlag = true; print("CINE_DONE") end; return end
	local i = 1
	for k, s in ipairs(shots) do if s.t0 <= t then i = k end end
	if i ~= cur then
		cur = i
		shots[i].enter(t)
		print(string.format("CINE_SHOT %d at %.2f", i, t))
	end
	events(t)
	local s = shots[i]
	local d = (shots[i + 1] and shots[i + 1].t0 or END_T) - s.t0
	s.update(t, t - s.t0, d)
end)
