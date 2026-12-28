-- Ep36 "Circle Back Jackpot" cinematic (LocalScript in StarterPlayer.StarterPlayerScripts)
-- Base map: base-map/office_base_v2.rbxl | Zones: conference_room (primary), dev_floor (secondary) | Preset: normal
-- Overhead device: Spinning slot-machine reel counter (BuzzwordSlotBeacon) that ticks up per buzzword, flashes sirens at 10, trips breaker at 99.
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
local END_T = 47.354

-- Line starts (VO seconds, 16 locked lines from preview/vo_timing.json)
local L = {0.00, 4.10, 7.06, 9.92, 12.66, 15.26, 18.24, 21.06, 24.00, 26.56, 29.70, 32.72, 36.68, 39.40, 42.92, 45.94}
local LEO_STEP = L[6]    -- "On Monday, Leo stepped before the monitor wall."
local CLICK_1_3 = L[8]   -- "His counter clicked one, then jumped to three."
local CIRCLE_BK = L[9]   -- "He said, Circle back, align offline, move needles."
local CLANG_789 = L[10]  -- "Clang! Seven. Eight. Nine."
local GOLD_SIREN = L[11] -- "Gold sirens erupted straight out of Leo's hair."
local CONFETTI = L[12]   -- "Confetti blasted Ravi's monitor while ceiling lights flickered."
local SAM_EARS = L[13]   -- "Sam covered his ears inside his cubicle."
local PARADIGM = L[14]   -- "Leo yelled, Let's double-click on this paradigm shift!"
local BREAKER_99 = L[15] -- "His reel hit ninety-nine and tripped the breaker."
local END_CARD = L[16]   -- "Say what you actually mean."

local GOLD = Color3.fromRGB(255, 206, 48)
local RED = Color3.fromRGB(242, 48, 62)
local TEAL = Color3.fromRGB(48, 208, 198)
local CYAN = Color3.fromRGB(80, 215, 255)
local DARK = Color3.fromRGB(22, 24, 34)
local ALL = {"Sam", "Leo", "Mia", "Ravi"}

pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false) end)
local char = player.Character or player.CharacterAdded:Wait()
char:WaitForChild("HumanoidRootPart").Anchored = true
char:PivotTo(CFrame.new(0, -400, 400))

----------------------------------------------------------------- v2 lighting + V2DepthOfField (normal -> breaker blackout)
local function ensureEffect(cls, name)
	local ex = Lighting:FindFirstChild(name)
	if not ex then
		ex = Instance.new(cls)
		ex.Name = name
		ex.Parent = Lighting
	end
	return ex
end

local v2Bloom = ensureEffect("BloomEffect", "V2Bloom")
local v2CC = ensureEffect("ColorCorrectionEffect", "V2ColorCorrection")
local v2Dof = ensureEffect("DepthOfFieldEffect", "V2DepthOfField")
v2Dof.Enabled = true
v2Dof.NearIntensity = 0.0

local function setDof(focusDist, inFocusRadius, farIntensity)
	v2Dof.FocusDistance = focusDist
	v2Dof.InFocusRadius = inFocusRadius
	v2Dof.FarIntensity = farIntensity or 0.25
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
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(color or GOLD)
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.45), NumberSequenceKeypoint.new(1, 0)})
	e.Speed = NumberRange.new(6, 16); e.SpreadAngle = Vector2.new(180, 180); e.Lifetime = NumberRange.new(0.45, 1.0); e.Drag = 4
	e.Parent = p; e:Emit(n or 65); Debris:AddItem(p, 4 / SPEED)
end
local fired = {}
local function once(key, fn) if not fired[key] then fired[key] = true; fn() end end

-- BuzzwordSlotBeacon BillboardGui
local SLOT = {}
local function makeSlot(n, col)
	local head = C[n]:WaitForChild("Head")
	local bb = Instance.new("BillboardGui"); bb.Name = "BuzzwordSlotBeacon"; bb.Adornee = head
	bb.Size = UDim2.fromOffset(132, 86); bb.StudsOffset = V(0, 3.0, 0); bb.AlwaysOnTop = true; bb.Parent = head

	local frame = Instance.new("Frame"); frame.AnchorPoint = Vector2.new(0.5, 0.5); frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.Size = UDim2.fromOffset(108, 62); frame.BackgroundColor3 = DARK; frame.BorderSizePixel = 0; frame.Parent = bb
	Instance.new("UICorner", frame).CornerRadius = UDim.new(0.2, 0)
	local st = Instance.new("UIStroke"); st.Thickness = 4; st.Color = col; st.Parent = frame

	local num = Instance.new("TextLabel"); num.Size = UDim2.fromScale(0.92, 0.62); num.Position = UDim2.fromScale(0.04, 0.05)
	num.BackgroundTransparency = 1; num.Font = Enum.Font.GothamBlack; num.TextScaled = true; TextWrapped = true; num.TextColor3 = col; num.Text = "00"; num.Parent = frame

	local sub = Instance.new("TextLabel"); sub.Size = UDim2.fromScale(0.92, 0.3); sub.Position = UDim2.fromScale(0.04, 0.66)
	sub.BackgroundTransparency = 1; sub.Font = Enum.Font.GothamBlack; sub.TextScaled = true; TextWrapped = true; sub.TextColor3 = Color3.new(0.8, 0.85, 0.95); sub.Text = "BUZZWORDS"; sub.Parent = frame

	SLOT[n] = {gui = bb, frame = frame, stroke = st, num = num, sub = sub, col = col}
end
makeSlot("Sam", CYAN)
makeSlot("Leo", GOLD)
makeSlot("Mia", TEAL)
makeSlot("Ravi", CYAN)

-- GoldSirenSpinners twin sirens over Leo
local sirenA = Instance.new("Part"); sirenA.Name = "GoldSirenSpinners"; sirenA.Shape = Enum.PartType.Cylinder
sirenA.Anchored = true; sirenA.CanCollide = false; sirenA.Material = Enum.Material.Neon
sirenA.Size = V(0.8, 2.8, 2.8); sirenA.Color = GOLD; sirenA.Transparency = 1; sirenA.Parent = fx

-- ConfettiBlastEmitter over Ravi's dev_floor desk [10, 8, 6]
local confettiPart = Instance.new("Part"); confettiPart.Name = "ConfettiBlastEmitter"; confettiPart.Anchored = true
confettiPart.CanCollide = false; confettiPart.Transparency = 1; confettiPart.Size = V(4, 1, 4); confettiPart.Position = V(10, 9, 6); confettiPart.Parent = fx
local confettiEmit = Instance.new("ParticleEmitter"); confettiEmit.Rate = 0; confettiEmit.TimeScale = SPEED
confettiEmit.Texture = "rbxasset://textures/particles/sparkles_main.dds"
confettiEmit.Color = ColorSequence.new(GOLD, RED)
confettiEmit.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0.1)})
confettiEmit.Speed = NumberRange.new(4, 10); confettiEmit.SpreadAngle = Vector2.new(90, 90); confettiEmit.Lifetime = NumberRange.new(1.0, 2.0)
confettiEmit.Parent = confettiPart

-- BreakerBoxProp on conference_room wall [-57, 5.5, -8]
local breakerProp = Instance.new("Part"); breakerProp.Name = "BreakerBoxProp"; breakerProp.Anchored = true; breakerProp.CanCollide = false
breakerProp.Size = V(0.6, 3.4, 2.4); breakerProp.Position = V(-57, 5.5, -8); breakerProp.Color = Color3.fromRGB(58, 64, 74)
breakerProp.Material = Enum.Material.Metal; breakerProp.Parent = fx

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
endLabel.TextColor3 = Color3.new(1, 1, 1); endLabel.Text = "SAY WHAT YOU ACTUALLY MEAN."; endLabel.Visible = false; endLabel.Parent = stage

local banner = Instance.new("TextLabel"); banner.AnchorPoint = Vector2.new(0.5, 0); banner.Position = UDim2.fromScale(0.5, 0.08); banner.Size = UDim2.fromScale(0.84, 0.07)
banner.BackgroundColor3 = GOLD; banner.Font = Enum.Font.GothamBlack; banner.TextScaled = true; TextWrapped = true; banner.TextColor3 = DARK
banner.Text = "JACKPOT: 99 BUZZWORDS!"; banner.Visible = false; banner.Parent = stage
Instance.new("UICorner", banner).CornerRadius = UDim.new(0.2, 0)

local black = Instance.new("Frame"); black.Size = UDim2.fromScale(1, 1); black.BackgroundColor3 = Color3.new(0, 0, 0); black.BorderSizePixel = 0; black.ZIndex = 10; black.Visible = false; black.Parent = gui
local cd = Instance.new("TextLabel"); cd.Size = UDim2.fromScale(1, 0.25); cd.Position = UDim2.fromScale(0, 0.375); cd.BackgroundTransparency = 1; cd.Font = Enum.Font.GothamBlack
cd.TextScaled = true; TextWrapped = true; cd.TextColor3 = Color3.new(1, 1, 1); cd.Text = ""; cd.Parent = black

----------------------------------------------------------------- state (pure function of t)
local function leoDial(t)
	if t >= BREAKER_99 then return 99
	elseif t >= PARADIGM then return 42
	elseif t >= GOLD_SIREN then return 10
	elseif t >= CLANG_789 then return (t > CLANG_789 + 1.8) and 9 or ((t > CLANG_789 + 0.9) and 8 or 7)
	elseif t >= CIRCLE_BK then return 5
	elseif t >= CLICK_1_3 then return (t > CLICK_1_3 + 1.2) and 3 or 1
	elseif t >= LEO_STEP then return 1
	end
	return 0
end

local function events(t)
	local count = leoDial(t)
	local sirenOn = t >= GOLD_SIREN and t < BREAKER_99
	local breakerTripped = t >= BREAKER_99

	-- Lighting preset normal, flickering during confetti, tripping to blackout at 99
	if breakerTripped then
		Lighting.ClockTime = 22.0; Lighting.Brightness = 0.25; Lighting.ExposureCompensation = -0.7
		Lighting.Ambient = Color3.fromRGB(28, 30, 42); v2Bloom.Intensity = 0.45
		v2CC.TintColor = Color3.fromRGB(170, 185, 220)
	elseif t >= CONFETTI then
		local flick = (math.sin(t * 26) > 0)
		Lighting.ClockTime = 14.5; Lighting.Brightness = flick and 2.4 or 0.9; Lighting.ExposureCompensation = 0.05
		Lighting.Ambient = Color3.fromRGB(90, 96, 110); v2Bloom.Intensity = 0.45
		v2CC.TintColor = Color3.fromRGB(255, 252, 246)
	else
		Lighting.ClockTime = 14.5; Lighting.Brightness = 2.4; Lighting.ExposureCompensation = 0.1
		Lighting.Ambient = Color3.fromRGB(90, 96, 110); Lighting.OutdoorAmbient = Color3.fromRGB(110, 120, 140)
		v2Bloom.Intensity = 0.25; v2CC.TintColor = Color3.fromRGB(255, 252, 246)
	end

	-- Exact office_v2_zones.json conference_room (Leo/Mia) + dev_floor (Sam/Ravi)
	put("Leo", -48, -8, 180)
	put("Mia", -38, 4, -90)
	put("Sam", -10, -4, 0)
	put("Ravi", 10, 6, 180)

	for _, n in ipairs(ALL) do
		local s = SLOT[n]
		if n == "Leo" then
			s.num.Text = string.format("%02d", count)
			local c = breakerTripped and RED or (sirenOn and ((math.sin(t * 18) > 0) and GOLD or RED) or GOLD)
			s.stroke.Color = c; s.num.TextColor3 = c
			s.sub.Text = breakerTripped and "BREAKER!" or (sirenOn and "JACKPOT!" or "BUZZWORDS")
		elseif n == "Mia" then
			s.num.Text = "00"; s.stroke.Color = TEAL; s.num.TextColor3 = TEAL; s.sub.Text = "PLAIN ENG"
		elseif n == "Sam" then
			s.num.Text = "01"; s.stroke.Color = CYAN; s.num.TextColor3 = CYAN; s.sub.Text = "CLIENT"
		else
			s.num.Text = "00"; s.stroke.Color = CYAN; s.num.TextColor3 = CYAN; s.sub.Text = "QUIET"
		end
	end

	sirenA.Transparency = sirenOn and 0.1 or 1
	if sirenOn then
		local lp = headPos("Leo") + V(0, 3.6, 0)
		sirenA.CFrame = CFrame.new(lp) * CFrame.Angles(0, t * 8, math.rad(90))
	end

	confettiEmit.Rate = (t >= CONFETTI and t < SAM_EARS) and 45 or 0
	banner.Visible = (t >= GOLD_SIREN and t < END_CARD)
	banner.Text = breakerTripped and "99! BREAKER TRIPPED!" or "JACKPOT: SIRENS AT 10!"
	banner.BackgroundColor3 = breakerTripped and RED or GOLD

	card.BackgroundTransparency = t >= END_CARD and (1 - 0.88 * easeOut((t - END_CARD) / 0.5)) or 1
	endLabel.Visible = t >= END_CARD
end

----------------------------------------------------------------- 7 SHOTS (exact office_v2_zones.json coordinates + V2DepthOfField)
local shots = {}
local function shot(t0, enter, update) table.insert(shots, {t0 = t0, enter = enter, update = update}) end

-- Shot 1: 01_HOOK (conference_room.wide -> dev_floor.wide)
shot(L[1], function()
	play("Mia", "idle"); play("Sam", "typing"); play("Ravi", "typing"); play("Leo", "idle")
end, function(t, lt, d)
	local u = smooth(lt / d)
	cam.FieldOfView = 54
	cam.CFrame = camPath(V(-32, 6.2, 10), V(-10, 5.8, 17), V(-44, 4.2, -2), V(-10, 5.3, 6), u)
	setDof(18, 12, 0.24)
end)

-- Shot 2: 02_RULE (conference_room.medium_presenter [-35,5.2,4], look_at Leo [-48,4.5,-8])
shot(L[6], function()
	play("Leo", "pointing")
end, function(t, lt, d)
	local u = smooth(lt / d)
	cam.FieldOfView = lerp(48, 44, u)
	cam.CFrame = camPath(V(-35, 5.2, 4), V(-39, 5.0, 0), V(-48, 4.5, -8), V(-48, 4.6, -8), u)
	setDof(lerp(16, 12, u), 7, 0.34)
end)

-- Shot 3: 03_INCITING (conference_room.over_shoulder [-33,5.0,-4] -> [-40,4.9,-4])
shot(L[9], function()
	play("Leo", "pointing"); play("Mia", "facepalm")
end, function(t, lt, d)
	local u = smooth(lt / d)
	cam.FieldOfView = 44
	cam.CFrame = camPath(V(-33, 5.0, -4), V(-40, 4.9, -4), V(-48, 4.8, -8), V(-48, 5.0, -8), u)
	setDof(lerp(11, 8, u), 5, 0.42)
end)

-- Shot 4: 04_ESCALATE_A (GoldSirenSpinners -> whip-pan to dev_floor.medium_leo / Ravi monitor confetti)
shot(L[11], function()
	play("Leo", "idle"); play("Ravi", "shocked_recoil")
end, function(t, lt, d)
	local lp = headPos("Leo")
	local rp = headPos("Ravi")
	local amp = 0.25 * (1 - smooth(lt / 0.6))
	cam.FieldOfView = 52
	if t < CONFETTI then
		cam.CFrame = shake(camPath(V(-35, 5.2, 4), V(-41, 5.2, -1), lp + V(0, 1.5, 0), lp + V(0, 1.5, 0), smooth(lt / 2.8)), amp, t)
		setDof(10, 6, 0.34)
		if t >= GOLD_SIREN then once("gold_siren", function() burst(lp + V(0, 3.2, 0), 65, GOLD, "JackpotSirenBurst") end) end
	else
		cam.CFrame = camPath(V(6, 5.2, 12), V(10, 5.2, 14), rp + V(0, 0.8, 0), rp + V(0, 0.8, 0), smooth((t - CONFETTI) / 3.2))
		setDof(10, 6, 0.34)
	end
end)

-- Shot 5: 04_ESCALATE_B (dev_floor.medium_sam [-10,5.2,6] -> [-12,4.8,2])
shot(L[13], function()
	play("Sam", "facepalm")
end, function(t, lt, d)
	local u = smooth(lt / d)
	cam.FieldOfView = 46
	cam.CFrame = camPath(V(-10, 5.2, 6), V(-12, 4.8, 2), V(-10, 4.4, -4), V(-10, 4.4, -4), u)
	setDof(8, 5, 0.38)
end)

-- Shot 6: 05_CLIMAX (conference_room.closeup_table [-42,4.6,8] -> [-44,4.8,1], reel 99 & BreakerBoxProp)
shot(L[14], function()
	play("Leo", "shocked_recoil")
end, function(t, lt, d)
	local u = smooth(lt / d)
	cam.FieldOfView = 48
	cam.CFrame = camPath(V(-42, 4.6, 8), V(-44, 4.8, 1), V(-48, 4.6, -8), V(-52, 5.0, -8), u)
	setDof(10, 6, 0.42)
	if t >= BREAKER_99 then once("breaker_trip", function() burst(V(-56, 5.5, -8), 70, AMBER, "BreakerTripBurst") end) end
end)

-- Shot 7: 06_ENDCARD (conference_room.wide centered lockoff, upper-middle safe band)
shot(L[16], function()
	for _, n in ipairs(ALL) do play(n, "idle") end
end, function(t, lt, d)
	local u = smooth(lt / d)
	cam.FieldOfView = 54
	cam.CFrame = camPath(V(-32, 6.2, 10), V(-29, 7.2, 13), V(-44, 4.2, -2), V(-44, 4.2, -2), u)
	setDof(20, 14, 0.25)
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
