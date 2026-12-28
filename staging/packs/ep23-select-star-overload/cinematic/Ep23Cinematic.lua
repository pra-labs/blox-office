-- Ep23 "Select Star Overload" cinematic (v2 — OfficeV2 enclosed zones + V2DepthOfField)
-- Primary zone: dev_floor | Secondary zone: pantry | Lighting preset: normal
-- Pure function of t = voiceover seconds. Workspace attributes: CineStartAt, Countdown, CineSpeed.
-- Timings: line starts & END_T from staging-packs/ep23-select-star-overload/preview/vo_timing.json.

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
local END_T = 53.007

-- Line starts (VO seconds, 16 locked lines)
local L = {0.00, 3.68, 7.22, 10.68, 13.52, 17.04, 20.42, 23.48, 27.10, 30.98, 34.46, 38.28, 41.62, 45.20, 48.64, 51.42}
local SELECT_STAR = L[7]  -- "Instead of one column, he writes SELECT star."
local INFLATE = L[9]      -- "Instantly, Leo's envelope inflates into a concrete container."
local WIRE_SNAP = L[10]   -- "Heavy network wires groan and snap across cubicles."
local MEM_SPIKE = L[11]   -- "Across the monitor wall, API memory spikes red."
local DUCK_SNACKS = L[12] -- "Sam ducks under desks as Ravi drops snacks."
local CLEAN_TWO = L[14]   -- "I rewrite his query selecting two columns cleanly."
local SHRINK = L[15]      -- "His crushing container shrinks back into paper."
local END_CARD = L[16]    -- "Select only what you need."

local BLUE = Color3.fromRGB(95, 195, 255)
local TEAL = Color3.fromRGB(40, 200, 200)
local CARDBOARD = Color3.fromRGB(210, 170, 115)
local CONCRETE = Color3.fromRGB(110, 114, 122)
local RED = Color3.fromRGB(238, 44, 58)
local DARK = Color3.fromRGB(24, 28, 36)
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

----------------------------------------------------------------- v2 lighting preset ("normal") + V2DepthOfField
pcall(function() Lighting.Technology = Enum.Technology.Future end)
Lighting.ClockTime = 14.5
Lighting.Brightness = 2.4
Lighting.ExposureCompensation = 0.1
Lighting.Ambient = Color3.fromRGB(90, 96, 110)
Lighting.OutdoorAmbient = Color3.fromRGB(110, 120, 140)

local bloom = Lighting:FindFirstChild("V2Bloom") or Instance.new("BloomEffect", Lighting)
bloom.Name = "V2Bloom"; bloom.Intensity = 0.25; bloom.Size = 24; bloom.Threshold = 1.6

local cc = Lighting:FindFirstChild("V2ColorCorrection") or Instance.new("ColorCorrectionEffect", Lighting)
cc.Name = "V2ColorCorrection"; cc.TintColor = Color3.fromRGB(255, 252, 246)

local dof = Lighting:FindFirstChild("V2DepthOfField")
if not dof then
	dof = Instance.new("DepthOfFieldEffect")
	dof.Name = "V2DepthOfField"
	dof.Parent = Lighting
end
dof.Enabled = true
dof.FocusDistance = 14
dof.InFocusRadius = 12
dof.FarIntensity = 0.22
dof.NearIntensity = 0.0

local function setDof(targetPos, radius, farInt, nearInt)
	local dist = math.clamp((cam.CFrame.Position - targetPos).Magnitude, 3, 90)
	dof.FocusDistance = lerp(dof.FocusDistance, dist, 0.28)
	dof.InFocusRadius = lerp(dof.InFocusRadius, radius or 10, 0.25)
	dof.FarIntensity = lerp(dof.FarIntensity, farInt or 0.22, 0.25)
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
	local p = Instance.new("Part"); p.Name = name or "PayloadBurst"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false
	p.Transparency = 1; p.Size = V(1, 1, 1); p.Position = pos; p.Parent = fx
	local e = Instance.new("ParticleEmitter"); e.Rate = 0; e.TimeScale = SPEED; e.LightEmission = 0.85
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(color or RED)
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0)})
	e.Speed = NumberRange.new(5, 11); e.SpreadAngle = Vector2.new(180, 180); e.Lifetime = NumberRange.new(0.45, 0.95); e.Drag = 4
	e.Parent = p; e:Emit(n or 45); Debris:AddItem(p, 4 / SPEED)
end
local fired = {}
local function once(key, fn) if not fired[key] then fired[key] = true; fn() end end

----------------------------------------------------------------- overhead payload crate BillboardGuis
local CRATES = {}
local function makeCrateGui(n, col, text, w, h)
	local head = C[n]:WaitForChild("Head")
	local old = head:FindFirstChild("PayloadCrate"); if old then old:Destroy() end
	local bb = Instance.new("BillboardGui"); bb.Name = "PayloadCrate"; bb.Adornee = head; bb.Size = UDim2.fromOffset(w or 108, h or 64)
	bb.StudsOffset = V(0, 2.9, 0); bb.AlwaysOnTop = true; bb.Parent = head

	local box = Instance.new("Frame"); box.AnchorPoint = Vector2.new(0.5, 0.5); box.Position = UDim2.fromScale(0.5, 0.5)
	box.Size = UDim2.fromScale(0.86, 0.82); box.BackgroundColor3 = DARK; box.BackgroundTransparency = 0.2; box.BorderSizePixel = 0; box.Parent = bb
	Instance.new("UICorner", box).CornerRadius = UDim.new(0.22, 0)
	local st = Instance.new("UIStroke"); st.Thickness = 4; st.Color = col; st.Parent = box

	local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.fromScale(0.92, 0.8); lbl.Position = UDim2.fromScale(0.04, 0.1)
	lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.GothamBlack; lbl.TextScaled = true; lbl.TextColor3 = col
	lbl.Text = text; lbl.Parent = box

	CRATES[n] = {gui = bb, box = box, stroke = st, lbl = lbl, col = col, baseText = text}
end
makeCrateGui("Sam", BLUE, "2 KB", 100, 56)
makeCrateGui("Leo", BLUE, "2 KB", 104, 58)
makeCrateGui("Mia", TEAL, "2 COLS", 104, 58)
makeCrateGui("Ravi", CARDBOARD, "64 KB", 112, 62)

----------------------------------------------------------------- runtime CineFX 3D props (OfficeV2 coords)
local concreteCrate = Instance.new("Part"); concreteCrate.Name = "ConcreteContainerProp"; concreteCrate.Anchored = true; concreteCrate.CanCollide = false
concreteCrate.Size = V(1.4, 0.3, 1.0); concreteCrate.Material = Enum.Material.Concrete; concreteCrate.Color = BLUE
concreteCrate.Position = V(10, 6.2, -4); concreteCrate.Transparency = 1; concreteCrate.Parent = fx

local WIRES = {}
for i = 1, 4 do
	local w = Instance.new("Part"); w.Name = "NetworkWire_" .. i; w.Anchored = true; w.CanCollide = false
	w.Size = V(0.28, 0.28, 18); w.Material = Enum.Material.Neon; w.Color = BLUE
	w.Position = V(-10 + i * 4.5, 6.5, -2); w.Transparency = 0.35; w.Parent = fx
	WIRES[i] = w
end

local existingFridge = workspace:FindFirstChild("Fridge", true)
local fridgeProp = Instance.new("Part"); fridgeProp.Name = "PantryFridgeProp"; fridgeProp.Anchored = true; fridgeProp.CanCollide = false
fridgeProp.Size = V(4.0, 7.5, 3.5); fridgeProp.Material = Enum.Material.Metal; fridgeProp.Color = Color3.fromRGB(205, 212, 220)
fridgeProp.Position = V(14, 3.75, 24.5); fridgeProp.Transparency = existingFridge and 1 or 0; fridgeProp.Parent = fx

local snackProp = Instance.new("Part"); snackProp.Name = "RaviSnackBoxProp"; snackProp.Anchored = true; snackProp.CanCollide = false
snackProp.Size = V(1.2, 0.8, 1.0); snackProp.Material = Enum.Material.SmoothPlastic; snackProp.Color = CARDBOARD
snackProp.Position = V(7.2, 3.5, 35.5); snackProp.Transparency = 0; snackProp.Parent = fx

----------------------------------------------------------------- office props & monitor wall
local LEO_CUBE = workspace:FindFirstChild("Cubicle_Leo", true)
local SCREEN = LEO_CUBE and LEO_CUBE:FindFirstChild("MonScreen", true)
local LEO_GUIS = {}
if SCREEN then
	for _, face in ipairs({Enum.NormalId.Front, Enum.NormalId.Back}) do
		local sg = Instance.new("SurfaceGui"); sg.Face = face; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 60; sg.Enabled = false; sg.Parent = SCREEN
		local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundColor3 = Color3.fromRGB(20, 24, 34); t.Font = Enum.Font.GothamBlack
		t.TextScaled = true; t.TextColor3 = BLUE; t.Text = "SELECT active FROM users"; t.Parent = sg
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
		t.TextScaled = true; t.TextColor3 = Color3.fromRGB(255, 115, 125); t.Text = "API MEMORY: 99% OOM"; t.Parent = sg
		table.insert(WALL_GUIS, {sg = sg, lbl = t})
	end
end

local wallFallback = Instance.new("Part"); wallFallback.Name = "ApiMemoryWallProp"; wallFallback.Anchored = true; wallFallback.CanCollide = false
wallFallback.Size = V(14, 5.5, 0.4); wallFallback.Position = V(0, 7.2, -16); wallFallback.Color = RED; wallFallback.Material = Enum.Material.Neon
wallFallback.Transparency = 1; wallFallback.Parent = fx
local wallSG = Instance.new("SurfaceGui"); wallSG.Face = Enum.NormalId.Front; wallSG.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; wallSG.PixelsPerStud = 45; wallSG.Enabled = false; wallSG.Parent = wallFallback
local wallLbl = Instance.new("TextLabel"); wallLbl.Size = UDim2.fromScale(1, 1); wallLbl.BackgroundColor3 = Color3.fromRGB(46, 8, 12); wallLbl.Font = Enum.Font.GothamBlack
wallLbl.TextScaled = true; wallLbl.TextColor3 = Color3.fromRGB(255, 115, 125); wallLbl.Text = "API MEMORY SPIKE  |  SELECT *"; wallLbl.Parent = wallSG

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
endLabel.Text = "SELECT ONLY WHAT YOU NEED."; endLabel.Visible = false; endLabel.Parent = stage

local banner = Instance.new("TextLabel"); banner.AnchorPoint = Vector2.new(0.5, 0); banner.Position = UDim2.fromScale(0.5, 0.08); banner.Size = UDim2.fromScale(0.84, 0.07)
banner.BackgroundColor3 = RED; banner.Font = Enum.Font.GothamBlack; banner.TextScaled = true; banner.TextColor3 = Color3.new(1, 1, 1)
banner.Text = "API MEMORY SPIKE: SELECT *"; banner.Visible = false; banner.Parent = stage
Instance.new("UICorner", banner).CornerRadius = UDim.new(0.2, 0)

local badge = Instance.new("TextLabel"); badge.AnchorPoint = Vector2.new(0.5, 0.5); badge.Position = UDim2.fromScale(0.5, 0.22); badge.Size = UDim2.fromScale(0.76, 0.075)
badge.BackgroundColor3 = Color3.fromRGB(16, 46, 48); badge.Font = Enum.Font.GothamBlack; badge.TextScaled = true; badge.TextColor3 = TEAL
badge.Text = "2 COLUMNS: 2 KB"; badge.Visible = false; badge.Parent = stage
Instance.new("UICorner", badge).CornerRadius = UDim.new(0.2, 0)

local black = Instance.new("Frame"); black.Size = UDim2.fromScale(1, 1); black.BackgroundColor3 = Color3.new(0, 0, 0); black.BorderSizePixel = 0; black.ZIndex = 10; black.Visible = false; black.Parent = gui
local cd = Instance.new("TextLabel"); cd.Size = UDim2.fromScale(1, 0.25); cd.Position = UDim2.fromScale(0, 0.375); cd.BackgroundTransparency = 1; cd.Font = Enum.Font.GothamBlack
cd.TextScaled = true; cd.TextColor3 = Color3.new(1, 1, 1); cd.Text = ""; cd.Parent = black

----------------------------------------------------------------- state (pure functions of t)
local function crateState(t)
	local heavyFactor = 0
	if t >= INFLATE and t < SHRINK then
		heavyFactor = smooth((t - INFLATE) / 1.2)
	elseif t >= SHRINK then
		heavyFactor = 1 - smooth((t - SHRINK) / 1.0)
	end

	for _, n in ipairs(ALL) do
		local c = CRATES[n]
		c.gui.Enabled = t < END_CARD
		local hover = math.sin(t * 3 + (n == "Sam" and 0 or 1.5)) * 0.14
		if n == "Leo" then
			local w = lerp(104, 188, heavyFactor)
			local h = lerp(58, 126, heavyFactor)
			c.gui.Size = UDim2.fromOffset(w, h)
			c.gui.StudsOffset = V(0, lerp(2.9, 2.2, heavyFactor) + (heavyFactor > 0.2 and 0 or hover), 0)
			if heavyFactor > 0.2 then
				c.stroke.Color = RED
				c.box.BackgroundColor3 = Color3.fromRGB(48, 36, 40)
				c.lbl.TextColor3 = Color3.fromRGB(255, 130, 130)
				c.lbl.Text = "SELECT *\n480 MB"
			else
				c.stroke.Color = BLUE
				c.box.BackgroundColor3 = DARK
				c.lbl.TextColor3 = BLUE
				c.lbl.Text = "2 KB"
			end
		else
			c.gui.StudsOffset = V(0, 2.9 + hover, 0)
		end
	end

	concreteCrate.Transparency = (heavyFactor > 0.05 and t < END_CARD) and 0.05 or 1
	concreteCrate.Size = V(lerp(1.4, 7.6, heavyFactor), lerp(0.3, 4.6, heavyFactor), lerp(1.0, 4.6, heavyFactor))
	concreteCrate.Color = heavyFactor > 0.2 and CONCRETE or BLUE
	concreteCrate.Material = heavyFactor > 0.2 and Enum.Material.Concrete or Enum.Material.Neon
	concreteCrate.Position = V(10, groundAt(10, -4) + 6.4 - heavyFactor * 1.4, -4)
end

local function events(t)
	crateState(t)
	local samDuck = (t >= DUCK_SNACKS and t < CLEAN_TWO) and 1 or 0
	-- Exact office_v2_zones.json cast_slots: Sam, Leo, Mia in dev_floor; Ravi in pantry near Fridge
	put("Sam", -10, -4 - samDuck * 1.2, 0)
	put("Leo", 10, -4, 0)
	put("Mia", -10, 6, 180)
	put("Ravi", 6, 36, 180)

	-- Poses synced to narration
	if t >= CLEAN_TWO then
		play("Mia", "pointing")
		play("Leo", t >= SHRINK and "idle" or "facepalm")
		play("Sam", "idle")
		play("Ravi", "idle")
	elseif t >= DUCK_SNACKS then
		play("Sam", "shocked_recoil")
		play("Ravi", "shocked_recoil")
		play("Leo", "facepalm")
		play("Mia", "typing")
	elseif t >= INFLATE then
		play("Leo", "shocked_recoil")
		play("Sam", "shocked_recoil")
		play("Mia", "typing")
		play("Ravi", "idle")
	elseif t >= L[5] and t < SELECT_STAR then
		play("Mia", "pointing")
		play("Sam", "typing")
		play("Leo", "typing")
		play("Ravi", "idle")
	else
		play("Sam", "typing")
		play("Leo", "typing")
		play("Mia", "typing")
		play("Ravi", "idle")
	end

	if t >= INFLATE then once("crate_inflate", function() burst(headPos("Leo") + V(0, 3, 0), 55, CONCRETE, "CrateInflateBurst") end) end
	if t >= WIRE_SNAP then once("wire_snap", function() burst(V(0, 5.5, -2), 55, RED, "WireSnapBurst") end) end
	if t >= SHRINK then once("shrink_clean", function() burst(headPos("Leo") + V(0, 2.8, 0), 50, TEAL, "ShrinkCleanBurst") end) end

	-- Pantry fridge & snack drop at pantry zone
	fridgeProp.Position = V(14, groundAt(14, 24.5) + 3.75, 24.5)
	local dropU = t >= DUCK_SNACKS and clamp01((t - DUCK_SNACKS) / 0.45) or 0
	local floorY = groundAt(7.2, 35.5) + 0.4
	snackProp.Transparency = t < END_CARD and 0 or 1
	snackProp.CFrame = CFrame.new(7.2, lerp(3.4, floorY, dropU * dropU), 35.5) * CFrame.Angles(0, 0, math.rad(lerp(0, 35, dropU)))

	-- Network wires strain and snap at L10 across dev_floor
	local snapped = t >= WIRE_SNAP and t < SHRINK
	for i, w in ipairs(WIRES) do
		w.Transparency = t < END_CARD and 0.25 or 1
		if snapped then
			w.Color = RED
			w.CFrame = CFrame.new(-10 + i * 4.5, 5.2 - (i % 2) * 1.1, -2 + math.sin(t * 20 + i) * 0.15) * CFrame.Angles(math.rad(28 * (i % 2 == 0 and 1 or -1)), 0, 0)
		else
			w.Color = BLUE
			w.CFrame = CFrame.new(-10 + i * 4.5, 6.5, -2)
		end
	end

	-- Leo cubicle monitor
	for _, item in ipairs(LEO_GUIS) do
		item.sg.Enabled = t >= L[6] and t < END_CARD
		if t >= CLEAN_TWO then
			item.lbl.Text = "SELECT id, active\nFROM users  (2 KB)"
			item.lbl.TextColor3 = TEAL
		elseif t >= SELECT_STAR then
			item.lbl.Text = "SELECT *\nFROM users  (480 MB)"
			item.lbl.TextColor3 = RED
		else
			item.lbl.Text = "SELECT active\nFROM users"
			item.lbl.TextColor3 = BLUE
		end
	end

	-- Monitor wall API memory spike
	local memRed = t >= MEM_SPIKE and t < SHRINK
	for _, s in ipairs(STATUS) do s.Color = memRed and RED or (t >= SHRINK and TEAL or STATUS_COL[s]) end
	for _, w in ipairs(WALL_GUIS) do
		w.sg.Enabled = t >= MEM_SPIKE and t < END_CARD
		if t >= SHRINK then
			w.lbl.Text = "API MEMORY: 18% OK"
			w.lbl.TextColor3 = TEAL
		else
			w.lbl.Text = "API MEMORY: 99% OOM"
			w.lbl.TextColor3 = Color3.fromRGB(255, 115, 125)
		end
	end
	wallFallback.Transparency = (#STATUS == 0 and t >= MEM_SPIKE and t < END_CARD) and 0.18 or 1
	wallSG.Enabled = (#STATUS == 0 and t >= MEM_SPIKE and t < END_CARD)
	wallLbl.Text = t >= SHRINK and "API MEMORY: 18% OK" or "API MEMORY SPIKE  |  SELECT *"

	flash.BackgroundTransparency = memRed and (0.74 + 0.2 * math.sin((t - MEM_SPIKE) * 10) ^ 2) or 1
	banner.Visible = memRed and t < END_CARD
	badge.Visible = t >= CLEAN_TWO and t < END_CARD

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
	setDof(headPos("Mia"), 8, 0.22, 0)
end)

-- 02_RULE (9.54): pantry.wide framing Ravi near Fridge -> dev_floor.medium_sam framing Mia
shot(9.54, noop, function(t, lt, d)
	cam.FieldOfView = 48
	if t < L[5] then
		cam.CFrame = camPath(V(-12, 6.0, 41), V(-4, 5.2, 38), V(4, 4.2, 30), headPos("Ravi"), smooth((t - 9.54) / (L[5] - 9.54)))
		setDof(headPos("Ravi"), 8, 0.28, 0)
	else
		cam.CFrame = camPath(V(-10, 5.2, 14), V(-10, 5.0, 11), headPos("Mia"), headPos("Mia") + V(0, 0.4, 0), smooth((t - L[5]) / (19.08 - L[5])))
		setDof(headPos("Mia"), 7, 0.28, 0)
	end
end)

-- 03_INCITING (19.08): dev_floor.medium_leo tight push-in
shot(19.08, noop, function(t, lt, d)
	cam.FieldOfView = 44
	cam.CFrame = camPath(V(16, 5.6, -6.2), V(14.2, 5.2, -6), headPos("Leo"), headPos("Leo") - V(0, 0.3, 0), smooth(lt / d))
	setDof(headPos("Leo"), 6, 0.34, 0)
end)

-- 04_INFLATE (27.10): ConcreteContainerProp crushes Leo + NetworkWire_1..4 snap
shot(INFLATE, noop, function(t, lt, d)
	local amp = 0.24 * (1 - smooth(lt / 1.0))
	cam.FieldOfView = 56
	cam.CFrame = shake(camPath(V(10, 5.2, 6), V(0, 6.0, 12), concreteCrate.Position, V(4, 5.5, -2), smooth(lt / d)), amp, t)
	setDof(concreteCrate.Position, 8, 0.30, 0)
end)

-- 05_ESCALATE (30.74): dev_floor.closeup_monitor -> ApiMemoryWallProp
shot(30.74, noop, function(t, lt, d)
	cam.FieldOfView = 52
	cam.CFrame = camPath(V(0, 4.8, -1), V(0, 5.6, 5), V(0, 4.6, -12), wallFallback.Position, smooth(lt / d))
	setDof(wallFallback.Position, 12, 0.25, 0)
end)

-- 06_PANTRY_DROP (38.28): pantry.reaction_cu -> table_chat as Ravi drops snack box
shot(DUCK_SNACKS, noop, function(t, lt, d)
	cam.FieldOfView = 48
	cam.CFrame = camPath(V(2, 5.0, 45), V(4, 4.8, 44), headPos("Ravi") - V(0, 0.6, 0), headPos("Ravi") - V(0, 0.8, 0), smooth(lt / d))
	setDof(headPos("Ravi"), 7, 0.34, 0)
end)

-- 07_CLIMAX (41.35): Leo crushed -> Mia rewriting 2 columns & ShrinkCleanBurst
shot(41.35, noop, function(t, lt, d)
	cam.FieldOfView = 46
	if t < CLEAN_TWO then
		cam.CFrame = camPath(V(10, 5.2, 6), V(11.5, 4.6, 3), concreteCrate.Position, headPos("Leo"), smooth((t - 41.35) / (CLEAN_TWO - 41.35)))
		setDof(headPos("Leo"), 6, 0.36, 0)
	elseif t < SHRINK then
		cam.CFrame = camPath(V(-10, 5.4, 16), V(-10, 5.2, 14), headPos("Mia"), headPos("Mia"), smooth((t - CLEAN_TWO) / (SHRINK - CLEAN_TWO)))
		setDof(headPos("Mia"), 7, 0.34, 0)
	else
		cam.CFrame = camPath(V(14, 5.6, -6.4), V(16, 6.0, -6.2), headPos("Leo") + V(0, 0.8, 0), headPos("Leo") + V(0, 0.8, 0), smooth((t - SHRINK) / (50.41 - SHRINK)))
		setDof(headPos("Leo"), 7, 0.34, 0)
	end
end)

-- 08_ENDCARD (50.41): dev_floor.wide lockoff with upper-middle end card
shot(50.41, noop, function(t, lt, d)
	cam.FieldOfView = 54
	cam.CFrame = camPath(V(0, 6.2, 14), V(0, 7.8, 22), V(0, 4.2, -4), V(0, 4.2, -4), smooth(lt / d))
	setDof(V(0, 4.2, -4), 12, 0.36, 0)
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
