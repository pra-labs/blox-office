-- Ep25 "The N+1 Query Storm" cinematic (v2 — OfficeV2 enclosed zones + V2DepthOfField)
-- Primary zone: dev_floor | Secondary zone: pantry | Lighting preset: dim_focus
-- Pure function of t = voiceover seconds. Workspace attributes: CineStartAt, Countdown, CineSpeed.
-- Timings: line starts & END_T from staging-packs/ep25-the-n-plus-one-storm/preview/vo_timing.json.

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
local END_T = 51.919

-- Line starts (VO seconds, 16 locked lines)
local L = {0.00, 3.34, 6.32, 9.78, 12.98, 16.70, 19.90, 23.18, 26.32, 30.08, 33.44, 36.94, 40.74, 44.16, 46.52, 49.74}
local LOOP_START = L[7]     -- "He loads five hundred orders, then loops customers."
local FIRE_QUERY = L[8]     -- "Each loop fires a brand-new query for names."
local WASP_SPLIT = L[9]     -- "Instantly, Leo's orb splits into five hundred red wasps."
local SWARM_FLOOD = L[10]   -- "The buzzing swarm floods aisles past the monitor wall."
local DB_SPIKE = L[11]      -- "Database connections spike red while pages hang."
local PANTRY_HIDE = L[12]   -- "Sam waves notebooks; Ravi hides behind espresso bags."
local EAGER_JOIN = L[14]    -- "I swap his loop for one eager JOIN."
local COLLAPSE = L[15]      -- "Five hundred wasps collapse into one blue orb."
local END_CARD = L[16]      -- "Join once, never loop queries."

local BLUE = Color3.fromRGB(70, 190, 255)
local TEAL = Color3.fromRGB(40, 210, 205)
local YELLOW = Color3.fromRGB(255, 214, 60)
local RED = Color3.fromRGB(245, 42, 60)
local CRIMSON = Color3.fromRGB(168, 20, 36)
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
local function shake(cf, amp, t, f) f = f or 22 return cf * CFrame.new(nz(t * f) * amp, nz(t * f + 40) * amp, 0) end
local function camPath(p0, p1, a0, a1, u) return look(p0:Lerp(p1, u), a0:Lerp(a1, u)) end

----------------------------------------------------------------- v2 lighting preset ("dim_focus") + V2DepthOfField
pcall(function() Lighting.Technology = Enum.Technology.Future end)
Lighting.ClockTime = 19.5
Lighting.Brightness = 1.4
Lighting.ExposureCompensation = -0.1
Lighting.Ambient = Color3.fromRGB(62, 72, 98)
Lighting.OutdoorAmbient = Color3.fromRGB(45, 55, 82)

local bloom = Lighting:FindFirstChild("V2Bloom") or Instance.new("BloomEffect", Lighting)
bloom.Name = "V2Bloom"; bloom.Intensity = 0.35; bloom.Size = 24; bloom.Threshold = 1.6

local cc = Lighting:FindFirstChild("V2ColorCorrection") or Instance.new("ColorCorrectionEffect", Lighting)
cc.Name = "V2ColorCorrection"; cc.TintColor = Color3.fromRGB(224, 236, 255)

local dof = Lighting:FindFirstChild("V2DepthOfField")
if not dof then
	dof = Instance.new("DepthOfFieldEffect")
	dof.Name = "V2DepthOfField"
	dof.Parent = Lighting
end
dof.Enabled = true
dof.FocusDistance = 14
dof.InFocusRadius = 10
dof.FarIntensity = 0.38
dof.NearIntensity = 0.0

local function setDof(targetPos, radius, farInt, nearInt)
	local dist = math.clamp((cam.CFrame.Position - targetPos).Magnitude, 3, 90)
	dof.FocusDistance = lerp(dof.FocusDistance, dist, 0.28)
	dof.InFocusRadius = lerp(dof.InFocusRadius, radius or 10, 0.25)
	dof.FarIntensity = lerp(dof.FarIntensity, farInt or 0.38, 0.25)
	dof.NearIntensity = lerp(dof.NearIntensity, nearInt or 0.0, 0.25)
end

----------------------------------------------------------------- world + cast (OfficeV2 zones)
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
			if d:IsA("BasePart") and d.Name == "Floor" then
				table.insert(walk, d)
			end
		end
	end
end
rpG.FilterDescendantsInstances = walk
local function groundAt(x, z)
	local r = workspace:Raycast(V(x, 12, z), V(0, -40, 0), rpG)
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

----------------------------------------------------------------- animation (v2 pose_helpers)
local ANIM = {
	idle = "rbxassetid://507766388",
	walk = "rbxassetid://913402848",
	pointing = "rbxassetid://507770453",
	typing = "rbxassetid://2506281703",
	sipping_coffee = "rbxassetid://507770239",
	facepalm = "rbxassetid://507770677",
	shocked_recoil = "rbxassetid://507770818",
}
local cache, tracks = {}, {}
local function track(n, key)
	cache[n] = cache[n] or {}
	if not cache[n][key] then
		local ok, tr = pcall(function()
			local a = Instance.new("Animation"); a.AnimationId = ANIM[key] or ANIM.idle
			local h = C[n]:FindFirstChildOfClass("Humanoid")
			local animator = h:FindFirstChildOfClass("Animator") or Instance.new("Animator", h)
			local t = animator:LoadAnimation(a); t.Looped = true
			return t
		end)
		if ok then cache[n][key] = tr end
	end
	return cache[n][key]
end
local function play(n, key, speed)
	key = ANIM[key] and key or "idle"
	local cur = tracks[n]
	if cur and cur.key == key then return end
	if cur and cur.tr then pcall(function() cur.tr:Stop(0.15) end) end
	local tr = track(n, key)
	if tr then
		pcall(function() tr:Play(0.15); tr:AdjustSpeed((speed or 1) * SPEED) end)
		tracks[n] = {key = key, tr = tr}
	end
end
do
	for n in pairs(C) do for k in pairs(ANIM) do track(n, k) end end
end

----------------------------------------------------------------- fx (runtime Workspace.CineFX)
local oldFx = workspace:FindFirstChild("CineFX")
if oldFx then oldFx:Destroy() end
local fx = Instance.new("Folder"); fx.Name = "CineFX"; fx.Parent = workspace

local function burst(pos, n, color, name)
	local p = Instance.new("Part"); p.Name = name or "QueryBurst"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false
	p.Transparency = 1; p.Size = V(1, 1, 1); p.Position = pos; p.Parent = fx
	local e = Instance.new("ParticleEmitter"); e.Rate = 0; e.TimeScale = SPEED; e.LightEmission = 0.85
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(color or RED)
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0)})
	e.Speed = NumberRange.new(5, 12); e.SpreadAngle = Vector2.new(180, 180); e.Lifetime = NumberRange.new(0.45, 0.95); e.Drag = 4
	e.Parent = p; e:Emit(n or 45); Debris:AddItem(p, 4 / SPEED)
end
local fired = {}
local function once(key, fn) if not fired[key] then fired[key] = true; fn() end end

----------------------------------------------------------------- overhead Query Drone BillboardGuis
local DRONE_GUI = {}
local function makeDroneGui(n, col, label)
	local head = C[n]:WaitForChild("Head")
	local old = head:FindFirstChild("QueryDrone"); if old then old:Destroy() end
	local bb = Instance.new("BillboardGui"); bb.Name = "QueryDrone"; bb.Adornee = head; bb.Size = UDim2.fromOffset(118, 96)
	bb.StudsOffset = V(0, 2.9, 0); bb.AlwaysOnTop = true; bb.Parent = head

	local orb = Instance.new("Frame"); orb.AnchorPoint = Vector2.new(0.5, 0.5); orb.Position = UDim2.fromScale(0.5, 0.5)
	orb.Size = UDim2.fromScale(0.68, 0.80); orb.BackgroundColor3 = col; orb.BackgroundTransparency = 0.18; orb.BorderSizePixel = 0; orb.Parent = bb
	Instance.new("UICorner", orb).CornerRadius = UDim.new(0.5, 0)
	local st = Instance.new("UIStroke"); st.Thickness = 4; st.Color = col; st.Parent = orb

	local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.fromScale(0.84, 0.6); lbl.Position = UDim2.fromScale(0.08, 0.22)
	lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.GothamBlack; lbl.TextScaled = true; lbl.TextColor3 = Color3.new(1, 1, 1)
	lbl.Text = label; lbl.Parent = orb

	DRONE_GUI[n] = {gui = bb, orb = orb, stroke = st, lbl = lbl, col = col, baseText = label}
end
makeDroneGui("Sam", BLUE, "1 JOIN")
makeDroneGui("Leo", BLUE, "1 ORB")
makeDroneGui("Mia", TEAL, "SQL: 1")
makeDroneGui("Ravi", YELLOW, "3x Q")

----------------------------------------------------------------- 3D Query Drones + 500-Wasp Swarm + Espresso Stack in CineFX (OfficeV2 coords)
local YELLOW_DRONES = {}
for i = 1, 3 do
	local d = Instance.new("Part"); d.Name = "YellowDrone_" .. i; d.Shape = Enum.PartType.Ball
	d.Anchored = true; d.CanCollide = false; d.CanQuery = false; d.Size = V(0.85, 0.85, 0.85)
	d.Material = Enum.Material.Neon; d.Color = YELLOW; d.Parent = fx
	YELLOW_DRONES[i] = d
end

local WASPS = {}
local WASP_TARGETS = {}
for i = 1, 24 do
	local w = Instance.new("Part"); w.Name = "RedWasp_" .. i; w.Shape = Enum.PartType.Ball
	w.Anchored = true; w.CanCollide = false; w.CanQuery = false; w.Size = V(0.75, 0.55, 1.05)
	w.Material = Enum.Material.Neon; w.Color = RED; w.Transparency = 1; w.Parent = fx
	WASPS[i] = w
	local row = ((i - 1) % 6) - 2.5
	local col = math.floor((i - 1) / 6)
	-- Spread across dev_floor aisles (-12..12, Z=-12..8)
	WASP_TARGETS[i] = V(lerp(-12, 12, col / 3), 4.5 + (i % 3) * 1.4, -4 + row * 3.0)
end

local espressoStack = Instance.new("Model"); espressoStack.Name = "EspressoBagStack"; espressoStack.Parent = fx
for i = 1, 3 do
	local bag = Instance.new("Part"); bag.Name = "EspressoBag_" .. i; bag.Anchored = true; bag.CanCollide = false; bag.CanQuery = false
	bag.Size = V(2.0, 2.2, 1.2); bag.Material = Enum.Material.SmoothPlastic
	bag.Color = (i == 2) and Color3.fromRGB(92, 54, 34) or Color3.fromRGB(64, 38, 24)
	bag.Position = V(3.5 + (i - 2) * 1.5, groundAt(4, 32) + 1.1 + (i == 2 and 1.8 or 0), 32.5)
	bag.Parent = espressoStack
end

----------------------------------------------------------------- office props & DB wall
local LEO_CUBE = workspace:FindFirstChild("Cubicle_Leo", true)
local SCREEN = LEO_CUBE and LEO_CUBE:FindFirstChild("MonScreen", true)
local LEO_GUIS = {}
if SCREEN then
	for _, face in ipairs({Enum.NormalId.Front, Enum.NormalId.Back}) do
		local sg = Instance.new("SurfaceGui"); sg.Face = face; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 60; sg.Enabled = false; sg.Parent = SCREEN
		local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundColor3 = Color3.fromRGB(18, 22, 32); t.Font = Enum.Font.GothamBlack
		t.TextScaled = true; t.TextColor3 = BLUE; t.Text = "ORDER HISTORY"; t.Parent = sg
		table.insert(LEO_GUIS, {sg = sg, lbl = t})
	end
end

local STATUS, STATUS_COL, WALL_GUIS = {}, {}, {}
for i = 1, 4 do
	local s = workspace:FindFirstChild("StatusScreen" .. i, true)
	if s and s:IsA("BasePart") then
		table.insert(STATUS, s); STATUS_COL[s] = s.Color
		local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Front; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 48; sg.Enabled = false; sg.Parent = s
		local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundColor3 = Color3.fromRGB(44, 8, 14); t.Font = Enum.Font.GothamBlack
		t.TextScaled = true; t.TextColor3 = Color3.fromRGB(255, 100, 115); t.Text = "DB POOL 501/50\nPAGES HANGING"; t.Parent = sg
		table.insert(WALL_GUIS, sg)
	end
end

local dbWall = Instance.new("Part"); dbWall.Name = "DbSpikeWallProp"; dbWall.Anchored = true; dbWall.CanCollide = false; dbWall.CanQuery = false
dbWall.Size = V(14, 5.5, 0.4); dbWall.Position = V(0, 7.2, -16); dbWall.Color = CRIMSON; dbWall.Material = Enum.Material.Neon
dbWall.Transparency = 1; dbWall.Parent = fx
local dbSG = Instance.new("SurfaceGui"); dbSG.Face = Enum.NormalId.Front; dbSG.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; dbSG.PixelsPerStud = 45; dbSG.Enabled = false; dbSG.Parent = dbWall
local dbLbl = Instance.new("TextLabel"); dbLbl.Size = UDim2.fromScale(1, 1); dbLbl.BackgroundColor3 = Color3.fromRGB(42, 8, 14); dbLbl.Font = Enum.Font.GothamBlack
dbLbl.TextScaled = true; dbLbl.TextColor3 = Color3.fromRGB(255, 100, 115); dbLbl.Text = "N+1 STORM: 501 QUERIES\nDB CONNECTIONS MAXED"; dbLbl.Parent = dbSG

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

local endLabel = Instance.new("TextLabel"); endLabel.Size = UDim2.fromScale(0.90, 0.20); endLabel.Position = UDim2.fromScale(0.05, 0.20); endLabel.BackgroundTransparency = 1
endLabel.Font = Enum.Font.GothamBlack; endLabel.TextScaled = true; endLabel.TextWrapped = true; endLabel.TextColor3 = Color3.new(1, 1, 1)
endLabel.Text = "JOIN ONCE, NEVER LOOP QUERIES."; endLabel.Visible = false; endLabel.Parent = stage

local banner = Instance.new("TextLabel"); banner.AnchorPoint = Vector2.new(0.5, 0); banner.Position = UDim2.fromScale(0.5, 0.08); banner.Size = UDim2.fromScale(0.84, 0.07)
banner.BackgroundColor3 = RED; banner.Font = Enum.Font.GothamBlack; banner.TextScaled = true; banner.TextColor3 = Color3.new(1, 1, 1)
banner.Text = "500 WASPS: DB CONNECTIONS SPIKE"; banner.Visible = false; banner.Parent = stage
Instance.new("UICorner", banner).CornerRadius = UDim.new(0.2, 0)

local badge = Instance.new("TextLabel"); badge.AnchorPoint = Vector2.new(0.5, 0.5); badge.Position = UDim2.fromScale(0.5, 0.22); badge.Size = UDim2.fromScale(0.76, 0.075)
badge.BackgroundColor3 = Color3.fromRGB(16, 42, 56); badge.Font = Enum.Font.GothamBlack; badge.TextScaled = true; badge.TextColor3 = BLUE
badge.Text = "1 EAGER JOIN: 1 QUERY"; badge.Visible = false; badge.Parent = stage
Instance.new("UICorner", badge).CornerRadius = UDim.new(0.2, 0)

local black = Instance.new("Frame"); black.Size = UDim2.fromScale(1, 1); black.BackgroundColor3 = Color3.new(0, 0, 0); black.BorderSizePixel = 0; black.ZIndex = 10; black.Visible = false; black.Parent = gui
local cd = Instance.new("TextLabel"); cd.Size = UDim2.fromScale(1, 0.25); cd.Position = UDim2.fromScale(0, 0.375); cd.BackgroundTransparency = 1; cd.Font = Enum.Font.GothamBlack
cd.TextScaled = true; cd.TextColor3 = Color3.new(1, 1, 1); cd.Text = ""; cd.Parent = black

----------------------------------------------------------------- state (pure functions of t)
local function droneState(t)
	local leoStorm = t >= WASP_SPLIT and t < COLLAPSE
	local leoFixed = t >= COLLAPSE
	for _, n in ipairs(ALL) do
		local g = DRONE_GUI[n]
		g.gui.Enabled = t < END_CARD
		g.gui.StudsOffset = V(0, 2.9 + math.sin(t * 3.8) * 0.16, 0)
		if n == "Leo" then
			if leoStorm then
				g.orb.BackgroundColor3 = RED
				g.stroke.Color = RED
				g.lbl.Text = "500 WASPS!"
				g.gui.StudsOffset = V(math.sin(t * 16) * 0.3, 3.0 + math.cos(t * 12) * 0.2, 0)
			elseif leoFixed then
				g.orb.BackgroundColor3 = BLUE
				g.stroke.Color = BLUE
				g.lbl.Text = "1 JOIN"
			else
				g.orb.BackgroundColor3 = BLUE
				g.stroke.Color = BLUE
				g.lbl.Text = (t >= FIRE_QUERY) and "LOOPING..." or "1 ORB"
			end
		end
	end

	-- 3 yellow drones orbiting Ravi in pantry
	local raviBase = V(6, groundAt(6, 36) + 5.8, 36)
	for i, d in ipairs(YELLOW_DRONES) do
		local a = t * 2.4 + (i - 1) * (math.pi * 2 / 3)
		d.Position = raviBase + V(math.cos(a) * 2.4, math.sin(t * 4 + i) * 0.45, math.sin(a) * 2.4)
		d.Transparency = (t >= END_CARD) and 1 or 0.1
	end

	-- 3D red wasps bursting from Leo [10, 0, -4] and flooding dev_floor aisles
	local leoTop = V(10, groundAt(10, -4) + 6.2, -4)
	local floodU = (t >= SWARM_FLOOD) and smooth((t - SWARM_FLOOD) / 2.2) or 0
	local collapseU = (t >= EAGER_JOIN) and smooth((t - EAGER_JOIN) / 1.8) or 0
	for i, w in ipairs(WASPS) do
		local active = t >= WASP_SPLIT and t < COLLAPSE
		w.Transparency = active and 0.12 or 1
		if active then
			local localOrbit = leoTop + V(math.cos(t * 7 + i) * 2.8, math.sin(t * 9 + i * 0.7) * 1.4, math.sin(t * 7 + i) * 2.8)
			local spreadPos = localOrbit:Lerp(WASP_TARGETS[i], floodU)
			local finalPos = spreadPos:Lerp(leoTop, collapseU)
			w.CFrame = CFrame.new(finalPos) * CFrame.Angles(0, t * 8 + i, 0)
		end
	end
end

local function events(t)
	droneState(t)
	local hideU = (t >= PANTRY_HIDE) and smooth((t - PANTRY_HIDE) / 1.0) or 0
	-- Exact office_v2_zones.json cast_slots: Sam, Leo, Mia in dev_floor; Ravi in pantry near EspressoBagStack
	put("Sam", -10, -4, 0)
	put("Leo", 10, -4, 0)
	put("Mia", -10, 6, 180)
	put("Ravi", lerp(6, 4.0, hideU), lerp(36, 33.8, hideU), 180)

	-- Poses synced to narration
	if t >= COLLAPSE then
		play("Mia", "pointing")
		play("Leo", "idle")
		play("Sam", "idle")
		play("Ravi", "idle")
	elseif t >= EAGER_JOIN then
		play("Mia", "pointing")
		play("Leo", "pointing")
		play("Sam", "shocked_recoil")
		play("Ravi", "facepalm")
	elseif t >= PANTRY_HIDE then
		play("Sam", "shocked_recoil")
		play("Ravi", "facepalm")
		play("Leo", "pointing")
		play("Mia", "typing")
	elseif t >= WASP_SPLIT then
		play("Leo", "shocked_recoil")
		play("Sam", "shocked_recoil")
		play("Mia", "typing")
		play("Ravi", "shocked_recoil")
	elseif t >= L[5] and t < LOOP_START then
		play("Mia", "pointing")
		play("Sam", "typing")
		play("Leo", "typing")
		play("Ravi", "shocked_recoil")
	else
		play("Sam", "typing")
		play("Leo", "typing")
		play("Mia", "typing")
		play("Ravi", "shocked_recoil")
	end

	if t >= WASP_SPLIT then once("wasp_split", function() burst(headPos("Leo") + V(0, 3, 0), 60, RED, "WaspSplitBurst") end) end
	if t >= DB_SPIKE then once("db_spike", function() burst(dbWall.Position, 55, RED, "DbSpikeBurst") end) end
	if t >= COLLAPSE then once("wasp_collapse", function() burst(headPos("Leo") + V(0, 3, 0), 55, BLUE, "WaspCollapseBurst") end) end

	for _, item in ipairs(LEO_GUIS) do
		item.sg.Enabled = t >= LOOP_START and t < END_CARD
		if t >= COLLAPSE then
			item.lbl.Text = "SELECT * JOIN\n1 QUERY OK"
			item.lbl.TextColor3 = BLUE
		elseif t >= WASP_SPLIT then
			item.lbl.Text = "501 QUERIES!\nN+1 STORM"
			item.lbl.TextColor3 = RED
		elseif t >= FIRE_QUERY then
			item.lbl.Text = "for o in orders:\n  get_customer()"
			item.lbl.TextColor3 = YELLOW
		else
			item.lbl.Text = "ORDER HISTORY\n500 ORDERS"
			item.lbl.TextColor3 = BLUE
		end
	end

	local dbAlert = t >= DB_SPIKE and t < COLLAPSE
	for _, s in ipairs(STATUS) do s.Color = dbAlert and RED or STATUS_COL[s] end
	for _, sg in ipairs(WALL_GUIS) do sg.Enabled = dbAlert end
	dbWall.Transparency = dbAlert and 0.15 or 1
	dbSG.Enabled = dbAlert

	flash.BackgroundTransparency = (t >= WASP_SPLIT and t < COLLAPSE) and (0.72 + 0.2 * math.sin((t - WASP_SPLIT) * 11) ^ 2) or 1
	banner.Visible = dbAlert and t < END_CARD
	badge.Visible = t >= EAGER_JOIN and t < END_CARD

	card.BackgroundTransparency = t >= END_CARD and (1 - 0.88 * easeOut((t - END_CARD) / 0.5)) or 1
	endLabel.Visible = t >= END_CARD
end

----------------------------------------------------------------- 8 TIGHT 9:16 SHOTS (office_v2_zones.json anchors + V2DepthOfField)
local shots = {}
local function shot(t0, enter, update) table.insert(shots, {t0 = t0, enter = enter, update = update}) end
local function noop() end

-- 01_HOOK: dev_floor.wide push-in
shot(L[1], noop, function(t, lt, d)
	cam.FieldOfView = 54
	cam.CFrame = camPath(V(-10, 5.8, 17), V(-10, 5.6, 15), V(-10, 5.3, 6), V(-10, 5.3, 6), smooth(lt / d))
	setDof(V(0, 4.2, -4), 15, 0.28, 0)
end)

-- 02_RULE (9.35): pantry.table_chat (Ravi + YellowDrones) -> dev_floor.medium_sam (Mia)
shot(9.35, noop, function(t, lt, d)
	cam.FieldOfView = 48
	if t < L[5] then
		cam.CFrame = camPath(V(-10, 4.8, 36), V(-3, 5.0, 38), V(6, 4.2, 34), headPos("Ravi") + V(0, 1.2, 0), smooth((t - 9.35) / (L[5] - 9.35)))
		setDof(headPos("Ravi"), 7, 0.38, 0)
	else
		cam.CFrame = camPath(V(-10, 5.2, 14), V(-10, 5.0, 11), headPos("Mia"), headPos("Mia") + V(0, 0.4, 0), smooth((t - L[5]) / (18.69 - L[5])))
		setDof(headPos("Mia"), 7, 0.38, 0)
	end
end)

-- 03_INCITING (18.69): dev_floor.medium_leo tight push-in on N+1 loop
shot(18.69, noop, function(t, lt, d)
	cam.FieldOfView = 44
	cam.CFrame = camPath(V(10, 5.2, 6), V(12.5, 4.8, 2), V(10, 4.2, -6), headPos("Leo"), smooth(lt / d))
	setDof(headPos("Leo"), 6, 0.42, 0)
end)

-- 04_WASP_SPLIT (26.32): whip pull-back + trauma shake as 500 red wasps erupt
shot(WASP_SPLIT, noop, function(t, lt, d)
	local amp = 0.24 * (1 - smooth(lt / 0.9))
	cam.FieldOfView = 56
	cam.CFrame = shake(camPath(V(10, 5.2, 6), V(0, 6.0, 12), headPos("Leo") + V(0, 1.5, 0), V(4, 5.5, -4), smooth(lt / d)), amp, t)
	setDof(headPos("Leo") + V(0, 1.5, 0), 8, 0.36, 0)
end)

-- 05_ESCALATE (30.11): dev_floor.closeup_monitor -> DbSpikeWallProp through wasp flood
shot(30.11, noop, function(t, lt, d)
	cam.FieldOfView = 54
	cam.CFrame = camPath(V(0, 4.8, -1), V(0, 5.8, 6), V(0, 4.6, -12), dbWall.Position, smooth(lt / d))
	setDof(dbWall.Position, 12, 0.30, 0)
end)

-- 06_CLIMAX (40.50): pantry.espresso_counter (Ravi behind espresso bags) -> Leo shouting through wings
shot(40.50, noop, function(t, lt, d)
	cam.FieldOfView = 48
	if t < L[13] then
		cam.CFrame = camPath(V(0, 4.8, 39), V(2, 4.4, 37), V(0, 4.2, 26), headPos("Ravi"), smooth((t - 40.50) / (L[13] - 40.50)))
		setDof(headPos("Ravi"), 6, 0.40, 0)
	else
		cam.CFrame = camPath(V(10, 5.2, 6), V(12, 4.9, 3), V(10, 4.2, -6), headPos("Leo"), smooth((t - L[13]) / (EAGER_JOIN - L[13])))
		setDof(headPos("Leo"), 6, 0.40, 0)
	end
end)

-- 07_COLLAPSE (44.16): Mia eager JOIN -> wasps implode into 1 blue orb
shot(EAGER_JOIN, noop, function(t, lt, d)
	cam.FieldOfView = 50
	if t < COLLAPSE then
		cam.CFrame = camPath(V(-10, 5.2, 14), V(-10, 5.0, 11), headPos("Mia"), headPos("Mia") + V(0, 0.4, 0), smooth((t - EAGER_JOIN) / (COLLAPSE - EAGER_JOIN)))
		setDof(headPos("Mia"), 7, 0.36, 0)
	else
		cam.CFrame = camPath(V(10, 5.2, 6), V(0, 6.2, 14), headPos("Leo") + V(0, 2, 0), V(0, 4.5, -4), smooth((t - COLLAPSE) / (49.32 - COLLAPSE)))
		setDof(headPos("Leo") + V(0, 2, 0), 9, 0.36, 0)
	end
end)

-- 08_ENDCARD (49.32): dev_floor.wide lockoff with upper-middle end card
shot(49.32, noop, function(t, lt, d)
	cam.FieldOfView = 54
	cam.CFrame = camPath(V(0, 6.2, 14), V(0, 7.8, 22), V(0, 4.2, -4), V(0, 4.2, -4), smooth(lt / d))
	setDof(V(0, 4.2, -4), 12, 0.42, 0)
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
