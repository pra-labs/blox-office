-- Ep39 "Double Booked" cinematic (LocalScript in StarterPlayer.StarterPlayerScripts, office_base_v2)
-- Zones: dev_floor (primary), pantry (secondary) | Lighting Preset: alert_red (transitions from normal at split)
-- Overhead device: glowing attendance orb above each head (solid white sphere -> splits into flickering red dual orbs when double-booked)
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
local END_T = 49.189

-- Line starts (VO seconds, 16 locked lines from preview/vo_timing.json)
local L = {0.00, 4.06, 6.58, 9.60, 13.02, 15.72, 19.20, 22.22, 25.54, 28.16, 31.02, 34.00, 37.52, 40.84, 44.24, 46.94}
local RULE_SPLIT = L[3]     -- "Overlapping calls split that orb right in half."
local MIA_DECLINE = L[4]    -- "Mia declines conflicts immediately inside her cubicle."
local WALL_SINGLE = L[5]    -- "I keep single blocks on the monitor wall."
local SAM_ACCEPT = L[6]     -- "At eleven, Sam accepted two calls at once."
local ORB_ZAP = L[7]        -- "His orb split apart with a static zap."
local FLICKER = L[8]        -- "Suddenly, Sam's avatar flickered between two chairs."
local NOD_LEO = L[9]        -- "First he nodded at Leo near the cubicles."
local BLINK_PANTRY = L[10]  -- "Then he blinked beside Ravi in the pantry."
local BOTH_ASK = L[11]      -- "Both calls asked Sam the same question together."
local SPIN_BLUR = L[12]     -- "His split orbs spun, dragging Sam in blurs."
local SHOUT_LR = L[13]      -- "He shouted half answers left, half answers right."
local FREEZE_INV = L[14]    -- "Both orbs collided and froze him upside down."
local PULL_PLUG = L[15]     -- "Mia pulled one plug to rescue his sanity."
local END_CARD = L[16]      -- "Never accept two overlapping calls."

local WHITE = Color3.fromRGB(242, 248, 255)
local CYAN = Color3.fromRGB(80, 228, 255)
local TEAL = Color3.fromRGB(36, 198, 192)
local RED = Color3.fromRGB(245, 48, 64)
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

----------------------------------------------------------------- v2 lighting & DOF
local function ensureLightEffect(cls, name)
	local ex = Lighting:FindFirstChild(name)
	if not ex then
		ex = Instance.new(cls)
		ex.Name = name
		ex.Parent = Lighting
	end
	return ex
end
local v2Dof = ensureLightEffect("DepthOfFieldEffect", "V2DepthOfField")
local v2Bloom = ensureLightEffect("BloomEffect", "V2Bloom")
local v2CC = ensureLightEffect("ColorCorrectionEffect", "V2ColorCorrection")
v2Dof.Enabled = true
v2Dof.NearIntensity = 0

local function applyLightingState(t)
	local alertU = (t >= ORB_ZAP and t < PULL_PLUG) and smooth((t - ORB_ZAP) / 0.8) or ((t >= PULL_PLUG) and (1 - smooth((t - PULL_PLUG) / 0.9)) or 0)
	Lighting.ClockTime = lerp(14.5, 21.0, alertU)
	Lighting.Brightness = lerp(2.4, 1.6, alertU)
	Lighting.ExposureCompensation = lerp(0.1, -0.05, alertU)
	Lighting.Ambient = Color3.fromRGB(90, 96, 110):Lerp(Color3.fromRGB(120, 42, 42), alertU)
	Lighting.OutdoorAmbient = Color3.fromRGB(110, 120, 140):Lerp(Color3.fromRGB(60, 20, 25), alertU)
	v2CC.TintColor = Color3.fromRGB(255, 252, 246):Lerp(Color3.fromRGB(255, 196, 196), alertU)
	v2Bloom.Intensity = lerp(0.25, 0.55, alertU)
end

local dofCur = {dist = 22, rad = 12, far = 0.18}
local function setDof(dist, rad, far, alpha)
	local a = alpha or 0.18
	dofCur.dist = lerp(dofCur.dist, dist, a)
	dofCur.rad = lerp(dofCur.rad, rad, a)
	dofCur.far = lerp(dofCur.far, far, a)
	v2Dof.FocusDistance = dofCur.dist
	v2Dof.InFocusRadius = dofCur.rad
	v2Dof.FarIntensity = dofCur.far
end

----------------------------------------------------------------- world + cast (office_base_v2)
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
for n, m in pairs(C) do
	local h = m:FindFirstChildOfClass("Humanoid")
	HIP[n] = h.HipHeight + m.HumanoidRootPart.Size.Y / 2
end
local function put(n, x, z, yaw, rollDeg)
	local base = CFrame.new(x, groundAt(x, z) + HIP[n], z) * CFrame.Angles(0, math.rad(yaw or 0), math.rad(rollDeg or 0))
	C[n]:PivotTo(base)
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
		local animator = h:FindFirstChildOfClass("Animator")
		if not animator then animator = Instance.new("Animator"); animator.Parent = h end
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
do
	for n in pairs(C) do for k in pairs(ANIM) do track(n, k) end end
end

----------------------------------------------------------------- Workspace.CineFX runtime props
local oldFx = workspace:FindFirstChild("CineFX")
if oldFx then oldFx:Destroy() end
local fx = Instance.new("Folder"); fx.Name = "CineFX"; fx.Parent = workspace

local function burst(pos, count, color, name)
	local p = Instance.new("Part"); p.Name = name or "ZapBurst"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false
	p.Transparency = 1; p.Size = V(1, 1, 1); p.Position = pos; p.Parent = fx
	local e = Instance.new("ParticleEmitter"); e.Rate = 0; e.TimeScale = SPEED; e.LightEmission = 0.85
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(color or RED)
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0)})
	e.Speed = NumberRange.new(5, 12); e.SpreadAngle = Vector2.new(180, 180); e.Lifetime = NumberRange.new(0.4, 0.9); e.Drag = 4
	e.Parent = p; e:Emit(count or 40); Debris:AddItem(p, 4 / SPEED)
end
local fired = {}
local function once(key, fn) if not fired[key] then fired[key] = true; fn() end end

-- Overhead AttendanceOrbGui
local ORB_GUI = {}
local function makeOrbGui(n, col)
	local head = C[n]:WaitForChild("Head")
	local bb = Instance.new("BillboardGui"); bb.Name = "AttendanceOrbGui"; bb.Adornee = head; bb.Size = UDim2.fromOffset(104, 104)
	bb.StudsOffset = V(0, 3.0, 0); bb.AlwaysOnTop = true; bb.Parent = head

	local orb = Instance.new("Frame"); orb.AnchorPoint = Vector2.new(0.5, 0.5); orb.Position = UDim2.fromScale(0.5, 0.5)
	orb.Size = UDim2.fromScale(0.7, 0.7); orb.BackgroundColor3 = col; orb.BackgroundTransparency = 0.12; orb.BorderSizePixel = 0; orb.Parent = bb
	Instance.new("UICorner", orb).CornerRadius = UDim.new(1, 0)
	local st = Instance.new("UIStroke"); st.Thickness = 4; st.Color = Color3.new(1, 1, 1); st.Parent = orb

	local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.fromScale(0.84, 0.5); lbl.Position = UDim2.fromScale(0.05, 0.25)
	lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.GothamBlack; lbl.TextScaled = true; lbl.TextColor3 = Color3.fromRGB(20, 28, 42)
	lbl.Text = "1x"; lbl.Parent = orb
	ORB_GUI[n] = {gui = bb, orb = orb, stroke = st, lbl = lbl, col = col}
end
makeOrbGui("Sam", WHITE)
makeOrbGui("Leo", WHITE)
makeOrbGui("Mia", TEAL)
makeOrbGui("Ravi", WHITE)

-- 3D Split Orbs + Sam Afterimage Ghost
local splitOrbL = Instance.new("Part"); splitOrbL.Name = "SplitOrbLeft"; splitOrbL.Shape = Enum.PartType.Ball
splitOrbL.Anchored = true; splitOrbL.CanCollide = false; splitOrbL.Size = V(1.6, 1.6, 1.6); splitOrbL.Material = Enum.Material.Neon
splitOrbL.Color = RED; splitOrbL.Transparency = 1; splitOrbL.Parent = fx

local splitOrbR = Instance.new("Part"); splitOrbR.Name = "SplitOrbRight"; splitOrbR.Shape = Enum.PartType.Ball
splitOrbR.Anchored = true; splitOrbR.CanCollide = false; splitOrbR.Size = V(1.6, 1.6, 1.6); splitOrbR.Material = Enum.Material.Neon
splitOrbR.Color = RED; splitOrbR.Transparency = 1; splitOrbR.Parent = fx

local ghostSam = Instance.new("Part"); ghostSam.Name = "SamAfterimageGhost"; ghostSam.Anchored = true; ghostSam.CanCollide = false
ghostSam.Size = V(2.2, 4.8, 1.2); ghostSam.Material = Enum.Material.Neon; ghostSam.Color = CYAN
ghostSam.Transparency = 1; ghostSam.Parent = fx

-- MonitorWallCalendarProp in dev_floor looking toward closeup_monitor (0, 4.6, -12)
local wallProp = Instance.new("Part"); wallProp.Name = "MonitorWallCalendarProp"; wallProp.Anchored = true; wallProp.CanCollide = false
wallProp.Size = V(10, 5.2, 0.35); wallProp.Position = V(0, 6.2, -13); wallProp.Color = Color3.fromRGB(22, 28, 40)
wallProp.Material = Enum.Material.SmoothPlastic; wallProp.Parent = fx
local wallSG = Instance.new("SurfaceGui"); wallSG.Face = Enum.NormalId.Front; wallSG.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
wallSG.PixelsPerStud = 48; wallSG.Parent = wallProp
local wallLbl = Instance.new("TextLabel"); wallLbl.Size = UDim2.fromScale(1, 1); wallLbl.BackgroundColor3 = Color3.fromRGB(18, 24, 36)
wallLbl.Font = Enum.Font.GothamBlack; wallLbl.TextScaled = true; wallLbl.TextColor3 = TEAL; wallLbl.Text = "CALENDAR: SINGLE BLOCKS\n0 CONFLICTS"; wallLbl.Parent = wallSG

----------------------------------------------------------------- GUI (9:16 stage, upper-middle safe end card)
local gui = Instance.new("ScreenGui"); gui.IgnoreGuiInset = true; gui.ResetOnSpawn = false; gui.DisplayOrder = 10
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; gui.Parent = player.PlayerGui

local flash = Instance.new("Frame"); flash.Size = UDim2.fromScale(1, 1); flash.BackgroundColor3 = RED; flash.BackgroundTransparency = 1
flash.BorderSizePixel = 0; flash.ZIndex = 1; flash.Parent = gui

local card = Instance.new("Frame"); card.Size = UDim2.fromScale(1, 1); card.BackgroundColor3 = Color3.new(0, 0, 0); card.BackgroundTransparency = 1
card.BorderSizePixel = 0; card.ZIndex = 2; card.Parent = gui

local stage = Instance.new("Frame"); stage.AnchorPoint = Vector2.new(0.5, 0.5); stage.Position = UDim2.fromScale(0.5, 0.5)
stage.Size = UDim2.fromScale(1, 1); stage.BackgroundTransparency = 1; stage.ZIndex = 3; stage.Parent = gui
local ar = Instance.new("UIAspectRatioConstraint"); ar.AspectRatio = 9 / 16; ar.Parent = stage

local endLabel = Instance.new("TextLabel"); endLabel.Size = UDim2.fromScale(0.88, 0.22); endLabel.Position = UDim2.fromScale(0.06, 0.20)
endLabel.BackgroundTransparency = 1; endLabel.Font = Enum.Font.GothamBlack; endLabel.TextScaled = true; endLabel.TextWrapped = true
endLabel.TextColor3 = Color3.new(1, 1, 1); endLabel.Text = "NEVER ACCEPT TWO OVERLAPPING CALLS."; endLabel.Visible = false; endLabel.Parent = stage

local banner = Instance.new("TextLabel"); banner.AnchorPoint = Vector2.new(0.5, 0); banner.Position = UDim2.fromScale(0.5, 0.08); banner.Size = UDim2.fromScale(0.84, 0.07)
banner.BackgroundColor3 = RED; banner.Font = Enum.Font.GothamBlack; banner.TextScaled = true; banner.TextColor3 = Color3.new(1, 1, 1)
banner.Text = "DOUBLE BOOKED: 2x CALLS"; banner.Visible = false; banner.Parent = stage
Instance.new("UICorner", banner).CornerRadius = UDim.new(0.2, 0)

local black = Instance.new("Frame"); black.Size = UDim2.fromScale(1, 1); black.BackgroundColor3 = Color3.new(0, 0, 0); black.BorderSizePixel = 0; black.ZIndex = 10; black.Visible = false; black.Parent = gui
local cd = Instance.new("TextLabel"); cd.Size = UDim2.fromScale(1, 0.25); cd.Position = UDim2.fromScale(0, 0.375); cd.BackgroundTransparency = 1; cd.Font = Enum.Font.GothamBlack
cd.TextScaled = true; cd.TextColor3 = Color3.new(1, 1, 1); cd.Text = ""; cd.Parent = black

----------------------------------------------------------------- state (pure function of t)
local function events(t)
	applyLightingState(t)
	local samSplit = t >= ORB_ZAP and t < PULL_PLUG
	local samFrozen = t >= FREEZE_INV and t < PULL_PLUG
	local samSpin = t >= SPIN_BLUR and t < FREEZE_INV

	-- Cast placements from office_v2_zones.json (dev_floor + pantry)
	local samYaw = samSpin and ((t * 720) % 360) or (t >= SHOUT_LR and t < FREEZE_INV and math.sin(t * 16) * 55 or 0)
	local samRoll = samFrozen and 180 or 0
	local samInPantry = (t >= BLINK_PANTRY and t < BOTH_ASK) and (math.floor(t * 8) % 2 == 0)
	local samAtLeo = (t >= FLICKER and t < BLINK_PANTRY) and (math.floor(t * 8) % 2 == 0)

	if samInPantry then
		put("Sam", 2, 34, 90, 0)
		ghostSam.CFrame = CFrame.new(-10, 2.5, -4)
		ghostSam.Transparency = 0.55
	elseif samAtLeo then
		put("Sam", 6, -4, -90, 0)
		ghostSam.CFrame = CFrame.new(-10, 2.5, -4)
		ghostSam.Transparency = 0.55
	else
		put("Sam", -10, -4, samYaw, samRoll)
		ghostSam.Transparency = (t >= FLICKER and t < SPIN_BLUR) and 0.65 or 1
		if t >= FLICKER and t < BLINK_PANTRY then
			ghostSam.CFrame = CFrame.new(6, 2.5, -4)
		elseif t >= BLINK_PANTRY and t < SPIN_BLUR then
			ghostSam.CFrame = CFrame.new(2, 2.5, 34)
		end
	end

	put("Leo", 10, -4, 0)
	put("Mia", -10, 6, 180)
	put("Ravi", 6, 36, 180)

	for _, n in ipairs(ALL) do
		local g = ORB_GUI[n]
		g.gui.Enabled = t < END_CARD
		if n == "Sam" and samSplit then
			g.orb.BackgroundColor3 = RED
			g.stroke.Color = RED
			g.lbl.Text = "2x !!"
			g.lbl.TextColor3 = Color3.new(1, 1, 1)
			g.gui.StudsOffset = V(math.sin(t * 18) * 0.25, 3.0, 0)
		else
			g.orb.BackgroundColor3 = g.col
			g.stroke.Color = WHITE
			g.lbl.Text = (t >= PULL_PLUG) and "1x OK" or "1x"
			g.lbl.TextColor3 = Color3.fromRGB(20, 28, 42)
			g.gui.StudsOffset = V(0, 3.0 + math.sin(t * 2) * 0.08, 0)
		end
	end

	-- 3D Split Orbs around Sam's head
	local sh = headPos("Sam")
	local spinAngle = t * (samSpin and 9 or 2.8)
	local radius = samFrozen and 0.5 or (samSpin and 3.2 or 2.0)
	splitOrbL.Position = sh + V(math.cos(spinAngle) * radius, 2.2 + math.sin(t * 6) * 0.25, math.sin(spinAngle) * radius)
	splitOrbR.Position = sh + V(-math.cos(spinAngle) * radius, 2.2 - math.sin(t * 6) * 0.25, -math.sin(spinAngle) * radius)
	local showSplit3D = (t >= RULE_SPLIT and t < MIA_DECLINE) or samSplit
	splitOrbL.Transparency = showSplit3D and 0.15 or 1
	splitOrbR.Transparency = showSplit3D and 0.15 or 1

	-- Monitor wall feedback
	if samSplit then
		wallLbl.Text = "CRITICAL: 2 OVERLAPPING CALLS\nSAM AVATAR DESYNC!"
		wallLbl.TextColor3 = RED
	elseif t >= PULL_PLUG then
		wallLbl.Text = "PLUG PULLED: 1 CALL\nSAM RESTORED"
		wallLbl.TextColor3 = TEAL
	else
		wallLbl.Text = "CALENDAR: SINGLE BLOCKS\n0 CONFLICTS"
		wallLbl.TextColor3 = TEAL
	end

	flash.BackgroundTransparency = (t >= ORB_ZAP and t < PULL_PLUG) and (0.82 + 0.14 * math.sin(t * 14) ^ 2) or 1
	banner.Visible = samSplit and t < END_CARD
	card.BackgroundTransparency = t >= END_CARD and (1 - 0.88 * easeOut((t - END_CARD) / 0.5)) or 1
	endLabel.Visible = t >= END_CARD
end

----------------------------------------------------------------- SHOTS (7 tight 9:16 shots)
local shots = {}
local function shot(t0, enter, update) table.insert(shots, {t0 = t0, enter = enter, update = update}) end

shot(L[1], function()
	play("Sam", "typing"); play("Leo", "idle"); play("Mia", "typing"); play("Ravi", "idle")
end, function(t, lt, d)
	cam.FieldOfView = 56
	setDof(22, 12, 0.18, 0.2)
	cam.CFrame = camPath(V(-10, 5.8, 17), V(-10, 5.8, 17), V(-10, 5.3, 6), V(-10, 5.3, 6), smooth(lt / d))
end)

shot(MIA_DECLINE, function()
	play("Mia", "pointing"); play("Sam", "typing")
end, function(t, lt, d)
	cam.FieldOfView = 48
	setDof(11, 6, 0.28, 0.18)
	if t < WALL_SINGLE then
		cam.CFrame = camPath(V(-10, 5.2, 6), V(-10, 5.0, 4.5), V(-10, 4.2, 6), V(-10, 4.2, -4), smooth(lt / math.max(0.1, WALL_SINGLE - MIA_DECLINE)))
	else
		local u = smooth((t - WALL_SINGLE) / math.max(0.1, SAM_ACCEPT - WALL_SINGLE))
		cam.CFrame = camPath(V(-2, 5.0, 2), V(0, 4.8, -1), V(0, 4.6, -12), V(0, 4.6, -12), u)
	end
end)

shot(SAM_ACCEPT, function()
	play("Sam", "typing")
end, function(t, lt, d)
	cam.FieldOfView = 46
	setDof(8, 4, 0.36, 0.2)
	if t >= ORB_ZAP then
		play("Sam", "shocked_recoil")
		once("static_zap", function() burst(headPos("Sam") + V(0, 2.2, 0), 45, RED, "StaticZapBurst") end)
	end
	local cf = camPath(V(-10, 5.2, 6), V(-10, 4.8, 2.5), V(-10, 4.2, -4), V(-10, 4.5, -4), smooth(lt / d))
	cam.CFrame = (t >= ORB_ZAP) and shake(cf, 0.14, t) or cf
end)

shot(FLICKER, function()
	play("Sam", "shocked_recoil"); play("Leo", "pointing")
end, function(t, lt, d)
	cam.FieldOfView = 50
	setDof(10, 5, 0.32, 0.2)
	local cf = camPath(V(-10, 5.2, 6), V(10, 5.2, 6), V(-10, 4.2, -4), V(10, 4.2, -4), smooth(lt / d))
	cam.CFrame = shake(cf, 0.12, t)
end)

shot(BLINK_PANTRY, function()
	play("Ravi", "sipping_coffee"); play("Sam", "shocked_recoil")
end, function(t, lt, d)
	cam.FieldOfView = 52
	setDof(9, 4.5, 0.34, 0.2)
	cam.CFrame = camPath(V(6, 5.0, 31), V(-12, 6.0, 41), V(0, 4.6, 35), V(4, 4.2, 30), smooth(lt / d))
end)

shot(SHOUT_LR, function()
	play("Sam", "shocked_recoil"); play("Mia", "pointing")
end, function(t, lt, d)
	cam.FieldOfView = 46
	setDof(7, 3.5, 0.42, 0.22)
	if t >= PULL_PLUG then
		play("Sam", "idle")
		once("plug_pull", function() burst(headPos("Sam") + V(0, 2.0, 0), 55, TEAL, "PlugPullBurst") end)
	end
	local amp = (t < PULL_PLUG) and 0.18 or 0
	cam.CFrame = shake(camPath(V(-10, 4.8, 3.2), V(-10, 5.0, 5.4), V(-10, 4.5, -4), V(-10, 4.5, -4), smooth(lt / d)), amp, t)
end)

shot(END_CARD, function()
	for _, n in ipairs(ALL) do play(n, "idle") end
end, function(t, lt, d)
	cam.FieldOfView = 56
	setDof(18, 10, 0.45, 0.2)
	cam.CFrame = camPath(V(-10, 5.8, 17), V(-10, 5.8, 17), V(-10, 5.3, 6), V(-10, 5.3, 6), smooth(lt / d))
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
	s.update(t, t - s.t0, math.max(0.05, d))
end)
