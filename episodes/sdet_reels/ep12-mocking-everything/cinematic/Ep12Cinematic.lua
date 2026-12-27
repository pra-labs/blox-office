-- Ep12 "Mocking Everything" cinematic (LocalScript in StarterPlayer.StarterPlayerScripts)
-- Overhead device: crystal reality orb above each head. Clear + sparkling = real integration tests;
-- fills with opaque purple fog until pitch-black when everything is mocked, then cracks and leaks smoke.
-- Pure function of t = voiceover seconds. Workspace attributes: CineStartAt, Countdown, CineSpeed.
-- Timings: line starts from staging-packs/ep12-mocking-everything/preview/vo_timing.json (word starts).

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer
local cam = workspace.CurrentCamera
local SPEED = workspace:GetAttribute("CineSpeed") or 1
local START_AT = workspace:GetAttribute("CineStartAt") or 0
local COUNTDOWN = workspace:GetAttribute("Countdown") or 3
local END_T = 51.962

-- Line starts (VO seconds)
local L = {0.00, 4.00, 7.40, 10.44, 13.68, 16.44, 19.86, 23.48, 26.46, 30.50, 34.18, 37.20, 40.48, 43.68, 47.00, 49.96}
local MOCK_START = L[6]    -- Leo mocks database, clock, payment gateway
local FAKE_JSON = L[7]     -- user profiles become fake test JSON
local PITCH_BLACK = L[8]   -- purple fog swirls until pitch-black
local CELEBRATE = L[9]     -- unit tests pass, Leo celebrates early
local STAGING_FAIL = L[10] -- real databases reject everything
local CRACK = L[11]        -- black orb cracks and leaks purple smoke
local WALL_500 = L[12]     -- monitor wall flashes 50 straight server errors
local FRIDGE_FOG = L[13]   -- Ravi waves away fog near the fridge
local CONTAINERS = L[15]   -- Mia boots real containers and clears the smoke
local ENDCARD = L[16]      -- "Mocked reality breaks in prod."

local CLEAR_CYAN = Color3.fromRGB(140, 240, 255)
local TEAL = Color3.fromRGB(50, 215, 200)
local GREEN = Color3.fromRGB(92, 255, 140)
local PURPLE = Color3.fromRGB(155, 65, 245)
local DARK_ORB = Color3.fromRGB(22, 10, 34)
local RED = Color3.fromRGB(230, 40, 40)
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

----------------------------------------------------------------- world + cast
local castF = workspace:WaitForChild("Cast")
local office = workspace:WaitForChild("OfficeBase")
local C = {}
for _, n in ipairs(ALL) do
	C[n] = castF:WaitForChild(n)
	C[n]:WaitForChild("Humanoid"); C[n]:WaitForChild("HumanoidRootPart"); C[n]:WaitForChild("Head")
end

-- Safely strip any existing BugCounter GUIs from base map / cast / PlayerGui
pcall(function()
	for _, n in ipairs(ALL) do
		for _, d in ipairs(C[n]:GetDescendants()) do
			if d.Name == "BugCounter" then d:Destroy() end
		end
	end
	for _, d in ipairs(workspace:GetDescendants()) do
		if d.Name == "BugCounter" and (d:IsA("BillboardGui") or d:IsA("SurfaceGui") or d:IsA("GuiObject")) then
			d:Destroy()
		end
	end
	local pg = player:FindFirstChild("PlayerGui")
	if pg then
		for _, d in ipairs(pg:GetDescendants()) do
			if d.Name == "BugCounter" then d:Destroy() end
		end
	end
end)

local rpG = RaycastParams.new(); rpG.FilterType = Enum.RaycastFilterType.Include
local walk = {}
if office:FindFirstChild("Floor") then table.insert(walk, office.Floor) end
rpG.FilterDescendantsInstances = walk
local function groundAt(x, z) local r = workspace:Raycast(V(x, 80, z), V(0, -200, 0), rpG) return r and r.Position.Y or 0 end

local HIP = {}
for n, m in pairs(C) do local h = m:FindFirstChildOfClass("Humanoid"); HIP[n] = h.HipHeight + m.HumanoidRootPart.Size.Y / 2 end
local function put(n, x, z, yaw)
	C[n]:PivotTo(CFrame.new(x, groundAt(x, z) + HIP[n], z) * CFrame.Angles(0, math.rad(yaw or 0), 0))
end
local function headPos(n) return C[n].Head.Position end

----------------------------------------------------------------- animation
local ANIM = {idle = "rbxassetid://507766388", walk = "rbxassetid://913402848", point = "rbxassetid://507770453"}
local cache, tracks = {}, {}
local function track(n, key)
	cache[n] = cache[n] or {}
	if not cache[n][key] then
		local a = Instance.new("Animation"); a.AnimationId = ANIM[key]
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

----------------------------------------------------------------- fx + runtime props
local fx = Instance.new("Folder"); fx.Name = "CineFX"; fx.Parent = workspace
local function part(name, size, color, mat)
	local p = Instance.new("Part"); p.Name = name; p.Anchored = true; p.CanCollide = false; p.CanQuery = false
	p.Size = size; p.Color = color; p.Material = mat or Enum.Material.SmoothPlastic; p.Parent = fx
	return p
end
local function burst(pos, n, color)
	local p = Instance.new("Part"); p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.Transparency = 1; p.Size = V(1, 1, 1); p.Position = pos; p.Parent = fx
	local e = Instance.new("ParticleEmitter"); e.Rate = 0; e.TimeScale = SPEED; e.LightEmission = 0.5
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(color or PURPLE)
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0)})
	e.Speed = NumberRange.new(4, 10); e.SpreadAngle = Vector2.new(180, 180); e.Lifetime = NumberRange.new(0.45, 1.0); e.Drag = 4
	e.Parent = p; e:Emit(n or 45); Debris:AddItem(p, 4 / SPEED)
end
local fired = {}
local function once(key, fn) if not fired[key] then fired[key] = true; fn() end end

-- Runtime PantryFridge fallback (per studio_notes.json PROP_CHECK)
local FRIDGE = workspace:FindFirstChild("Fridge", true)
if not FRIDGE then
	local fy = groundAt(34, -22)
	FRIDGE = part("PantryFridge", V(3.2, 6.4, 2.8), Color3.fromRGB(220, 228, 236), Enum.Material.Metal)
	FRIDGE.CFrame = CFrame.new(35.5, fy + 3.2, -21)
	local handle = part("PantryFridgeHandle", V(0.2, 1.8, 0.3), Color3.fromRGB(160, 170, 180), Enum.Material.Metal)
	handle.CFrame = FRIDGE.CFrame * CFrame.new(-1.65, 0.4, -0.8)
end

-- Runtime PurpleFogAnchor for continuous purple smoke leak & pantry fog
local FOG_ANCHOR = part("PurpleFogAnchor", V(1, 1, 1), PURPLE)
FOG_ANCHOR.Transparency = 1
local fogEmitter = Instance.new("ParticleEmitter")
fogEmitter.Rate = 0; fogEmitter.TimeScale = SPEED; fogEmitter.LightEmission = 0.35
fogEmitter.Texture = "rbxasset://textures/particles/smoke_main.dds"
fogEmitter.Color = ColorSequence.new(PURPLE, DARK_ORB)
fogEmitter.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.7), NumberSequenceKeypoint.new(1, 2.4)})
fogEmitter.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 1)})
fogEmitter.Speed = NumberRange.new(2, 5); fogEmitter.SpreadAngle = Vector2.new(180, 180); fogEmitter.Lifetime = NumberRange.new(1.0, 2.0)
fogEmitter.Parent = FOG_ANCHOR

local PANTRY_FOG = part("PantryFogCloud", V(1, 1, 1), PURPLE)
PANTRY_FOG.Transparency = 1
PANTRY_FOG.Position = V(32, groundAt(32, -20) + 4.2, -20)
local pantryFogEmit = fogEmitter:Clone()
pantryFogEmit.Parent = PANTRY_FOG

-- Real container pods spawned when Mia boots real containers (L15)
local PODS = {}
for i = 1, 2 do
	local pod = part("RealContainerPod" .. i, V(2.0, 2.6, 2.0), TEAL, Enum.Material.Neon)
	pod.Transparency = 1
	local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Front; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 60; sg.Parent = pod
	local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.fromScale(1, 1); lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.GothamBlack
	lbl.TextScaled = true; lbl.TextColor3 = Color3.new(1, 1, 1); lbl.Text = i == 1 and "DB LIVE" or "PAY LIVE"; lbl.Parent = sg
	PODS[i] = pod
end

----------------------------------------------------------------- overhead crystal reality orbs
local ORBS = {}
local function makeOrb(n, accentColor)
	local head = C[n]:WaitForChild("Head")
	-- 3D crystal orb in CineFX
	local orb3d = part("RealityOrb_" .. n, V(1.65, 1.65, 1.65), accentColor, Enum.Material.Glass)
	orb3d.Shape = Enum.PartType.Ball; orb3d.Transparency = 0.55
	local core3d = part("RealityOrbCore_" .. n, V(0.85, 0.85, 0.85), accentColor, Enum.Material.Neon)
	core3d.Shape = Enum.PartType.Ball; core3d.Transparency = 0.35

	-- High-legibility BillboardGui crystal orb
	local bb = Instance.new("BillboardGui"); bb.Name = "RealityOrb"; bb.Adornee = head; bb.Size = UDim2.fromOffset(104, 104)
	bb.StudsOffset = V(0, 3.2, 0); bb.AlwaysOnTop = true; bb.Parent = head

	local outer = Instance.new("Frame"); outer.Size = UDim2.fromScale(0.84, 0.84); outer.Position = UDim2.fromScale(0.08, 0.08)
	outer.BackgroundColor3 = accentColor; outer.BackgroundTransparency = 0.65; outer.Parent = bb
	Instance.new("UICorner", outer).CornerRadius = UDim.new(1, 0)
	local st = Instance.new("UIStroke"); st.Thickness = 4; st.Color = Color3.fromRGB(220, 250, 255); st.Parent = outer

	local swirl = Instance.new("Frame"); swirl.Size = UDim2.fromScale(0.7, 0.7); swirl.AnchorPoint = Vector2.new(0.5, 0.5)
	swirl.Position = UDim2.fromScale(0.5, 0.5); swirl.BackgroundColor3 = PURPLE; swirl.BackgroundTransparency = 1; swirl.Parent = outer
	Instance.new("UICorner", swirl).CornerRadius = UDim.new(1, 0)

	local shine = Instance.new("Frame"); shine.Size = UDim2.fromScale(0.26, 0.16); shine.Position = UDim2.fromScale(0.2, 0.18)
	shine.Rotation = -25; shine.BackgroundColor3 = Color3.new(1, 1, 1); shine.BackgroundTransparency = 0.2; shine.BorderSizePixel = 0; shine.Parent = outer
	Instance.new("UICorner", shine).CornerRadius = UDim.new(1, 0)

	local crack1 = Instance.new("Frame"); crack1.Size = UDim2.fromScale(0.78, 0.06); crack1.AnchorPoint = Vector2.new(0.5, 0.5)
	crack1.Position = UDim2.fromScale(0.5, 0.5); crack1.Rotation = 38; crack1.BackgroundColor3 = PURPLE; crack1.BorderSizePixel = 0; crack1.Visible = false; crack1.Parent = outer
	local crack2 = crack1:Clone(); crack2.Rotation = -42; crack2.Size = UDim2.fromScale(0.65, 0.06); crack2.Parent = outer

	local tag = Instance.new("TextLabel"); tag.Size = UDim2.fromScale(1.2, 0.24); tag.Position = UDim2.fromScale(-0.1, 0.88)
	tag.BackgroundTransparency = 1; tag.Font = Enum.Font.GothamBlack; tag.TextScaled = true; tag.TextColor3 = Color3.new(1, 1, 1)
	tag.Text = ""; tag.Parent = bb
	Instance.new("UIStroke", tag).Thickness = 2

	ORBS[n] = {
		orb3d = orb3d, core3d = core3d, bb = bb, outer = outer, stroke = st,
		swirl = swirl, shine = shine, crack1 = crack1, crack2 = crack2, tag = tag, baseColor = accentColor
	}
end
makeOrb("Sam", CLEAR_CYAN)
makeOrb("Leo", CLEAR_CYAN)
makeOrb("Mia", TEAL)
makeOrb("Ravi", CLEAR_CYAN)

----------------------------------------------------------------- office props
local LEO_CUBE = workspace:FindFirstChild("Cubicle_Leo", true)
local SCREEN = LEO_CUBE and LEO_CUBE:FindFirstChild("MonScreen", true)
local SCREEN_GUIS = {}
if SCREEN then
	for _, face in ipairs({Enum.NormalId.Front, Enum.NormalId.Back}) do
		local sg = Instance.new("SurfaceGui"); sg.Face = face; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 60; sg.Enabled = false; sg.Parent = SCREEN
		local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundColor3 = Color3.fromRGB(22, 24, 34); t.Font = Enum.Font.GothamBlack
		t.TextScaled = true; t.TextColor3 = GREEN; t.Text = "UNIT PASS"; t.Parent = sg
		table.insert(SCREEN_GUIS, {sg = sg, lbl = t})
	end
end

local STATUS, STATUS_COL = {}, {}
for i = 1, 4 do
	local s = workspace:FindFirstChild("StatusScreen" .. i, true)
	if s and s:IsA("BasePart") then table.insert(STATUS, s); STATUS_COL[s] = s.Color end
end

----------------------------------------------------------------- GUI (9:16 stage, centred)
local gui = Instance.new("ScreenGui"); gui.IgnoreGuiInset = true; gui.ResetOnSpawn = false; gui.DisplayOrder = 10
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; gui.Parent = player.PlayerGui

local flash = Instance.new("Frame"); flash.Size = UDim2.fromScale(1, 1); flash.BackgroundColor3 = RED; flash.BackgroundTransparency = 1
flash.BorderSizePixel = 0; flash.ZIndex = 2; flash.Parent = gui

local card = Instance.new("Frame"); card.Size = UDim2.fromScale(1, 1); card.BackgroundColor3 = Color3.new(0, 0, 0); card.BackgroundTransparency = 1
card.BorderSizePixel = 0; card.ZIndex = 3; card.Parent = gui

local stage = Instance.new("Frame"); stage.AnchorPoint = Vector2.new(0.5, 0.5); stage.Position = UDim2.fromScale(0.5, 0.5)
stage.Size = UDim2.fromScale(1, 1); stage.BackgroundTransparency = 1; stage.ZIndex = 5; stage.Parent = gui
local ar = Instance.new("UIAspectRatioConstraint"); ar.AspectRatio = 9 / 16; ar.Parent = stage

local banner = Instance.new("TextLabel"); banner.AnchorPoint = Vector2.new(0.5, 0); banner.Position = UDim2.fromScale(0.5, 0.08); banner.Size = UDim2.fromScale(0.84, 0.075)
banner.BackgroundColor3 = RED; banner.Font = Enum.Font.GothamBlack; banner.TextScaled = true; banner.TextColor3 = Color3.new(1, 1, 1)
banner.Text = "500 SERVER ERRORS (x50)"; banner.Visible = false; banner.Parent = stage
Instance.new("UICorner", banner).CornerRadius = UDim.new(0.15, 0)

local mockBadge = Instance.new("TextLabel"); mockBadge.AnchorPoint = Vector2.new(0.5, 0.5); mockBadge.Position = UDim2.fromScale(0.5, 0.21); mockBadge.Size = UDim2.fromScale(0.76, 0.075)
mockBadge.BackgroundColor3 = PURPLE; mockBadge.Font = Enum.Font.GothamBlack; mockBadge.TextScaled = true; mockBadge.TextColor3 = Color3.new(1, 1, 1)
mockBadge.Text = "MOCKED: DB + CLOCK + PAY"; mockBadge.Visible = false; mockBadge.Parent = stage
Instance.new("UICorner", mockBadge).CornerRadius = UDim.new(0.2, 0)

local endLabel = Instance.new("TextLabel"); endLabel.Size = UDim2.fromScale(0.9, 0.2); endLabel.Position = UDim2.fromScale(0.05, 0.2); endLabel.BackgroundTransparency = 1
endLabel.Font = Enum.Font.GothamBlack; endLabel.TextScaled = true; endLabel.TextWrapped = true; endLabel.TextColor3 = Color3.new(1, 1, 1)
endLabel.Text = "MOCKED REALITY BREAKS IN PROD."; endLabel.Visible = false; endLabel.Parent = stage

local black = Instance.new("Frame"); black.Size = UDim2.fromScale(1, 1); black.BackgroundColor3 = Color3.new(0, 0, 0); black.BorderSizePixel = 0
black.Visible = false; black.ZIndex = 10; black.Parent = gui
local cd = Instance.new("TextLabel"); cd.Size = UDim2.fromScale(1, 0.25); cd.Position = UDim2.fromScale(0, 0.375); cd.BackgroundTransparency = 1; cd.Font = Enum.Font.GothamBlack
cd.TextScaled = true; cd.TextColor3 = Color3.new(1, 1, 1); cd.Text = ""; cd.Parent = black

----------------------------------------------------------------- state (pure functions of t)
local function orbState(t)
	for _, n in ipairs(ALL) do
		local o = ORBS[n]
		local bob = math.sin(t * 2.6 + (#n)) * 0.14
		local pos = headPos(n) + V(0, 3.2 + bob, 0)
		o.orb3d.Position = pos
		o.core3d.Position = pos
		if n ~= "Leo" then
			o.orb3d.Color = o.baseColor
			o.orb3d.Material = Enum.Material.Glass
			o.orb3d.Transparency = 0.5
			o.core3d.Color = o.baseColor
			o.core3d.Transparency = 0.35
			o.outer.BackgroundColor3 = o.baseColor
			o.outer.BackgroundTransparency = 0.65
			o.swirl.BackgroundTransparency = 1
			o.crack1.Visible = false; o.crack2.Visible = false
			o.tag.Text = n == "Mia" and "INTEGRATION" or ""
			o.tag.TextColor3 = TEAL
		end
	end

	-- Leo's orb progression: clear -> fogging -> pitch-black -> cracked -> cleared by real containers
	local lo = ORBS.Leo
	local mockAmt = 0
	if t >= MOCK_START and t < CONTAINERS then
		mockAmt = clamp01((t - MOCK_START) / (PITCH_BLACK - MOCK_START))
	elseif t >= CONTAINERS then
		mockAmt = 1 - smooth((t - CONTAINERS) / 1.5)
	end
	local cracked = t >= CRACK and t < CONTAINERS
	local orbCol = CLEAR_CYAN:Lerp(PURPLE, clamp01(mockAmt * 1.4)):Lerp(DARK_ORB, clamp01((mockAmt - 0.5) * 2))
	lo.orb3d.Color = orbCol
	lo.orb3d.Transparency = lerp(0.5, 0.05, mockAmt)
	lo.core3d.Color = mockAmt > 0.3 and PURPLE or CLEAR_CYAN
	lo.core3d.Transparency = lerp(0.35, 0.1, mockAmt)
	lo.outer.BackgroundColor3 = orbCol
	lo.outer.BackgroundTransparency = lerp(0.65, 0.08, mockAmt)
	lo.swirl.BackgroundTransparency = lerp(1, 0.15, mockAmt)
	lo.swirl.Rotation = t * 140
	lo.shine.BackgroundTransparency = lerp(0.2, 0.9, mockAmt)
	lo.crack1.Visible = cracked; lo.crack2.Visible = cracked
	if t >= CONTAINERS then
		lo.tag.Text = "CONTAINERS OK"; lo.tag.TextColor3 = TEAL
	elseif cracked then
		lo.tag.Text = "LEAK!"; lo.tag.TextColor3 = RED
	elseif mockAmt > 0.6 then
		lo.tag.Text = "ALL MOCKED"; lo.tag.TextColor3 = PURPLE
	elseif t >= MOCK_START then
		lo.tag.Text = "MOCKING..."; lo.tag.TextColor3 = PURPLE
	else
		lo.tag.Text = ""
	end
end

local function events(t)
	-- Character positions
	local sam_u = smooth((t - L[3]) / (L[4] - L[3]))
	put("Sam", lerp(-26, -14, sam_u), -2, sam_u < 1 and 90 or 180)
	local mia_u = t >= CONTAINERS and smooth((t - CONTAINERS) / 1.2) or 0
	put("Mia", lerp(-24, -13, mia_u), lerp(10, -4, mia_u), mia_u > 0 and 150 or 180)
	put("Leo", -8, -10, 180)
	put("Ravi", 32, -20, 180)

	orbState(t)

	-- Fog & containers
	FOG_ANCHOR.Position = headPos("Leo") + V(0, 3.2, 0)
	fogEmitter.Rate = (t >= CRACK and t < CONTAINERS) and 28 or 0
	pantryFogEmit.Rate = (t >= FRIDGE_FOG and t < CONTAINERS) and 22 or 0

	local showPods = t >= CONTAINERS
	for i, pod in ipairs(PODS) do
		pod.Transparency = showPods and 0.15 or 1
		local py = groundAt(-16 + i * 3, -6) + 1.3
		pod.CFrame = CFrame.new(-16 + i * 3, py, -6) * CFrame.Angles(0, t * 0.8 + i, 0)
	end

	-- Leo's monitor
	for _, item in ipairs(SCREEN_GUIS) do
		item.sg.Enabled = t >= CELEBRATE and t < ENDCARD
		if t >= CONTAINERS then
			item.lbl.Text = "200 REAL DB OK"; item.lbl.TextColor3 = TEAL
		elseif t >= STAGING_FAIL then
			item.lbl.Text = "500 DB REJECTED"; item.lbl.TextColor3 = RED
		else
			item.lbl.Text = "UNIT PASS (FAKE)"; item.lbl.TextColor3 = GREEN
		end
	end

	-- Monitor wall & alarm
	local wallErr = t >= WALL_500 and t < CONTAINERS
	for _, s in ipairs(STATUS) do
		local blink = (math.sin(t * 14) > 0)
		s.Color = wallErr and (blink and RED or Color3.fromRGB(90, 15, 15)) or (t >= CONTAINERS and TEAL or STATUS_COL[s])
	end
	flash.BackgroundTransparency = (wallErr and t < ENDCARD) and (0.68 + 0.22 * math.sin((t - WALL_500) * 10) ^ 2) or 1

	-- Stage banners (hidden when end card appears)
	mockBadge.Visible = t >= MOCK_START and t < STAGING_FAIL
	banner.Visible = t >= STAGING_FAIL and t < CONTAINERS and t < ENDCARD
	banner.Text = t >= WALL_500 and "500 SERVER ERRORS (x50)" or "STAGING REJECTED"

	-- End card
	card.BackgroundTransparency = t >= ENDCARD and (1 - 0.88 * easeOut((t - ENDCARD) / 0.5)) or 1
	endLabel.Visible = t >= ENDCARD
end

----------------------------------------------------------------- SHOTS
local shots = {}
local function shot(t0, enter, update) table.insert(shots, {t0 = t0, enter = enter, update = update}) end
local function idleAll() for _, n in ipairs(ALL) do play(n, "idle") end end

-- L1 wide aerial, all four crystal reality orbs visible
shot(L[1], idleAll, function(t, lt, d)
	cam.FieldOfView = 56
	cam.CFrame = camPath(V(-42.1, 53.6, 71.3), V(-40.6, 51.1, 68.1), V(-9.8, 0.4, 3.8), V(-9.8, 0.4, 3.8), smooth(lt / d))
end)
-- L2 rule highlight: Sam's clear crystal orb
shot(L[2], idleAll, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 50
	cam.CFrame = camPath(hp + V(1.5, 1.5, 9.5), hp + V(0.5, 1.8, 5.8), hp + V(0, 1.5, 0), hp + V(0, 1.8, 0), smooth(lt / d))
end)
-- L3 Mia's orb sparkles clearly beside the monitor wall
shot(L[3], function() play("Mia", "idle"); play("Sam", "walk") end, function(t, lt, d)
	local hp = headPos("Mia")
	play("Sam", t < L[4] and "walk" or "idle")
	cam.FieldOfView = 50
	cam.CFrame = camPath(hp + V(-4, 1.5, 9), hp + V(-2, 1.6, 6.2), hp + V(0, 1.4, 0), hp + V(0, 1.6, 0), smooth(lt / d))
end)
-- L4 Sam checks his clear orb before approving code
shot(L[4], function() play("Sam", "point", 0.7) end, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(3, 1.2, 8), hp + V(1.8, 1.5, 5.5), hp + V(0, 1.3, 0), hp + V(0, 1.5, 0), smooth(lt / d))
end)
-- L5 Leo builds new billing service alone
shot(L[5], function() idleAll() end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 54
	cam.CFrame = camPath(hp + V(7, 1.8, 10), hp + V(5, 1.6, 7), hp + V(0, 0.8, 0), hp + V(0, 1.0, 0), smooth(lt / d))
end)
-- L6 He mocks database, clock, payment gateway
shot(L[6], function() play("Leo", "idle") end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 50
	cam.CFrame = camPath(hp + V(5, 1.4, 7.5), hp + V(3.8, 1.6, 5.8), hp + V(0, 1.4, 0), hp + V(0, 1.7, 0), smooth(lt / d))
end)
-- L7 User profiles become fake test JSON
shot(L[7], function() play("Leo", "idle") end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(-5, 1.4, 6.5), hp + V(-3.5, 1.7, 5.0), hp + V(0, 1.6, 0), hp + V(0, 1.8, 0), smooth(lt / d))
end)
-- L8 Purple fog swirls inside his orb until pitch-black
shot(L[8], function() play("Leo", "idle") end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 46
	cam.CFrame = camPath(hp + V(3.5, 1.8, 5.5), hp + V(2.4, 2.0, 4.4), hp + V(0, 2.2, 0), hp + V(0, 2.3, 0), smooth(lt / d))
end)
-- L9 Every unit test passes so Leo celebrates early
shot(L[9], function() play("Leo", "point", 0.9) end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 52
	cam.CFrame = camPath(hp + V(5.5, 1.2, 6.5), hp + V(4.2, 1.4, 5.5), hp + V(0, 1.0, 0), hp + V(0, 1.2, 0), smooth(lt / d))
end)
-- L10 Staging boots up, real databases reject everything
shot(L[10], idleAll, function(t, lt, d)
	local mp = SCREEN and SCREEN.Position or V(-8, 5, -15)
	cam.FieldOfView = 50
	cam.CFrame = camPath(mp + V(8, 3, 13), mp + V(4, 1.6, 9.5), mp, mp, smooth(lt / d))
end)
-- L11 His black orb cracks and leaks purple smoke
shot(L[11], function() play("Leo", "idle") end, function(t, lt, d)
	local hp = headPos("Leo")
	local amp = 0.18 * (1 - smooth(lt / 0.6))
	cam.FieldOfView = 48
	cam.CFrame = shake(camPath(hp + V(4.5, 2.0, 5.2), hp + V(3.2, 2.2, 4.2), hp + V(0, 2.2, 0), hp + V(0, 2.3, 0), smooth(lt / d)), amp, t)
	once("orb_crack", function() burst(hp + V(0, 3.2, 0), 55, PURPLE) end)
end)
-- L12 Whip-pan monitor wall flashing 50 straight server errors
shot(L[12], idleAll, function(t, lt, d)
	local a = lerp(-0.45, 0.45, smooth(lt / d))
	cam.FieldOfView = 62
	cam.CFrame = look(V(-12, 4, -6) + V(math.sin(a) * 44, 13, math.cos(a) * 44), V(-12, 6, -14))
end)
-- L13 Ravi waves away fog coughing near the fridge
shot(L[13], function() play("Ravi", "point", 1.2) end, function(t, lt, d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 54
	cam.CFrame = camPath(V(18, 8, -5), V(24, 6.5, -12), rp + V(1, 0.8, 0), rp + V(1, 0.8, 0), smooth(lt / d))
end)
-- L14 Leo sighs, "It worked against my fake database!"
shot(L[14], function() play("Leo", "idle") end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 46
	cam.CFrame = camPath(hp + V(-6.5, 1.4, 4.5), hp + V(-4.8, 1.5, 3.4), hp + V(0, 1.1, 0), hp + V(0, 1.2, 0), smooth(lt / d))
end)
-- L15 Mia boots real containers and clears the smoke
shot(L[15], function() play("Mia", "walk") end, function(t, lt, d)
	local hp = headPos("Mia")
	play("Mia", lt < 1.2 and "walk" or "point", 0.9)
	cam.FieldOfView = 54
	cam.CFrame = camPath(hp + V(4, 1.6, 10), hp + V(2, 1.8, 8), hp + V(0, 1.0, 0), hp + V(0, 1.2, 0), smooth(lt / d))
	once("real_pods", function() burst(hp + V(2, 1.5, -4), 45, TEAL) end)
end)
-- L16 Pull-back lockoff + end card
shot(L[16], idleAll, function(t, lt, d)
	cam.FieldOfView = 58
	cam.CFrame = camPath(V(-14, 8, 6), V(-40, 42, 56), V(-14, 4, -12), V(-4, 3, -4), smooth(lt / d))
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
