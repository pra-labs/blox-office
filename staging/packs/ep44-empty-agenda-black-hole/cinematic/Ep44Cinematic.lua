-- Ep44 "The Blank Agenda" cinematic (LocalScript in StarterPlayer.StarterPlayerScripts, office_base_v2)
-- Zones: dev_floor (primary), pantry (secondary) | Lighting Preset: alert_red (transitions from normal at void collapse)
-- Overhead device: floating glass agenda orb above each head (collapses into a pulling black hole when invite is blank)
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
local END_T = 49.871

-- Line starts (VO seconds, 16 locked lines from preview/vo_timing.json)
local L = {0.00, 3.78, 6.86, 9.64, 12.60, 15.38, 18.50, 22.28, 25.80, 28.46, 32.38, 35.48, 38.64, 41.60, 44.40, 48.10}
local MIA_REJECT = L[4]     -- "Mia rejects any call lacking three goals."
local LEO_INVITE = L[6]     -- "At two thirty, Leo sent a sixty-minute invite."
local VOID_OPEN = L[8]      -- "Instantly, a spinning black void opened overhead."
local MUGS_LIFT = L[9]      -- "Pantry mugs lifted toward the monitor wall."
local STICKY_PEEL = L[10]   -- "Ravi's sticky notes peeled upward in swirling streams."
local SAM_CLING = L[11]     -- "Sam clung onto his cubicle as keyboards floated."
local MIA_SLIDE = L[12]     -- "Even Mia's rolling chair slid toward the void."
local LEO_YELL = L[13]      -- "Leo yelled over wind, I just wanted alignment!"
local SAVE_BULLETS = L[14]  -- "I typed three bullets and hit save fast."
local VOID_SNAP = L[15]     -- "The black hole snapped shut, dropping mugs everywhere."
local END_CARD = L[16]      -- "No agenda, no attendance."

local GLASS_CYAN = Color3.fromRGB(165, 240, 255)
local TEAL = Color3.fromRGB(36, 198, 192)
local RED = Color3.fromRGB(245, 52, 68)
local VOID_DARK = Color3.fromRGB(12, 8, 22)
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

----------------------------------------------------------------- v2 lighting (alert_red transitions) & DOF
local function ensureLightEffect(cls, name)
	local ex = Lighting:FindFirstChild(name)
	if not ex then ex = Instance.new(cls); ex.Name = name; ex.Parent = Lighting end
	return ex
end
local v2Dof = ensureLightEffect("DepthOfFieldEffect", "V2DepthOfField")
local v2Bloom = ensureLightEffect("BloomEffect", "V2Bloom")
local v2CC = ensureLightEffect("ColorCorrectionEffect", "V2ColorCorrection")
v2Dof.Enabled = true
v2Dof.NearIntensity = 0

local function applyLightingState(t)
	local alertU = (t >= VOID_OPEN and t < VOID_SNAP) and smooth((t - VOID_OPEN) / 0.8) or ((t >= VOID_SNAP) and (1 - smooth((t - VOID_SNAP) / 0.8)) or 0)
	Lighting.ClockTime = lerp(14.5, 21.0, alertU)
	Lighting.Brightness = lerp(2.4, 1.6, alertU)
	Lighting.ExposureCompensation = lerp(0.1, -0.05, alertU)
	Lighting.Ambient = Color3.fromRGB(90, 96, 110):Lerp(Color3.fromRGB(120, 42, 42), alertU)
	Lighting.OutdoorAmbient = Color3.fromRGB(110, 120, 140):Lerp(Color3.fromRGB(60, 20, 25), alertU)
	v2CC.TintColor = Color3.fromRGB(255, 252, 246):Lerp(Color3.fromRGB(255, 196, 196), alertU)
	v2Bloom.Intensity = lerp(0.25, 0.55, alertU)
end

local dofCur = {dist = 20, rad = 10, far = 0.24}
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
	local p = Instance.new("Part"); p.Name = name or "VoidBurst"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false
	p.Transparency = 1; p.Size = V(1, 1, 1); p.Position = pos; p.Parent = fx
	local e = Instance.new("ParticleEmitter"); e.Rate = 0; e.TimeScale = SPEED; e.LightEmission = 0.85
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(color or RED)
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.38), NumberSequenceKeypoint.new(1, 0)})
	e.Speed = NumberRange.new(5, 12); e.SpreadAngle = Vector2.new(180, 180); e.Lifetime = NumberRange.new(0.45, 0.9); e.Drag = 4
	e.Parent = p; e:Emit(count or 50); Debris:AddItem(p, 4 / SPEED)
end
local fired = {}
local function once(key, fn) if not fired[key] then fired[key] = true; fn() end end

-- Overhead AgendaGlassOrb BillboardGuis
local ORB_GUI = {}
for _, n in ipairs(ALL) do
	local head = C[n]:WaitForChild("Head")
	local bb = Instance.new("BillboardGui"); bb.Name = "AgendaGlassOrb"; bb.Adornee = head; bb.Size = UDim2.fromOffset(106, 106)
	bb.StudsOffset = V(0, 3.0, 0); bb.AlwaysOnTop = true; bb.Parent = head
	local orb = Instance.new("Frame"); orb.AnchorPoint = Vector2.new(0.5, 0.5); orb.Position = UDim2.fromScale(0.5, 0.5)
	orb.Size = UDim2.fromScale(0.72, 0.72); orb.BackgroundColor3 = GLASS_CYAN; orb.BackgroundTransparency = 0.35; orb.BorderSizePixel = 0; orb.Parent = bb
	Instance.new("UICorner", orb).CornerRadius = UDim.new(1, 0)
	local st = Instance.new("UIStroke"); st.Thickness = 4; st.Color = Color3.new(1, 1, 1); st.Parent = orb
	local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.fromScale(0.88, 0.5); lbl.Position = UDim2.fromScale(0.06, 0.25)
	lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.GothamBlack; lbl.TextScaled = true; lbl.TextColor3 = Color3.new(1, 1, 1)
	lbl.Text = "3 GOALS"; lbl.Parent = orb
	ORB_GUI[n] = {gui = bb, orb = orb, stroke = st, lbl = lbl}
end

-- 3D BlackHoleVortex above dev_floor
local vortex = Instance.new("Part"); vortex.Name = "BlackHoleVortex"; vortex.Shape = Enum.PartType.Ball
vortex.Anchored = true; vortex.CanCollide = false; vortex.Size = V(4.2, 4.2, 4.2)
vortex.Material = Enum.Material.Neon; vortex.Color = VOID_DARK; vortex.Transparency = 1; vortex.Parent = fx
local vortexRing = Instance.new("Part"); vortexRing.Name = "BlackHoleRing"; vortexRing.Anchored = true; vortexRing.CanCollide = false
vortexRing.Size = V(6.4, 0.3, 6.4); vortexRing.Material = Enum.Material.Neon; vortexRing.Color = RED
vortexRing.Transparency = 1; vortexRing.Parent = fx

-- FloatingMug_1..6 + SwirlingStickyNote_1..8 + FloatingKeyboardProp
local MUGS = {}
for i = 1, 6 do
	local m = Instance.new("Part"); m.Name = "FloatingMug_" .. i; m.Anchored = true; m.CanCollide = false
	m.Size = V(0.75, 0.9, 0.75); m.Color = Color3.fromRGB(240, 244, 250); m.Material = Enum.Material.SmoothPlastic
	m.Position = V(-6 + i * 2, 3.6, 25); m.Parent = fx
	MUGS[i] = m
end

local NOTES = {}
for i = 1, 8 do
	local s = Instance.new("Part"); s.Name = "SwirlingStickyNote_" .. i; s.Anchored = true; s.CanCollide = false
	s.Size = V(0.7, 0.7, 0.08); s.Color = Color3.fromRGB(255, 232, 108); s.Material = Enum.Material.SmoothPlastic
	s.Position = V(10 + (i % 3) * 0.8, 3.6 + (i % 2) * 0.5, 4); s.Parent = fx
	NOTES[i] = s
end

local kb = Instance.new("Part"); kb.Name = "FloatingKeyboardProp"; kb.Anchored = true; kb.CanCollide = false
kb.Size = V(1.8, 0.18, 0.75); kb.Color = Color3.fromRGB(36, 40, 48); kb.Material = Enum.Material.SmoothPlastic
kb.Position = V(-10, 3.2, -5.5); kb.Parent = fx

local wallProp = Instance.new("Part"); wallProp.Name = "MonitorWallAgendaProp"; wallProp.Anchored = true; wallProp.CanCollide = false
wallProp.Size = V(10, 5, 0.35); wallProp.Position = V(0, 6.2, -13); wallProp.Color = Color3.fromRGB(22, 26, 36)
wallProp.Material = Enum.Material.SmoothPlastic; wallProp.Parent = fx
local wallSG = Instance.new("SurfaceGui"); wallSG.Face = Enum.NormalId.Front; wallSG.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
wallSG.PixelsPerStud = 48; wallSG.Parent = wallProp
local wallLbl = Instance.new("TextLabel"); wallLbl.Size = UDim2.fromScale(1, 1); wallLbl.BackgroundColor3 = Color3.fromRGB(18, 22, 34)
wallLbl.Font = Enum.Font.GothamBlack; wallLbl.TextScaled = true; wallLbl.TextColor3 = TEAL; wallLbl.Text = "INVITE: 3 GOALS OK"; wallLbl.Parent = wallSG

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
endLabel.TextColor3 = Color3.new(1, 1, 1); endLabel.Text = "NO AGENDA, NO ATTENDANCE."; endLabel.Visible = false; endLabel.Parent = stage

local banner = Instance.new("TextLabel"); banner.AnchorPoint = Vector2.new(0.5, 0); banner.Position = UDim2.fromScale(0.5, 0.08); banner.Size = UDim2.fromScale(0.84, 0.07)
banner.BackgroundColor3 = RED; banner.Font = Enum.Font.GothamBlack; banner.TextScaled = true; banner.TextColor3 = Color3.new(1, 1, 1)
banner.Text = "SUBJECT: CHAT | AGENDA: EMPTY"; banner.Visible = false; banner.Parent = stage
Instance.new("UICorner", banner).CornerRadius = UDim.new(0.2, 0)

local black = Instance.new("Frame"); black.Size = UDim2.fromScale(1, 1); black.BackgroundColor3 = Color3.new(0, 0, 0); black.BorderSizePixel = 0; black.ZIndex = 10; black.Visible = false; black.Parent = gui
local cd = Instance.new("TextLabel"); cd.Size = UDim2.fromScale(1, 0.25); cd.Position = UDim2.fromScale(0, 0.375); cd.BackgroundTransparency = 1; cd.Font = Enum.Font.GothamBlack
cd.TextScaled = true; cd.TextColor3 = Color3.new(1, 1, 1); cd.Text = ""; cd.Parent = black

----------------------------------------------------------------- state (pure function of t)
local function events(t)
	applyLightingState(t)
	local voidActive = t >= VOID_OPEN and t < VOID_SNAP
	local slideU = (t >= MIA_SLIDE and t < VOID_SNAP) and smooth((t - MIA_SLIDE) / 2.5) or 0

	put("Sam", -10, -4, 0)
	put("Leo", 10, -4, 0)
	put("Mia", lerp(-10, -2, slideU), lerp(6, -1, slideU), 180)
	if t >= MUGS_LIFT and t < SAM_CLING then
		put("Ravi", 6, 36, 180)
	else
		put("Ravi", 10, 6, 180)
	end

	for _, n in ipairs(ALL) do
		local g = ORB_GUI[n]
		g.gui.Enabled = t < END_CARD
		if n == "Leo" and voidActive then
			g.orb.BackgroundColor3 = VOID_DARK
			g.stroke.Color = RED
			g.orb.BackgroundTransparency = 0.05
			g.lbl.Text = "EMPTY!"
			g.lbl.TextColor3 = RED
		elseif t >= VOID_SNAP then
			g.orb.BackgroundColor3 = TEAL
			g.stroke.Color = Color3.new(1, 1, 1)
			g.orb.BackgroundTransparency = 0.25
			g.lbl.Text = "3 BULLETS"
			g.lbl.TextColor3 = Color3.new(1, 1, 1)
		else
			g.orb.BackgroundColor3 = GLASS_CYAN
			g.stroke.Color = Color3.new(1, 1, 1)
			g.orb.BackgroundTransparency = 0.35
			g.lbl.Text = "3 GOALS"
			g.lbl.TextColor3 = Color3.new(1, 1, 1)
		end
	end

	-- 3D BlackHoleVortex above Leo / dev_floor center
	local vortexCenter = V(6, 7.6, -4)
	vortex.Position = vortexCenter
	vortex.Transparency = voidActive and 0.05 or 1
	vortexRing.Transparency = voidActive and 0.25 or 1
	vortexRing.CFrame = CFrame.new(vortexCenter) * CFrame.Angles(0.35, t * 5, 0.2)

	-- Floating mugs & swirling sticky notes & keyboard
	local liftU = (t >= MUGS_LIFT and t < VOID_SNAP) and smooth((t - MUGS_LIFT) / 3.0) or 0
	for i = 1, 6 do
		local startPos = V(-6 + i * 2, 3.6, 25)
		if t >= VOID_SNAP then
			MUGS[i].CFrame = CFrame.new(-6 + i * 2, 0.5, 10 + i * 2) * CFrame.Angles(0.8, i, 0.4)
		elseif voidActive then
			local ang = t * 2.5 + i
			MUGS[i].CFrame = CFrame.new(startPos:Lerp(vortexCenter + V(math.cos(ang) * 3.5, math.sin(ang) * 1.2, math.sin(ang) * 3.5), liftU)) * CFrame.Angles(t * 2, i, t)
		else
			MUGS[i].CFrame = CFrame.new(startPos)
		end
	end

	local noteU = (t >= STICKY_PEEL and t < VOID_SNAP) and smooth((t - STICKY_PEEL) / 2.5) or 0
	for i = 1, 8 do
		local basePos = V(10 + (i % 3) * 0.8, 3.6 + (i % 2) * 0.5, 4)
		if voidActive and t >= STICKY_PEEL then
			local ang = t * 4.2 + i * 0.8
			NOTES[i].CFrame = CFrame.new(basePos:Lerp(vortexCenter + V(math.cos(ang) * 2.8, math.sin(t * 3 + i), math.sin(ang) * 2.8), noteU)) * CFrame.Angles(t * 3, t * 2, i)
		else
			NOTES[i].CFrame = CFrame.new(basePos)
		end
	end

	if voidActive and t >= SAM_CLING then
		local kbU = smooth((t - SAM_CLING) / 2.2)
		kb.CFrame = CFrame.new(V(-10, 3.2, -5.5):Lerp(vortexCenter + V(-2.2, -0.5, 1.5), kbU)) * CFrame.Angles(t * 2, t, 0)
	else
		kb.CFrame = CFrame.new(-10, 3.2, -5.5)
	end

	if t >= SAVE_BULLETS then
		wallLbl.Text = "3 BULLETS SAVED\nVOID CLOSED"
		wallLbl.TextColor3 = TEAL
	elseif t >= LEO_INVITE then
		wallLbl.Text = "CHAT (60m)\nDESCRIPTION: EMPTY"
		wallLbl.TextColor3 = RED
	else
		wallLbl.Text = "INVITE: 3 GOALS OK"
		wallLbl.TextColor3 = TEAL
	end

	banner.Visible = (t >= LEO_INVITE and t < VOID_SNAP) and t < END_CARD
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
	setDof(20, 10, 0.24, 0.2)
	cam.CFrame = camPath(V(-10, 5.8, 17), V(0, 6.0, 14), V(-10, 5.3, 6), V(-10, 5.3, 6), smooth(lt / d))
end)

shot(MIA_REJECT, function()
	play("Mia", "pointing"); play("Sam", "typing")
end, function(t, lt, d)
	cam.FieldOfView = 48
	setDof(11, 5.5, 0.28, 0.2)
	cam.CFrame = camPath(V(-10, 5.2, 6), V(-10, 4.9, 3.5), V(-10, 4.2, -4), V(-10, 4.2, -4), smooth(lt / d))
end)

shot(LEO_INVITE, function()
	play("Leo", "typing")
end, function(t, lt, d)
	cam.FieldOfView = 46
	setDof(8.5, 4.2, 0.36, 0.2)
	if t >= VOID_OPEN then
		play("Leo", "shocked_recoil")
		once("void_open", function() burst(V(6, 7.6, -4), 55, RED, "VoidCollapseBurst") end)
	end
	local cf = camPath(V(10, 5.2, 6), V(10, 4.8, 2.8), V(10, 4.2, -4), V(6, 6.5, -4), smooth(lt / d))
	cam.CFrame = (t >= VOID_OPEN) and shake(cf, 0.14, t) or cf
end)

shot(MUGS_LIFT, function()
	play("Ravi", "shocked_recoil")
end, function(t, lt, d)
	cam.FieldOfView = 52
	setDof(11, 5, 0.34, 0.2)
	cam.CFrame = camPath(V(0, 4.8, 39), V(-12, 6.0, 41), V(0, 4.2, 26), V(4, 4.2, 30), smooth(lt / d))
end)

shot(SAM_CLING, function()
	play("Sam", "shocked_recoil"); play("Mia", "shocked_recoil")
end, function(t, lt, d)
	cam.FieldOfView = 52
	setDof(8, 4, 0.40, 0.2)
	cam.CFrame = shake(camPath(V(-10, 5.2, 6), V(-6, 5.0, 4), V(0, 4.6, -4), V(6, 6.8, -4), smooth(lt / d)), 0.18, t)
end)

shot(LEO_YELL, function()
	play("Leo", "shocked_recoil"); play("Sam", "typing")
end, function(t, lt, d)
	cam.FieldOfView = 46
	setDof(7.5, 3.8, 0.38, 0.2)
	if t >= VOID_SNAP then
		play("Leo", "facepalm")
		once("save_snap", function() burst(V(6, 7.6, -4), 60, TEAL, "SaveSnapBurst") end)
	end
	local amp = (t < VOID_SNAP) and 0.14 or 0
	cam.CFrame = shake(camPath(V(0, 4.8, -1), V(0, 4.6, -3.2), V(0, 4.6, -12), V(0, 5.4, -12), smooth(lt / d)), amp, t)
end)

shot(END_CARD, function()
	for _, n in ipairs(ALL) do play(n, "idle") end
end, function(t, lt, d)
	cam.FieldOfView = 56
	setDof(18, 10, 0.45, 0.2)
	cam.CFrame = camPath(V(0, 6.0, 14), V(-10, 5.8, 17), V(-10, 5.3, 6), V(-10, 5.3, 6), smooth(lt / d))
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
