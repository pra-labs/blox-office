-- Ep46 "The Fake Green Dot" cinematic (LocalScript in StarterPlayer.StarterPlayerScripts)
-- Base map: base-map/office_base_v2.rbxl | Primary zone: dev_floor | Secondary zone: pantry | Preset: dim_focus
-- Overhead device: Floating Slack status orb above each head (green active, yellow away, glitching rainbow when faked).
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
local END_T = 49.935

-- Line starts (VO seconds, 16 locked lines from preview/vo_timing.json)
local L = {0.00, 3.24, 6.42, 9.18, 12.22, 15.24, 17.78, 21.16, 24.46, 27.92, 30.76, 34.72, 38.94, 41.60, 44.72, 47.72}
local RAVI_PANTRY = L[5]  -- "Ravi turns yellow sneaking into the pantry."
local TAPE_MOUSE = L[7]   -- "He taped his mouse onto a vibrating coffee cup."
local SAM_NAP = L[8]      -- "Now Sam napped under his cubicle while glowing green."
local MUG_RATTLE = L[10]  -- "Suddenly, the mug rattled off the counter."
local RAINBOW = L[11]     -- "Sam's mouse spun wild, turning his orb glitchy rainbow."
local SPACES_700 = L[12]  -- "The monitor wall flashed: Sam typed seven hundred spaces."
local MIA_PEEK = L[13]    -- "Mia peeked under his desk and caught him snoring."
local LEO_SNAP = L[14]    -- "Leo snapped photos while Ravi unplugged the mug."
local END_CARD = L[16]    -- "Fake green orbs always betray you."

local GREEN = Color3.fromRGB(64, 224, 128)
local YELLOW = Color3.fromRGB(255, 200, 54)
local RED = Color3.fromRGB(242, 48, 60)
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

local curDofRadius, curDofFar = 14, 0.38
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
	dev_floor = {
		Sam = {-10, -4, 0}, Leo = {10, -4, 0}, Mia = {-10, 6, 180}, Ravi = {10, 6, 180},
	},
	pantry = {
		Sam = {-4, 30, 0}, Leo = {4, 30, 0}, Mia = {-6, 36, 180}, Ravi = {6, 36, 180},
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
			if d.Name == "BugCounter" or d.Name == "StatusOrbBeacon" then d:Destroy() end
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
	local p = Instance.new("Part"); p.Name = name or "RainbowGlitchBurst"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false
	p.Transparency = 1; p.Size = V(1, 1, 1); p.Position = pos; p.Parent = fx
	local e = Instance.new("ParticleEmitter"); e.Rate = 0; e.TimeScale = SPEED; e.LightEmission = 0.9
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(color or GREEN)
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 0)})
	e.Speed = NumberRange.new(5, 14); e.SpreadAngle = Vector2.new(180, 180); e.Lifetime = NumberRange.new(0.4, 0.9); e.Drag = 3
	e.Parent = p; e:Emit(n or 50); Debris:AddItem(p, 4 / SPEED)
end
local fired = {}
local function once(key, fn) if not fired[key] then fired[key] = true; fn() end end

-- 1. StatusOrbBeacon (overhead glowing orb)
local ORB = {}
for _, n in ipairs(ALL) do
	local head = C[n]:WaitForChild("Head")
	local bb = Instance.new("BillboardGui"); bb.Name = "StatusOrbBeacon"; bb.Adornee = head; bb.Size = UDim2.fromOffset(110, 90)
	bb.StudsOffset = V(0, 2.75, 0); bb.AlwaysOnTop = true; bb.Parent = head

	local dot = Instance.new("Frame"); dot.AnchorPoint = Vector2.new(0.5, 0.5); dot.Position = UDim2.fromScale(0.5, 0.42)
	dot.Size = UDim2.fromOffset(48, 48); dot.BackgroundColor3 = GREEN; dot.BorderSizePixel = 0; dot.Parent = bb
	Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
	local st = Instance.new("UIStroke"); st.Thickness = 4; st.Color = Color3.new(1, 1, 1); st.Parent = dot

	local lbl = Instance.new("TextLabel"); lbl.AnchorPoint = Vector2.new(0.5, 0); lbl.Position = UDim2.fromScale(0.5, 0.72)
	lbl.Size = UDim2.fromScale(1, 0.28); lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.GothamBlack
	lbl.TextScaled = true; TextWrapped = true; lbl.TextColor3 = GREEN; lbl.Text = "ACTIVE"; lbl.Parent = bb

	ORB[n] = {gui = bb, dot = dot, stroke = st, lbl = lbl}
end

-- 2. VibratingCoffeeMugProp (Sam's desk [-10, 3.4, -5.5])
local mugProp = Instance.new("Part"); mugProp.Name = "VibratingCoffeeMugProp"; mugProp.Shape = Enum.PartType.Cylinder
mugProp.Anchored = true; mugProp.CanCollide = false; mugProp.Size = V(1.1, 0.9, 0.9); mugProp.Color = Color3.fromRGB(235, 240, 248)
mugProp.Material = Enum.Material.SmoothPlastic; mugProp.Position = V(-10, 3.5, -5.5); mugProp.Transparency = 1; mugProp.Parent = fx

-- 3. SevenHundredSpacesWall (monitor wall fallback)
local spacesWall = Instance.new("Part"); spacesWall.Name = "SevenHundredSpacesWall"; spacesWall.Anchored = true; spacesWall.CanCollide = false
spacesWall.Size = V(18, 7, 0.5); spacesWall.Position = V(0, 6.2, -14); spacesWall.Color = DARK; spacesWall.Material = Enum.Material.Neon
spacesWall.Transparency = 0.1; spacesWall.Parent = fx
local wallSG = Instance.new("SurfaceGui"); wallSG.Face = Enum.NormalId.Front; wallSG.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
wallSG.PixelsPerStud = 42; wallSG.Parent = spacesWall
local wallLbl = Instance.new("TextLabel"); wallLbl.Size = UDim2.fromScale(1, 1); wallLbl.BackgroundColor3 = DARK
wallLbl.Font = Enum.Font.GothamBlack; wallLbl.TextScaled = true; TextWrapped = true; wallLbl.TextColor3 = GREEN; wallLbl.Text = "TEAM PRESENCE: ONLINE"; wallLbl.Parent = wallSG

-- 4. PhoneCameraFlash (Leo snapping photos)
local camFlash = Instance.new("Part"); camFlash.Name = "PhoneCameraFlash"; camFlash.Anchored = true; camFlash.CanCollide = false
camFlash.Size = V(1.2, 1.2, 0.2); camFlash.Color = Color3.new(1, 1, 1); camFlash.Material = Enum.Material.Neon
camFlash.Position = V(-7, 4.6, -2); camFlash.Transparency = 1; camFlash.Parent = fx

----------------------------------------------------------------- GUI (9:16 stage, upper-middle safe band)
local gui = Instance.new("ScreenGui"); gui.IgnoreGuiInset = true; gui.ResetOnSpawn = false; gui.DisplayOrder = 10
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; gui.Parent = player.PlayerGui

local flash = Instance.new("Frame"); flash.Size = UDim2.fromScale(1, 1); flash.BackgroundColor3 = Color3.new(1, 1, 1); flash.BackgroundTransparency = 1
flash.BorderSizePixel = 0; flash.ZIndex = 1; flash.Parent = gui

local card = Instance.new("Frame"); card.Size = UDim2.fromScale(1, 1); card.BackgroundColor3 = Color3.new(0, 0, 0); card.BackgroundTransparency = 1
card.BorderSizePixel = 0; card.ZIndex = 2; card.Parent = gui

local stage = Instance.new("Frame"); stage.AnchorPoint = Vector2.new(0.5, 0.5); stage.Position = UDim2.fromScale(0.5, 0.5)
stage.Size = UDim2.fromScale(1, 1); stage.BackgroundTransparency = 1; stage.ZIndex = 3; stage.Parent = gui
local ar = Instance.new("UIAspectRatioConstraint"); ar.AspectRatio = 9 / 16; ar.Parent = stage

local endLabel = Instance.new("TextLabel"); endLabel.AnchorPoint = Vector2.new(0.5, 0.5); endLabel.Position = UDim2.fromScale(0.5, 0.30)
endLabel.Size = UDim2.fromScale(0.88, 0.18); endLabel.BackgroundTransparency = 1; endLabel.Font = Enum.Font.GothamBlack
endLabel.TextScaled = true; TextWrapped = true; endLabel.TextColor3 = Color3.new(1, 1, 1); endLabel.Text = "FAKE GREEN ORBS ALWAYS BETRAY YOU."; endLabel.Visible = false; endLabel.Parent = stage

local banner = Instance.new("TextLabel"); banner.AnchorPoint = Vector2.new(0.5, 0); banner.Position = UDim2.fromScale(0.5, 0.08); banner.Size = UDim2.fromScale(0.84, 0.07)
banner.BackgroundColor3 = RED; banner.Font = Enum.Font.GothamBlack; banner.TextScaled = true; TextWrapped = true; banner.TextColor3 = Color3.new(1, 1, 1)
banner.Text = "SAM TYPED 700 SPACES"; banner.Visible = false; banner.Parent = stage
Instance.new("UICorner", banner).CornerRadius = UDim.new(0.2, 0)

local black = Instance.new("Frame"); black.Size = UDim2.fromScale(1, 1); black.BackgroundColor3 = Color3.new(0, 0, 0); black.BorderSizePixel = 0; black.ZIndex = 10; black.Visible = false; black.Parent = gui
local cd = Instance.new("TextLabel"); cd.Size = UDim2.fromScale(1, 0.25); cd.Position = UDim2.fromScale(0, 0.375); cd.BackgroundTransparency = 1; cd.Font = Enum.Font.GothamBlack
cd.TextScaled = true; TextWrapped = true; cd.TextColor3 = Color3.new(1, 1, 1); cd.Text = ""; cd.Parent = black

----------------------------------------------------------------- state (pure function of t)
local function events(t)
	local samNap = (t >= SAM_NAP and t < MIA_PEEK) and -1.9 or 0
	putZone("Sam", "dev_floor", samNap)
	if t >= LEO_SNAP then
		put("Leo", -6, -1.5, 135)
	else
		putZone("Leo", "dev_floor")
	end
	if t >= MIA_PEEK then
		put("Mia", -13, -1.5, -135)
	else
		putZone("Mia", "dev_floor")
	end
	if t >= RAVI_PANTRY and t < TAPE_MOUSE then
		putZone("Ravi", "pantry")
	elseif t >= LEO_SNAP then
		put("Ravi", -11.5, -5.5, 0)
	else
		putZone("Ravi", "dev_floor")
	end

	-- Orb colors
	for _, n in ipairs(ALL) do
		local o = ORB[n]
		if n == "Sam" then
			if t >= RAINBOW and t < LEO_SNAP then
				local hue = (t * 2.5) % 1
				local rCol = Color3.fromHSV(hue, 0.95, 1)
				o.dot.BackgroundColor3 = rCol
				o.lbl.TextColor3 = rCol
				o.lbl.Text = "GLITCH!"
			elseif t >= LEO_SNAP then
				o.dot.BackgroundColor3 = YELLOW
				o.lbl.TextColor3 = YELLOW
				o.lbl.Text = "BUSTED"
			else
				local pulse = 44 + ((t >= SAM_NAP) and (6 * math.sin(t * 10)) or 0)
				o.dot.Size = UDim2.fromOffset(pulse, pulse)
				o.dot.BackgroundColor3 = GREEN
				o.lbl.TextColor3 = GREEN
				o.lbl.Text = "ACTIVE"
			end
		elseif n == "Ravi" and t >= RAVI_PANTRY and t < TAPE_MOUSE then
			o.dot.BackgroundColor3 = YELLOW
			o.lbl.TextColor3 = YELLOW
			o.lbl.Text = "AWAY"
		else
			o.dot.BackgroundColor3 = GREEN
			o.lbl.TextColor3 = GREEN
			o.lbl.Text = "ACTIVE"
		end
	end

	-- Vibrating mug prop
	if t >= TAPE_MOUSE and t < END_CARD then
		mugProp.Transparency = 0
		if t >= MUG_RATTLE and t < LEO_SNAP then
			mugProp.CFrame = CFrame.new(-10 + nz(t * 32) * 0.4, 1.2 + math.abs(math.sin(t * 18)) * 0.6, -5.5) * CFrame.Angles(t * 8, 0, math.rad(90))
		elseif t >= LEO_SNAP then
			mugProp.CFrame = CFrame.new(-10, 0.5, -5.5) * CFrame.Angles(0, 0, 0)
		else
			mugProp.CFrame = CFrame.new(-10 + math.sin(t * 45) * 0.08, 3.5, -5.5) * CFrame.Angles(0, 0, math.rad(90))
		end
	else
		mugProp.Transparency = 1
	end

	if t >= SPACES_700 then
		wallLbl.Text = "ALERT: SAM TYPED\n700 CONSECUTIVE SPACES"
		wallLbl.BackgroundColor3 = Color3.fromRGB(54, 12, 18)
		wallLbl.TextColor3 = RED
	else
		wallLbl.Text = "TEAM PRESENCE: ONLINE"
		wallLbl.BackgroundColor3 = DARK
		wallLbl.TextColor3 = GREEN
	end

	local snapPulse = (t >= LEO_SNAP and t < L[15]) and (math.sin(t * 14) > 0.85)
	camFlash.Transparency = snapPulse and 0 or 1
	flash.BackgroundTransparency = snapPulse and 0.65 or 1
	banner.Visible = (t >= SPACES_700 and t < END_CARD)
	card.BackgroundTransparency = t >= END_CARD and (1 - 0.88 * easeOut((t - END_CARD) / 0.5)) or 1
	endLabel.Visible = t >= END_CARD
end

----------------------------------------------------------------- 8 SHOTS (matched to cinematic/shots.md)
local shots = {}
local function shot(t0, enter, update) table.insert(shots, {t0 = t0, enter = enter, update = update}) end

shot(L[1], function()
	play("Sam", "typing"); play("Leo", "typing"); play("Mia", "typing"); play("Ravi", "idle")
end, function(t, lt, d)
	cam.FieldOfView = 54
	cam.CFrame = camPath(V(-10, 5.8, 17), V(-10, 5.4, 14), V(-10, 5.3, 6), V(-10, 5.3, 6), smooth(lt / d))
	updateDof(V(0, 4.5, -2), 14, 0.38, lt)
end)

shot(L[4], function()
	play("Mia", "typing"); play("Ravi", "idle")
end, function(t, lt, d)
	if t < RAVI_PANTRY then
		cam.FieldOfView = 48
		cam.CFrame = camPath(V(-10, 5.2, 12), V(-10, 5.0, 9.5), V(-10, 4.6, 6), V(-10, 4.6, 6), smooth(lt / (RAVI_PANTRY - L[4])))
		updateDof(V(-10, 4.8, 6), 6, 0.36, lt)
	else
		cam.FieldOfView = 48
		cam.CFrame = camPath(V(-12, 6.0, 41), V(-8, 5.2, 38), V(4, 4.4, 30), V(6, 4.5, 36), smooth((t - RAVI_PANTRY) / (L[6] - RAVI_PANTRY)))
		updateDof(V(6, 4.6, 36), 7, 0.36, lt)
	end
end)

shot(L[6], function()
	play("Sam", "pointing")
end, function(t, lt, d)
	cam.FieldOfView = 44
	cam.CFrame = camPath(V(-10, 5.2, 6), V(-10, 4.2, 1.5), V(-10, 3.6, -5.2), V(-10, 3.6, -5.2), smooth(lt / d))
	updateDof(V(-10, 3.5, -5.2), 4.5, 0.42, lt)
end)

shot(L[8], function()
	play("Sam", "facepalm")
end, function(t, lt, d)
	cam.FieldOfView = 46
	cam.CFrame = camPath(V(-13.5, 2.4, 1.5), V(-11.5, 2.6, 0.5), V(-10, 2.4, -4), V(-10, 2.4, -4), smooth(lt / d))
	updateDof(V(-10, 2.4, -4), 5, 0.40, lt)
end)

shot(L[10], function()
	play("Sam", "shocked_recoil")
end, function(t, lt, d)
	local amp = (t >= RAINBOW) and 0.16 or 0.05
	cam.FieldOfView = 42
	cam.CFrame = shake(camPath(V(-7.5, 4.4, -2.5), V(-8.5, 3.8, -3.5), V(-10, 3.4, -5.5), V(-10, 3.4, -5.5), smooth(lt / d)), amp, t)
	updateDof(V(-10, 3.4, -5.5), 4, 0.44, lt)
	if t >= RAINBOW then once("rainbow_glitch", function() burst(headPos("Sam") + V(0, 3, 0), 55, Color3.fromRGB(180, 90, 255)) end) end
end)

shot(L[12], function()
	play("Mia", "shocked_recoil")
end, function(t, lt, d)
	cam.FieldOfView = 54
	cam.CFrame = camPath(V(0, 4.8, -1), V(0, 5.6, 5), V(0, 6.2, -14), V(0, 6.2, -14), smooth(lt / d))
	updateDof(V(0, 6.2, -14), 10, 0.34, lt)
end)

shot(L[13], function()
	play("Mia", "pointing"); play("Leo", "pointing"); play("Sam", "shocked_recoil")
end, function(t, lt, d)
	cam.FieldOfView = 48
	cam.CFrame = camPath(V(-14, 3.4, 2), V(-10, 4.6, 4), V(-10, 3.2, -4), V(-10, 3.2, -4), smooth(lt / d))
	updateDof(V(-10, 3.2, -4), 6.5, 0.38, lt)
end)

shot(L[16], function()
	for _, n in ipairs(ALL) do play(n, "idle") end
end, function(t, lt, d)
	cam.FieldOfView = 54
	cam.CFrame = camPath(V(0, 6.8, 17), V(0, 6.8, 15.5), V(0, 4.4, -4), V(0, 4.4, -4), smooth(lt / d))
	updateDof(V(0, 4.4, -4), 16, 0.40, lt)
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
