-- Ep45 "Reply-All Apocalypse" cinematic (LocalScript in StarterPlayer.StarterPlayerScripts)
-- Base map: base-map/office_base_v2.rbxl | Primary zone: dev_floor | Secondary zone: pantry | Preset: alert_red
-- Overhead device: Floating inbox envelope stack above each head that grows taller with every Reply-All message.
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
local END_T = 51.621

-- Line starts (VO seconds, 16 locked lines from preview/vo_timing.json)
local L = {0.00, 4.08, 7.40, 9.82, 12.58, 15.40, 18.84, 21.96, 25.24, 28.38, 32.62, 36.20, 39.46, 42.56, 45.68, 49.16}
local HR_CAKE = L[6]      -- "Then HR emailed everyone about leftover cake."
local RAVI_SEND = L[7]    -- "I'm Ravi, and I accidentally clicked Reply All."
local LEO_YELL = L[9]     -- "Seconds later, Leo hit Reply All yelling, Stop replying!"
local SAM_EXPLAIN = L[10] -- "Sam hit Reply All explaining how Reply All works."
local BURY_CUBES = L[11]  -- "Envelopes multiplied, burying all four cubicles."
local WALL_FLOOD = L[12]  -- "Red notification badges flooded the monitor wall."
local MIA_DIVE = L[13]    -- "Mia dove under her desk as paper hit the ceiling."
local RAVI_PLATE = L[14]  -- "Only my head poked out, holding one plate."
local END_CARD = L[16]    -- "Never reply all to stop reply all."

local AMBER = Color3.fromRGB(255, 192, 56)
local TEAL = Color3.fromRGB(28, 156, 152)
local RED = Color3.fromRGB(242, 42, 54)
local BLUE = Color3.fromRGB(64, 156, 255)
local WHITE = Color3.fromRGB(246, 248, 252)
local DARK = Color3.fromRGB(22, 24, 32)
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

----------------------------------------------------------------- v2 lighting & V2DepthOfField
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

local function applyLightingPreset(alertMix)
	local u = clamp01(alertMix or 1)
	pcall(function() Lighting.Technology = Enum.Technology.Future end)
	Lighting.ClockTime = lerp(14.5, 21.0, u)
	Lighting.Brightness = lerp(2.4, 1.6, u)
	Lighting.ExposureCompensation = lerp(0.1, -0.05, u)
	Lighting.Ambient = Color3.fromRGB(90, 96, 110):Lerp(Color3.fromRGB(120, 42, 42), u)
	Lighting.OutdoorAmbient = Color3.fromRGB(110, 120, 140):Lerp(Color3.fromRGB(60, 20, 25), u)
	v2Bloom.Intensity = lerp(0.25, 0.55, u)
	v2Bloom.Size = 24
	v2Bloom.Threshold = 1.6
	v2CC.TintColor = Color3.fromRGB(255, 252, 246):Lerp(Color3.fromRGB(255, 196, 196), u)
end
applyLightingPreset(0.35)

local curDofRadius, curDofFar = 14, 0.22
local function updateDof(focusPos, targetRadius, targetFar, lt)
	local blend = smooth(lt / 0.35)
	curDofRadius = lerp(curDofRadius, targetRadius or 10, blend)
	curDofFar = lerp(curDofFar, targetFar or 0.30, blend)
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
			if d.Name == "BugCounter" or d.Name == "EnvelopeStackBeacon" then d:Destroy() end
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
	local p = Instance.new("Part"); p.Name = name or "ReplyAllExplosionBurst"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false
	p.Transparency = 1; p.Size = V(1, 1, 1); p.Position = pos; p.Parent = fx
	local e = Instance.new("ParticleEmitter"); e.Rate = 0; e.TimeScale = SPEED; e.LightEmission = 0.85
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(color or RED)
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.45), NumberSequenceKeypoint.new(1, 0)})
	e.Speed = NumberRange.new(6, 15); e.SpreadAngle = Vector2.new(180, 180); e.Lifetime = NumberRange.new(0.45, 1.0); e.Drag = 3
	e.Parent = p; e:Emit(n or 55); Debris:AddItem(p, 4 / SPEED)
end
local fired = {}
local function once(key, fn) if not fired[key] then fired[key] = true; fn() end end

-- 1. EnvelopeStackBeacon (overhead BillboardGui)
local BEACON = {}
for _, n in ipairs(ALL) do
	local head = C[n]:WaitForChild("Head")
	local bb = Instance.new("BillboardGui"); bb.Name = "EnvelopeStackBeacon"; bb.Adornee = head; bb.Size = UDim2.fromOffset(128, 96)
	bb.StudsOffset = V(0, 2.8, 0); bb.AlwaysOnTop = true; bb.Parent = head

	local cardF = Instance.new("Frame"); cardF.AnchorPoint = Vector2.new(0.5, 0.5); cardF.Position = UDim2.fromScale(0.5, 0.5)
	cardF.Size = UDim2.fromOffset(90, 56); cardF.BackgroundColor3 = DARK; cardF.BorderSizePixel = 0; cardF.Parent = bb
	Instance.new("UICorner", cardF).CornerRadius = UDim.new(0.18, 0)
	local st = Instance.new("UIStroke"); st.Thickness = 4; st.Color = BLUE; st.Parent = cardF

	local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.fromScale(0.84, 0.86); lbl.Position = UDim2.fromScale(0.05, 0.07)
	lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.GothamBlack; lbl.TextScaled = true; TextWrapped = true; lbl.TextColor3 = WHITE; lbl.Text = "0"; lbl.Parent = cardF

	BEACON[n] = {gui = bb, frame = cardF, stroke = st, lbl = lbl}
end

-- 2. PantryCoffeeProp (by EspressoCounter at [0, 1.75, 24.5])
local coffeeProp = Instance.new("Part"); coffeeProp.Name = "PantryCoffeeProp"; coffeeProp.Anchored = true; coffeeProp.CanCollide = false
coffeeProp.Size = V(1.4, 1.8, 1.4); coffeeProp.Position = V(-3.2, 4.4, 25.2); coffeeProp.Color = Color3.fromRGB(48, 52, 60)
coffeeProp.Material = Enum.Material.Metal; coffeeProp.Parent = fx

-- 3. ReplyAllFloodWall (monitor wall fallback in dev_floor)
local floodWall = Instance.new("Part"); floodWall.Name = "ReplyAllFloodWall"; floodWall.Anchored = true; floodWall.CanCollide = false
floodWall.Size = V(18, 7, 0.5); floodWall.Position = V(0, 7.2, -16); floodWall.Color = DARK; floodWall.Material = Enum.Material.Neon
floodWall.Transparency = 0.1; floodWall.Parent = fx
local wallSG = Instance.new("SurfaceGui"); wallSG.Face = Enum.NormalId.Front; wallSG.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
wallSG.PixelsPerStud = 42; wallSG.Parent = floodWall
local wallLbl = Instance.new("TextLabel"); wallLbl.Size = UDim2.fromScale(1, 1); wallLbl.BackgroundColor3 = DARK
wallLbl.Font = Enum.Font.GothamBlack; wallLbl.TextScaled = true; TextWrapped = true; wallLbl.TextColor3 = BLUE; wallLbl.Text = "INBOX HEALTHY  |  ALL CLEAR"; wallLbl.Parent = wallSG

-- 4. PaperPileCubicle (4 growing envelope mounds in dev_floor)
local PILES = {}
local pileSpots = {Sam = V(-10, 0, -4), Leo = V(10, 0, -4), Mia = V(-10, 0, 6), Ravi = V(10, 0, 6)}
for n, pos in pairs(pileSpots) do
	local p = Instance.new("Part"); p.Name = "PaperPileCubicle"; p.Anchored = true; p.CanCollide = false
	p.Size = V(6.5, 0.4, 6.5); p.Position = V(pos.X, 0.2, pos.Z); p.Color = WHITE; p.Material = Enum.Material.SmoothPlastic
	p.Transparency = 1; p.Parent = fx
	PILES[n] = p
end

-- 5. RaviCakePlateProp
local plateProp = Instance.new("Part"); plateProp.Name = "RaviCakePlateProp"; plateProp.Shape = Enum.PartType.Cylinder
plateProp.Anchored = true; plateProp.CanCollide = false; plateProp.Size = V(0.25, 2.2, 2.2); plateProp.Color = WHITE
plateProp.Material = Enum.Material.SmoothPlastic; plateProp.Position = V(10, 3.6, 4.4); plateProp.Transparency = 1; plateProp.Parent = fx

----------------------------------------------------------------- GUI (9:16 stage, upper-middle safe band)
local gui = Instance.new("ScreenGui"); gui.IgnoreGuiInset = true; gui.ResetOnSpawn = false; gui.DisplayOrder = 10
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; gui.Parent = player.PlayerGui

local flash = Instance.new("Frame"); flash.Size = UDim2.fromScale(1, 1); flash.BackgroundColor3 = RED; flash.BackgroundTransparency = 1
flash.BorderSizePixel = 0; flash.ZIndex = 1; flash.Parent = gui

local card = Instance.new("Frame"); card.Size = UDim2.fromScale(1, 1); card.BackgroundColor3 = Color3.new(0, 0, 0); card.BackgroundTransparency = 1
card.BorderSizePixel = 0; card.ZIndex = 2; card.Parent = gui

local stage = Instance.new("Frame"); stage.AnchorPoint = Vector2.new(0.5, 0.5); stage.Position = UDim2.fromScale(0.5, 0.5)
stage.Size = UDim2.fromScale(1, 1); stage.BackgroundTransparency = 1; stage.ZIndex = 3; stage.Parent = gui
local ar = Instance.new("UIAspectRatioConstraint"); ar.AspectRatio = 9 / 16; ar.Parent = stage

local endLabel = Instance.new("TextLabel"); endLabel.AnchorPoint = Vector2.new(0.5, 0.5); endLabel.Position = UDim2.fromScale(0.5, 0.30)
endLabel.Size = UDim2.fromScale(0.88, 0.18); endLabel.BackgroundTransparency = 1; endLabel.Font = Enum.Font.GothamBlack
endLabel.TextScaled = true; TextWrapped = true; endLabel.TextColor3 = Color3.new(1, 1, 1); endLabel.Text = "NEVER REPLY ALL TO STOP REPLY ALL."; endLabel.Visible = false; endLabel.Parent = stage

local banner = Instance.new("TextLabel"); banner.AnchorPoint = Vector2.new(0.5, 0); banner.Position = UDim2.fromScale(0.5, 0.08); banner.Size = UDim2.fromScale(0.84, 0.07)
banner.BackgroundColor3 = RED; banner.Font = Enum.Font.GothamBlack; banner.TextScaled = true; TextWrapped = true; banner.TextColor3 = Color3.new(1, 1, 1)
banner.Text = "REPLY-ALL STORM: 9,999+"; banner.Visible = false; banner.Parent = stage
Instance.new("UICorner", banner).CornerRadius = UDim.new(0.2, 0)

local black = Instance.new("Frame"); black.Size = UDim2.fromScale(1, 1); black.BackgroundColor3 = Color3.new(0, 0, 0); black.BorderSizePixel = 0; black.ZIndex = 10; black.Visible = false; black.Parent = gui
local cd = Instance.new("TextLabel"); cd.Size = UDim2.fromScale(1, 0.25); cd.Position = UDim2.fromScale(0, 0.375); cd.BackgroundTransparency = 1; cd.Font = Enum.Font.GothamBlack
cd.TextScaled = true; TextWrapped = true; cd.TextColor3 = Color3.new(1, 1, 1); cd.Text = ""; cd.Parent = black

----------------------------------------------------------------- state (pure function of t)
local function events(t)
	local storm = clamp01((t - RAVI_SEND) / 14.0)
	applyLightingPreset(0.2 + 0.8 * storm)

	-- Cast placement by beat
	if t >= L[4] and t < L[5] then
		putZone("Sam", "pantry")
	else
		putZone("Sam", "dev_floor")
	end
	putZone("Leo", "dev_floor")
	local miaDuck = (t >= MIA_DIVE and t < END_CARD) and -1.8 or 0
	putZone("Mia", "dev_floor", miaDuck)
	putZone("Ravi", "dev_floor")

	-- Overhead envelope counts
	local countVal = 0
	if t >= WALL_FLOOD then countVal = math.floor(lerp(600, 9999, clamp01((t - WALL_FLOOD) / 10)))
	elseif t >= LEO_YELL then countVal = math.floor(lerp(42, 600, clamp01((t - LEO_YELL) / (WALL_FLOOD - LEO_YELL))))
	elseif t >= RAVI_SEND then countVal = math.floor(lerp(1, 42, clamp01((t - RAVI_SEND) / (LEO_YELL - RAVI_SEND))))
	end

	for _, n in ipairs(ALL) do
		local b = BEACON[n]
		if t < RAVI_SEND then
			local baseCount = (n == "Mia") and 0 or ((n == "Leo") and 4 or ((n == "Sam") and 2 or 3))
			b.lbl.Text = tostring(baseCount) .. " UNREAD"
			b.stroke.Color = (n == "Mia") and TEAL or BLUE
			b.lbl.TextColor3 = WHITE
		else
			b.lbl.Text = tostring(countVal) .. "!"
			local col = (t >= BURY_CUBES and math.sin(t * 18) > 0) and RED or AMBER
			b.stroke.Color = col
			b.lbl.TextColor3 = col
		end
	end

	-- Growing cubicle paper piles
	local pileFrac = smooth((t - BURY_CUBES) / 8.0)
	for n, p in pairs(PILES) do
		if t >= BURY_CUBES then
			local h = lerp(0.5, 6.2, pileFrac)
			p.Transparency = 0.05
			p.Size = V(7.0, h, 7.0)
			p.Position = V(pileSpots[n].X, h * 0.5, pileSpots[n].Z)
			p.Color = (n == "Sam" and t >= SAM_EXPLAIN) and Color3.fromRGB(255, 225, 225) or WHITE
		else
			p.Transparency = 1
		end
	end

	plateProp.Transparency = (t >= RAVI_PLATE and t < END_CARD) and 0 or 1
	plateProp.CFrame = CFrame.new(10, 3.8, 4.4) * CFrame.Angles(0, 0, math.rad(90))

	if t >= WALL_FLOOD then
		wallLbl.Text = "CRITICAL: 9,999+ REPLY-ALL\nALL CUBICLES BURIED"
		wallLbl.BackgroundColor3 = Color3.fromRGB(58, 10, 14)
		wallLbl.TextColor3 = RED
	elseif t >= RAVI_SEND then
		wallLbl.Text = "REPLY-ALL THREAD ACTIVE\n\"STOP REPLYING!\""
		wallLbl.BackgroundColor3 = Color3.fromRGB(48, 32, 10)
		wallLbl.TextColor3 = AMBER
	else
		wallLbl.Text = "INBOX HEALTHY  |  ALL CLEAR"
		wallLbl.BackgroundColor3 = DARK
		wallLbl.TextColor3 = BLUE
	end

	flash.BackgroundTransparency = (t >= WALL_FLOOD and t < END_CARD) and (0.76 + 0.18 * math.sin(t * 12) ^ 2) or 1
	banner.Visible = (t >= BURY_CUBES and t < END_CARD)
	card.BackgroundTransparency = t >= END_CARD and (1 - 0.88 * easeOut((t - END_CARD) / 0.5)) or 1
	endLabel.Visible = t >= END_CARD
end

----------------------------------------------------------------- 8 SHOTS (matched to cinematic/shots.md)
local shots = {}
local function shot(t0, enter, update) table.insert(shots, {t0 = t0, enter = enter, update = update}) end

shot(L[1], function()
	for _, n in ipairs(ALL) do play(n, "typing") end
end, function(t, lt, d)
	cam.FieldOfView = 54
	cam.CFrame = camPath(V(-10, 5.8, 17), V(-2, 6.2, 14), V(-10, 5.3, 6), V(-10, 5.3, 6), smooth(lt / d))
	updateDof(V(0, 4.5, -4), 14, 0.22, lt)
end)

shot(L[3], function()
	play("Mia", "typing")
end, function(t, lt, d)
	cam.FieldOfView = 46
	cam.CFrame = camPath(V(-10, 5.2, 12), V(-10, 5.0, 9.5), V(-10, 4.6, 6), V(-10, 4.6, 6), smooth(lt / d))
	updateDof(V(-10, 4.8, 6), 6, 0.34, lt)
end)

shot(L[4], function()
	play("Sam", "sipping_coffee")
	play("Leo", "typing")
end, function(t, lt, d)
	if t < L[5] then
		cam.FieldOfView = 48
		cam.CFrame = camPath(V(0, 4.8, 39), V(-2, 4.9, 36), V(-4, 4.5, 30), V(-4, 4.5, 30), smooth(lt / (L[5] - L[4])))
		updateDof(V(-4, 4.8, 30), 7, 0.30, lt)
	else
		cam.FieldOfView = 48
		cam.CFrame = camPath(V(10, 5.2, 6), V(10, 4.9, 3), V(10, 4.4, -4), V(10, 4.4, -4), smooth((t - L[5]) / (L[6] - L[5])))
		updateDof(V(10, 4.6, -4), 6, 0.30, lt)
	end
end)

shot(L[6], function()
	play("Ravi", "typing")
end, function(t, lt, d)
	if t >= RAVI_SEND then play("Ravi", "shocked_recoil") end
	cam.FieldOfView = 45
	cam.CFrame = camPath(V(10, 5.2, 13), V(10, 4.8, 9.8), V(10, 4.5, 6), V(10, 4.5, 6), smooth(lt / d))
	updateDof(V(10, 4.8, 6), 5.5, 0.36, lt)
	if t >= RAVI_SEND then once("ravi_reply_burst", function() burst(headPos("Ravi") + V(0, 2, 0), 45, AMBER) end) end
end)

shot(L[9], function()
	play("Leo", "pointing"); play("Sam", "facepalm")
end, function(t, lt, d)
	cam.FieldOfView = 52
	cam.CFrame = camPath(V(-8, 5.6, 8), V(8, 5.4, 8), V(0, 4.8, -4), V(0, 4.8, -4), smooth(lt / d))
	updateDof(V(0, 4.8, -4), 10, 0.28, lt)
end)

shot(L[11], function()
	for _, n in ipairs(ALL) do play(n, "shocked_recoil") end
end, function(t, lt, d)
	local amp = 0.20 * (1 - smooth(lt / 0.8))
	cam.FieldOfView = 56
	cam.CFrame = shake(camPath(V(0, 4.8, -1), V(0, 6.2, 8), V(0, 5.2, -12), V(0, 5.8, -14), smooth(lt / d)), amp, t)
	updateDof(V(0, 6.0, -14), 12, 0.30, lt)
	if t >= BURY_CUBES then once("envelope_flood_burst", function() burst(V(0, 5, -4), 65, RED) end) end
end)

shot(L[13], function()
	play("Ravi", "idle"); play("Sam", "facepalm"); play("Mia", "shocked_recoil")
end, function(t, lt, d)
	cam.FieldOfView = 44
	cam.CFrame = camPath(V(-10, 3.2, 11), V(10, 4.6, 10.2), V(-10, 2.8, 6), V(10, 4.5, 6), smooth(lt / d))
	updateDof(V(10, 4.8, 6), 5, 0.40, lt)
end)

shot(L[16], function()
	for _, n in ipairs(ALL) do play(n, "idle") end
end, function(t, lt, d)
	cam.FieldOfView = 54
	cam.CFrame = camPath(V(0, 6.8, 18), V(0, 6.8, 16), V(0, 4.6, -4), V(0, 4.6, -4), smooth(lt / d))
	updateDof(V(0, 4.6, -4), 16, 0.35, lt)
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
