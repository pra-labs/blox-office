-- Ep25 "The N+1 Query Storm" cinematic (LocalScript in StarterPlayer.StarterPlayerScripts)
-- Overhead device: Floating Query Drone Swarm above each head (calm blue orb on a JOIN; 500 buzzing red wasps on N+1 loops).
-- Pure function of t = voiceover seconds. Workspace attributes: CineStartAt, Countdown, CineSpeed.
-- Timings: line starts from staging-packs/ep25-the-n-plus-one-storm/preview/vo_timing.json (word starts).

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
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
local function shake(cf, amp, t, f) f = f or 24 return cf * CFrame.new(nz(t * f) * amp, nz(t * f + 40) * amp, 0) end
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
	local bb = Instance.new("BillboardGui"); bb.Name = "QueryDrone"; bb.Adornee = head; bb.Size = UDim2.fromOffset(118, 96)
	bb.StudsOffset = V(0, 2.9, 0); bb.AlwaysOnTop = true; bb.Parent = head

	local orb = Instance.new("Frame"); orb.AnchorPoint = Vector2.new(0.5, 0.5); orb.Position = UDim2.fromScale(0.5, 0.5)
	orb.Size = UDim2.fromScale(0.68, 0.80); orb.BackgroundColor3 = col; orb.BackgroundTransparency = 0.18; orb.BorderSizePixel = 0; orb.Parent = bb
	Instance.new("UICorner", orb).CornerRadius = UDim.new(0.5, 0)
	local st = Instance.new("UIStroke"); st.Thickness = 4; st.Color = col; st.Parent = orb

	local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.fromScale(0.9, 0.6); lbl.Position = UDim2.fromScale(0.05, 0.2)
	lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.GothamBlack; lbl.TextScaled = true; lbl.TextColor3 = Color3.new(1, 1, 1)
	lbl.Text = label; lbl.Parent = orb

	DRONE_GUI[n] = {gui = bb, orb = orb, stroke = st, lbl = lbl, col = col, baseText = label}
end
makeDroneGui("Sam", BLUE, "1 JOIN")
makeDroneGui("Leo", BLUE, "1 ORB")
makeDroneGui("Mia", TEAL, "SQL: 1")
makeDroneGui("Ravi", YELLOW, "3x Q")

----------------------------------------------------------------- 3D Query Drones + 500-Wasp Swarm + Espresso Stack in CineFX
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
	WASP_TARGETS[i] = V(-4 - col * 8, 4.5 + (i % 3) * 1.4, -10 + row * 4.2)
end

local espressoStack = Instance.new("Model"); espressoStack.Name = "EspressoBagStack"; espressoStack.Parent = fx
for i = 1, 3 do
	local bag = Instance.new("Part"); bag.Name = "EspressoBag_" .. i; bag.Anchored = true; bag.CanCollide = false; bag.CanQuery = false
	bag.Size = V(2.0, 2.2, 1.2); bag.Material = Enum.Material.SmoothPlastic
	bag.Color = (i == 2) and Color3.fromRGB(92, 54, 34) or Color3.fromRGB(64, 38, 24)
	bag.Position = V(30.2 + (i - 2) * 1.5, groundAt(30, -18) + 1.1 + (i == 2 and 1.8 or 0), -17.5)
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
dbWall.Size = V(11, 5.5, 0.4); dbWall.Position = V(-12, 8.5, -16); dbWall.Color = CRIMSON; dbWall.Material = Enum.Material.Neon
dbWall.Transparency = 1; dbWall.Parent = fx
local dbSG = Instance.new("SurfaceGui"); dbSG.Face = Enum.NormalId.Front; dbSG.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; dbSG.PixelsPerStud = 45; dbSG.Enabled = false; dbSG.Parent = dbWall
local dbLbl = Instance.new("TextLabel"); dbLbl.Size = UDim2.fromScale(1, 1); dbLbl.BackgroundColor3 = Color3.fromRGB(42, 8, 14); dbLbl.Font = Enum.Font.GothamBlack
dbLbl.TextScaled = true; dbLbl.TextColor3 = Color3.fromRGB(255, 100, 115); dbLbl.Text = "N+1 STORM: 501 QUERIES\nDB CONNECTIONS MAXED"; dbLbl.Parent = dbSG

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
endLabel.Text = "JOIN ONCE, NEVER LOOP QUERIES."; endLabel.Visible = false; endLabel.Parent = stage

local banner = Instance.new("TextLabel"); banner.AnchorPoint = Vector2.new(0.5, 0); banner.Position = UDim2.fromScale(0.5, 0.08); banner.Size = UDim2.fromScale(0.84, 0.07)
banner.BackgroundColor3 = RED; banner.Font = Enum.Font.GothamBlack; banner.TextScaled = true; banner.TextColor3 = Color3.new(1, 1, 1)
banner.Text = "500 WASPS: DB CONNECTIONS SPIKE"; banner.Visible = false; banner.Parent = stage
Instance.new("UICorner", banner).CornerRadius = UDim.new(0.2, 0)

local badge = Instance.new("TextLabel"); badge.AnchorPoint = Vector2.new(0.5, 0.5); badge.Position = UDim2.fromScale(0.5, 0.22); badge.Size = UDim2.fromScale(0.76, 0.075)
badge.BackgroundColor3 = Color3.fromRGB(16, 40, 52); badge.Font = Enum.Font.GothamBlack; badge.TextScaled = true; badge.TextColor3 = BLUE
badge.Text = "1 EAGER JOIN -> 1 QUERY"; badge.Visible = false; badge.Parent = stage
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

	-- 3 yellow drones orbiting Ravi near the pantry
	local raviBase = V(32, groundAt(32, -20) + 5.8, -20)
	for i, d in ipairs(YELLOW_DRONES) do
		local a = t * 2.4 + (i - 1) * (math.pi * 2 / 3)
		d.Position = raviBase + V(math.cos(a) * 2.4, math.sin(t * 4 + i) * 0.45, math.sin(a) * 2.4)
		d.Transparency = (t >= END_CARD) and 1 or 0.1
	end

	-- 3D red wasps bursting from Leo and flooding aisles
	local leoTop = V(-8, groundAt(-8, -10) + 6.2, -10)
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
	local hideU = smooth((t - PANTRY_HIDE) / 1.0)
	put("Sam", -26, -2, 180)
	put("Leo", -8, -10, 180)
	put("Mia", -26, 14, 180)
	put("Ravi", lerp(32, 30.2, hideU), lerp(-20, -19.5, hideU), 180)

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
	dbWall.Transparency = (#STATUS == 0 and dbAlert) and 0.15 or 1
	dbSG.Enabled = (#STATUS == 0 and dbAlert)

	flash.BackgroundTransparency = (t >= WASP_SPLIT and t < COLLAPSE) and (0.72 + 0.2 * math.sin((t - WASP_SPLIT) * 11) ^ 2) or 1
	banner.Visible = dbAlert and t < END_CARD
	badge.Visible = t >= EAGER_JOIN and t < END_CARD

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
	cam.CFrame = camPath(hp + V(4, 1.4, 8.5), hp + V(2, 1.6, 5.5), hp + V(0, 1.8, 0), hp + V(0, 2.0, 0), smooth(lt / d))
end)
shot(L[3], idleAll, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(-3.8, 1.2, 8.5), hp + V(-2, 1.4, 6), hp + V(0, 1.2, 0), hp + V(0, 1.4, 0), smooth(lt / d))
end)
shot(L[4], idleAll, function(t, lt, d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 56
	cam.CFrame = camPath(V(18, 9, -6), V(23, 7, -12), rp, rp + V(0, 1, 0), smooth(lt / d))
end)
shot(L[5], function() play("Mia", "point") end, function(t, lt, d)
	local hp = headPos("Mia")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(-3.8, 1.2, 8.5), hp + V(-2, 1.4, 6), hp + V(0, 1.1, 0), hp + V(0, 1.3, 0), smooth(lt / d))
end)
shot(L[6], function() play("Leo", "idle") end, function(t, lt, d)
	local lp = headPos("Leo")
	cam.FieldOfView = 50
	cam.CFrame = camPath(lp + V(5, 1.4, 8), lp + V(3.2, 1.5, 5.8), lp + V(0, 0.9, 0), lp + V(0, 1.1, 0), smooth(lt / d))
end)
shot(L[7], idleAll, function(t, lt, d)
	local mp = SCREEN and SCREEN.Position or headPos("Leo") + V(0, 0, -3)
	cam.FieldOfView = 46
	cam.CFrame = camPath(mp + V(6, 2, 10), mp + V(4, 1.5, 8), mp, mp, smooth(lt / d))
end)
shot(L[8], idleAll, function(t, lt, d)
	local lp = headPos("Leo")
	cam.FieldOfView = 48
	cam.CFrame = camPath(lp + V(-5, 1.4, 7), lp + V(-3.5, 1.5, 5.2), lp + V(0, 0.9, 0), lp + V(0, 1.1, 0), smooth(lt / d))
end)
shot(L[9], idleAll, function(t, lt, d)
	local lp = headPos("Leo")
	local amp = 0.22 * (1 - smooth(lt / 0.8))
	cam.FieldOfView = 56
	cam.CFrame = shake(camPath(lp + V(3, 2.6, 11), lp + V(5, 3.6, 15), lp + V(0, 2, 0), lp + V(0, 2, 0), smooth(lt / d)), amp, t)
	if t >= WASP_SPLIT then once("wasp_split", function() burst(lp + V(0, 2.8, 0), 55, RED, "WaspSplitBurst") end) end
end)
shot(L[10], idleAll, function(t, lt, d)
	cam.FieldOfView = 62
	cam.CFrame = camPath(V(8, 12, 14), V(-32, 16, 22), V(-8, 2, -2), V(-16, 2, 2), smooth(lt / d))
end)
shot(L[11], idleAll, function(t, lt, d)
	local a = lerp(-0.45, 0.45, smooth(lt / d))
	cam.FieldOfView = 62
	cam.CFrame = look(V(-12, 4, -6) + V(math.sin(a) * 44, 14, math.cos(a) * 44), V(-12, 6, -14))
	if t >= DB_SPIKE then once("db_spike", function() burst(V(-12, 8, -14), 45, RED, "DbSpikeBurst") end) end
end)
shot(L[12], function() play("Sam", "point"); play("Ravi", "idle") end, function(t, lt, d)
	local hp = headPos("Sam")
	local rp = headPos("Ravi")
	cam.FieldOfView = 56
	cam.CFrame = camPath(hp + V(4, 1.5, 9), rp + V(-6, 1.8, 8), hp + V(0, 1, 0), rp + V(0, 0.8, 0), smooth(lt / d))
end)
shot(L[13], function() idleAll(); play("Leo", "point") end, function(t, lt, d)
	local lp = headPos("Leo")
	cam.FieldOfView = 48
	cam.CFrame = camPath(lp + V(4.8, 1.4, 7.5), lp + V(3.2, 1.5, 5.4), lp + V(0, 1.1, 0), lp + V(0, 1.2, 0), smooth(lt / d))
end)
shot(L[14], function() play("Mia", "point") end, function(t, lt, d)
	local hp = headPos("Mia")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(4, 1.2, 8.2), hp + V(2.4, 1.4, 5.8), hp + V(0, 1.0, 0), hp + V(0, 1.2, 0), smooth(lt / d))
end)
shot(L[15], idleAll, function(t, lt, d)
	local lp = headPos("Leo")
	cam.FieldOfView = 54
	cam.CFrame = camPath(lp + V(5, 3, 14), lp + V(3, 2.2, 9), lp + V(0, 2, 0), lp + V(0, 2.2, 0), smooth(lt / d))
	if t >= COLLAPSE then once("wasp_collapse", function() burst(lp + V(0, 2.8, 0), 65, BLUE, "WaspCollapseBurst") end) end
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
