-- Ep37 "The Broken Decline Shield" cinematic (LocalScript in StarterPlayer.StarterPlayerScripts)
-- Base map: base-map/office_base_v2.rbxl | Zones: conference_room (primary), pantry (secondary) | Preset: dim_focus
-- Overhead device: Glowing translucent RSVP shield (RSVPShieldBeacon) that cracks purple and shatters on Mandatory Optional invites.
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
local END_T = 50.853

-- Line starts (VO seconds, 16 locked lines from preview/vo_timing.json)
local L = {0.00, 3.94, 7.52, 10.38, 13.50, 15.94, 19.28, 23.66, 26.58, 29.80, 32.98, 35.94, 39.08, 41.94, 45.04, 48.68}
local SHADOWS_WL = L[6]  -- "Until Friday, when shadows crossed the monitor wall."
local INVITE_OPT = L[7]  -- "Leo sent an invite marked Mandatory, Optional Attendance."
local SAM_CRACK = L[9]   -- "Suddenly, purple cracks split down his blue shield."
local RAVI_FRDG = L[10]  -- "Ravi's barrier shattered into pixels by the fridge."
local MIA_EXPL = L[11]   -- "Mia braced her keyboard as her shield exploded."
local RED_BEAM = L[12]   -- "A red beam dragged four chairs toward Leo."
local LEO_MARKER = L[13] -- "He waited calmly holding a whiteboard marker."
local END_CARD = L[16]   -- "Optional never really means optional."

local BLUE = Color3.fromRGB(64, 168, 255)
local PURPLE = Color3.fromRGB(186, 72, 255)
local RED = Color3.fromRGB(242, 48, 62)
local DARK = Color3.fromRGB(20, 24, 36)
local ALL = {"Sam", "Leo", "Mia", "Ravi"}

pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false) end)
local char = player.Character or player.CharacterAdded:Wait()
char:WaitForChild("HumanoidRootPart").Anchored = true
char:PivotTo(CFrame.new(0, -400, 400))

----------------------------------------------------------------- v2 lighting + V2DepthOfField (dim_focus)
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
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(color or PURPLE)
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 0)})
	e.Speed = NumberRange.new(6, 15); e.SpreadAngle = Vector2.new(180, 180); e.Lifetime = NumberRange.new(0.45, 1.0); e.Drag = 4
	e.Parent = p; e:Emit(n or 65); Debris:AddItem(p, 4 / SPEED)
end
local fired = {}
local function once(key, fn) if not fired[key] then fired[key] = true; fn() end end

-- RSVPShieldBeacon BillboardGui
local SHIELD = {}
local function makeShield(n)
	local head = C[n]:WaitForChild("Head")
	local bb = Instance.new("BillboardGui"); bb.Name = "RSVPShieldBeacon"; bb.Adornee = head
	bb.Size = UDim2.fromOffset(132, 92); bb.StudsOffset = V(0, 3.0, 0); bb.AlwaysOnTop = true; bb.Parent = head

	local frame = Instance.new("Frame"); frame.AnchorPoint = Vector2.new(0.5, 0.5); frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.Size = UDim2.fromOffset(102, 68); frame.BackgroundColor3 = DARK; frame.BackgroundTransparency = 0.18
	frame.BorderSizePixel = 0; frame.Parent = bb
	Instance.new("UICorner", frame).CornerRadius = UDim.new(0.28, 0)
	local st = Instance.new("UIStroke"); st.Thickness = 4; st.Color = BLUE; st.Parent = frame

	local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.fromScale(0.92, 0.8); lbl.Position = UDim2.fromScale(0.04, 0.1)
	lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.GothamBlack; lbl.TextScaled = true; TextWrapped = true; lbl.TextColor3 = BLUE; lbl.Text = "DECLINED"; lbl.Parent = frame

	SHIELD[n] = {gui = bb, frame = frame, stroke = st, lbl = lbl}
end
for _, n in ipairs(ALL) do makeShield(n) end

-- MandatoryOptionalHoloProp in conference_room above Leo [-48, 6.2, -8]
local holoProp = Instance.new("Part"); holoProp.Name = "MandatoryOptionalHoloProp"; holoProp.Anchored = true; holoProp.CanCollide = false
holoProp.Size = V(5.2, 2.8, 0.2); holoProp.Position = V(-48, 6.2, -6); holoProp.Color = PURPLE
holoProp.Material = Enum.Material.Neon; holoProp.Transparency = 1; holoProp.Parent = fx
local holoSG = Instance.new("SurfaceGui"); holoSG.Face = Enum.NormalId.Front; holoSG.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
holoSG.PixelsPerStud = 50; holoSG.Enabled = false; holoSG.Parent = holoProp
local holoLbl = Instance.new("TextLabel"); holoLbl.Size = UDim2.fromScale(1, 1); holoLbl.BackgroundColor3 = Color3.fromRGB(36, 14, 52)
holoLbl.Font = Enum.Font.GothamBlack; holoLbl.TextScaled = true; TextWrapped = true; holoLbl.TextColor3 = Color3.new(1, 1, 1)
holoLbl.Text = "INVITE:\nMANDATORY (OPTIONAL)"; holoLbl.Parent = holoSG

-- TractorBeamLine pulling cast toward conference_room
local beamLine = Instance.new("Part"); beamLine.Name = "TractorBeamLine"; beamLine.Anchored = true; beamLine.CanCollide = false
beamLine.Material = Enum.Material.Neon; beamLine.Color = RED; beamLine.Size = V(0.35, 0.35, 1); beamLine.Transparency = 1; beamLine.Parent = fx

-- WhiteboardMarkerProp near Leo in conference_room
local markerProp = Instance.new("Part"); markerProp.Name = "WhiteboardMarkerProp"; markerProp.Anchored = true; markerProp.CanCollide = false
markerProp.Size = V(0.22, 1.1, 0.22); markerProp.Color = RED; markerProp.Material = Enum.Material.Neon
markerProp.Transparency = 1; markerProp.Parent = fx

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
endLabel.TextColor3 = Color3.new(1, 1, 1); endLabel.Text = "OPTIONAL NEVER REALLY MEANS OPTIONAL."; endLabel.Visible = false; endLabel.Parent = stage

local banner = Instance.new("TextLabel"); banner.AnchorPoint = Vector2.new(0.5, 0); banner.Position = UDim2.fromScale(0.5, 0.08); banner.Size = UDim2.fromScale(0.84, 0.07)
banner.BackgroundColor3 = PURPLE; banner.Font = Enum.Font.GothamBlack; banner.TextScaled = true; TextWrapped = true; banner.TextColor3 = Color3.new(1, 1, 1)
banner.Text = "MANDATORY: OPTIONAL ATTENDANCE"; banner.Visible = false; banner.Parent = stage
Instance.new("UICorner", banner).CornerRadius = UDim.new(0.2, 0)

local black = Instance.new("Frame"); black.Size = UDim2.fromScale(1, 1); black.BackgroundColor3 = Color3.new(0, 0, 0); black.BorderSizePixel = 0; black.ZIndex = 10; black.Visible = false; black.Parent = gui
local cd = Instance.new("TextLabel"); cd.Size = UDim2.fromScale(1, 0.25); cd.Position = UDim2.fromScale(0, 0.375); cd.BackgroundTransparency = 1; cd.Font = Enum.Font.GothamBlack
cd.TextScaled = true; TextWrapped = true; cd.TextColor3 = Color3.new(1, 1, 1); cd.Text = ""; cd.Parent = black

----------------------------------------------------------------- state (pure function of t)
local function updateShields(t)
	for _, n in ipairs(ALL) do
		local s = SHIELD[n]
		if n == "Leo" then
			s.stroke.Color = RED; s.lbl.TextColor3 = RED; s.lbl.Text = "HOST"
		elseif n == "Sam" then
			if t >= RED_BEAM then
				s.stroke.Color = RED; s.lbl.TextColor3 = RED; s.lbl.Text = "FORCED!"
			elseif t >= SAM_CRACK then
				s.stroke.Color = PURPLE; s.lbl.TextColor3 = PURPLE; s.lbl.Text = "CRACKED!"
			else
				s.stroke.Color = BLUE; s.lbl.TextColor3 = BLUE; s.lbl.Text = "DECLINED"
			end
		elseif n == "Ravi" then
			if t >= RAVI_FRDG then
				s.stroke.Color = RED; s.lbl.TextColor3 = RED; s.lbl.Text = "SHATTERED"
			else
				s.stroke.Color = BLUE; s.lbl.TextColor3 = BLUE; s.lbl.Text = "DECLINED"
			end
		elseif n == "Mia" then
			if t >= MIA_EXPL then
				s.stroke.Color = RED; s.lbl.TextColor3 = RED; s.lbl.Text = "BROKEN!"
			else
				s.stroke.Color = BLUE; s.lbl.TextColor3 = BLUE; s.lbl.Text = "DECLINED"
			end
		end
	end
end

local function events(t)
	updateShields(t)

	-- Exact office_v2_zones.json conference_room + pantry cast_slots (Ravi by pantry fridge until dragged in)
	put("Leo", -48, -8, 180)
	put("Sam", -42, -2, 0)
	put("Mia", -38, 4, -90)

	local raviX, raviZ, raviYaw = 6, 36, 180
	if t >= RED_BEAM then
		local u = smooth((t - RED_BEAM) / 2.2)
		raviX = lerp(6, -46, u)
		raviZ = lerp(36, 4, u)
		raviYaw = 90
	end
	put("Ravi", raviX, raviZ, raviYaw)

	local holoOn = t >= INVITE_OPT and t < RED_BEAM
	holoProp.Transparency = holoOn and 0.15 or 1
	holoSG.Enabled = holoOn

	local beamOn = t >= RED_BEAM and t < LEO_MARKER
	beamLine.Transparency = beamOn and 0.12 or 1
	if beamOn then
		local p0 = headPos("Leo")
		local p1 = headPos("Sam")
		beamLine.Size = V(0.32, 0.32, (p1 - p0).Magnitude)
		beamLine.CFrame = CFrame.lookAt(p0:Lerp(p1, 0.5), p1)
	end

	local markOn = t >= LEO_MARKER and t < END_CARD
	markerProp.Transparency = markOn and 0.05 or 1
	if markOn then
		markerProp.CFrame = CFrame.new(headPos("Leo") + V(1.2, -1.3, 1.0)) * CFrame.Angles(0, 0, math.rad(15))
	end

	banner.Visible = (t >= INVITE_OPT and t < END_CARD)
	card.BackgroundTransparency = t >= END_CARD and (1 - 0.88 * easeOut((t - END_CARD) / 0.5)) or 1
	endLabel.Visible = t >= END_CARD
end

----------------------------------------------------------------- 7 SHOTS (exact office_v2_zones.json coordinates + V2DepthOfField)
local shots = {}
local function shot(t0, enter, update) table.insert(shots, {t0 = t0, enter = enter, update = update}) end

-- Shot 1: 01_HOOK (conference_room.wide [-29,6.8,12] -> pantry.espresso_counter [0,4.8,39])
shot(L[1], function()
	play("Sam", "idle"); play("Mia", "typing"); play("Ravi", "sipping_coffee"); play("Leo", "idle")
end, function(t, lt, d)
	local u = smooth(lt / d)
	cam.FieldOfView = 52
	if t < L[5] then
		cam.CFrame = camPath(V(-32, 6.2, 10), V(-32, 6.2, 10), V(-42, 4.2, -2), V(-38, 4.2, 4), smooth(lt / 12.0))
		setDof(18, 12, 0.34)
	else
		cam.CFrame = camPath(V(0, 4.8, 39), V(2, 4.8, 38), V(6, 4.4, 36), V(0, 4.2, 26), smooth((t - L[5]) / 2.4))
		setDof(12, 10, 0.34)
	end
end)

-- Shot 2: 02_RULE (conference_room.medium_presenter [-35,5.2,4] -> closeup_table [-42,4.6,8])
shot(L[6], function()
	play("Leo", "idle"); play("Sam", "idle")
end, function(t, lt, d)
	cam.FieldOfView = 48
	if t < L[8] then
		cam.CFrame = camPath(V(-35, 5.2, 4), V(-38, 5.2, 2), V(-48, 4.8, -8), V(-48, 5.2, -6), smooth(lt / 7.5))
		setDof(14, 7, 0.38)
	else
		cam.CFrame = camPath(V(-42, 4.6, 8), V(-42, 4.7, 5), V(-42, 4.2, -2), V(-42, 4.4, -2), smooth((t - L[8]) / 2.8))
		setDof(9, 6, 0.40)
	end
end)

-- Shot 3: 03_INCITING (conference_room.closeup_table snap zoom on Sam's cracking shield)
shot(L[9], function()
	play("Sam", "shocked_recoil")
end, function(t, lt, d)
	local u = smooth(lt / d)
	local sp = headPos("Sam")
	cam.FieldOfView = 44
	cam.CFrame = camPath(V(-42, 4.6, 8), V(-42, 4.8, 4), sp + V(0, 1.0, 0), sp + V(0, 1.2, 0), u)
	setDof(6.5, 4, 0.46)
end)

-- Shot 4: 04_ESCALATE_A (pantry.reaction_cu [6,5.0,31] -> conference_room.over_shoulder [-33,5.0,-4])
shot(L[10], function()
	play("Ravi", "shocked_recoil"); play("Mia", "typing")
end, function(t, lt, d)
	cam.FieldOfView = 48
	if t < MIA_EXPL then
		local rp = headPos("Ravi")
		cam.CFrame = camPath(V(6, 5.0, 31), V(6, 5.0, 32), rp + V(0, 0.8, 0), rp + V(0, 1.0, 0), smooth(lt / 3.0))
		setDof(7.5, 5, 0.42)
		if t >= RAVI_FRDG then once("ravi_shatter", function() burst(rp + V(0, 3.0, 0), 65, PURPLE, "ShieldShatterBurst") end) end
	else
		local mp = headPos("Mia")
		cam.CFrame = camPath(V(-33, 5.0, -4), V(-34, 4.9, 0), mp + V(0, 0.8, 0), mp + V(0, 1.0, 0), smooth((t - MIA_EXPL) / 2.8))
		setDof(7.5, 5, 0.42)
		if t >= MIA_EXPL then once("mia_shatter", function() burst(mp + V(0, 3.0, 0), 60, RED, "ShieldShatterBurst") end) end
	end
end)

-- Shot 5: 04_ESCALATE_B (conference_room.wide TractorBeamLine pulling cast in)
shot(L[12], function()
	play("Leo", "pointing"); play("Sam", "shocked_recoil"); play("Mia", "shocked_recoil"); play("Ravi", "shocked_recoil")
end, function(t, lt, d)
	local u = smooth(lt / d)
	local amp = 0.2 * (1 - smooth(lt / 0.6))
	cam.FieldOfView = 52
	cam.CFrame = shake(camPath(V(-32, 6.2, 10), V(-34, 5.4, 6), V(-44, 4.2, -2), V(-46, 4.5, -6), u), amp, t)
	setDof(lerp(16, 11, u), 8, 0.36)
	if t >= RED_BEAM then once("beam_lock", function() burst(headPos("Leo") + V(0, 1.8, 0), 50, RED, "BeamLockBurst") end) end
end)

-- Shot 6: 05_CLIMAX (conference_room.over_shoulder [-33,5.0,-4] onto Leo smiling at glass)
shot(L[14], function()
	play("Sam", "shocked_recoil"); play("Leo", "idle")
end, function(t, lt, d)
	local u = smooth(lt / d)
	cam.FieldOfView = 45
	cam.CFrame = camPath(V(-33, 5.0, -4), V(-36, 4.9, -4), V(-48, 4.6, -8), V(-48, 4.6, -8), u)
	setDof(14, 6, 0.44)
end)

-- Shot 7: 06_ENDCARD (conference_room.wide centered lockoff, upper-middle safe band)
shot(L[16], function()
	for _, n in ipairs(ALL) do play(n, "idle") end
end, function(t, lt, d)
	local u = smooth(lt / d)
	cam.FieldOfView = 54
	cam.CFrame = camPath(V(-32, 6.2, 10), V(-29, 7.2, 14), V(-44, 4.2, -2), V(-44, 4.2, -2), u)
	setDof(18, 14, 0.36)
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
