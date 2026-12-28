-- Ep48 "CC'd the Boss" cinematic (LocalScript in StarterPlayer.StarterPlayerScripts)
-- Base map: base-map/office_base_v2.rbxl | Primary zone: pantry | Secondary zone: dev_floor | Preset: dim_focus
-- Overhead device: Floating dim halo above each head that turns into a blinding vertical stage beam when a manager is CC'd.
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
local END_T = 51.77

-- Line starts (VO seconds, 16 locked lines from preview/vo_timing.json)
local L = {0.00, 3.76, 6.88, 10.02, 13.06, 16.00, 19.22, 23.14, 26.30, 29.66, 33.16, 36.40, 39.34, 42.76, 45.96, 48.90}
local SAM_IGNORE = L[6]   -- "Then Sam ignored Ravi's printer tickets twice."
local RAVI_CC = L[7]      -- "Ravi hesitated at his cubicle, staring at CC."
local RAVI_SEND = L[8]    -- "He typed the VP's address and clicked send."
local SPOT_SLAM = L[9]    -- "Boom! A blinding stage spotlight slammed onto Sam."
local FOLLOW_PAN = L[11]  -- "The giant beam followed Sam straight into the pantry."
local DONUT_EXP = L[12]   -- "It exposed the stolen donut hidden in his hand."
local LEO_WHISP = L[14]   -- "Leo whispered, Never ignore the intern again."
local FIX_PRINT = L[15]   -- "Sam fixed that printer in forty seconds flat."
local END_CARD = L[16]    -- "One CC turns whispers into spotlights."

local GOLD = Color3.fromRGB(255, 224, 110)
local SOFT_WHITE = Color3.fromRGB(220, 232, 255)
local RED = Color3.fromRGB(242, 48, 60)
local GREEN = Color3.fromRGB(72, 228, 138)
local DARK = Color3.fromRGB(20, 24, 34)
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
	if not ex then
		ex = Instance.new(className)
		ex.Name = name
		ex.Parent = Lighting
	end
	return ex
end

local v2Bloom = ensureEffect("BloomEffect", "V2Bloom")
local v2CC = ensureEffect("ColorCorrectionEffect", "V2ColorCorrection")
local v2Dof = ensureEffect("DepthOfFieldEffect", "V2DepthOfField")

pcall(function() Lighting.Technology = Enum.Technology.Future end)
Lighting.ClockTime = 19.5
Lighting.Brightness = 1.4
Lighting.ExposureCompensation = -0.1
Lighting.Ambient = Color3.fromRGB(62, 72, 98)
Lighting.OutdoorAmbient = Color3.fromRGB(45, 55, 82)
v2Bloom.Intensity = 0.35; v2Bloom.Size = 24; v2Bloom.Threshold = 1.6
v2CC.TintColor = Color3.fromRGB(224, 236, 255)

local curDofRadius, curDofFar = 12, 0.36
local function updateDof(focusPos, targetRadius, targetFar, lt)
	local blend = smooth(lt / 0.35)
	curDofRadius = lerp(curDofRadius, targetRadius or 10, blend)
	curDofFar = lerp(curDofFar, targetFar or 0.38, blend)
	v2Dof.Enabled = true
	v2Dof.FocusDistance = math.max(2, (cam.CFrame.Position - focusPos).Magnitude)
	v2Dof.InFocusRadius = curDofRadius
	v2Dof.FarIntensity = curDofFar
	v2Dof.NearIntensity = 0
end

----------------------------------------------------------------- world + cast (office_v2_zones.json)
local ZONES = {
	pantry = {
		Sam = {-4, 30, 0}, Leo = {4, 30, 0}, Mia = {-6, 36, 180}, Ravi = {6, 36, 180},
	},
	dev_floor = {
		Sam = {-10, -4, 0}, Leo = {10, -4, 0}, Mia = {-10, 6, 180}, Ravi = {10, 6, 180},
	},
}

local castF = workspace:WaitForChild("Cast")
local office = workspace:FindFirstChild("OfficeBase") or workspace:FindFirstChild("OfficeV2") or workspace:FindFirstChild("Office") or workspace
local officeV2 = workspace:FindFirstChild("OfficeV2")
local castColors = {
	Sam = Color3.fromRGB(34, 64, 128),
	Leo = Color3.fromRGB(214, 158, 46),
	Mia = Color3.fromRGB(28, 156, 152),
	Ravi = Color3.fromRGB(156, 46, 68),
}
local C = {}
for _, n in ipairs(ALL) do
	C[n] = castF:WaitForChild(n)
	C[n]:WaitForChild("Humanoid"); C[n]:WaitForChild("HumanoidRootPart"); C[n]:WaitForChild("Head")
	pcall(function()
		for _, d in ipairs(C[n]:GetDescendants()) do
			if d.Name == "BugCounter" or d.Name == "HaloSpotlightBeacon" then d:Destroy() end
		end
		local torso = C[n]:FindFirstChild("UpperTorso") or C[n]:FindFirstChild("Torso")
		if torso and torso:IsA("BasePart") then torso.Color = castColors[n] end
	end)
end

local rpG = RaycastParams.new(); rpG.FilterType = Enum.RaycastFilterType.Include
local walk = {}
if office:FindFirstChild("Floor") then table.insert(walk, office.Floor) end
if officeV2 then
	for _, zName in ipairs({"Zone_DevFloor", "Zone_ConferenceRoom", "Zone_ServerRoom", "Zone_Pantry"}) do
		local zf = officeV2:FindFirstChild(zName)
		if zf and zf:FindFirstChild("Floor") then table.insert(walk, zf.Floor) end
	end
end
rpG.FilterDescendantsInstances = walk
local function groundAt(x, z) local r = workspace:Raycast(V(x, 80, z), V(0, -200, 0), rpG) return r and r.Position.Y or 0 end

local HIP = {}
for n, m in pairs(C) do local h = m:FindFirstChildOfClass("Humanoid"); HIP[n] = h.HipHeight + m.HumanoidRootPart.Size.Y / 2 end
local function put(n, x, z, yaw, yOffset)
	C[n]:PivotTo(CFrame.new(x, groundAt(x, z) + HIP[n] + (yOffset or 0), z) * CFrame.Angles(0, math.rad(yaw or 0), 0))
end
local function putZone(n, zoneName, yOffset)
	local s = ZONES[zoneName][n]
	put(n, s[1], s[2], s[3], yOffset)
end
local function headPos(n) return C[n].Head.Position end

----------------------------------------------------------------- pose helpers
local ANIM = {
	idle = "rbxassetid://507766388",
	typing = "rbxassetid://507766388",
	sipping_coffee = "rbxassetid://507766388",
	facepalm = "rbxassetid://507766388",
	shocked_recoil = "rbxassetid://507766388",
	pointing = "rbxassetid://507770453",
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
do for n in pairs(C) do for k in pairs(ANIM) do track(n, k) end end end

----------------------------------------------------------------- fx (Workspace.CineFX runtime props)
local oldFx = workspace:FindFirstChild("CineFX")
if oldFx then oldFx:Destroy() end
local fx = Instance.new("Folder"); fx.Name = "CineFX"; fx.Parent = workspace

local function burst(pos, n, color, name)
	local p = Instance.new("Part"); p.Name = name or "SpotlightSlamBurst"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false
	p.Transparency = 1; p.Size = V(1, 1, 1); p.Position = pos; p.Parent = fx
	local e = Instance.new("ParticleEmitter"); e.Rate = 0; e.TimeScale = SPEED; e.LightEmission = 1
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(color or GOLD)
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.45), NumberSequenceKeypoint.new(1, 0)})
	e.Speed = NumberRange.new(6, 16); e.SpreadAngle = Vector2.new(180, 180); e.Lifetime = NumberRange.new(0.45, 0.9); e.Drag = 3
	e.Parent = p; e:Emit(n or 55); Debris:AddItem(p, 4 / SPEED)
end
local fired = {}
local function once(key, fn) if not fired[key] then fired[key] = true; fn() end end

-- 1. HaloSpotlightBeacon
local HALO = {}
for _, n in ipairs(ALL) do
	local head = C[n]:WaitForChild("Head")
	local bb = Instance.new("BillboardGui"); bb.Name = "HaloSpotlightBeacon"; bb.Adornee = head; bb.Size = UDim2.fromOffset(124, 52)
	bb.StudsOffset = V(0, 2.75, 0); bb.AlwaysOnTop = true; bb.Parent = head

	local ring = Instance.new("Frame"); ring.AnchorPoint = Vector2.new(0.5, 0.5); ring.Position = UDim2.fromScale(0.5, 0.5)
	ring.Size = UDim2.fromOffset(78, 24); ring.BackgroundColor3 = DARK; ring.BackgroundTransparency = 0.55; ring.BorderSizePixel = 0; ring.Parent = bb
	Instance.new("UICorner", ring).CornerRadius = UDim.new(1, 0)
	local st = Instance.new("UIStroke"); st.Thickness = 3; st.Color = SOFT_WHITE; st.Transparency = 0.55; st.Parent = ring

	local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.fromScale(0.84, 0.85); lbl.Position = UDim2.fromScale(0.05, 0.08)
	lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.GothamBlack; lbl.TextScaled = true; TextWrapped = true; lbl.TextColor3 = SOFT_WHITE; lbl.Text = "DM"; lbl.Parent = ring

	HALO[n] = {gui = bb, ring = ring, stroke = st, lbl = lbl}
end

-- 2. StageSpotlightCone (vertical translucent beam tracking Sam)
local spotBeam = Instance.new("Part"); spotBeam.Name = "StageSpotlightCone"; spotBeam.Shape = Enum.PartType.Cylinder
spotBeam.Anchored = true; spotBeam.CanCollide = false; spotBeam.CanQuery = false
spotBeam.Size = V(14, 5.5, 5.5); spotBeam.Color = GOLD; spotBeam.Material = Enum.Material.Neon
spotBeam.Transparency = 1; spotBeam.Parent = fx
local spotLight = Instance.new("PointLight"); spotLight.Color = GOLD; spotLight.Brightness = 4; spotLight.Range = 20; spotLight.Enabled = false; spotLight.Parent = spotBeam

-- 3. OfficePrinterProp (near Ravi in dev_floor [12.5, 1.5, 6])
local printerProp = Instance.new("Part"); printerProp.Name = "OfficePrinterProp"; printerProp.Anchored = true; printerProp.CanCollide = false
printerProp.Size = V(2.4, 2.2, 2.0); printerProp.Position = V(12.5, 1.1, 6); printerProp.Color = Color3.fromRGB(220, 224, 232)
printerProp.Material = Enum.Material.SmoothPlastic; printerProp.Parent = fx
local printerSG = Instance.new("SurfaceGui"); printerSG.Face = Enum.NormalId.Front; printerSG.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
printerSG.PixelsPerStud = 40; printerSG.Parent = printerProp
local printerLbl = Instance.new("TextLabel"); printerLbl.Size = UDim2.fromScale(1, 1); printerLbl.BackgroundColor3 = DARK
printerLbl.Font = Enum.Font.GothamBlack; printerLbl.TextScaled = true; TextWrapped = true; printerLbl.TextColor3 = RED; printerLbl.Text = "PC LOAD\nLETTER"; printerLbl.Parent = printerSG

-- 4. StolenDonutProp (pink donut exposed in Sam's hand)
local donutProp = Instance.new("Part"); donutProp.Name = "StolenDonutProp"; donutProp.Shape = Enum.PartType.Cylinder
donutProp.Anchored = true; donutProp.CanCollide = false; donutProp.Size = V(0.45, 1.4, 1.4); donutProp.Color = Color3.fromRGB(255, 130, 185)
donutProp.Material = Enum.Material.SmoothPlastic; donutProp.Position = V(-4, 3.6, 28.4); donutProp.Transparency = 1; donutProp.Parent = fx

-- 5. CCAlertWallProp
local ccWall = Instance.new("Part"); ccWall.Name = "CCAlertWallProp"; ccWall.Anchored = true; ccWall.CanCollide = false
ccWall.Size = V(18, 7, 0.5); ccWall.Position = V(0, 6.2, -14); ccWall.Color = DARK; ccWall.Material = Enum.Material.Neon
ccWall.Transparency = 0.1; ccWall.Parent = fx
local wallSG = Instance.new("SurfaceGui"); wallSG.Face = Enum.NormalId.Front; wallSG.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
wallSG.PixelsPerStud = 42; wallSG.Parent = ccWall
local wallLbl = Instance.new("TextLabel"); wallLbl.Size = UDim2.fromScale(1, 1); wallLbl.BackgroundColor3 = DARK
wallLbl.Font = Enum.Font.GothamBlack; wallLbl.TextScaled = true; TextWrapped = true; wallLbl.TextColor3 = SOFT_WHITE; wallLbl.Text = "THREADS: PRIVATE"; wallLbl.Parent = wallSG

----------------------------------------------------------------- GUI (9:16 stage, upper-middle safe band)
local gui = Instance.new("ScreenGui"); gui.IgnoreGuiInset = true; gui.ResetOnSpawn = false; gui.DisplayOrder = 10
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; gui.Parent = player.PlayerGui

local flash = Instance.new("Frame"); flash.Size = UDim2.fromScale(1, 1); flash.BackgroundColor3 = GOLD; flash.BackgroundTransparency = 1
flash.BorderSizePixel = 0; flash.ZIndex = 1; flash.Parent = gui

local card = Instance.new("Frame"); card.Size = UDim2.fromScale(1, 1); card.BackgroundColor3 = Color3.new(0, 0, 0); card.BackgroundTransparency = 1
card.BorderSizePixel = 0; card.ZIndex = 2; card.Parent = gui

local stage = Instance.new("Frame"); stage.AnchorPoint = Vector2.new(0.5, 0.5); stage.Position = UDim2.fromScale(0.5, 0.5)
stage.Size = UDim2.fromScale(1, 1); stage.BackgroundTransparency = 1; stage.ZIndex = 3; stage.Parent = gui
local ar = Instance.new("UIAspectRatioConstraint"); ar.AspectRatio = 9 / 16; ar.Parent = stage

local endLabel = Instance.new("TextLabel"); endLabel.AnchorPoint = Vector2.new(0.5, 0.5); endLabel.Position = UDim2.fromScale(0.5, 0.30)
endLabel.Size = UDim2.fromScale(0.88, 0.18); endLabel.BackgroundTransparency = 1; endLabel.Font = Enum.Font.GothamBlack
endLabel.TextScaled = true; TextWrapped = true; endLabel.TextColor3 = Color3.new(1, 1, 1); endLabel.Text = "ONE CC TURNS WHISPERS INTO SPOTLIGHTS."; endLabel.Visible = false; endLabel.Parent = stage

local banner = Instance.new("TextLabel"); banner.AnchorPoint = Vector2.new(0.5, 0); banner.Position = UDim2.fromScale(0.5, 0.08); banner.Size = UDim2.fromScale(0.84, 0.07)
banner.BackgroundColor3 = GOLD; banner.Font = Enum.Font.GothamBlack; banner.TextScaled = true; TextWrapped = true; banner.TextColor3 = DARK
banner.Text = "VP CC'D: STAGE BEAM ON SAM"; banner.Visible = false; banner.Parent = stage
Instance.new("UICorner", banner).CornerRadius = UDim.new(0.2, 0)

local black = Instance.new("Frame"); black.Size = UDim2.fromScale(1, 1); black.BackgroundColor3 = Color3.new(0, 0, 0); black.BorderSizePixel = 0; black.ZIndex = 10; black.Visible = false; black.Parent = gui
local cd = Instance.new("TextLabel"); cd.Size = UDim2.fromScale(1, 0.25); cd.Position = UDim2.fromScale(0, 0.375); cd.BackgroundTransparency = 1; cd.Font = Enum.Font.GothamBlack
cd.TextScaled = true; TextWrapped = true; cd.TextColor3 = Color3.new(1, 1, 1); cd.Text = ""; cd.Parent = black

----------------------------------------------------------------- state (pure function of t)
local function events(t)
	if t >= SPOT_SLAM and t < FOLLOW_PAN then
		putZone("Sam", "dev_floor")
	elseif t >= FIX_PRINT and t < END_CARD then
		put("Sam", 10.5, 4.5, 0)
	else
		putZone("Sam", "pantry")
	end
	if t >= DONUT_EXP and t < LEO_WHISP then
		putZone("Leo", "pantry")
	else
		putZone("Leo", "dev_floor")
	end
	putZone("Mia", "pantry")
	putZone("Ravi", "dev_floor")

	local beamOn = t >= SPOT_SLAM and t < FIX_PRINT
	v2Bloom.Intensity = beamOn and 0.65 or 0.35

	for _, n in ipairs(ALL) do
		local h = HALO[n]
		if n == "Sam" and beamOn then
			h.stroke.Color = GOLD
			h.stroke.Transparency = 0
			h.ring.BackgroundTransparency = 0.1
			h.lbl.TextColor3 = GOLD
			h.lbl.Text = "VP CC'D!"
		else
			h.stroke.Color = SOFT_WHITE
			h.stroke.Transparency = 0.55
			h.ring.BackgroundTransparency = 0.55
			h.lbl.TextColor3 = SOFT_WHITE
			h.lbl.Text = "DM"
		end
	end

	spotBeam.Transparency = beamOn and 0.52 or 1
	spotLight.Enabled = beamOn
	if beamOn then
		local sp = headPos("Sam")
		spotBeam.CFrame = CFrame.new(sp.X, 7.0, sp.Z) * CFrame.Angles(0, 0, math.rad(90))
	end

	donutProp.Transparency = (t >= DONUT_EXP and t < LEO_WHISP) and 0 or 1
	donutProp.CFrame = CFrame.new(-3.2, 3.6, 28.4) * CFrame.Angles(0, 0, math.rad(90))

	if t >= FIX_PRINT then
		printerLbl.Text = "PRINTER:\nFIXED (40s)"
		printerLbl.TextColor3 = GREEN
	else
		printerLbl.Text = "TICKET #1 & #2\nIGNORED"
		printerLbl.TextColor3 = RED
	end

	if beamOn then
		wallLbl.Text = "ALERT: VP CC'D ON TICKET\nSPOTLIGHT ON SAM"
		wallLbl.BackgroundColor3 = Color3.fromRGB(58, 38, 12)
		wallLbl.TextColor3 = GOLD
	else
		wallLbl.Text = "THREADS: PRIVATE"
		wallLbl.BackgroundColor3 = DARK
		wallLbl.TextColor3 = SOFT_WHITE
	end

	local slamFlash = (t >= SPOT_SLAM and t < SPOT_SLAM + 0.5)
	flash.BackgroundTransparency = slamFlash and lerp(0.15, 1, smooth((t - SPOT_SLAM) / 0.5)) or 1
	banner.Visible = beamOn
	card.BackgroundTransparency = t >= END_CARD and (1 - 0.88 * easeOut((t - END_CARD) / 0.5)) or 1
	endLabel.Visible = t >= END_CARD
end

----------------------------------------------------------------- 8 SHOTS (matched to cinematic/shots.md)
local shots = {}
local function shot(t0, enter, update) table.insert(shots, {t0 = t0, enter = enter, update = update}) end

shot(L[1], function()
	play("Sam", "sipping_coffee"); play("Mia", "idle"); play("Leo", "idle"); play("Ravi", "idle")
end, function(t, lt, d)
	cam.FieldOfView = 54
	cam.CFrame = camPath(V(-12, 6.0, 41), V(-10, 5.8, 39), V(4, 4.4, 30), V(4, 4.4, 30), smooth(lt / d))
	updateDof(V(0, 4.6, 32), 12, 0.36, lt)
end)

shot(L[4], function()
	play("Sam", "sipping_coffee"); play("Ravi", "facepalm")
end, function(t, lt, d)
	if t < SAM_IGNORE then
		cam.FieldOfView = 48
		cam.CFrame = camPath(V(0, 4.8, 39), V(-2, 4.8, 36), V(-4, 4.5, 30), V(-4, 4.5, 30), smooth(lt / (SAM_IGNORE - L[4])))
		updateDof(V(-4, 4.5, 30), 6.5, 0.38, lt)
	else
		cam.FieldOfView = 48
		cam.CFrame = camPath(V(14, 4.6, 11), V(12, 4.6, 9.5), V(10, 4.2, 6), V(10, 4.2, 6), smooth((t - SAM_IGNORE) / (RAVI_CC - SAM_IGNORE)))
		updateDof(V(10, 4.4, 6), 6.5, 0.38, lt)
	end
end)

shot(L[7], function()
	play("Ravi", "typing")
end, function(t, lt, d)
	cam.FieldOfView = 44
	cam.CFrame = camPath(V(10, 4.9, 11.5), V(10, 4.7, 9.2), V(10, 4.4, 6), V(10, 4.4, 6), smooth(lt / d))
	updateDof(V(10, 4.4, 6), 4.5, 0.42, lt)
	if t >= RAVI_SEND then once("vp_cc_send", function() burst(headPos("Ravi") + V(0, 2, 0), 35, GOLD) end) end
end)

shot(L[9], function()
	play("Sam", "shocked_recoil")
end, function(t, lt, d)
	local amp = 0.25 * (1 - smooth(lt / 0.6))
	cam.FieldOfView = 50
	cam.CFrame = shake(camPath(V(-10, 5.2, 6), V(-10, 5.6, 9), V(-10, 4.8, -4), V(-10, 4.8, -4), smooth(lt / d)), amp, t)
	updateDof(V(-10, 4.8, -4), 6, 0.36, lt)
	if t >= SPOT_SLAM then once("spotlight_slam", function() burst(headPos("Sam") + V(0, 2.5, 0), 65, GOLD) end) end
end)

shot(L[11], function()
	play("Sam", "shocked_recoil")
end, function(t, lt, d)
	cam.FieldOfView = 48
	cam.CFrame = camPath(V(-10, 4.8, 36), V(-6, 4.8, 34), V(-2, 4.5, 30), V(-4, 4.5, 30), smooth(lt / d))
	updateDof(V(-4, 4.6, 30), 6, 0.38, lt)
end)

shot(L[12], function()
	play("Sam", "shocked_recoil"); play("Leo", "pointing")
end, function(t, lt, d)
	cam.FieldOfView = 42
	cam.CFrame = camPath(V(6, 5.0, 31), V(2, 4.9, 31.5), V(-4, 4.4, 30), V(-4, 4.4, 30), smooth(lt / d))
	updateDof(V(-4, 4.2, 30), 4.5, 0.44, lt)
end)

shot(L[14], function()
	play("Sam", "typing"); play("Leo", "idle"); play("Ravi", "pointing")
end, function(t, lt, d)
	cam.FieldOfView = 48
	cam.CFrame = camPath(V(14, 5.0, 12), V(12, 4.8, 10), V(11, 4.2, 6), V(11, 4.2, 6), smooth(lt / d))
	updateDof(V(11, 4.2, 6), 7, 0.36, lt)
end)

shot(L[16], function()
	for _, n in ipairs(ALL) do play(n, "idle") end
end, function(t, lt, d)
	cam.FieldOfView = 54
	cam.CFrame = camPath(V(-12, 6.0, 41), V(-12, 6.5, 40), V(0, 4.6, 30), V(0, 4.6, 30), smooth(lt / d))
	updateDof(V(0, 4.6, 30), 16, 0.38, lt)
end)

----------------------------------------------------------------- main loop
table.sort(shots, function(a, b) return a.t0 < b.t0 end)
cam.CameraType = Enum.CameraType.Scriptable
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
