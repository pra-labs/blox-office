-- Ep32 "The Memory Leak Balloon" cinematic (v2: office_base_v2.rbxl, LocalScript in StarterPlayer.StarterPlayerScripts)
-- Zones: conference_room (primary), dev_floor (secondary) | Lighting Preset: normal
-- Overhead device: Floating RAM balloon above each head (teacup-sized when clean; room-filling purple sphere during leaks).
-- Pure function of t = voiceover seconds. Workspace attributes: CineStartAt, Countdown, CineSpeed.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local Lighting = game:GetService("Lighting")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer
local cam = workspace.CurrentCamera
local SPEED = workspace:GetAttribute("CineSpeed") or 1
local START_AT = workspace:GetAttribute("CineStartAt") or 0
local COUNTDOWN = workspace:GetAttribute("Countdown") or 3
local END_T = 51.471

-- Line starts (VO seconds, 16 locked lines from preview/vo_timing.json)
local L = {0.00, 3.76, 6.54, 9.90, 12.68, 15.72, 19.28, 22.88, 26.06, 29.14, 32.26, 35.08, 38.70, 42.92, 45.88, 49.42}
local ADD_CHART = L[4]    -- "Sam adds a live chart inside settings."
local STRESS_20 = L[8]    -- "Then I run an automated twenty-click stress test."
local SWELL_DARK = L[9]   -- "Each click swells Sam's balloon bigger and darker."
local HALL_SPHERE = L[10] -- "Soon the giant purple sphere blocks the hallway."
local SQUISH_LEO = L[11]  -- "Leo gets squished against the glass meeting wall."
local TABS_FREEZE = L[12] -- "Across the monitor wall, customer tabs freeze dead."
local POP_BANG = L[13]    -- "BANG! The overstuffed balloon pops over Ravi's keyboard."
local CONFETTI_OPEN = L[14] -- "Sam blinks through confetti and opens his code."
local TEARDOWN = L[15]    -- "I add one teardown hook verifying zero leaks."
local END_CARD = L[16]    -- "Always clean up open listeners."

local TEAL = Color3.fromRGB(40, 210, 205)
local SKY = Color3.fromRGB(95, 205, 255)
local PURPLE = Color3.fromRGB(132, 46, 212)
local DEEP_PURPLE = Color3.fromRGB(78, 18, 128)
local RED = Color3.fromRGB(242, 46, 64)
local GREEN = Color3.fromRGB(80, 235, 145)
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

----------------------------------------------------------------- v2 lighting & V2DepthOfField (normal)
local function ensureEffect(className, name)
	local ex = Lighting:FindFirstChild(name)
	if not ex then ex = Instance.new(className); ex.Name = name; ex.Parent = Lighting end
	return ex
end

pcall(function() Lighting.Technology = Enum.Technology.Future end)
Lighting.ClockTime = 14.5
Lighting.Brightness = 2.4
Lighting.ExposureCompensation = 0.1
Lighting.Ambient = Color3.fromRGB(90, 96, 110)
Lighting.OutdoorAmbient = Color3.fromRGB(110, 120, 140)
local v2Bloom = ensureEffect("BloomEffect", "V2Bloom")
v2Bloom.Intensity = 0.25
local v2CC = ensureEffect("ColorCorrectionEffect", "V2ColorCorrection")
v2CC.TintColor = Color3.fromRGB(255, 252, 246)
local v2Dof = ensureEffect("DepthOfFieldEffect", "V2DepthOfField")
v2Dof.Enabled = true
local function setDof(focusDist, radius, farInt, nearInt)
	v2Dof.FocusDistance = focusDist
	v2Dof.InFocusRadius = radius
	v2Dof.FarIntensity = farInt
	v2Dof.NearIntensity = nearInt or 0
end
setDof(22, 12, 0.22, 0)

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
	local p = Instance.new("Part"); p.Name = name or "LeakBurst"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false
	p.Transparency = 1; p.Size = V(1, 1, 1); p.Position = pos; p.Parent = fx
	local e = Instance.new("ParticleEmitter"); e.Rate = 0; e.TimeScale = SPEED; e.LightEmission = 0.85
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(color or PURPLE)
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 0)})
	e.Speed = NumberRange.new(6, 14); e.SpreadAngle = Vector2.new(180, 180); e.Lifetime = NumberRange.new(0.5, 1.1); e.Drag = 4
	e.Parent = p; e:Emit(n or 50); Debris:AddItem(p, 4 / SPEED)
end
local fired = {}
local function once(key, fn) if not fired[key] then fired[key] = true; fn() end end

-- Simple Luau confetti primitives (per studio_notes.json PROP_CHECK)
local CONFETTI_COLS = {
	Color3.fromRGB(255, 92, 132),
	Color3.fromRGB(85, 225, 255),
	Color3.fromRGB(255, 215, 75),
	Color3.fromRGB(165, 95, 255),
	Color3.fromRGB(95, 245, 155),
}
local function spawnConfettiPrimitives(origin)
	for i = 1, 28 do
		local c = Instance.new("Part"); c.Name = "ConfettiPiece"; c.Anchored = true; c.CanCollide = false; c.CanQuery = false
		c.Size = V(0.32, 0.06, 0.22)
		c.Color = CONFETTI_COLS[((i - 1) % #CONFETTI_COLS) + 1]
		c.Material = Enum.Material.SmoothPlastic
		local ox = ((i * 37) % 10 - 5) * 0.85
		local oy = ((i * 19) % 7) * 0.55 + 1.4
		local oz = ((i * 23) % 10 - 5) * 0.75
		c.CFrame = CFrame.new(origin + V(ox, oy, oz)) * CFrame.Angles(i * 0.4, i * 0.7, i * 0.3)
		c.Parent = fx
		Debris:AddItem(c, 7 / SPEED)
	end
end

----------------------------------------------------------------- overhead RAM Balloons (BillboardGui + 3D PurpleLeakSphere)
local BALLOON = {}
local function makeBalloon(n, col)
	local head = C[n]:WaitForChild("Head")
	local bb = Instance.new("BillboardGui"); bb.Name = "RamBalloon"; bb.Adornee = head; bb.Size = UDim2.fromOffset(124, 108)
	bb.StudsOffset = V(0, 2.9, 0); bb.AlwaysOnTop = true; bb.Parent = head

	local orb = Instance.new("Frame"); orb.AnchorPoint = Vector2.new(0.5, 0.5); orb.Position = UDim2.fromScale(0.5, 0.42)
	orb.Size = UDim2.fromOffset(44, 48); orb.BackgroundColor3 = DARK; orb.BorderSizePixel = 0; orb.Parent = bb
	Instance.new("UICorner", orb).CornerRadius = UDim.new(0.5, 0)
	local st = Instance.new("UIStroke"); st.Thickness = 4; st.Color = col; st.Parent = orb

	local tail = Instance.new("Frame"); tail.AnchorPoint = Vector2.new(0.5, 0); tail.Position = UDim2.fromScale(0.5, 0.68)
	tail.Size = UDim2.fromOffset(3, 24); tail.BackgroundColor3 = col; tail.BorderSizePixel = 0; tail.Parent = bb

	local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.fromScale(0.84, 0.6); lbl.Position = UDim2.fromScale(0.08, 0.22)
	lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.GothamBlack; lbl.TextScaled = true; TextWrapped = true; lbl.TextColor3 = col; lbl.Text = "12 MB"; lbl.Parent = orb

	BALLOON[n] = {gui = bb, orb = orb, stroke = st, tail = tail, lbl = lbl, col = col}
end
makeBalloon("Sam", SKY)
makeBalloon("Leo", SKY)
makeBalloon("Mia", TEAL)
makeBalloon("Ravi", SKY)

local leakSphere = Instance.new("Part"); leakSphere.Name = "PurpleLeakSphere"; leakSphere.Shape = Enum.PartType.Ball
leakSphere.Anchored = true; leakSphere.CanCollide = false; leakSphere.CanQuery = false
leakSphere.Size = V(2.5, 2.5, 2.5); leakSphere.Material = Enum.Material.SmoothPlastic; leakSphere.Color = PURPLE
leakSphere.Transparency = 1; leakSphere.Parent = fx

----------------------------------------------------------------- office props & monitor wall (enclosed v2 shell)
local chartMonitor = Instance.new("Part"); chartMonitor.Name = "SettingsChartMonitorProp"; chartMonitor.Anchored = true; chartMonitor.CanCollide = false; chartMonitor.CanQuery = false
chartMonitor.Size = V(4.2, 2.6, 0.25); chartMonitor.Position = V(-10, 4.4, -6.5); chartMonitor.Color = DARK; chartMonitor.Material = Enum.Material.SmoothPlastic
chartMonitor.Transparency = 1; chartMonitor.Parent = fx
local chartSG = Instance.new("SurfaceGui"); chartSG.Face = Enum.NormalId.Front; chartSG.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; chartSG.PixelsPerStud = 55; chartSG.Enabled = false; chartSG.Parent = chartMonitor
local chartLbl = Instance.new("TextLabel"); chartLbl.Size = UDim2.fromScale(1, 1); chartLbl.BackgroundColor3 = DARK; chartLbl.Font = Enum.Font.GothamBlack
chartLbl.TextScaled = true; TextWrapped = true; chartLbl.TextColor3 = SKY; chartLbl.Text = "SETTINGS CHART\n1 STREAM OPEN"; chartLbl.Parent = chartSG

local STATUS, STATUS_COL, WALL_GUIS = {}, {}, {}
for i = 1, 4 do
	local s = workspace:FindFirstChild("StatusScreen" .. i, true)
	if s and s:IsA("BasePart") then
		table.insert(STATUS, s); STATUS_COL[s] = s.Color
		local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Front; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 50; sg.Enabled = false; sg.Parent = s
		local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundColor3 = Color3.fromRGB(36, 12, 52); t.Font = Enum.Font.GothamBlack
		t.TextScaled = true; TextWrapped = true; t.TextColor3 = Color3.fromRGB(220, 150, 255); t.Text = "OOM FREEZE\n20 LISTENERS"; t.Parent = sg
		table.insert(WALL_GUIS, sg)
	end
end

local wallFallback = Instance.new("Part"); wallFallback.Name = "FrozenTabsWallProp"; wallFallback.Anchored = true; wallFallback.CanCollide = false; wallFallback.CanQuery = false
wallFallback.Size = V(10, 5, 0.4); wallFallback.Position = V(0, 6.2, -14); wallFallback.Color = PURPLE; wallFallback.Material = Enum.Material.Neon
wallFallback.Transparency = 1; wallFallback.Parent = fx
local wallSG = Instance.new("SurfaceGui"); wallSG.Face = Enum.NormalId.Front; wallSG.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; wallSG.PixelsPerStud = 45; wallSG.Enabled = false; wallSG.Parent = wallFallback
local wallLbl = Instance.new("TextLabel"); wallLbl.Size = UDim2.fromScale(1, 1); wallLbl.BackgroundColor3 = Color3.fromRGB(36, 12, 52); wallLbl.Font = Enum.Font.GothamBlack
wallLbl.TextScaled = true; TextWrapped = true; wallLbl.TextColor3 = Color3.fromRGB(220, 150, 255); wallLbl.Text = "CUSTOMER TABS FROZEN  |  HEAP OVERFLOW"; wallLbl.Parent = wallSG

----------------------------------------------------------------- GUI (9:16 stage, upper-middle end-card safe band)
local gui = Instance.new("ScreenGui"); gui.IgnoreGuiInset = true; gui.ResetOnSpawn = false; gui.DisplayOrder = 10
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; gui.Parent = player.PlayerGui

local flash = Instance.new("Frame"); flash.Size = UDim2.fromScale(1, 1); flash.BackgroundColor3 = PURPLE; flash.BackgroundTransparency = 1
flash.BorderSizePixel = 0; flash.ZIndex = 1; flash.Parent = gui

local card = Instance.new("Frame"); card.Size = UDim2.fromScale(1, 1); card.BackgroundColor3 = Color3.new(0, 0, 0); card.BackgroundTransparency = 1
card.BorderSizePixel = 0; card.ZIndex = 2; card.Parent = gui

local stage = Instance.new("Frame"); stage.AnchorPoint = Vector2.new(0.5, 0.5); stage.Position = UDim2.fromScale(0.5, 0.5)
stage.Size = UDim2.fromScale(1, 1); stage.BackgroundTransparency = 1; stage.ZIndex = 3; stage.Parent = gui
local ar = Instance.new("UIAspectRatioConstraint"); ar.AspectRatio = 9 / 16; ar.Parent = stage

local endLabel = Instance.new("TextLabel"); endLabel.Size = UDim2.fromScale(0.84, 0.2); endLabel.Position = UDim2.fromScale(0.08, 0.22); endLabel.BackgroundTransparency = 1
endLabel.Font = Enum.Font.GothamBlack; endLabel.TextScaled = true; TextWrapped = true; endLabel.TextColor3 = Color3.new(1, 1, 1); endLabel.Text = "ALWAYS CLEAN UP OPEN LISTENERS."; endLabel.Visible = false; endLabel.Parent = stage

local banner = Instance.new("TextLabel"); banner.AnchorPoint = Vector2.new(0.5, 0); banner.Position = UDim2.fromScale(0.5, 0.08); banner.Size = UDim2.fromScale(0.84, 0.07)
banner.BackgroundColor3 = PURPLE; banner.Font = Enum.Font.GothamBlack; banner.TextScaled = true; TextWrapped = true; banner.TextColor3 = Color3.new(1, 1, 1); banner.Text = "20x LEAK — HEAP FULL"; banner.Visible = false; banner.Parent = stage
Instance.new("UICorner", banner).CornerRadius = UDim.new(0.2, 0)

local badge = Instance.new("TextLabel"); badge.AnchorPoint = Vector2.new(0.5, 0.5); badge.Position = UDim2.fromScale(0.5, 0.22); badge.Size = UDim2.fromScale(0.76, 0.075)
badge.BackgroundColor3 = Color3.fromRGB(20, 44, 40); badge.Font = Enum.Font.GothamBlack; badge.TextScaled = true; TextWrapped = true; badge.TextColor3 = GREEN
badge.Text = "TEARDOWN HOOK: 0 LEAKS"; badge.Visible = false; badge.Parent = stage
Instance.new("UICorner", badge).CornerRadius = UDim.new(0.2, 0)

local black = Instance.new("Frame"); black.Size = UDim2.fromScale(1, 1); black.BackgroundColor3 = Color3.new(0, 0, 0); black.BorderSizePixel = 0; black.ZIndex = 10; black.Visible = false; black.Parent = gui
local cd = Instance.new("TextLabel"); cd.Size = UDim2.fromScale(1, 0.25); cd.Position = UDim2.fromScale(0, 0.375); cd.BackgroundTransparency = 1; cd.Font = Enum.Font.GothamBlack
cd.TextScaled = true; TextWrapped = true; cd.TextColor3 = Color3.new(1, 1, 1); cd.Text = ""; cd.Parent = black

----------------------------------------------------------------- state (pure functions of t)
local function balloonState(t)
	local swelling = t >= STRESS_20 and t < POP_BANG
	local popped = t >= POP_BANG and t < TEARDOWN
	local clean = t >= TEARDOWN
	local swellU = swelling and smooth((t - STRESS_20) / (POP_BANG - STRESS_20)) or 0

	for _, n in ipairs(ALL) do
		local b = BALLOON[n]
		if n == "Sam" then
			if swelling then
				local col = Color3.fromRGB(math.floor(lerp(132, 78, swellU)), math.floor(lerp(46, 18, swellU)), math.floor(lerp(212, 128, swellU)))
				b.stroke.Color = col; b.tail.BackgroundColor3 = col
				b.orb.Size = UDim2.fromOffset(lerp(44, 108, swellU), lerp(48, 114, swellU))
				b.lbl.Text = string.format("%d GB!", math.floor(lerp(1, 16, swellU)))
				b.lbl.TextColor3 = Color3.new(1, 1, 1)
			elseif popped then
				b.stroke.Color = RED; b.tail.BackgroundColor3 = RED
				b.orb.Size = UDim2.fromOffset(38, 40)
				b.lbl.Text = "POP!"; b.lbl.TextColor3 = RED
			elseif clean then
				b.stroke.Color = GREEN; b.tail.BackgroundColor3 = GREEN
				b.orb.Size = UDim2.fromOffset(44, 48)
				b.lbl.Text = "0 LEAK"; b.lbl.TextColor3 = GREEN
			else
				b.stroke.Color = SKY; b.tail.BackgroundColor3 = SKY
				b.orb.Size = UDim2.fromOffset(44, 48)
				b.lbl.Text = "12 MB"; b.lbl.TextColor3 = SKY
			end
		else
			b.stroke.Color = clean and GREEN or b.col
			b.tail.BackgroundColor3 = clean and GREEN or b.col
			b.lbl.Text = clean and "0 LEAK" or "12 MB"
			b.lbl.TextColor3 = clean and GREEN or b.col
		end
		b.gui.StudsOffset = V(0, 2.9 + math.sin(t * 2.8) * 0.12, 0)
	end

	-- 3D PurpleLeakSphere swelling across dev_floor toward conference_room GlassPartition_East (x = -26)
	local showSphere = t >= SWELL_DARK and t < POP_BANG
	leakSphere.Transparency = showSphere and 0.14 or 1
	if showSphere then
		local r = lerp(2.5, 16.5, smooth((t - SWELL_DARK) / (POP_BANG - SWELL_DARK)))
		leakSphere.Size = V(r, r * 0.85, r)
		local cx = lerp(-10, -18, smooth((t - HALL_SPHERE) / 3.0))
		leakSphere.Position = V(cx, groundAt(cx, -2) + r * 0.42, -2)
		leakSphere.Color = (t >= HALL_SPHERE) and DEEP_PURPLE or PURPLE
	end
end

local function events(t)
	-- Exact office_v2_zones.json cast_slots (conference_room primary + dev_floor secondary)
	local squishU = smooth((t - HALL_SPHERE) / 2.2)
	local leoX = (t < HALL_SPHERE) and -48 or lerp(-48, -28, squishU)
	local leoZ = (t < HALL_SPHERE) and -8 or lerp(-8, -2, squishU)

	put("Sam", -10, -4, 0)
	put("Mia", -10, 6, 180)
	put("Ravi", 10, 6, 180)
	put("Leo", leoX, leoZ, (t >= HALL_SPHERE) and 90 or 180)

	balloonState(t)

	local showMon = t >= ADD_CHART and t < END_CARD
	chartMonitor.Transparency = showMon and 0.05 or 1
	chartSG.Enabled = showMon
	if t >= TEARDOWN then
		chartLbl.Text = "TEARDOWN HOOK\n0 LISTENERS"; chartLbl.TextColor3 = GREEN
	elseif t >= STRESS_20 then
		chartLbl.Text = "20x STRESS TEST\nLEAK GROWING!"; chartLbl.TextColor3 = PURPLE
	else
		chartLbl.Text = "SETTINGS CHART\n1 STREAM OPEN"; chartLbl.TextColor3 = SKY
	end

	local freezeOn = t >= TABS_FREEZE and t < TEARDOWN
	for _, s in ipairs(STATUS) do s.Color = freezeOn and PURPLE or STATUS_COL[s] end
	for _, sg in ipairs(WALL_GUIS) do sg.Enabled = freezeOn end
	wallFallback.Transparency = (#STATUS == 0 and freezeOn) and 0.15 or 1
	wallSG.Enabled = (#STATUS == 0 and freezeOn)

	flash.BackgroundTransparency = (t >= POP_BANG and t < CONFETTI_OPEN) and (0.68 + 0.2 * math.sin((t - POP_BANG) * 14) ^ 2) or 1
	banner.Visible = t >= HALL_SPHERE and t < TEARDOWN
	badge.Visible = t >= TEARDOWN and t < END_CARD

	card.BackgroundTransparency = t >= END_CARD and (1 - 0.88 * easeOut((t - END_CARD) / 0.5)) or 1
	endLabel.Visible = t >= END_CARD
end

----------------------------------------------------------------- SHOTS (7 tight 9:16 v2 shots)
local shots = {}
local function shot(t0, enter, update) table.insert(shots, {t0 = t0, enter = enter, update = update}) end

-- Shot 1: 01_HOOK (L1-L3) dev_floor.wide -> dev_floor.medium_sam (RAM balloons + Mia 50x popup test)
shot(L[1], function()
	play("Mia", "typing"); play("Sam", "typing"); play("Ravi", "typing"); play("Leo", "idle")
end, function(t, lt, d)
	local u = smooth(lt / d)
	cam.FieldOfView = lerp(54, 48, u)
	cam.CFrame = camPath(V(-10, 5.8, 17), V(-10, 5.2, 6), V(-10, 5.3, 6), V(-10, 4.2, 6), u)
	setDof(lerp(22, 10, u), lerp(12, 7, u), 0.22)
end)

-- Shot 2: 02_RULE (L4-L7) dev_floor.medium_sam push-in (Sam live chart, forgets stream, tiny balloon on blue fabric)
shot(L[4], function()
	play("Sam", "typing")
end, function(t, lt, d)
	if t >= L[6] then play("Sam", "idle") end
	local u = smooth(lt / d)
	cam.FieldOfView = lerp(48, 46, u)
	cam.CFrame = camPath(V(-10, 5.2, 6), V(-12, 4.9, 2), V(-10, 4.2, -4), V(-10, 4.2, -4), u)
	setDof(lerp(10, 7, u), 6, 0.30)
end)

-- Shot 3: 03_INCITING (L8-L9) dev_floor.closeup_monitor -> dev_floor.medium_sam (20-click stress test swells balloon)
shot(L[8], function()
	play("Mia", "pointing"); play("Sam", "shocked_recoil")
end, function(t, lt, d)
	if t >= SWELL_DARK then once("balloon_swell", function() burst(headPos("Sam") + V(0, 3, 0), 40, PURPLE, "BalloonSwellBurst") end) end
	local u = smooth(lt / d)
	cam.FieldOfView = lerp(48, 52, u)
	cam.CFrame = camPath(V(0, 4.8, -1), V(-10, 5.2, 6), V(-10, 4.8, -4), V(-10, 4.8, -4), u)
	setDof(11, 7, 0.32)
end)

-- Shot 4: 04_ESCALATE_A (L10-L11) conference_room.wide -> conference_room.over_shoulder (Leo squished against GlassPartition_East)
shot(L[10], function()
	play("Leo", "facepalm")
end, function(t, lt, d)
	local u = smooth(lt / d)
	cam.FieldOfView = lerp(54, 48, u)
	cam.CFrame = camPath(V(-32, 6.2, 10), V(-33, 5.0, -4), V(-26, 4.2, -2), V(-26, 4.2, -2), u)
	setDof(lerp(15, 8, u), 6, 0.34)
end)

-- Shot 5: 04_ESCALATE_B (L12-L13) dev_floor.closeup_monitor -> Ravi's desk BANG pop + confetti
shot(L[12], function()
	play("Ravi", "shocked_recoil")
end, function(t, lt, d)
	local rp = headPos("Ravi")
	if t >= POP_BANG then
		once("balloon_pop", function()
			burst(rp + V(0, 2.8, 0), 70, PURPLE, "ConfettiPopBurst")
			spawnConfettiPrimitives(rp + V(0, 1.5, 0))
		end)
	end
	local u = smooth(lt / d)
	local amp = (t >= POP_BANG) and (0.28 * (1 - smooth((t - POP_BANG) / 0.7))) or 0
	cam.FieldOfView = 50
	cam.CFrame = shake(camPath(V(0, 4.8, -1), V(10, 5.2, 6), V(0, 4.6, -12), V(10, 4.2, 6), u), amp, t)
	setDof(lerp(11, 8, u), 7, 0.34)
end)

-- Shot 6: 05_CLIMAX (L14-L15) dev_floor.medium_sam -> dev_floor.wide (Sam opens code, Mia adds teardown hook)
shot(L[14], function()
	play("Sam", "typing"); play("Mia", "pointing")
end, function(t, lt, d)
	if t >= TEARDOWN then once("teardown_clean", function() burst(headPos("Mia") + V(0, 2.6, 0), 45, GREEN, "TeardownCleanBurst") end) end
	local u = smooth(lt / d)
	cam.FieldOfView = lerp(48, 54, u)
	cam.CFrame = camPath(V(-10, 5.2, 6), V(-10, 5.8, 17), V(-10, 4.2, -4), V(-10, 5.3, 6), u)
	setDof(lerp(10, 20, u), 10, 0.28)
end)

-- Shot 7: 06_ENDCARD (L16) conference_room.wide centered lockoff
shot(L[16], function()
	for _, n in ipairs(ALL) do play(n, "idle") end
end, function(t, lt, d)
	local u = smooth(lt / d)
	cam.FieldOfView = 54
	cam.CFrame = camPath(V(-32, 6.2, 10), V(-31, 7.4, 14), V(-44, 4.2, -2), V(-44, 4.2, -2), u)
	setDof(20, 14, 0.24)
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
