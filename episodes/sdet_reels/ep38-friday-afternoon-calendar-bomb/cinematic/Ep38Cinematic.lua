-- Ep38 "The 4:30 PM Invite" cinematic (LocalScript in StarterPlayer.StarterPlayerScripts)
-- Base map: base-map/office_base_v2.rbxl | Zones: dev_floor (primary), pantry (secondary) | Preset: normal
-- Overhead device: Glowing weekend-freedom fuel gauge (WeekendGaugeBeacon) — 99% sky-blue, plunges to 0% blinking orange on 4:30 PM invite.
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
local END_T = 49.189

-- Line starts (VO seconds, 16 locked lines from preview/vo_timing.json)
local L = {0.00, 3.28, 6.66, 9.70, 12.44, 14.78, 18.58, 21.94, 25.68, 28.68, 31.66, 34.52, 37.40, 40.78, 44.30, 47.46}
local CHIME_429 = L[6]  -- "At four twenty-nine, one calendar chime echoed loud."
local INVITE_430 = L[7] -- "Leo sent an invite: Four-Thirty Weekend Handoff."
local PLUNGE_0 = L[8]   -- "Every sky-blue gauge plunged straight down to zero."
local ORANGE_CON = L[9] -- "Orange warning cones blinked above Mia's dark glasses."
local BACKPACK = L[10]  -- "Ravi's backpack slid onto the pantry floor."
local LEO_STROL = L[12] -- "Leo strolled over smiling, Got a quick sec?"
local LEO_FROZE = L[14] -- "Leo spotted our blinking zero gauges and froze."
local CANCEL_RUN = L[15]-- "He hit Cancel Meeting and bolted outside."
local END_CARD = L[16]  -- "Respect the Friday finish line."

local SKY = Color3.fromRGB(72, 198, 255)
local ORANGE = Color3.fromRGB(255, 138, 36)
local GREEN = Color3.fromRGB(78, 235, 145)
local RED = Color3.fromRGB(242, 52, 62)
local DARK = Color3.fromRGB(22, 26, 36)
local ALL = {"Sam", "Leo", "Mia", "Ravi"}

pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false) end)
local char = player.Character or player.CharacterAdded:Wait()
char:WaitForChild("HumanoidRootPart").Anchored = true
char:PivotTo(CFrame.new(0, -400, 400))

----------------------------------------------------------------- v2 lighting + V2DepthOfField (normal)
local function ensureEffect(cls, name)
	local ex = Lighting:FindFirstChild(name)
	if not ex then
		ex = Instance.new(cls)
		ex.Name = name
		ex.Parent = Lighting
	end
	return ex
end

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
v2Dof.NearIntensity = 0.0

local function setDof(focusDist, inFocusRadius, farIntensity)
	v2Dof.FocusDistance = focusDist
	v2Dof.InFocusRadius = inFocusRadius
	v2Dof.FarIntensity = farIntensity or 0.22
end

----------------------------------------------------------------- helpers
local function clamp01(x) return math.clamp(x, 0, 1) end
local function smooth(x) x = clamp01(x) return x * x * (3 - 2 * x) end
local function easeOut(x) x = clamp01(x) return 1 - (1 - x) ^ 3 end
local function lerp(a, b, u) return a + (b - a) * u end
local function V(x, y, z) return Vector3.new(x, y, z) end
local function look(from, at) return CFrame.lookAt(from, at) end
local function camPath(p0, p1, a0, a1, u) return look(p0:Lerp(p1, u), a0:Lerp(a1, u)) end

----------------------------------------------------------------- world + cast (office_v2_zones.json)
local castF = workspace:WaitForChild("Cast")
local officeBase = workspace:FindFirstChild("OfficeBase")
local officeV2 = workspace:FindFirstChild("OfficeV2")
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
if officeBase and officeBase:FindFirstChild("Floor") then table.insert(walk, officeBase.Floor) end
if officeV2 then
	for _, d in ipairs(officeV2:GetDescendants()) do
		if d:IsA("BasePart") and d.Name == "Floor" then table.insert(walk, d) end
	end
end
rpG.FilterDescendantsInstances = walk
local function groundAt(x, z)
	if #walk == 0 then return 0 end
	local r = workspace:Raycast(V(x, 80, z), V(0, -200, 0), rpG)
	return r and r.Position.Y or 0
end

local HIP = {}
for n, m in pairs(C) do
	local h = m:FindFirstChildOfClass("Humanoid")
	HIP[n] = h.HipHeight + m.HumanoidRootPart.Size.Y / 2
end
local function put(n, x, z, yaw)
	C[n]:PivotTo(CFrame.new(x, groundAt(x, z) + HIP[n], z) * CFrame.Angles(0, math.rad(yaw or 0), 0))
end
local function headPos(n) return C[n].Head.Position end

----------------------------------------------------------------- pose_helpers
local ANIM = {
	idle = "rbxassetid://507766388",
	walk = "rbxassetid://913402848",
	point = "rbxassetid://507770453",
	typing = "rbxassetid://507766388",
	sipping_coffee = "rbxassetid://507766388",
	facepalm = "rbxassetid://507766388",
	shocked_recoil = "rbxassetid://507766388",
	pointing = "rbxassetid://507770453",
}
local cache, tracks = {}, {}
local function track(n, key)
	cache[n] = cache[n] or {}
	local id = ANIM[key] or ANIM.idle
	if not cache[n][id] then
		local a = Instance.new("Animation"); a.AnimationId = id
		local h = C[n]:FindFirstChildOfClass("Humanoid")
		local animator = h:FindFirstChildOfClass("Animator")
		if not animator then animator = Instance.new("Animator"); animator.Parent = h end
		local tr = animator:LoadAnimation(a); tr.Looped = true; cache[n][id] = tr
	end
	return cache[n][id]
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
	for n in pairs(C) do track(n, "idle"); track(n, "walk"); track(n, "pointing") end
end

----------------------------------------------------------------- runtime CineFX props
local fx = Instance.new("Folder"); fx.Name = "CineFX"; fx.Parent = workspace
local function burst(pos, n, color, name)
	local p = Instance.new("Part"); p.Name = name; p.Anchored = true; p.CanCollide = false; p.CanQuery = false
	p.Transparency = 1; p.Size = V(1, 1, 1); p.Position = pos; p.Parent = fx
	local e = Instance.new("ParticleEmitter"); e.Rate = 0; e.TimeScale = SPEED; e.LightEmission = 0.85
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(color or ORANGE)
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 0)})
	e.Speed = NumberRange.new(6, 14); e.SpreadAngle = Vector2.new(180, 180); e.Lifetime = NumberRange.new(0.45, 0.95); e.Drag = 4
	e.Parent = p; e:Emit(n or 55); Debris:AddItem(p, 4 / SPEED)
end
local fired = {}
local function once(key, fn) if not fired[key] then fired[key] = true; fn() end end

-- WeekendGaugeBeacon BillboardGui
local GAUGE = {}
local function makeGauge(n)
	local head = C[n]:WaitForChild("Head")
	local bb = Instance.new("BillboardGui"); bb.Name = "WeekendGaugeBeacon"; bb.Adornee = head
	bb.Size = UDim2.fromOffset(136, 86); bb.StudsOffset = V(0, 3.0, 0); bb.AlwaysOnTop = true; bb.Parent = head

	local frame = Instance.new("Frame"); frame.AnchorPoint = Vector2.new(0.5, 0.5); frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.Size = UDim2.fromOffset(114, 60); frame.BackgroundColor3 = DARK; frame.BorderSizePixel = 0; frame.Parent = bb
	Instance.new("UICorner", frame).CornerRadius = UDim.new(0.2, 0)
	local st = Instance.new("UIStroke"); st.Thickness = 4; st.Color = SKY; st.Parent = frame

	local barBg = Instance.new("Frame"); barBg.Position = UDim2.fromScale(0.08, 0.55); barBg.Size = UDim2.fromScale(0.84, 0.28)
	barBg.BackgroundColor3 = Color3.fromRGB(40, 44, 58); barBg.BorderSizePixel = 0; barBg.Parent = frame
	local barFill = Instance.new("Frame"); barFill.Size = UDim2.fromScale(0.99, 1); barFill.BackgroundColor3 = SKY
	barFill.BorderSizePixel = 0; barFill.Parent = barBg

	local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.fromScale(0.92, 0.44); lbl.Position = UDim2.fromScale(0.04, 0.06)
	lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.GothamBlack; lbl.TextScaled = true; TextWrapped = true; lbl.TextColor3 = SKY; lbl.Text = "WKND 99%"; lbl.Parent = frame

	GAUGE[n] = {gui = bb, frame = frame, stroke = st, fill = barFill, lbl = lbl}
end
for _, n in ipairs(ALL) do makeGauge(n) end

-- ClockWallProp on dev_floor monitor wall [0, 7.2, -14]
local clockProp = Instance.new("Part"); clockProp.Name = "ClockWallProp"; clockProp.Anchored = true; clockProp.CanCollide = false
clockProp.Size = V(7.5, 3.6, 0.35); clockProp.Position = V(0, 6.2, -14); clockProp.Color = DARK
clockProp.Material = Enum.Material.SmoothPlastic; clockProp.Transparency = 0.08; clockProp.Parent = fx
local clockSG = Instance.new("SurfaceGui"); clockSG.Face = Enum.NormalId.Front; clockSG.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
clockSG.PixelsPerStud = 50; clockSG.Enabled = true; clockSG.Parent = clockProp
local clockLbl = Instance.new("TextLabel"); clockLbl.Size = UDim2.fromScale(1, 1); clockLbl.BackgroundColor3 = DARK
clockLbl.Font = Enum.Font.GothamBlack; clockLbl.TextScaled = true; TextWrapped = true; clockLbl.TextColor3 = SKY; clockLbl.Text = "FRI 4:28 PM"; clockLbl.Parent = clockSG

-- OrangeWarningCones blinking above Mia
local coneProp = Instance.new("Part"); coneProp.Name = "OrangeWarningCones"; coneProp.Anchored = true; coneProp.CanCollide = false
coneProp.Size = V(1.6, 1.8, 1.6); coneProp.Color = ORANGE; coneProp.Material = Enum.Material.Neon
coneProp.Transparency = 1; coneProp.Parent = fx

-- RaviBackpackProp sliding onto pantry floor [6, 0.7, 36]
local packProp = Instance.new("Part"); packProp.Name = "RaviBackpackProp"; packProp.Anchored = true; packProp.CanCollide = false
packProp.Size = V(1.6, 1.8, 1.0); packProp.Color = Color3.fromRGB(58, 78, 128); packProp.Material = Enum.Material.Fabric
packProp.Position = V(7.2, 2.2, 36); packProp.Parent = fx

----------------------------------------------------------------- GUI (9:16 stage + upper-middle end-card safe band)
local gui = Instance.new("ScreenGui"); gui.IgnoreGuiInset = true; gui.ResetOnSpawn = false; gui.DisplayOrder = 10
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; gui.Parent = player.PlayerGui

local card = Instance.new("Frame"); card.Size = UDim2.fromScale(1, 1); card.BackgroundColor3 = Color3.new(0, 0, 0); card.BackgroundTransparency = 1
card.BorderSizePixel = 0; card.ZIndex = 2; card.Parent = gui

local stage = Instance.new("Frame"); stage.AnchorPoint = Vector2.new(0.5, 0.5); stage.Position = UDim2.fromScale(0.5, 0.5)
stage.Size = UDim2.fromScale(1, 1); stage.BackgroundTransparency = 1; stage.ZIndex = 3; stage.Parent = gui
local ar = Instance.new("UIAspectRatioConstraint"); ar.AspectRatio = 9 / 16; ar.Parent = stage

local endLabel = Instance.new("TextLabel")
endLabel.AnchorPoint = Vector2.new(0.5, 0.5); endLabel.Position = UDim2.fromScale(0.5, 0.24); endLabel.Size = UDim2.fromScale(0.88, 0.16)
endLabel.BackgroundTransparency = 1; endLabel.Font = Enum.Font.GothamBlack; endLabel.TextScaled = true; TextWrapped = true
endLabel.TextColor3 = Color3.new(1, 1, 1); endLabel.Text = "RESPECT THE FRIDAY FINISH LINE."; endLabel.Visible = false; endLabel.Parent = stage

local banner = Instance.new("TextLabel"); banner.AnchorPoint = Vector2.new(0.5, 0); banner.Position = UDim2.fromScale(0.5, 0.08); banner.Size = UDim2.fromScale(0.84, 0.07)
banner.BackgroundColor3 = ORANGE; banner.Font = Enum.Font.GothamBlack; banner.TextScaled = true; TextWrapped = true; banner.TextColor3 = DARK
banner.Text = "INVITE: 4:30 PM WEEKEND HANDOFF"; banner.Visible = false; banner.Parent = stage
Instance.new("UICorner", banner).CornerRadius = UDim.new(0.2, 0)

local black = Instance.new("Frame"); black.Size = UDim2.fromScale(1, 1); black.BackgroundColor3 = Color3.new(0, 0, 0); black.BorderSizePixel = 0; black.ZIndex = 10; black.Visible = false; black.Parent = gui
local cd = Instance.new("TextLabel"); cd.Size = UDim2.fromScale(1, 0.25); cd.Position = UDim2.fromScale(0, 0.375); cd.BackgroundTransparency = 1; cd.Font = Enum.Font.GothamBlack
cd.TextScaled = true; TextWrapped = true; cd.TextColor3 = Color3.new(1, 1, 1); cd.Text = ""; cd.Parent = black

----------------------------------------------------------------- state (pure function of t)
local function updateGauges(t)
	local blink = (math.sin(t * 16) > 0)
	local zeroed = t >= PLUNGE_0 and t < CANCEL_RUN
	local restored = t >= CANCEL_RUN
	for _, n in ipairs(ALL) do
		local g = GAUGE[n]
		if n == "Leo" then
			g.stroke.Color = restored and GREEN or ORANGE
			g.fill.BackgroundColor3 = g.stroke.Color
			g.fill.Size = UDim2.fromScale(restored and 1 or 0.5, 1)
			g.lbl.TextColor3 = g.stroke.Color
			g.lbl.Text = restored and "CANCELED!" or "4:30 INVITE"
		else
			if restored then
				g.stroke.Color = GREEN; g.fill.BackgroundColor3 = GREEN; g.fill.Size = UDim2.fromScale(1.0, 1)
				g.lbl.TextColor3 = GREEN; g.lbl.Text = "WKND 100%"
			elseif zeroed then
				local c = blink and ORANGE or RED
				g.stroke.Color = c; g.fill.BackgroundColor3 = c; g.fill.Size = UDim2.fromScale(0.03, 1)
				g.lbl.TextColor3 = c; g.lbl.Text = "WKND 0%!"
			else
				g.stroke.Color = SKY; g.fill.BackgroundColor3 = SKY; g.fill.Size = UDim2.fromScale(0.99, 1)
				g.lbl.TextColor3 = SKY; g.lbl.Text = "WKND 99%"
			end
		end
	end
end

local function events(t)
	updateGauges(t)

	-- Exact office_v2_zones.json dev_floor (Sam/Mia/Leo) + pantry (Ravi)
	put("Sam", -10, -4, 0)
	put("Mia", -10, 6, 180)
	put("Ravi", 6, 36, 180)

	local leoX, leoZ, leoYaw = 10, -4, 0
	if t >= CANCEL_RUN then
		local u = smooth((t - CANCEL_RUN) / 2.2)
		leoX = lerp(0, 26, u)
		leoZ = lerp(4, 14, u)
		leoYaw = -90
	elseif t >= LEO_STROL then
		local u = smooth((t - LEO_STROL) / 1.8)
		leoX = lerp(10, 0, u)
		leoZ = lerp(-4, 4, u)
		leoYaw = 180
	end
	put("Leo", leoX, leoZ, leoYaw)

	-- ClockWallProp text
	if t >= CANCEL_RUN then
		clockLbl.Text = "FRI 4:31 PM\nMEETING CANCELED"; clockLbl.TextColor3 = GREEN
	elseif t >= INVITE_430 then
		clockLbl.Text = "FRI 4:30 PM\nHANDOFF SENT!"; clockLbl.TextColor3 = RED
	elseif t >= CHIME_429 then
		clockLbl.Text = "FRI 4:29 PM\nCHIME!"; clockLbl.TextColor3 = ORANGE
	else
		clockLbl.Text = "FRI 4:28 PM\nALMOST FREE"; clockLbl.TextColor3 = SKY
	end

	-- Orange warning cones above Mia
	local conesOn = t >= ORANGE_CON and t < CANCEL_RUN
	coneProp.Transparency = conesOn and ((math.sin(t * 16) > 0) and 0.08 or 0.5) or 1
	if conesOn then
		coneProp.Position = headPos("Mia") + V(0, 4.4, 0)
	end

	-- Ravi backpack sliding to pantry floor at L10
	local dropU = smooth((t - BACKPACK) / 0.8)
	packProp.Position = (t >= BACKPACK) and V(7.2, lerp(2.2, 0.9, dropU), 36) or V(7.2, 2.2, 36)

	banner.Visible = (t >= INVITE_430 and t < CANCEL_RUN)
	card.BackgroundTransparency = t >= END_CARD and (1 - 0.88 * easeOut((t - END_CARD) / 0.5)) or 1
	endLabel.Visible = t >= END_CARD
end

----------------------------------------------------------------- 7 SHOTS (exact office_v2_zones.json coordinates + V2DepthOfField)
local shots = {}
local function shot(t0, enter, update) table.insert(shots, {t0 = t0, enter = enter, update = update}) end

-- Shot 1: 01_HOOK (dev_floor.wide -> pantry.table_chat -> dev_floor.closeup_monitor)
shot(L[1], function()
	play("Sam", "idle"); play("Ravi", "idle"); play("Mia", "typing"); play("Leo", "idle")
end, function(t, lt, d)
	cam.FieldOfView = 52
	if t < L[4] then
		cam.CFrame = camPath(V(-10, 5.8, 17), V(-4, 6.2, 12), V(-10, 5.3, 6), V(-10, 4.2, -4), smooth(lt / 9.0))
		setDof(18, 10, 0.24)
	elseif t < L[5] then
		cam.CFrame = camPath(V(-10, 4.8, 36), V(-4, 4.8, 36), V(6, 4.2, 34), V(6, 4.4, 36), smooth((t - L[4]) / 2.6))
		setDof(14, 10, 0.24)
	else
		cam.CFrame = camPath(V(0, 4.8, -1), V(0, 5.2, -3), V(0, 6.2, -14), V(0, 6.2, -14), smooth((t - L[5]) / 2.2))
		setDof(13, 10, 0.24)
	end
end)

-- Shot 2: 02_RULE (ClockWallProp 4:29 -> dev_floor.medium_leo sending 4:30 invite)
shot(L[6], function()
	play("Leo", "pointing")
end, function(t, lt, d)
	local u = smooth(lt / d)
	cam.FieldOfView = 48
	cam.CFrame = camPath(V(0, 4.8, -1), V(10, 5.2, 6), V(0, 6.2, -14), headPos("Leo") + V(0, 0.6, 0), u)
	setDof(lerp(12, 10, u), 6, 0.34)
	if t >= INVITE_430 then once("chime_burst", function() burst(headPos("Leo") + V(0, 3.0, 0), 55, ORANGE, "CalendarChimeBurst") end) end
end)

-- Shot 3: 03_INCITING (dev_floor.medium_sam -> Mia's OrangeWarningCones & 0% gauge)
shot(L[8], function()
	play("Mia", "shocked_recoil")
end, function(t, lt, d)
	local u = smooth(lt / d)
	local mp = headPos("Mia")
	cam.FieldOfView = 46
	cam.CFrame = camPath(V(-10, 5.2, 6), V(-10, 5.0, 12), mp + V(0, 1.0, 0), mp + V(0, 1.6, 0), u)
	setDof(7, 5, 0.40)
end)

-- Shot 4: 04_ESCALATE_A (pantry.reaction_cu backpack drop -> Sam staring blankly)
shot(L[10], function()
	play("Ravi", "facepalm"); play("Sam", "idle")
end, function(t, lt, d)
	cam.FieldOfView = 48
	if t < L[11] then
		cam.CFrame = camPath(V(6, 5.0, 31), V(4, 4.2, 32), V(7.2, 1.5, 36), V(6, 4.2, 36), smooth(lt / 2.8))
		setDof(6, 5, 0.36)
	else
		cam.CFrame = camPath(V(-10, 5.2, 6), V(-10, 5.0, 3), V(-10, 4.4, -4), V(-10, 4.4, -4), smooth((t - L[11]) / 2.6))
		setDof(10, 6, 0.36)
	end
end)

-- Shot 5: 04_ESCALATE_B (Leo strolling in -> three pairs of glaring eyes)
shot(L[12], function()
	play("Leo", "walk"); play("Sam", "idle"); play("Mia", "idle"); play("Ravi", "idle")
end, function(t, lt, d)
	local u = smooth(lt / d)
	cam.FieldOfView = 50
	cam.CFrame = camPath(V(10, 5.2, 6), V(-10, 5.8, 17), headPos("Leo") + V(0, 0.5, 0), V(0, 4.4, 2), u)
	setDof(12, 7, 0.32)
end)

-- Shot 6: 05_CLIMAX (Leo freezes -> hits Cancel Meeting & bolts)
shot(L[14], function()
	play("Leo", "shocked_recoil")
end, function(t, lt, d)
	cam.FieldOfView = 48
	if t < CANCEL_RUN then
		local lp = headPos("Leo")
		cam.CFrame = camPath(V(6, 5.2, 10), V(4, 5.2, 9), lp + V(0, 0.6, 0), lp + V(0, 0.8, 0), smooth(lt / 3.2))
		setDof(10, 6, 0.36)
	else
		play("Leo", "walk")
		cam.CFrame = camPath(V(4, 5.2, 9), V(14, 5.4, 14), headPos("Leo"), V(26, 4.2, 10), smooth((t - CANCEL_RUN) / 2.8))
		setDof(14, 6, 0.36)
		once("cancel_burst", function() burst(V(0, 6.5, 4), 60, GREEN, "CancelMeetingBurst") end)
	end
end)

-- Shot 7: 06_ENDCARD (dev_floor.wide centered lockoff, upper-middle safe band)
shot(L[16], function()
	for _, n in ipairs(ALL) do play(n, "idle") end
end, function(t, lt, d)
	local u = smooth(lt / d)
	cam.FieldOfView = 54
	cam.CFrame = camPath(V(-10, 5.8, 17), V(0, 8.2, 22), V(-10, 5.3, 6), V(-10, 5.3, 6), u)
	setDof(24, 16, 0.22)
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
	local d = math.max(0.05, (shots[i + 1] and shots[i + 1].t0 or END_T) - s.t0)
	s.update(t, t - s.t0, d)
end)
