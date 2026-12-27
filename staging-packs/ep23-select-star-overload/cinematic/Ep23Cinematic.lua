-- Ep23 "Select Star Overload" cinematic (LocalScript in StarterPlayer.StarterPlayerScripts)
-- Overhead device: floating Payload Crate above each head that hovers light as a paper envelope for lean projections and swells into a crushing concrete container on SELECT *.
-- Pure function of t = voiceover seconds. Workspace attributes: CineStartAt, Countdown, CineSpeed.
-- Timings: line starts from staging-packs/ep23-select-star-overload/preview/vo_timing.json (word starts).

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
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

----------------------------------------------------------------- world + cast
local castF = workspace:WaitForChild("Cast")
local office = workspace:WaitForChild("OfficeBase")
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
pcall(function()
	for _, d in ipairs(office:GetDescendants()) do
		if d.Name == "BugCounter" then d:Destroy() end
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

----------------------------------------------------------------- fx (runtime CineFX)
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

----------------------------------------------------------------- runtime CineFX 3D props
local concreteCrate = Instance.new("Part"); concreteCrate.Name = "ConcreteContainerProp"; concreteCrate.Anchored = true; concreteCrate.CanCollide = false
concreteCrate.Size = V(1.4, 0.3, 1.0); concreteCrate.Material = Enum.Material.Concrete; concreteCrate.Color = BLUE
concreteCrate.Position = V(-8, 6.2, -10); concreteCrate.Transparency = 1; concreteCrate.Parent = fx

local WIRES = {}
for i = 1, 4 do
	local w = Instance.new("Part"); w.Name = "NetworkWire_" .. i; w.Anchored = true; w.CanCollide = false
	w.Size = V(0.28, 0.28, 18); w.Material = Enum.Material.Neon; w.Color = BLUE
	w.Position = V(-18 + i * 4.5, 6.5, -2); w.Transparency = 0.35; w.Parent = fx
	WIRES[i] = w
end

local existingFridge = workspace:FindFirstChild("Fridge", true)
local fridgeProp = Instance.new("Part"); fridgeProp.Name = "PantryFridgeProp"; fridgeProp.Anchored = true; fridgeProp.CanCollide = false
fridgeProp.Size = V(3.0, 6.2, 2.8); fridgeProp.Material = Enum.Material.SmoothPlastic; fridgeProp.Color = Color3.fromRGB(225, 232, 240)
fridgeProp.Position = V(33, 3.1, -21); fridgeProp.Transparency = existingFridge and 1 or 0; fridgeProp.Parent = fx

local snackProp = Instance.new("Part"); snackProp.Name = "RaviSnackBoxProp"; snackProp.Anchored = true; snackProp.CanCollide = false
snackProp.Size = V(1.2, 0.8, 1.0); snackProp.Material = Enum.Material.SmoothPlastic; snackProp.Color = CARDBOARD
snackProp.Position = V(29.5, 3.5, -18); snackProp.Transparency = 0; snackProp.Parent = fx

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
wallFallback.Size = V(11, 5, 0.4); wallFallback.Position = V(-12, 8, -16); wallFallback.Color = RED; wallFallback.Material = Enum.Material.Neon
wallFallback.Transparency = 1; wallFallback.Parent = fx
local wallSG = Instance.new("SurfaceGui"); wallSG.Face = Enum.NormalId.Front; wallSG.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; wallSG.PixelsPerStud = 45; wallSG.Enabled = false; wallSG.Parent = wallFallback
local wallLbl = Instance.new("TextLabel"); wallLbl.Size = UDim2.fromScale(1, 1); wallLbl.BackgroundColor3 = Color3.fromRGB(46, 8, 12); wallLbl.Font = Enum.Font.GothamBlack
wallLbl.TextScaled = true; wallLbl.TextColor3 = Color3.fromRGB(255, 115, 125); wallLbl.Text = "API MEMORY SPIKE  |  SELECT *"; wallLbl.Parent = wallSG

----------------------------------------------------------------- GUI (9:16 stage, centred)
local gui = Instance.new("ScreenGui"); gui.IgnoreGuiInset = true; gui.ResetOnSpawn = false; gui.DisplayOrder = 10
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; gui.Parent = player.PlayerGui

local flash = Instance.new("Frame"); flash.Size = UDim2.fromScale(1, 1); flash.BackgroundColor3 = RED; flash.BackgroundTransparency = 1
flash.BorderSizePixel = 0; flash.ZIndex = 1; flash.Parent = gui

local card = Instance.new("Frame"); card.Size = UDim2.fromScale(1, 1); card.BackgroundColor3 = Color3.new(0, 0, 0); card.BackgroundTransparency = 1
card.BorderSizePixel = 0; card.ZIndex = 2; card.Parent = gui

local stage = Instance.new("Frame"); stage.AnchorPoint = Vector2.new(0.5, 0.5); stage.Position = UDim2.fromScale(0.5, 0.5)
stage.Size = UDim2.fromScale(1, 1); stage.BackgroundTransparency = 1; stage.ZIndex = 3; stage.Parent = gui
local ar = Instance.new("UIAspectRatioConstraint"); ar.AspectRatio = 9 / 16; ar.Parent = stage

local endLabel = Instance.new("TextLabel"); endLabel.Size = UDim2.fromScale(0.9, 0.2); endLabel.Position = UDim2.fromScale(0.05, 0.2); endLabel.BackgroundTransparency = 1
endLabel.Font = Enum.Font.GothamBlack; endLabel.TextScaled = true; endLabel.TextColor3 = Color3.new(1, 1, 1)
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
	local growU = t >= INFLATE and smooth((t - INFLATE) / 1.1) or 0
	local shrinkU = t >= SHRINK and smooth((t - SHRINK) / 1.1) or 0
	local heavyFactor = clamp01(growU - shrinkU)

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

	-- 3D concrete container over Leo
	concreteCrate.Transparency = (heavyFactor > 0.05 and t < END_CARD) and 0.05 or 1
	concreteCrate.Size = V(lerp(1.4, 7.6, heavyFactor), lerp(0.3, 4.6, heavyFactor), lerp(1.0, 4.6, heavyFactor))
	concreteCrate.Color = heavyFactor > 0.2 and CONCRETE or BLUE
	concreteCrate.Material = heavyFactor > 0.2 and Enum.Material.Concrete or Enum.Material.Neon
	concreteCrate.Position = V(-8, groundAt(-8, -10) + 6.4 - heavyFactor * 1.4, -10)
end

local function events(t)
	crateState(t)
	local samDuck = (t >= DUCK_SNACKS and t < CLEAN_TWO) and 1 or 0
	put("Sam", -24, -10 - samDuck * 1.2, 180)
	put("Leo", -8, -10, 180)
	put("Mia", -26, 14, 180)
	put("Ravi", 28, -18, 180)

	-- Pantry fridge & snack drop
	fridgeProp.Position = V(33, groundAt(33, -21) + 3.1, -21)
	local dropU = t >= DUCK_SNACKS and clamp01((t - DUCK_SNACKS) / 0.45) or 0
	local floorY = groundAt(29.5, -18) + 0.4
	snackProp.Transparency = t < END_CARD and 0 or 1
	snackProp.CFrame = CFrame.new(29.5, lerp(3.4, floorY, dropU * dropU), -18) * CFrame.Angles(0, 0, math.rad(lerp(0, 35, dropU)))

	-- Network wires strain and snap at L10
	local snapped = t >= WIRE_SNAP and t < SHRINK
	for i, w in ipairs(WIRES) do
		w.Transparency = t < END_CARD and 0.25 or 1
		if snapped then
			w.Color = RED
			w.CFrame = CFrame.new(-18 + i * 4.5, 5.2 - (i % 2) * 1.1, -2 + math.sin(t * 20 + i) * 0.15) * CFrame.Angles(math.rad(28 * (i % 2 == 0 and 1 or -1)), 0, 0)
		else
			w.Color = BLUE
			w.CFrame = CFrame.new(-18 + i * 4.5, 6.5, -2)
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

----------------------------------------------------------------- SHOTS
local shots = {}
local function shot(t0, enter, update) table.insert(shots, {t0 = t0, enter = enter, update = update}) end
local function idleAll() for _, n in ipairs(ALL) do play(n, "idle") end end

shot(L[1], idleAll, function(t, lt, d)
	cam.FieldOfView = 56
	cam.CFrame = camPath(V(-42, 52, 70), V(-38, 48, 64), V(-10, 1, 2), V(-10, 1, 2), smooth(lt / d))
end)
shot(L[2], idleAll, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(4, 1.8, 8.5), hp + V(2.4, 2.0, 5.5), hp + V(0, 2.0, 0), hp + V(0, 2.2, 0), smooth(lt / d))
end)
shot(L[3], idleAll, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(-4, 1.4, 7.8), hp + V(-2.4, 1.5, 5.5), hp + V(0, 1.1, 0), hp + V(0, 1.3, 0), smooth(lt / d))
end)
shot(L[4], idleAll, function(t, lt, d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 52
	cam.CFrame = camPath(rp + V(-6, 2, 9), rp + V(-3.5, 1.5, 6.2), rp + V(2, 0, -1), rp + V(2, 0, -1), smooth(lt / d))
end)
shot(L[5], function() play("Mia", "point") end, function(t, lt, d)
	local hp = headPos("Mia")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(-3.8, 1.2, 8.5), hp + V(-2, 1.4, 6), hp + V(0, 1.1, 0), hp + V(0, 1.3, 0), smooth(lt / d))
end)
shot(L[6], idleAll, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(5, 1.4, 8), hp + V(3.4, 1.5, 5.6), hp + V(0, 1.0, 0), hp + V(0, 1.1, 0), smooth(lt / d))
end)
shot(L[7], idleAll, function(t, lt, d)
	local mp = SCREEN and SCREEN.Position or headPos("Leo") + V(0, 0, -2)
	cam.FieldOfView = 44
	cam.CFrame = camPath(mp + V(5.5, 1.8, 9.5), mp + V(3.2, 1.3, 6.5), mp, mp, smooth(lt / d))
end)
shot(L[8], idleAll, function(t, lt, d)
	local mp = SCREEN and SCREEN.Position or headPos("Leo") + V(0, 0, -2)
	cam.FieldOfView = 46
	cam.CFrame = camPath(mp + V(-5, 1.6, 8.5), mp + V(-3, 1.4, 6), mp, mp, smooth(lt / d))
end)
shot(L[9], idleAll, function(t, lt, d)
	local hp = headPos("Leo")
	local amp = 0.25 * (1 - smooth(lt / 0.8))
	cam.FieldOfView = 54
	cam.CFrame = shake(camPath(hp + V(4, 2.2, 10), hp + V(5.5, 3.2, 14), hp + V(0, 2.5, 0), hp + V(0, 3.0, 0), smooth(lt / d)), amp, t)
	if t >= INFLATE then once("crate_inflate", function() burst(hp + V(0, 3.5, 0), 50, CONCRETE, "CrateInflateBurst") end) end
end)
shot(L[10], idleAll, function(t, lt, d)
	local wp = V(-10, 5.5, -2)
	local amp = 0.18 * (1 - smooth(lt / 0.7))
	cam.FieldOfView = 58
	cam.CFrame = shake(camPath(wp + V(10, 3, 16), wp + V(4, 2, 12), wp, wp, smooth(lt / d)), amp, t)
	if t >= WIRE_SNAP then once("wire_snap", function() burst(wp, 55, RED, "WireSnapBurst") end) end
end)
shot(L[11], idleAll, function(t, lt, d)
	local a = lerp(-0.45, 0.45, smooth(lt / d))
	cam.FieldOfView = 62
	cam.CFrame = look(V(-12, 4, -6) + V(math.sin(a) * 44, 14, math.cos(a) * 44), V(-12, 6, -14))
end)
shot(L[12], idleAll, function(t, lt, d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 52
	cam.CFrame = camPath(rp + V(-6, 1.8, 8.5), rp + V(-3.8, 1.0, 5.8), rp + V(0.5, -1.6, 0), rp + V(0.5, -2.2, 0), smooth(lt / d))
end)
shot(L[13], idleAll, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(5, 1.2, 8.5), hp + V(3.4, 1.0, 6.2), hp + V(0, 1.4, 0), hp + V(0, 1.6, 0), smooth(lt / d))
end)
shot(L[14], function() play("Mia", "point") end, function(t, lt, d)
	local hp = headPos("Mia")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(4, 1.2, 8.2), hp + V(2.4, 1.4, 5.8), hp + V(0, 1.0, 0), hp + V(0, 1.2, 0), smooth(lt / d))
end)
shot(L[15], idleAll, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 50
	cam.CFrame = camPath(hp + V(5, 2.8, 12), hp + V(3.2, 2.0, 8), hp + V(0, 2.4, 0), hp + V(0, 2.2, 0), smooth(lt / d))
	if t >= SHRINK then once("crate_shrink", function() burst(hp + V(0, 3.0, 0), 50, TEAL, "ShrinkCleanBurst") end) end
end)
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
