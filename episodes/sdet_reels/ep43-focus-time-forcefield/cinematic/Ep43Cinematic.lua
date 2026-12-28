-- Ep43 "The Focus Shield" cinematic (LocalScript in StarterPlayer.StarterPlayerScripts, office_base_v2)
-- Zones: dev_floor (primary), pantry (secondary) | Lighting Preset: dim_focus
-- Overhead device: translucent purple dome halo over each head (blocks chat pings until shattered by a desk tap)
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
local END_T = 47.823

-- Line starts (VO seconds, 16 locked lines from preview/vo_timing.json)
local L = {0.00, 4.02, 7.46, 10.38, 12.94, 15.74, 19.14, 22.46, 25.48, 28.48, 31.18, 34.04, 37.12, 40.32, 43.00, 46.08}
local MIA_CUBICLE = L[3]    -- "Mia activates hers inside her quiet cubicle."
local SAM_WALL = L[4]       -- "Sam uses one near the monitor wall."
local MIA_BRIGHT = L[6]     -- "At two, Mia raised her brightest purple dome."
local PINGS_BOUNCE = L[7]   -- "Notifications bounced away like rubber balls."
local LEO_COFFEE = L[8]     -- "Then Leo strolled from the pantry holding coffee."
local TAP_GLASS = L[9]      -- "Ignoring her dome, he tapped Mia's cubicle glass."
local TWO_MINS = L[10]      -- "He smiled, Hey, got two quick minutes?"
local CRACKS = L[11]        -- "Cracks raced across her shield like thin ice."
local SHATTER = L[12]       -- "Pop! Her purple dome shattered onto the carpet."
local FORTY_PINGS = L[13]   -- "Forty buffered pings flooded her screen at once."
local RAVI_DUCK = L[14]     -- "Ravi ducked behind the wall to escape."
local EMAIL_NOTE = L[15]    -- "Mia handed Leo a note: Send an email."
local END_CARD = L[16]      -- "Respect the purple focus dome."

local PURPLE = Color3.fromRGB(168, 92, 255)
local TEAL = Color3.fromRGB(36, 198, 192)
local RED = Color3.fromRGB(245, 58, 72)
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

----------------------------------------------------------------- v2 lighting (dim_focus preset) & DOF
local function ensureLightEffect(cls, name)
	local ex = Lighting:FindFirstChild(name)
	if not ex then ex = Instance.new(cls); ex.Name = name; ex.Parent = Lighting end
	return ex
end
local v2Dof = ensureLightEffect("DepthOfFieldEffect", "V2DepthOfField")
local v2Bloom = ensureLightEffect("BloomEffect", "V2Bloom")
local v2CC = ensureLightEffect("ColorCorrectionEffect", "V2ColorCorrection")
Lighting.ClockTime = 19.5
Lighting.Brightness = 1.4
Lighting.ExposureCompensation = -0.1
Lighting.Ambient = Color3.fromRGB(62, 72, 98)
Lighting.OutdoorAmbient = Color3.fromRGB(45, 55, 82)
v2CC.TintColor = Color3.fromRGB(224, 236, 255)
v2Bloom.Intensity = 0.35
v2Dof.Enabled = true
v2Dof.NearIntensity = 0

local dofCur = {dist = 19, rad = 10, far = 0.32}
local function setDof(dist, rad, far, alpha)
	local a = alpha or 0.18
	dofCur.dist = lerp(dofCur.dist, dist, a)
	dofCur.rad = lerp(dofCur.rad, rad, a)
	dofCur.far = lerp(dofCur.far, far, a)
	v2Dof.FocusDistance = dofCur.dist
	v2Dof.InFocusRadius = dofCur.rad
	v2Dof.FarIntensity = dofCur.far
end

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
for _, root in ipairs({officeV2, officeBase}) do
	if root then
		pcall(function()
			for _, d in ipairs(root:GetDescendants()) do
				if d.Name == "BugCounter" then d:Destroy() end
			end
		end)
	end
end

local rpG = RaycastParams.new(); rpG.FilterType = Enum.RaycastFilterType.Include
local walk = {}
for _, root in ipairs({officeV2, officeBase}) do
	if root then
		for _, d in ipairs(root:GetDescendants()) do
			if d:IsA("BasePart") and d.Name == "Floor" then table.insert(walk, d) end
		end
	end
end
rpG.FilterDescendantsInstances = walk
local function groundAt(x, z)
	if #walk == 0 then return 0 end
	local r = workspace:Raycast(V(x, 40, z), V(0, -100, 0), rpG)
	return r and r.Position.Y or 0
end

local HIP = {}
for n, m in pairs(C) do local h = m:FindFirstChildOfClass("Humanoid"); HIP[n] = h.HipHeight + m.HumanoidRootPart.Size.Y / 2 end
local function put(n, x, z, yaw)
	C[n]:PivotTo(CFrame.new(x, groundAt(x, z) + HIP[n], z) * CFrame.Angles(0, math.rad(yaw or 0), 0))
end
local function headPos(n) return C[n].Head.Position end

----------------------------------------------------------------- pose helpers & animation
local ANIM = {
	idle = "rbxassetid://507766388",
	walk = "rbxassetid://913402848",
	pointing = "rbxassetid://507770453",
	typing = "rbxassetid://507766388",
	sipping_coffee = "rbxassetid://507766388",
	facepalm = "rbxassetid://507770453",
	shocked_recoil = "rbxassetid://507765644",
}
local cache, tracks = {}, {}
local function track(n, key)
	cache[n] = cache[n] or {}
	if not cache[n][key] then
		local a = Instance.new("Animation"); a.AnimationId = ANIM[key] or ANIM.idle
		local h = C[n]:FindFirstChildOfClass("Humanoid")
		local animator = h:FindFirstChildOfClass("Animator"); if not animator then animator = Instance.new("Animator"); animator.Parent = h end
		local tr = animator:LoadAnimation(a); tr.Looped = (key ~= "shocked_recoil"); cache[n][key] = tr
	end
	return cache[n][key]
end
local function play(n, key, speed)
	local cur = tracks[n]
	if cur and cur.key == key then return end
	if cur then cur.tr:Stop(0.12) end
	local tr = track(n, key)
	tr:Play(0.12); tr:AdjustSpeed((speed or 1) * SPEED)
	tracks[n] = {key = key, tr = tr}
end
do for n in pairs(C) do for k in pairs(ANIM) do track(n, k) end end end

----------------------------------------------------------------- Workspace.CineFX runtime props
local oldFx = workspace:FindFirstChild("CineFX"); if oldFx then oldFx:Destroy() end
local fx = Instance.new("Folder"); fx.Name = "CineFX"; fx.Parent = workspace

local function burst(pos, count, color, name)
	local p = Instance.new("Part"); p.Name = name or "FocusBurst"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false
	p.Transparency = 1; p.Size = V(1, 1, 1); p.Position = pos; p.Parent = fx
	local e = Instance.new("ParticleEmitter"); e.Rate = 0; e.TimeScale = SPEED; e.LightEmission = 0.88
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(color or PURPLE)
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.36), NumberSequenceKeypoint.new(1, 0)})
	e.Speed = NumberRange.new(5, 12); e.SpreadAngle = Vector2.new(180, 180); e.Lifetime = NumberRange.new(0.45, 0.9); e.Drag = 4
	e.Parent = p; e:Emit(count or 45); Debris:AddItem(p, 4 / SPEED)
end
local fired = {}
local function once(key, fn) if not fired[key] then fired[key] = true; fn() end end

-- Overhead FocusDomeGui
local DOME_GUI = {}
for _, n in ipairs(ALL) do
	local head = C[n]:WaitForChild("Head")
	local bb = Instance.new("BillboardGui"); bb.Name = "FocusDomeGui"; bb.Adornee = head; bb.Size = UDim2.fromOffset(112, 82)
	bb.StudsOffset = V(0, 3.0, 0); bb.AlwaysOnTop = true; bb.Parent = head
	local fr = Instance.new("Frame"); fr.Size = UDim2.fromScale(1, 1); fr.BackgroundColor3 = Color3.fromRGB(48, 22, 82)
	fr.BackgroundTransparency = 0.2; fr.BorderSizePixel = 0; fr.Parent = bb
	Instance.new("UICorner", fr).CornerRadius = UDim.new(0.45, 0)
	local st = Instance.new("UIStroke"); st.Thickness = 3.5; st.Color = PURPLE; st.Parent = fr
	local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.fromScale(0.84, 0.82); lbl.Position = UDim2.fromScale(0.05, 0.09)
	lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.GothamBlack; lbl.TextScaled = true; lbl.TextColor3 = Color3.new(1, 1, 1)
	lbl.Text = "FOCUS"; lbl.Parent = fr
	DOME_GUI[n] = {gui = bb, frame = fr, stroke = st, lbl = lbl}
end

-- 3D Translucent Purple FocusDomeSphere around Mia
local domeSphere = Instance.new("Part"); domeSphere.Name = "FocusDomeSphere"; domeSphere.Shape = Enum.PartType.Ball
domeSphere.Anchored = true; domeSphere.CanCollide = false; domeSphere.Size = V(7.5, 7.5, 7.5)
domeSphere.Material = Enum.Material.ForceField; domeSphere.Color = PURPLE; domeSphere.Transparency = 0.65; domeSphere.Parent = fx

-- 8 ChatPingBall_1..8 bouncing off dome
local PINGS = {}
for i = 1, 8 do
	local p = Instance.new("Part"); p.Name = "ChatPingBall_" .. i; p.Shape = Enum.PartType.Ball
	p.Anchored = true; p.CanCollide = false; p.Size = V(0.75, 0.75, 0.75); p.Material = Enum.Material.Neon
	p.Color = (i % 2 == 0) and RED or TEAL; p.Transparency = 1; p.Parent = fx
	PINGS[i] = p
end

local coffeeCup = Instance.new("Part"); coffeeCup.Name = "CoffeeCupProp"; coffeeCup.Anchored = true; coffeeCup.CanCollide = false
coffeeCup.Size = V(0.65, 0.85, 0.65); coffeeCup.Color = Color3.fromRGB(238, 236, 230); coffeeCup.Material = Enum.Material.SmoothPlastic
coffeeCup.Transparency = 1; coffeeCup.Parent = fx

local emailNote = Instance.new("Part"); emailNote.Name = "EmailNoteProp"; emailNote.Anchored = true; emailNote.CanCollide = false
emailNote.Size = V(1.8, 1.3, 0.12); emailNote.Color = Color3.fromRGB(255, 238, 118); emailNote.Material = Enum.Material.SmoothPlastic
emailNote.Transparency = 1; emailNote.Parent = fx
local noteSG = Instance.new("SurfaceGui"); noteSG.Face = Enum.NormalId.Front; noteSG.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
noteSG.PixelsPerStud = 60; noteSG.Enabled = false; noteSG.Parent = emailNote
local noteLbl = Instance.new("TextLabel"); noteLbl.Size = UDim2.fromScale(1, 1); noteLbl.BackgroundColor3 = Color3.fromRGB(255, 238, 118)
noteLbl.Font = Enum.Font.GothamBlack; noteLbl.TextScaled = true; noteLbl.TextColor3 = Color3.fromRGB(25, 25, 30); noteLbl.Text = "SEND AN\nEMAIL."; noteLbl.Parent = noteSG

local wallProp = Instance.new("Part"); wallProp.Name = "MonitorPingWallProp"; wallProp.Anchored = true; wallProp.CanCollide = false
wallProp.Size = V(10, 5, 0.35); wallProp.Position = V(0, 6.2, -13); wallProp.Color = Color3.fromRGB(24, 20, 42)
wallProp.Material = Enum.Material.SmoothPlastic; wallProp.Parent = fx
local wallSG = Instance.new("SurfaceGui"); wallSG.Face = Enum.NormalId.Front; wallSG.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
wallSG.PixelsPerStud = 48; wallSG.Parent = wallProp
local wallLbl = Instance.new("TextLabel"); wallLbl.Size = UDim2.fromScale(1, 1); wallLbl.BackgroundColor3 = Color3.fromRGB(24, 18, 42)
wallLbl.Font = Enum.Font.GothamBlack; wallLbl.TextScaled = true; wallLbl.TextColor3 = PURPLE; wallLbl.Text = "FOCUS TIME: DND ACTIVE"; wallLbl.Parent = wallSG

----------------------------------------------------------------- GUI (9:16 stage, upper-middle safe end card)
local gui = Instance.new("ScreenGui"); gui.IgnoreGuiInset = true; gui.ResetOnSpawn = false; gui.DisplayOrder = 10
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; gui.Parent = player.PlayerGui

local card = Instance.new("Frame"); card.Size = UDim2.fromScale(1, 1); card.BackgroundColor3 = Color3.new(0, 0, 0); card.BackgroundTransparency = 1
card.BorderSizePixel = 0; card.ZIndex = 2; card.Parent = gui

local stage = Instance.new("Frame"); stage.AnchorPoint = Vector2.new(0.5, 0.5); stage.Position = UDim2.fromScale(0.5, 0.5)
stage.Size = UDim2.fromScale(1, 1); stage.BackgroundTransparency = 1; stage.ZIndex = 3; stage.Parent = gui
local ar = Instance.new("UIAspectRatioConstraint"); ar.AspectRatio = 9 / 16; ar.Parent = stage

local endLabel = Instance.new("TextLabel"); endLabel.Size = UDim2.fromScale(0.88, 0.22); endLabel.Position = UDim2.fromScale(0.06, 0.20)
endLabel.BackgroundTransparency = 1; endLabel.Font = Enum.Font.GothamBlack; endLabel.TextScaled = true; endLabel.TextWrapped = true
endLabel.TextColor3 = Color3.new(1, 1, 1); endLabel.Text = "RESPECT THE PURPLE FOCUS DOME."; endLabel.Visible = false; endLabel.Parent = stage

local banner = Instance.new("TextLabel"); banner.AnchorPoint = Vector2.new(0.5, 0); banner.Position = UDim2.fromScale(0.5, 0.08); banner.Size = UDim2.fromScale(0.84, 0.07)
banner.BackgroundColor3 = RED; banner.Font = Enum.Font.GothamBlack; banner.TextScaled = true; banner.TextColor3 = Color3.new(1, 1, 1)
banner.Text = "40 BUFFERED PINGS FLOODED!"; banner.Visible = false; banner.Parent = stage
Instance.new("UICorner", banner).CornerRadius = UDim.new(0.2, 0)

local black = Instance.new("Frame"); black.Size = UDim2.fromScale(1, 1); black.BackgroundColor3 = Color3.new(0, 0, 0); black.BorderSizePixel = 0; black.ZIndex = 10; black.Visible = false; black.Parent = gui
local cd = Instance.new("TextLabel"); cd.Size = UDim2.fromScale(1, 0.25); cd.Position = UDim2.fromScale(0, 0.375); cd.BackgroundTransparency = 1; cd.Font = Enum.Font.GothamBlack
cd.TextScaled = true; cd.TextColor3 = Color3.new(1, 1, 1); cd.Text = ""; cd.Parent = black

----------------------------------------------------------------- state (pure function of t)
local function events(t)
	local shattered = t >= SHATTER
	local leoWalkU = (t >= LEO_COFFEE) and smooth((t - LEO_COFFEE) / 2.6) or 0

	put("Sam", -10, -4, 0)
	put("Mia", -10, 6, 180)
	if t >= RAVI_DUCK then
		put("Ravi", 10, 12, 180)
	else
		put("Ravi", 10, 6, 180)
	end

	if t < LEO_COFFEE then
		put("Leo", 10, -4, 0)
	elseif t < TAP_GLASS then
		put("Leo", lerp(4, -5, leoWalkU), lerp(30, 8, leoWalkU), 180)
	else
		put("Leo", -5.5, 6, 90)
	end

	for _, n in ipairs(ALL) do
		local g = DOME_GUI[n]
		g.gui.Enabled = t < END_CARD
		if n == "Mia" and shattered then
			g.lbl.Text = "40 PINGS!!"
			g.stroke.Color = RED
			g.lbl.TextColor3 = RED
		elseif n == "Leo" and t >= LEO_COFFEE then
			g.lbl.Text = "2 MINS?"
			g.stroke.Color = Color3.fromRGB(255, 200, 64)
		else
			g.lbl.Text = "FOCUS ON"
			g.stroke.Color = PURPLE
			g.lbl.TextColor3 = Color3.new(1, 1, 1)
		end
	end

	-- FocusDomeSphere around Mia (-10, 3.6, 6)
	domeSphere.Position = V(-10, 3.6, 6)
	if shattered then
		domeSphere.Transparency = 1
	elseif t >= CRACKS then
		domeSphere.Color = RED
		domeSphere.Transparency = 0.4 + 0.25 * math.abs(math.sin(t * 20))
	elseif t >= MIA_BRIGHT then
		domeSphere.Color = PURPLE
		domeSphere.Transparency = 0.45
	else
		domeSphere.Color = PURPLE
		domeSphere.Transparency = 0.72
	end

	-- ChatPingBall_1..8 bouncing off dome or swarming Mia
	for i = 1, 8 do
		local p = PINGS[i]
		local showPings = (t >= L[2] and t < LEO_COFFEE) or (t >= PINGS_BOUNCE and t < END_CARD)
		p.Transparency = showPings and 0.1 or 1
		local ang = t * 2.8 + i * (math.pi / 4)
		local r = shattered and lerp(4.2, 0.9, smooth((t - SHATTER) / 1.0)) or (4.0 + math.abs(math.sin(t * 5 + i)) * 2.2)
		p.Position = V(-10, 4.2 + math.sin(t * 4 + i) * 0.9, 6) + V(math.cos(ang) * r, 0, math.sin(ang) * r)
	end

	coffeeCup.Transparency = (t >= LEO_COFFEE and t < END_CARD) and 0 or 1
	coffeeCup.Position = headPos("Leo") + V(0.7, -1.5, -0.7)

	emailNote.Transparency = (t >= EMAIL_NOTE and t < END_CARD) and 0 or 1
	noteSG.Enabled = (t >= EMAIL_NOTE and t < END_CARD)
	emailNote.CFrame = CFrame.new(V(-7.6, 4.3, 6)) * CFrame.Angles(0, math.rad(15), 0)

	if t >= FORTY_PINGS then
		wallLbl.Text = "40 BUFFERED PINGS!\nFOCUS DESTROYED"
		wallLbl.TextColor3 = RED
	else
		wallLbl.Text = "FOCUS TIME: DND ACTIVE"
		wallLbl.TextColor3 = PURPLE
	end

	banner.Visible = (t >= FORTY_PINGS and t < EMAIL_NOTE) and t < END_CARD
	card.BackgroundTransparency = t >= END_CARD and (1 - 0.88 * easeOut((t - END_CARD) / 0.5)) or 1
	endLabel.Visible = t >= END_CARD
end

----------------------------------------------------------------- SHOTS (7 tight 9:16 shots)
local shots = {}
local function shot(t0, enter, update) table.insert(shots, {t0 = t0, enter = enter, update = update}) end

shot(L[1], function()
	play("Sam", "typing"); play("Mia", "typing"); play("Leo", "idle"); play("Ravi", "idle")
end, function(t, lt, d)
	cam.FieldOfView = 56
	setDof(19, 10, 0.32, 0.2)
	cam.CFrame = camPath(V(-10, 5.8, 17), V(0, 5.8, 13), V(-10, 5.3, 6), V(-10, 5.3, 6), smooth(lt / d))
end)

shot(MIA_CUBICLE, function()
	play("Mia", "typing"); play("Sam", "typing")
end, function(t, lt, d)
	cam.FieldOfView = 48
	setDof(10.5, 5.5, 0.34, 0.2)
	if t < SAM_WALL then
		cam.CFrame = camPath(V(-10, 5.2, 6), V(-10, 4.9, 8.8), V(-10, 4.2, 6), V(-10, 4.2, 6), smooth(lt / math.max(0.1, SAM_WALL - MIA_CUBICLE)))
	else
		cam.CFrame = camPath(V(-2, 5.0, 2), V(0, 4.8, -1), V(0, 4.6, -12), V(0, 4.6, -12), smooth((t - SAM_WALL) / math.max(0.1, MIA_BRIGHT - SAM_WALL)))
	end
end)

shot(MIA_BRIGHT, function()
	play("Mia", "typing")
end, function(t, lt, d)
	cam.FieldOfView = 46
	setDof(7.5, 4, 0.38, 0.2)
	if t >= PINGS_BOUNCE then
		once("ping_bounce", function() burst(V(-10, 4.5, 6), 35, PURPLE, "PingBounceBurst") end)
	end
	cam.CFrame = camPath(V(-10, 5.2, 6), V(-8.5, 4.8, 9), V(-10, 4.5, 6), V(-10, 4.5, 6), smooth(lt / d))
end)

shot(LEO_COFFEE, function()
	play("Leo", "sipping_coffee"); play("Mia", "typing")
end, function(t, lt, d)
	cam.FieldOfView = 50
	setDof(9, 4.5, 0.36, 0.2)
	if t < TAP_GLASS then
		cam.CFrame = camPath(V(-12, 6.0, 41), V(-8, 5.5, 34), V(4, 4.2, 30), V(0, 4.2, 22), smooth(lt / math.max(0.1, TAP_GLASS - LEO_COFFEE)))
	else
		cam.CFrame = camPath(V(10, 5.2, 6), V(-3, 5.0, 9), V(-6, 4.5, 6), V(-8, 4.5, 6), smooth((t - TAP_GLASS) / math.max(0.1, TWO_MINS - TAP_GLASS)))
	end
end)

shot(TWO_MINS, function()
	play("Leo", "pointing"); play("Mia", "typing")
end, function(t, lt, d)
	cam.FieldOfView = 44
	setDof(6, 3.2, 0.44, 0.22)
	if t >= SHATTER then
		play("Mia", "shocked_recoil")
		once("dome_shatter", function() burst(V(-10, 4.5, 6), 65, PURPLE, "DomeShatterBurst") end)
	end
	local amp = (t >= CRACKS) and 0.16 or 0
	cam.CFrame = shake(camPath(V(-7, 4.8, 9.5), V(-6, 4.6, 8.2), V(-10, 4.6, 6), V(-10, 4.6, 6), smooth(lt / d)), amp, t)
end)

shot(FORTY_PINGS, function()
	play("Ravi", "shocked_recoil"); play("Mia", "pointing"); play("Leo", "facepalm")
end, function(t, lt, d)
	cam.FieldOfView = 46
	setDof(8, 4, 0.40, 0.2)
	if t < EMAIL_NOTE then
		cam.CFrame = camPath(V(0, 4.8, -1), V(2, 4.8, 2), V(0, 4.6, -12), V(10, 4.2, 6), smooth(lt / math.max(0.1, EMAIL_NOTE - FORTY_PINGS)))
	else
		cam.CFrame = camPath(V(-7, 4.8, 9.5), V(-6.5, 4.7, 8.5), V(-8.5, 4.5, 6), V(-7.6, 4.3, 6), smooth((t - EMAIL_NOTE) / math.max(0.1, END_CARD - EMAIL_NOTE)))
	end
end)

shot(END_CARD, function()
	for _, n in ipairs(ALL) do play(n, "idle") end
end, function(t, lt, d)
	cam.FieldOfView = 56
	setDof(18, 10, 0.46, 0.2)
	cam.CFrame = camPath(V(0, 5.8, 13), V(-10, 5.8, 17), V(-10, 5.3, 6), V(-10, 5.3, 6), smooth(lt / d))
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
	s.update(t, t - s.t0, math.max(0.05, d))
end)
