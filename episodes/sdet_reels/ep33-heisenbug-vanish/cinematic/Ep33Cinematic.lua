-- Ep33 "The Heisenbug Vanish" cinematic (LocalScript in StarterPlayer.StarterPlayerScripts)
-- Base map: base-map/office_base_v2.rbxl | Zones: dev_floor (primary), pantry (secondary) | Preset: dim_focus
-- Overhead device: Floating radar screen (RadarBeacon) with blinking red bug blips that vanish when a debugger gets close.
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
local END_T = 52.175

-- Line starts (VO seconds, 16 locked lines from preview/vo_timing.json)
local L = {0.00, 3.78, 7.70, 10.98, 13.86, 17.02, 19.28, 22.48, 26.44, 30.16, 32.84, 35.66, 39.72, 42.96, 46.58, 49.58}
local RAVI_CRASH = L[4]   -- "Ravi runs his payment script, and it crashes."
local GIANT_BLIP = L[5]   -- "A giant red blip screams above spiky hair."
local ATTACH_DBG = L[7]   -- "I attach the debugger behind his cubicle chair."
local BLIP_VANISH = L[8]  -- "Instantly, the blinking red radar blip vanishes completely."
local WALK_PANTRY = L[11] -- "I unplug the debugger and walk toward pantry."
local FIVE_BLIPS = L[12]  -- "Three steps away, five red blips explode onscreen."
local LEO_LAUGHS = L[13]  -- "Leo laughs, The debugger slowed it past the race!"
local SWAP_LOGS = L[14]   -- "I swap heavy breakpoints for lightweight timestamp logs."
local TIMING_LIT = L[15]  -- "The hidden timing bug lights up crystal clear."
local END_CARD = L[16]    -- "Inspecting timing changes timing bugs."

local RED = Color3.fromRGB(242, 48, 62)
local CYAN = Color3.fromRGB(64, 210, 245)
local GREEN = Color3.fromRGB(76, 232, 148)
local AMBER = Color3.fromRGB(255, 196, 64)
local DARK = Color3.fromRGB(18, 22, 32)
local ALL = {"Sam", "Leo", "Mia", "Ravi"}

pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false) end)
local char = player.Character or player.CharacterAdded:Wait()
char:WaitForChild("HumanoidRootPart").Anchored = true
char:PivotTo(CFrame.new(0, -400, 400))

----------------------------------------------------------------- v2 lighting + V2DepthOfField
local function ensureEffect(cls, name)
	local ex = Lighting:FindFirstChild(name)
	if not ex then
		ex = Instance.new(cls)
		ex.Name = name
		ex.Parent = Lighting
	end
	return ex
end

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
v2Dof.NearIntensity = 0.0

local function setDof(focusDist, inFocusRadius, farIntensity)
	v2Dof.FocusDistance = focusDist
	v2Dof.InFocusRadius = inFocusRadius
	v2Dof.FarIntensity = farIntensity or 0.38
end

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
	local e = Instance.new("ParticleEmitter"); e.Rate = 0; e.TimeScale = SPEED; e.LightEmission = 0.9
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(color or RED)
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 0)})
	e.Speed = NumberRange.new(6, 14); e.SpreadAngle = Vector2.new(180, 180); e.Lifetime = NumberRange.new(0.45, 0.95); e.Drag = 4
	e.Parent = p; e:Emit(n or 55); Debris:AddItem(p, 4 / SPEED)
end
local fired = {}
local function once(key, fn) if not fired[key] then fired[key] = true; fn() end end

-- Overhead RadarBeacon BillboardGui per cast member
local RADAR = {}
local function makeRadar(n, baseCol)
	local head = C[n]:WaitForChild("Head")
	local bb = Instance.new("BillboardGui"); bb.Name = "RadarBeacon"; bb.Adornee = head
	bb.Size = UDim2.fromOffset(136, 98); bb.StudsOffset = V(0, 3.0, 0); bb.AlwaysOnTop = true; bb.Parent = head

	local frame = Instance.new("Frame"); frame.AnchorPoint = Vector2.new(0.5, 0.5); frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.Size = UDim2.fromOffset(112, 74); frame.BackgroundColor3 = DARK; frame.BorderSizePixel = 0; frame.Parent = bb
	Instance.new("UICorner", frame).CornerRadius = UDim.new(0.18, 0)
	local st = Instance.new("UIStroke"); st.Thickness = 4; st.Color = baseCol; st.Parent = frame

	local title = Instance.new("TextLabel"); title.Size = UDim2.fromScale(0.92, 0.36); title.Position = UDim2.fromScale(0.04, 0.08)
	title.BackgroundTransparency = 1; title.Font = Enum.Font.GothamBlack; title.TextScaled = true; TextWrapped = true; title.TextColor3 = baseCol; title.Text = "RADAR OK"; title.Parent = frame

	local blip = Instance.new("TextLabel"); blip.Size = UDim2.fromScale(0.92, 0.48); blip.Position = UDim2.fromScale(0.04, 0.46)
	blip.BackgroundTransparency = 1; blip.Font = Enum.Font.GothamBlack; blip.TextScaled = true; TextWrapped = true; blip.TextColor3 = GREEN; blip.Text = "0 BLIPS"; blip.Parent = frame

	RADAR[n] = {gui = bb, frame = frame, stroke = st, title = title, blip = blip, col = baseCol}
end
makeRadar("Sam", CYAN)
makeRadar("Leo", AMBER)
makeRadar("Mia", CYAN)
makeRadar("Ravi", CYAN)

-- DebuggerTetherProp (glowing cyan beam linking Mia to Ravi when attached)
local tetherProp = Instance.new("Part"); tetherProp.Name = "DebuggerTetherProp"; tetherProp.Anchored = true; tetherProp.CanCollide = false
tetherProp.Material = Enum.Material.Neon; tetherProp.Color = CYAN; tetherProp.Size = V(0.24, 0.24, 1); tetherProp.Transparency = 1; tetherProp.Parent = fx

-- PaymentCrashMonitorProp (dev_floor monitor wall prop at [0, 5.2, -12])
local monProp = Instance.new("Part"); monProp.Name = "PaymentCrashMonitorProp"; monProp.Anchored = true; monProp.CanCollide = false
monProp.Size = V(9.5, 4.8, 0.35); monProp.Position = V(0, 5.2, -12); monProp.Color = DARK; monProp.Material = Enum.Material.SmoothPlastic
monProp.Transparency = 0.08; monProp.Parent = fx
local monSG = Instance.new("SurfaceGui"); monSG.Face = Enum.NormalId.Front; monSG.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
monSG.PixelsPerStud = 48; monSG.Enabled = true; monSG.Parent = monProp
local monLbl = Instance.new("TextLabel"); monLbl.Size = UDim2.fromScale(1, 1); monLbl.BackgroundColor3 = DARK; monLbl.Font = Enum.Font.GothamBlack
monLbl.TextScaled = true; TextWrapped = true; monLbl.TextColor3 = CYAN; monLbl.Text = "PAYMENTS: IDLE"; monLbl.Parent = monSG

-- TimestampLogBadgeProp (lightweight log readout near Mia)
local logBadge = Instance.new("Part"); logBadge.Name = "TimestampLogBadgeProp"; logBadge.Anchored = true; logBadge.CanCollide = false
logBadge.Size = V(4.2, 2.2, 0.2); logBadge.Position = V(-6, 4.8, 2); logBadge.Color = Color3.fromRGB(16, 40, 28)
logBadge.Material = Enum.Material.Neon; logBadge.Transparency = 1; logBadge.Parent = fx
local logSG = Instance.new("SurfaceGui"); logSG.Face = Enum.NormalId.Front; logSG.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
logSG.PixelsPerStud = 55; logSG.Enabled = false; logSG.Parent = logBadge
local logLbl = Instance.new("TextLabel"); logLbl.Size = UDim2.fromScale(1, 1); logLbl.BackgroundColor3 = Color3.fromRGB(14, 34, 24)
logLbl.Font = Enum.Font.GothamBlack; logLbl.TextScaled = true; TextWrapped = true; logLbl.TextColor3 = GREEN; logLbl.Text = "[TS 0.002ms]\nRACE FOUND"; logLbl.Parent = logSG

----------------------------------------------------------------- GUI (9:16 stage + upper-middle end-card safe band)
local gui = Instance.new("ScreenGui"); gui.IgnoreGuiInset = true; gui.ResetOnSpawn = false; gui.DisplayOrder = 10
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; gui.Parent = player.PlayerGui

local flash = Instance.new("Frame"); flash.Size = UDim2.fromScale(1, 1); flash.BackgroundColor3 = RED; flash.BackgroundTransparency = 1
flash.BorderSizePixel = 0; flash.ZIndex = 1; flash.Parent = gui

local card = Instance.new("Frame"); card.Size = UDim2.fromScale(1, 1); card.BackgroundColor3 = Color3.new(0, 0, 0); card.BackgroundTransparency = 1
card.BorderSizePixel = 0; card.ZIndex = 2; card.Parent = gui

local stage = Instance.new("Frame"); stage.AnchorPoint = Vector2.new(0.5, 0.5); stage.Position = UDim2.fromScale(0.5, 0.5)
stage.Size = UDim2.fromScale(1, 1); stage.BackgroundTransparency = 1; stage.ZIndex = 3; stage.Parent = gui
local ar = Instance.new("UIAspectRatioConstraint"); ar.AspectRatio = 9 / 16; ar.Parent = stage

local endLabel = Instance.new("TextLabel")
endLabel.AnchorPoint = Vector2.new(0.5, 0.5); endLabel.Position = UDim2.fromScale(0.5, 0.24); endLabel.Size = UDim2.fromScale(0.88, 0.16)
endLabel.BackgroundTransparency = 1; endLabel.Font = Enum.Font.GothamBlack; endLabel.TextScaled = true; TextWrapped = true
endLabel.TextColor3 = Color3.new(1, 1, 1); endLabel.Text = "INSPECTING TIMING CHANGES TIMING BUGS."; endLabel.Visible = false; endLabel.Parent = stage

local banner = Instance.new("TextLabel"); banner.AnchorPoint = Vector2.new(0.5, 0); banner.Position = UDim2.fromScale(0.5, 0.08); banner.Size = UDim2.fromScale(0.84, 0.07)
banner.BackgroundColor3 = RED; banner.Font = Enum.Font.GothamBlack; banner.TextScaled = true; TextWrapped = true; banner.TextColor3 = Color3.new(1, 1, 1)
banner.Text = "HEISENBUG: 5 BLIPS!"; banner.Visible = false; banner.Parent = stage
Instance.new("UICorner", banner).CornerRadius = UDim.new(0.2, 0)

local black = Instance.new("Frame"); black.Size = UDim2.fromScale(1, 1); black.BackgroundColor3 = Color3.new(0, 0, 0); black.BorderSizePixel = 0; black.ZIndex = 10; black.Visible = false; black.Parent = gui
local cd = Instance.new("TextLabel"); cd.Size = UDim2.fromScale(1, 0.25); cd.Position = UDim2.fromScale(0, 0.375); cd.BackgroundTransparency = 1; cd.Font = Enum.Font.GothamBlack
cd.TextScaled = true; TextWrapped = true; cd.TextColor3 = Color3.new(1, 1, 1); cd.Text = ""; cd.Parent = black

----------------------------------------------------------------- state (pure function of t)
local function updateRadars(t)
	local pulse = math.sin(t * 14) > 0
	for _, n in ipairs(ALL) do
		local r = RADAR[n]
		if n == "Ravi" then
			if t >= TIMING_LIT then
				r.stroke.Color = GREEN; r.title.TextColor3 = GREEN; r.title.Text = "LOGGED!"
				r.blip.TextColor3 = AMBER; r.blip.Text = "RACE @ T+4ms"
			elseif t >= FIVE_BLIPS then
				local c = pulse and RED or AMBER
				r.stroke.Color = c; r.title.TextColor3 = c; r.title.Text = "CRITICAL!"
				r.blip.TextColor3 = c; r.blip.Text = "5 RED BLIPS"
			elseif t >= BLIP_VANISH then
				r.stroke.Color = GREEN; r.title.TextColor3 = GREEN; r.title.Text = "DEBUGGER ON"
				r.blip.TextColor3 = GREEN; r.blip.Text = "0 ERRORS"
			elseif t >= RAVI_CRASH then
				local c = pulse and RED or Color3.fromRGB(255, 110, 110)
				r.stroke.Color = c; r.title.TextColor3 = c; r.title.Text = "CRASH!"
				r.blip.TextColor3 = c; r.blip.Text = (t >= GIANT_BLIP) and "GIANT BLIP!" or "1 RED BLIP"
			else
				r.stroke.Color = CYAN; r.title.TextColor3 = CYAN; r.title.Text = "RADAR OK"
				r.blip.TextColor3 = GREEN; r.blip.Text = "SCANNING"
			end
		elseif n == "Mia" then
			r.stroke.Color = (t >= ATTACH_DBG and t < WALK_PANTRY) and CYAN or GREEN
			r.title.TextColor3 = r.stroke.Color
			r.title.Text = (t >= SWAP_LOGS) and "TS LOGS" or ((t >= ATTACH_DBG and t < WALK_PANTRY) and "DEBUGGER" or "QA RADAR")
			r.blip.Text = (t >= TIMING_LIT) and "LOCKED" or "ACTIVE"
			r.blip.TextColor3 = CYAN
		else
			r.stroke.Color = r.col; r.title.TextColor3 = r.col; r.title.Text = "RADAR OK"
			r.blip.Text = "CLEAN"; r.blip.TextColor3 = GREEN
		end
	end
end

local function events(t)
	updateRadars(t)

	-- Exact office_v2_zones.json dev_floor cast_slots + Mia walking toward pantry
	put("Sam", -10, -4, 0)
	put("Leo", 10, -4, 0)
	put("Ravi", 10, 6, 180)

	local miaX, miaZ, miaYaw = -10, 6, 180
	if t >= WALK_PANTRY and t < LEO_LAUGHS then
		local u = smooth((t - WALK_PANTRY) / 2.6)
		miaX = lerp(4, -4, u)
		miaZ = lerp(6, 30, u)
		miaYaw = 0
	elseif t >= ATTACH_DBG and t < WALK_PANTRY then
		local u = smooth((t - ATTACH_DBG) / 1.2)
		miaX = lerp(-10, 4, u)
		miaZ = 6
		miaYaw = -90
	elseif t >= SWAP_LOGS then
		miaX = 2
		miaZ = 6
		miaYaw = -90
	end
	put("Mia", miaX, miaZ, miaYaw)

	-- Debugger tether between Mia and Ravi while attached
	local tetherOn = t >= ATTACH_DBG and t < WALK_PANTRY
	tetherProp.Transparency = tetherOn and 0.15 or 1
	if tetherOn then
		local p0 = headPos("Mia") + V(0, -0.5, 0)
		local p1 = headPos("Ravi") + V(0, -0.5, 0)
		tetherProp.Size = V(0.22, 0.22, (p1 - p0).Magnitude)
		tetherProp.CFrame = CFrame.lookAt(p0:Lerp(p1, 0.5), p1)
	end

	-- Monitor wall readout
	if t >= TIMING_LIT then
		monLbl.Text = "TIMESTAMP LOGS:\nRACE DETECTED @ 4ms"; monLbl.TextColor3 = GREEN
	elseif t >= FIVE_BLIPS then
		monLbl.Text = "PAYMENT SCRIPT:\n5X RACE CRASH!"; monLbl.TextColor3 = RED
	elseif t >= BLIP_VANISH then
		monLbl.Text = "DEBUGGER ATTACHED:\n0 ERRORS (?)"; monLbl.TextColor3 = GREEN
	elseif t >= RAVI_CRASH then
		monLbl.Text = "PAYMENT SCRIPT:\nCRASH DETECTED"; monLbl.TextColor3 = RED
	else
		monLbl.Text = "DEV_FLOOR RADAR:\nALL CLEAR"; monLbl.TextColor3 = CYAN
	end

	local logsOn = t >= SWAP_LOGS and t < END_CARD
	logBadge.Transparency = logsOn and 0.12 or 1
	logSG.Enabled = logsOn

	flash.BackgroundTransparency = (t >= FIVE_BLIPS and t < LEO_LAUGHS) and (0.72 + 0.2 * math.sin(t * 14) ^ 2) or 1
	banner.Visible = (t >= FIVE_BLIPS and t < SWAP_LOGS)
	card.BackgroundTransparency = t >= END_CARD and (1 - 0.88 * easeOut((t - END_CARD) / 0.5)) or 1
	endLabel.Visible = t >= END_CARD
end

----------------------------------------------------------------- 7 SHOTS (exact office_v2_zones.json coordinates + V2DepthOfField)
local shots = {}
local function shot(t0, enter, update) table.insert(shots, {t0 = t0, enter = enter, update = update}) end

-- Shot 1: 01_HOOK (dev_floor.wide [0,7.5,20] -> [0,6.0,14], look_at [0,4.2,-4])
shot(L[1], function()
	play("Sam", "typing"); play("Leo", "idle"); play("Mia", "typing"); play("Ravi", "typing")
end, function(t, lt, d)
	local u = smooth(lt / d)
	cam.FieldOfView = lerp(54, 50, u)
	cam.CFrame = camPath(V(-10, 5.8, 17), V(0, 6.0, 14), V(-10, 5.3, 6), V(-10, 5.3, 6), u)
	setDof(lerp(24, 18, u), 14, 0.34)
end)

-- Shot 2: 02_RULE (dev_floor.medium_leo [10,5.2,6] -> [6,5.0,12], look_at Ravi)
shot(L[4], function()
	play("Ravi", "shocked_recoil"); play("Mia", "pointing")
end, function(t, lt, d)
	local u = smooth(lt / d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 48
	cam.CFrame = camPath(V(10, 5.2, 14), V(6, 5.0, 12), rp + V(0, 0.8, 0), rp + V(0, 1.0, 0), u)
	setDof(9, 6, 0.42)
end)

-- Shot 3: 03_INCITING (dev_floor.closeup_monitor -> Mia & Ravi debugger tether)
shot(L[7], function()
	play("Mia", "pointing"); play("Ravi", "idle")
end, function(t, lt, d)
	local u = smooth(lt / d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 44
	cam.CFrame = camPath(V(0, 4.8, 12), V(5.5, 5.0, 11.5), rp + V(0, 0.8, 0), V(0, 4.6, -12), u * 0.35)
	setDof(7, 5, 0.45)
end)

-- Shot 4: 04_ESCALATE_A (dev_floor -> pantry.wide [-14,6.5,42], look_at [4,4.2,30])
shot(L[10], function()
	play("Ravi", "facepalm"); play("Mia", "walk")
end, function(t, lt, d)
	local u = smooth(lt / d)
	local mp = headPos("Mia")
	cam.FieldOfView = 52
	if t < WALK_PANTRY then
		cam.CFrame = camPath(V(6, 5.0, 13), V(4, 5.2, 15), headPos("Ravi") + V(0, 0.6, 0), mp, u)
		setDof(9, 6, 0.38)
	else
		cam.CFrame = camPath(V(-12, 6.0, 41), V(-8, 5.8, 38), mp + V(0, 0.5, 0), V(4, 4.2, 30), u)
		setDof(13, 8, 0.36)
	end
end)

-- Shot 5: 04_ESCALATE_B (whip-pan back to dev_floor Ravi's 5 red blips exploding)
shot(L[12], function()
	play("Ravi", "shocked_recoil"); play("Mia", "idle")
end, function(t, lt, d)
	local u = smooth(lt / d)
	local rp = headPos("Ravi")
	local amp = 0.24 * (1 - smooth(lt / 0.65))
	cam.FieldOfView = 50
	cam.CFrame = shake(camPath(V(6, 5.0, 31), V(10, 4.8, 13), rp + V(0, 1.2, 0), rp + V(0, 1.4, 0), easeOut(lt / 0.45)), amp, t)
	setDof(10, 6, 0.42)
	if t >= FIVE_BLIPS then once("five_blips", function() burst(rp + V(0, 3.0, 0), 65, RED, "RadarBlipExplodeBurst") end) end
end)

-- Shot 6: 05_CLIMAX (Leo laughing at [10,0,-4,0] -> Mia timestamp logs)
shot(L[13], function()
	play("Leo", "idle"); play("Mia", "typing")
end, function(t, lt, d)
	cam.FieldOfView = 46
	if t < SWAP_LOGS then
		local lp = headPos("Leo")
		cam.CFrame = camPath(V(10, 5.2, 6), V(10, 5.0, 3), lp + V(0, 0.5, 0), lp + V(0, 0.6, 0), smooth(lt / 3.0))
		setDof(10, 6, 0.40)
	else
		cam.CFrame = camPath(V(0, 4.8, 10), V(0, 4.8, -1), V(-4, 4.6, 2), V(0, 4.6, -12), smooth((t - SWAP_LOGS) / 3.5))
		setDof(11, 6, 0.44)
		if t >= TIMING_LIT then once("timing_lit", function() burst(headPos("Ravi") + V(0, 3.0, 0), 50, GREEN, "TimestampRevealBurst") end) end
	end
end)

-- Shot 7: 06_ENDCARD (dev_floor.wide centered lockoff, upper-middle safe band)
shot(L[16], function()
	for _, n in ipairs(ALL) do play(n, "idle") end
end, function(t, lt, d)
	local u = smooth(lt / d)
	cam.FieldOfView = 54
	cam.CFrame = camPath(V(-10, 5.8, 17), V(0, 8.2, 22), V(-10, 5.3, 6), V(-10, 5.3, 6), u)
	setDof(24, 16, 0.30)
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
