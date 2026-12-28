-- Ep28 "The Missing Index" cinematic (v2: office_base_v2.rbxl, LocalScript in StarterPlayer.StarterPlayerScripts)
-- Zones: dev_floor (primary), pantry (secondary) | Lighting Preset: dim_focus
-- Overhead device: Floating Query Scanner Lens above each head (thin green laser vs blinding red searchlight).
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
local END_T = 51.365

-- Line starts (VO seconds, 16 locked lines)
local L = {0.00, 3.22, 6.68, 10.24, 13.04, 15.96, 18.98, 22.72, 26.26, 30.08, 33.82, 36.66, 40.00, 42.68, 45.92, 49.36}
local FULL_SCAN = L[7]    -- "He queries eighty million rows without an email index"
local SEARCHLIGHT = L[9]  -- "Suddenly, his lens swells into a blinding red searchlight"
local SWEEP = L[10]       -- "It sweeps wildly across cubicles like a prison tower"
local CPU_RED = L[11]     -- "On the monitor wall, CPU pegs red"
local FREEZE = L[13]      -- "Leo yells, 'Why did checkout freeze?'"
local CREATE_IDX = L[14]  -- "I tape CREATE INDEX onto his glowing monitor"
local VANISH = L[15]      -- "One B-tree index later, the red searchlight vanishes"
local END_CARD = L[16]    -- "Always index before you query."

local GREEN = Color3.fromRGB(85, 255, 135)
local YELLOW = Color3.fromRGB(255, 215, 65)
local TEAL = Color3.fromRGB(40, 210, 205)
local RED = Color3.fromRGB(245, 40, 50)
local DARK = Color3.fromRGB(24, 26, 34)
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
	if not ex then ex = Instance.new(className); ex.Name = name; ex.Parent = Lighting end
	return ex
end

pcall(function() Lighting.Technology = Enum.Technology.Future end)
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
local function setDof(focusDist, radius, farInt, nearInt)
	v2Dof.FocusDistance = focusDist
	v2Dof.InFocusRadius = radius
	v2Dof.FarIntensity = farInt
	v2Dof.NearIntensity = nearInt or 0
end
setDof(22, 12, 0.34, 0)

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

local rpG = RaycastParams.new(); rpG.FilterType = Enum.RaycastFilterType.Include
local walk = {}
if officeV2 then
	for _, d in ipairs(officeV2:GetDescendants()) do
		if d:IsA("BasePart") and d.Name == "Floor" then table.insert(walk, d) end
	end
end
if officeBase and officeBase:FindFirstChild("Floor") then table.insert(walk, officeBase.Floor) end
rpG.FilterDescendantsInstances = walk
local function groundAt(x, z)
	if #walk == 0 then return 0 end
	local r = workspace:Raycast(V(x, 80, z), V(0, -200, 0), rpG)
	return r and r.Position.Y or 0
end

local HIP = {}
for n, m in pairs(C) do local h = m:FindFirstChildOfClass("Humanoid"); HIP[n] = h.HipHeight + m.HumanoidRootPart.Size.Y / 2 end
local function put(n, x, z, yaw)
	C[n]:PivotTo(CFrame.new(x, groundAt(x, z) + HIP[n], z) * CFrame.Angles(0, math.rad(yaw or 0), 0))
end
local function headPos(n) return C[n].Head.Position end

----------------------------------------------------------------- animation (pose_helpers)
local ANIM = {
	idle = "rbxassetid://507766388",
	walk = "rbxassetid://913402848",
	point = "rbxassetid://507770453",
	pointing = "rbxassetid://507770453",
	typing = "rbxassetid://507766388",
	sipping_coffee = "rbxassetid://507766388",
	facepalm = "rbxassetid://507766388",
	shocked_recoil = "rbxassetid://507770453",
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
do
	for n in pairs(C) do for k in pairs(ANIM) do track(n, k) end end
end

----------------------------------------------------------------- fx (runtime Workspace.CineFX)
local oldFx = workspace:FindFirstChild("CineFX")
if oldFx then oldFx:Destroy() end
local fx = Instance.new("Folder"); fx.Name = "CineFX"; fx.Parent = workspace

local function burst(pos, n, color, name)
	local p = Instance.new("Part"); p.Name = name or "IndexBurst"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false
	p.Transparency = 1; p.Size = V(1, 1, 1); p.Position = pos; p.Parent = fx
	local e = Instance.new("ParticleEmitter"); e.Rate = 0; e.TimeScale = SPEED; e.LightEmission = 0.85
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(color or RED)
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0)})
	e.Speed = NumberRange.new(5, 12); e.SpreadAngle = Vector2.new(180, 180); e.Lifetime = NumberRange.new(0.45, 0.95); e.Drag = 4
	e.Parent = p; e:Emit(n or 45); Debris:AddItem(p, 4 / SPEED)
end
local fired = {}
local function once(key, fn) if not fired[key] then fired[key] = true; fn() end end

----------------------------------------------------------------- overhead query scanner lenses (BillboardGui + 3D Searchlight in CineFX)
local LENS = {}
local function makeLens(n, col)
	local head = C[n]:WaitForChild("Head")
	local bb = Instance.new("BillboardGui"); bb.Name = "QueryLens"; bb.Adornee = head; bb.Size = UDim2.fromOffset(140, 110)
	bb.StudsOffset = V(0, 2.9, 0); bb.AlwaysOnTop = true; bb.Parent = head

	local ring = Instance.new("Frame"); ring.AnchorPoint = Vector2.new(0.5, 0.25); ring.Position = UDim2.fromScale(0.5, 0.25)
	ring.Size = UDim2.fromOffset(66, 32); ring.BackgroundColor3 = DARK; ring.BackgroundTransparency = 0.25; ring.BorderSizePixel = 0; ring.Parent = bb
	Instance.new("UICorner", ring).CornerRadius = UDim.new(0.5, 0)
	local st = Instance.new("UIStroke"); st.Thickness = 5; st.Color = col; st.Parent = ring

	local beam = Instance.new("Frame"); beam.AnchorPoint = Vector2.new(0.5, 0); beam.Position = UDim2.fromScale(0.5, 0.42)
	beam.Size = UDim2.fromOffset(5, 52); beam.BackgroundColor3 = col; beam.BackgroundTransparency = 0.15; beam.BorderSizePixel = 0; beam.Parent = bb

	local tag = Instance.new("TextLabel"); tag.Size = UDim2.fromScale(0.84, 0.7); tag.Position = UDim2.fromScale(0.05, 0.15)
	tag.BackgroundTransparency = 1; tag.Font = Enum.Font.GothamBlack; tag.TextScaled = true; TextWrapped = true; tag.TextColor3 = col; tag.Text = "IDX"; tag.Parent = ring

	LENS[n] = {gui = bb, ring = ring, stroke = st, beam = beam, tag = tag, col = col}
end
makeLens("Sam", GREEN)
makeLens("Leo", GREEN)
makeLens("Mia", TEAL)
makeLens("Ravi", YELLOW)

local sweepOrigin = Instance.new("Part"); sweepOrigin.Name = "RedSearchlightBeam"; sweepOrigin.Anchored = true; sweepOrigin.CanCollide = false; sweepOrigin.CanQuery = false
sweepOrigin.Size = V(2.2, 2.2, 38); sweepOrigin.Material = Enum.Material.Neon; sweepOrigin.Color = RED; sweepOrigin.Transparency = 1; sweepOrigin.Parent = fx

local idxNoteProp = Instance.new("Part"); idxNoteProp.Name = "CreateIndexTapeProp"; idxNoteProp.Anchored = true; idxNoteProp.CanCollide = false; idxNoteProp.CanQuery = false
idxNoteProp.Size = V(3.2, 1.4, 0.15); idxNoteProp.Material = Enum.Material.SmoothPlastic; idxNoteProp.Color = Color3.fromRGB(255, 224, 90); idxNoteProp.Transparency = 1; idxNoteProp.Parent = fx
local idxNoteSG = Instance.new("SurfaceGui"); idxNoteSG.Face = Enum.NormalId.Front; idxNoteSG.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; idxNoteSG.PixelsPerStud = 60; idxNoteSG.Enabled = false; idxNoteSG.Parent = idxNoteProp
local idxNoteLbl = Instance.new("TextLabel"); idxNoteLbl.Size = UDim2.fromScale(1, 1); idxNoteLbl.BackgroundColor3 = Color3.fromRGB(255, 224, 90)
idxNoteLbl.Font = Enum.Font.GothamBlack; idxNoteLbl.TextScaled = true; TextWrapped = true; idxNoteLbl.TextColor3 = DARK; idxNoteLbl.Text = "CREATE INDEX\nON users(email);"; idxNoteLbl.Parent = idxNoteSG

----------------------------------------------------------------- office props & monitor wall (enclosed v2 shell)
local LEO_CUBE = workspace:FindFirstChild("Cubicle_Leo", true)
local SCREEN = LEO_CUBE and LEO_CUBE:FindFirstChild("MonScreen", true)
local LEO_GUIS = {}
if SCREEN then
	for _, face in ipairs({Enum.NormalId.Front, Enum.NormalId.Back}) do
		local sg = Instance.new("SurfaceGui"); sg.Face = face; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 60; sg.Enabled = false; sg.Parent = SCREEN
		local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundColor3 = DARK; t.Font = Enum.Font.GothamBlack
		t.TextScaled = true; TextWrapped = true; t.TextColor3 = GREEN; t.Text = "SEARCH /users\n80M ROWS"; t.Parent = sg
		table.insert(LEO_GUIS, {sg = sg, lbl = t})
	end
end

local STATUS, STATUS_COL, WALL_GUIS = {}, {}, {}
for i = 1, 4 do
	local s = workspace:FindFirstChild("StatusScreen" .. i, true)
	if s and s:IsA("BasePart") then
		table.insert(STATUS, s); STATUS_COL[s] = s.Color
		local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Front; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 50; sg.Enabled = false; sg.Parent = s
		local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundColor3 = Color3.fromRGB(48, 8, 12); t.Font = Enum.Font.GothamBlack
		t.TextScaled = true; TextWrapped = true; t.TextColor3 = Color3.fromRGB(255, 115, 120); t.Text = "CPU 100%\nSEQ SCAN 80M"; t.Parent = sg
		table.insert(WALL_GUIS, sg)
	end
end

local wallFallback = Instance.new("Part"); wallFallback.Name = "CpuPeggedWallProp"; wallFallback.Anchored = true; wallFallback.CanCollide = false; wallFallback.CanQuery = false
wallFallback.Size = V(10, 5, 0.4); wallFallback.Position = V(0, 6.2, -14); wallFallback.Color = RED; wallFallback.Material = Enum.Material.Neon
wallFallback.Transparency = 1; wallFallback.Parent = fx
local wallSG = Instance.new("SurfaceGui"); wallSG.Face = Enum.NormalId.Front; wallSG.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; wallSG.PixelsPerStud = 45; wallSG.Enabled = false; wallSG.Parent = wallFallback
local wallLbl = Instance.new("TextLabel"); wallLbl.Size = UDim2.fromScale(1, 1); wallLbl.BackgroundColor3 = Color3.fromRGB(46, 8, 12); wallLbl.Font = Enum.Font.GothamBlack
wallLbl.TextScaled = true; TextWrapped = true; wallLbl.TextColor3 = Color3.fromRGB(255, 115, 120); wallLbl.Text = "CPU: 100%  |  FULL TABLE SCAN (80M ROWS)"; wallLbl.Parent = wallSG

----------------------------------------------------------------- GUI (9:16 stage, upper-middle end-card safe band)
local gui = Instance.new("ScreenGui"); gui.IgnoreGuiInset = true; gui.ResetOnSpawn = false; gui.DisplayOrder = 10
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; gui.Parent = player.PlayerGui

local flash = Instance.new("Frame"); flash.Size = UDim2.fromScale(1, 1); flash.BackgroundColor3 = RED; flash.BackgroundTransparency = 1
flash.BorderSizePixel = 0; flash.ZIndex = 1; flash.Parent = gui

local card = Instance.new("Frame"); card.Size = UDim2.fromScale(1, 1); card.BackgroundColor3 = Color3.new(0, 0, 0); card.BackgroundTransparency = 1
card.BorderSizePixel = 0; card.ZIndex = 2; card.Parent = gui

local stage = Instance.new("Frame"); stage.AnchorPoint = Vector2.new(0.5, 0.5); stage.Position = UDim2.fromScale(0.5, 0.5)
stage.Size = UDim2.fromScale(1, 1); stage.BackgroundTransparency = 1; stage.ZIndex = 3; stage.Parent = gui
local ar = Instance.new("UIAspectRatioConstraint"); ar.AspectRatio = 9 / 16; ar.Parent = stage

local endLabel = Instance.new("TextLabel"); endLabel.Size = UDim2.fromScale(0.84, 0.2); endLabel.Position = UDim2.fromScale(0.08, 0.22); endLabel.BackgroundTransparency = 1
endLabel.Font = Enum.Font.GothamBlack; endLabel.TextScaled = true; TextWrapped = true; endLabel.TextColor3 = Color3.new(1, 1, 1); endLabel.Text = "ALWAYS INDEX BEFORE YOU QUERY."; endLabel.Visible = false; endLabel.Parent = stage

local banner = Instance.new("TextLabel"); banner.AnchorPoint = Vector2.new(0.5, 0); banner.Position = UDim2.fromScale(0.5, 0.08); banner.Size = UDim2.fromScale(0.84, 0.07)
banner.BackgroundColor3 = RED; banner.Font = Enum.Font.GothamBlack; banner.TextScaled = true; TextWrapped = true; banner.TextColor3 = Color3.new(1, 1, 1); banner.Text = "CPU 100% — NO INDEX"; banner.Visible = false; banner.Parent = stage
Instance.new("UICorner", banner).CornerRadius = UDim.new(0.2, 0)

local badge = Instance.new("TextLabel"); badge.AnchorPoint = Vector2.new(0.5, 0.5); badge.Position = UDim2.fromScale(0.5, 0.22); badge.Size = UDim2.fromScale(0.76, 0.075)
badge.BackgroundColor3 = Color3.fromRGB(20, 44, 40); badge.Font = Enum.Font.GothamBlack; badge.TextScaled = true; TextWrapped = true; badge.TextColor3 = GREEN
badge.Text = "B-TREE INDEX ACTIVE"; badge.Visible = false; badge.Parent = stage
Instance.new("UICorner", badge).CornerRadius = UDim.new(0.2, 0)

local black = Instance.new("Frame"); black.Size = UDim2.fromScale(1, 1); black.BackgroundColor3 = Color3.new(0, 0, 0); black.BorderSizePixel = 0; black.ZIndex = 10; black.Visible = false; black.Parent = gui
local cd = Instance.new("TextLabel"); cd.Size = UDim2.fromScale(1, 0.25); cd.Position = UDim2.fromScale(0, 0.375); cd.BackgroundTransparency = 1; cd.Font = Enum.Font.GothamBlack
cd.TextScaled = true; TextWrapped = true; cd.TextColor3 = Color3.new(1, 1, 1); cd.Text = ""; cd.Parent = black

----------------------------------------------------------------- state (pure functions of t)
local function lensState(t)
	local leoRed = t >= SEARCHLIGHT and t < VANISH
	local leoFixed = t >= VANISH
	local swellU = leoRed and easeOut((t - SEARCHLIGHT) / 0.7) or 0

	for _, n in ipairs(ALL) do
		local l = LENS[n]
		l.gui.Enabled = true
		if n == "Ravi" then
			local flick = (math.sin(t * 21) + math.sin(t * 35)) > 0.1
			local alpha = (t >= L[4] and not flick) and 0.7 or 0.15
			l.stroke.Color = YELLOW; l.beam.BackgroundColor3 = YELLOW; l.beam.BackgroundTransparency = alpha
			l.tag.Text = "SCAN?"; l.tag.TextColor3 = YELLOW
		elseif n == "Leo" then
			if leoRed then
				l.stroke.Color = RED; l.beam.BackgroundColor3 = RED; l.beam.BackgroundTransparency = 0.05
				l.ring.Size = UDim2.fromOffset(lerp(66, 124, swellU), lerp(32, 54, swellU))
				l.beam.Size = UDim2.fromOffset(lerp(5, 42, swellU), 58)
				l.tag.Text = "80M!"; l.tag.TextColor3 = RED
			elseif leoFixed then
				l.stroke.Color = GREEN; l.beam.BackgroundColor3 = GREEN; l.beam.BackgroundTransparency = 0.15
				l.ring.Size = UDim2.fromOffset(66, 32); l.beam.Size = UDim2.fromOffset(5, 52)
				l.tag.Text = "B-TREE"; l.tag.TextColor3 = GREEN
			else
				l.stroke.Color = GREEN; l.beam.BackgroundColor3 = GREEN; l.beam.BackgroundTransparency = 0.15
				l.ring.Size = UDim2.fromOffset(66, 32); l.beam.Size = UDim2.fromOffset(5, 52)
				l.tag.Text = "10 ROWS"; l.tag.TextColor3 = GREEN
			end
		elseif n == "Mia" then
			l.stroke.Color = TEAL; l.beam.BackgroundColor3 = TEAL; l.tag.Text = "TEAL"; l.tag.TextColor3 = TEAL
		else
			l.stroke.Color = GREEN; l.beam.BackgroundColor3 = GREEN; l.tag.Text = "SQL"; l.tag.TextColor3 = GREEN
		end
	end

	local leoHead = headPos("Leo") + V(0, 2.8, 0)
	local sweepActive = t >= SEARCHLIGHT and t < VANISH
	sweepOrigin.Transparency = sweepActive and 0.35 or 1
	if sweepActive then
		local yaw = math.sin((t - SEARCHLIGHT) * 3.1) * 1.35
		local pitch = -0.18 + math.sin(t * 2.2) * 0.08
		local rot = CFrame.Angles(0, yaw, 0) * CFrame.Angles(pitch, 0, 0)
		sweepOrigin.CFrame = CFrame.new(leoHead) * rot * CFrame.new(0, 0, -19)
	end
end

local function events(t)
	-- Exact office_v2_zones.json cast_slots (dev_floor primary + pantry secondary)
	local miaStep = smooth((t - CREATE_IDX) / 1.4)
	local miaX = (t < CREATE_IDX) and -10 or lerp(-10, 6, miaStep)
	local miaZ = (t < CREATE_IDX) and 6 or lerp(6, -2, miaStep)

	put("Sam", -10, -4, 0)
	put("Leo", 10, -4, 0)
	put("Mia", miaX, miaZ, (t >= CREATE_IDX) and 130 or 180)
	put("Ravi", 6, 36, 180)

	lensState(t)

	local cpuOn = t >= CPU_RED and t < VANISH
	for _, item in ipairs(LEO_GUIS) do
		item.sg.Enabled = t >= FULL_SCAN and t < END_CARD
		if t >= VANISH then
			item.lbl.Text = "B-TREE INDEX\n0.4 ms OK"; item.lbl.TextColor3 = GREEN
		elseif t >= CREATE_IDX then
			item.lbl.Text = "CREATE INDEX\nBUILDING..."; item.lbl.TextColor3 = YELLOW
		elseif t >= SEARCHLIGHT then
			item.lbl.Text = "CHECKOUT\nFROZEN!"; item.lbl.TextColor3 = RED
		else
			item.lbl.Text = "QUERY 80M\nNO INDEX"; item.lbl.TextColor3 = Color3.fromRGB(255, 190, 80)
		end
	end

	local tapeActive = t >= CREATE_IDX and t < END_CARD
	idxNoteProp.Transparency = tapeActive and 0 or 1
	idxNoteSG.Enabled = tapeActive
	if SCREEN then
		idxNoteProp.CFrame = SCREEN.CFrame * CFrame.new(0, 0, 0.35)
	else
		idxNoteProp.CFrame = CFrame.new(10, groundAt(10, -4) + 4.5, -7)
	end

	for _, s in ipairs(STATUS) do s.Color = cpuOn and RED or STATUS_COL[s] end
	for _, sg in ipairs(WALL_GUIS) do sg.Enabled = cpuOn end
	wallFallback.Transparency = (#STATUS == 0 and cpuOn) and 0.15 or 1
	wallSG.Enabled = (#STATUS == 0 and cpuOn)

	local alertActive = t >= SEARCHLIGHT and t < VANISH
	v2Bloom.Intensity = alertActive and 0.55 or 0.35
	v2CC.TintColor = alertActive and Color3.fromRGB(255, 200, 208) or Color3.fromRGB(224, 236, 255)

	flash.BackgroundTransparency = alertActive and (0.72 + 0.2 * math.sin((t - SEARCHLIGHT) * 10) ^ 2) or 1
	banner.Visible = alertActive
	badge.Visible = t >= VANISH and t < END_CARD

	card.BackgroundTransparency = t >= END_CARD and (1 - 0.88 * easeOut((t - END_CARD) / 0.5)) or 1
	endLabel.Visible = t >= END_CARD
end

----------------------------------------------------------------- SHOTS (8 tight 9:16 v2 shots)
local shots = {}
local function shot(t0, enter, update) table.insert(shots, {t0 = t0, enter = enter, update = update}) end

-- Shot 1: 01_HOOK (L1-L3) dev_floor.wide -> dev_floor.medium_sam
shot(L[1], function()
	play("Sam", "typing"); play("Leo", "typing"); play("Mia", "idle"); play("Ravi", "idle")
end, function(t, lt, d)
	local u = smooth(lt / d)
	cam.FieldOfView = lerp(54, 46, u)
	cam.CFrame = camPath(V(-10, 5.8, 17), V(-10, 5.2, 6), V(-10, 5.3, 6), V(-10, 4.2, -6), u)
	setDof(lerp(22, 11, u), lerp(12, 7, u), 0.34)
end)

-- Shot 2: 02_RULE (L4) pantry.wide -> pantry.reaction_cu (Ravi flickering yellow)
shot(L[4], function()
	play("Ravi", "idle")
end, function(t, lt, d)
	local u = smooth(lt / d)
	cam.FieldOfView = lerp(52, 48, u)
	cam.CFrame = camPath(V(-12, 6.0, 41), V(6, 5.0, 31), V(6, 4.2, 36), V(6, 4.2, 36), u)
	setDof(lerp(18, 7, u), 7, 0.40)
end)

-- Shot 3: 03_INCITING (L5-L8) dev_floor.medium_leo -> dev_floor.closeup_monitor
shot(L[5], function()
	play("Mia", "idle"); play("Leo", "typing")
end, function(t, lt, d)
	local u = smooth(lt / d)
	cam.FieldOfView = lerp(48, 46, u)
	cam.CFrame = camPath(V(10, 5.2, 6), V(0, 4.8, -1), V(10, 4.2, -6), V(0, 4.6, -12), u)
	setDof(lerp(11, 10, u), 6, 0.40)
end)

-- Shot 4: 04_ESCALATE_A (L9-L11) searchlight sweep + CPU 100% wall
shot(L[9], function()
	play("Leo", "shocked_recoil"); play("Sam", "facepalm")
end, function(t, lt, d)
	local lp = headPos("Leo")
	if t >= SEARCHLIGHT then once("searchlight_burst", function() burst(lp + V(0, 3, 0), 50, RED, "SearchlightBurst") end) end
	local amp = (t < SWEEP) and (0.24 * (1 - smooth(lt / 0.7))) or 0
	if t < SWEEP then
		cam.FieldOfView = 52
		cam.CFrame = shake(camPath(V(10, 5.2, 6), V(7, 5.0, 4), V(10, 4.6, -4), V(10, 4.6, -4), smooth(lt / (SWEEP - SEARCHLIGHT))), amp, t)
		setDof(11, 8, 0.36)
	elseif t < CPU_RED then
		cam.FieldOfView = 58
		cam.CFrame = camPath(V(10, 5.2, 6), V(-10, 5.8, 17), V(10, 4.4, -4), V(-10, 5.3, 6), smooth((t - SWEEP) / (CPU_RED - SWEEP)))
		setDof(20, 10, 0.36)
	else
		cam.FieldOfView = 48
		cam.CFrame = camPath(V(0, 4.8, -1), V(0, 5.2, 2), V(0, 4.6, -12), V(0, 5.6, -14), smooth((t - CPU_RED) / (L[12] - CPU_RED)))
		setDof(11, 8, 0.36)
	end
end)

-- Shot 5: 04_ESCALATE_B (L12) pantry.reaction_cu -> pantry.wide (Ravi locks pantry)
shot(L[12], function()
	play("Ravi", "shocked_recoil")
end, function(t, lt, d)
	local u = smooth(lt / d)
	cam.FieldOfView = lerp(48, 54, u)
	cam.CFrame = camPath(V(6, 5.0, 31), V(-12, 6.0, 41), V(6, 4.2, 36), V(4, 4.2, 30), u)
	setDof(lerp(7, 18, u), 8, 0.38)
end)

-- Shot 6: 05_CLIMAX_A (L13-L14) dev_floor.medium_leo -> tight monitor CREATE INDEX
shot(L[13], function()
	play("Leo", "pointing"); play("Mia", "pointing")
end, function(t, lt, d)
	local u = smooth(lt / d)
	cam.FieldOfView = lerp(48, 46, u)
	cam.CFrame = camPath(V(10, 5.2, 6), V(6, 4.9, 2), V(10, 4.4, -4), V(10, 4.4, -4), u)
	setDof(lerp(9, 6.5, u), 5, 0.42)
end)

-- Shot 7: 05_CLIMAX_B (L15) dev_floor.medium_leo -> dev_floor.wide (B-tree fix)
shot(L[15], function()
	play("Leo", "idle"); play("Mia", "idle")
end, function(t, lt, d)
	local u = smooth(lt / d)
	cam.FieldOfView = lerp(48, 54, u)
	cam.CFrame = camPath(V(10, 5.2, 6), V(-10, 5.8, 17), V(10, 4.4, -4), V(-10, 5.3, 6), u)
	setDof(lerp(10, 22, u), 10, 0.34)
	if t >= VANISH then once("index_fixed", function() burst(headPos("Leo") + V(0, 3, 0), 55, GREEN, "BTreeFixBurst") end) end
end)

-- Shot 8: 06_ENDCARD (L16) dev_floor.wide centered lockoff
shot(L[16], function()
	for _, n in ipairs(ALL) do play(n, "idle") end
end, function(t, lt, d)
	local u = smooth(lt / d)
	cam.FieldOfView = 56
	cam.CFrame = camPath(V(-10, 5.8, 17), V(0, 8.2, 22), V(-10, 5.3, 6), V(-10, 5.3, 6), u)
	setDof(24, 16, 0.32)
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
	s.update(t, t - s.t0, d)
end)
