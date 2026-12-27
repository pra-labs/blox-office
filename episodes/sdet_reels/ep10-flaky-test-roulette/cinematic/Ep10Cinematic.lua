-- Ep10 "Flaky Test Roulette" cinematic (LocalScript in StarterPlayer.StarterPlayerScripts)
-- Overhead device: spinning casino slot reel above each head showing green checks or red skulls on each CI run.
-- Ravi slams rerun until spin 4 lands triple green, merges, then his reel catches fire and locks on three red skulls.
-- Pure function of t = voiceover seconds. Workspace attributes: CineStartAt, Countdown, CineSpeed.
-- Timings: line starts from staging-packs/ep10-flaky-test-roulette/preview/vo_timing.json (word starts).

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer
local cam = workspace.CurrentCamera
local SPEED = workspace:GetAttribute("CineSpeed") or 1
local START_AT = workspace:GetAttribute("CineStartAt") or 0
local COUNTDOWN = workspace:GetAttribute("Countdown") or 3
local END_T = 49.743

-- Line starts (VO seconds)
local L = {0.00, 3.08, 6.44, 9.06, 12.14, 15.14, 18.38, 21.92, 25.58, 28.40, 31.70, 35.04, 38.44, 41.40, 44.80, 47.74}
local SAM_SPIN = L[4]     -- "Sam watches his spin once, then settle cleanly"
local RERUN = L[5]        -- "Ravi keeps slamming rerun at his corner cubicle"
local THIRD = L[7]        -- "Instead of fixing it, he whispers, Third time works"
local FOURTH = L[8]       -- "Fourth spin, the reel finally lands triple green"
local MERGE = L[9]        -- "Ravi cheers and merges before the client demo"
local FIRE = L[10]        -- "Five minutes later, his slot reel catches fire"
local SKULLS = L[11]      -- "All three wheels slam onto screaming red skulls"
local FREEZE = L[12]      -- "On the monitor wall, live client login freezes"
local SPRINT = L[13]      -- "Leo sprints from the pantry dropping his latte"
local PAUSE = L[15]       -- "I pause CI and point at the race bug"
local NEVER = L[16]       -- end card: "Retrying a flake hides fire."

local GREEN = Color3.fromRGB(70, 235, 120)
local RED = Color3.fromRGB(235, 40, 50)
local ORANGE = Color3.fromRGB(255, 145, 35)
local GOLD = Color3.fromRGB(255, 210, 60)
local DARK = Color3.fromRGB(24, 24, 30)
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

-- Safely strip any pre-existing BugCounter GUIs from base map / cast
for _, n in ipairs(ALL) do
	pcall(function()
		for _, d in ipairs(C[n]:GetDescendants()) do
			if d.Name:find("BugCounter") and (d:IsA("BillboardGui") or d:IsA("SurfaceGui") or d:IsA("ScreenGui")) then
				d:Destroy()
			end
		end
	end)
end
pcall(function()
	local pg = player:FindFirstChild("PlayerGui")
	if pg then
		for _, g in ipairs(pg:GetDescendants()) do
			if g.Name:find("BugCounter") and (g:IsA("ScreenGui") or g:IsA("BillboardGui")) then
				g:Destroy()
			end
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

----------------------------------------------------------------- fx
local fx = Instance.new("Folder"); fx.Name = "CineFX"; fx.Parent = workspace
local function burst(pos, n, color)
	local p = Instance.new("Part"); p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.Transparency = 1; p.Size = V(1, 1, 1); p.Position = pos; p.Parent = fx
	local e = Instance.new("ParticleEmitter"); e.Rate = 0; e.TimeScale = SPEED; e.LightEmission = 0.6
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(color or ORANGE)
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 0)})
	e.Speed = NumberRange.new(4, 10); e.SpreadAngle = Vector2.new(180, 180); e.Lifetime = NumberRange.new(0.4, 0.9); e.Drag = 4
	e.Parent = p; e:Emit(n or 40); Debris:AddItem(p, 4 / SPEED)
end
local fired = {}
local function once(key, fn) if not fired[key] then fired[key] = true; fn() end end

----------------------------------------------------------------- overhead slot reels (BillboardGui + 3D CineFX slot boxes)
local REEL = {}
local function makeReel(n)
	local head = C[n]:WaitForChild("Head")
	local bb = Instance.new("BillboardGui"); bb.Name = "SlotReel"; bb.Adornee = head; bb.Size = UDim2.fromOffset(186, 68)
	bb.StudsOffset = V(0, 3.0, 0); bb.AlwaysOnTop = true; bb.Parent = head

	local frame = Instance.new("Frame"); frame.Size = UDim2.fromScale(1, 1); frame.BackgroundColor3 = DARK; frame.Parent = bb
	Instance.new("UICorner", frame).CornerRadius = UDim.new(0.22, 0)
	local st = Instance.new("UIStroke"); st.Thickness = 5; st.Color = GREEN; st.Parent = frame

	local wheels = {}
	for i = 1, 3 do
		local w = Instance.new("TextLabel"); w.Size = UDim2.fromScale(0.29, 0.8); w.Position = UDim2.fromScale(0.05 + (i - 1) * 0.31, 0.1)
		w.BackgroundColor3 = Color3.fromRGB(16, 18, 22); w.Font = Enum.Font.GothamBlack; w.TextScaled = true
		w.TextColor3 = GREEN; w.Text = "OK"; w.Parent = frame
		Instance.new("UICorner", w).CornerRadius = UDim.new(0.18, 0)
		wheels[i] = w
	end

	local part = Instance.new("Part"); part.Name = "SlotReel_" .. n; part.Size = V(2.4, 0.95, 0.8)
	part.Material = Enum.Material.SmoothPlastic; part.Color = DARK; part.Anchored = true; part.CanCollide = false; part.CanQuery = false
	part.CastShadow = false; part.Parent = fx

	local fire = Instance.new("Fire"); fire.Enabled = false; fire.Size = 5; fire.Heat = 10; fire.Color = ORANGE
	fire.SecondaryColor = RED; fire.Parent = part

	REEL[n] = {gui = bb, frame = frame, stroke = st, wheels = wheels, part = part, fire = fire}
end
for _, n in ipairs(ALL) do makeReel(n) end

----------------------------------------------------------------- runtime CineFX props + office wall
local raviDeskY = groundAt(-8, -10)
local rerunConsole = Instance.new("Part"); rerunConsole.Name = "RerunConsole"
rerunConsole.Anchored = true; rerunConsole.CanCollide = false; rerunConsole.Size = V(1.6, 0.35, 1.1)
rerunConsole.Color = Color3.fromRGB(50, 54, 64); rerunConsole.Material = Enum.Material.SmoothPlastic
rerunConsole.CFrame = CFrame.new(-8, raviDeskY + 3.0, -12.2); rerunConsole.Parent = fx
local rerunBtn = Instance.new("SurfaceGui"); rerunBtn.Face = Enum.NormalId.Top; rerunBtn.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
rerunBtn.PixelsPerStud = 60; rerunBtn.Parent = rerunConsole
local rerunLbl = Instance.new("TextLabel"); rerunLbl.Size = UDim2.fromScale(1, 1); rerunLbl.BackgroundColor3 = ORANGE
rerunLbl.Font = Enum.Font.GothamBlack; rerunLbl.TextScaled = true; rerunLbl.TextColor3 = DARK; rerunLbl.Text = "RERUN CI"
rerunLbl.Parent = rerunBtn

local latteFloorY = groundAt(4, -10)
local latteModel = Instance.new("Model"); latteModel.Name = "DroppedLatte"; latteModel.Parent = fx
local latteCup = Instance.new("Part"); latteCup.Name = "LatteCup"; latteCup.Shape = Enum.PartType.Cylinder
latteCup.Size = V(0.9, 0.6, 0.6); latteCup.Color = Color3.fromRGB(245, 242, 235); latteCup.Material = Enum.Material.SmoothPlastic
latteCup.Anchored = true; latteCup.CanCollide = false; latteCup.Parent = latteModel
local latteSpill = Instance.new("Part"); latteSpill.Name = "LatteSpill"; latteSpill.Shape = Enum.PartType.Cylinder
latteSpill.Size = V(0.08, 2.2, 2.2); latteSpill.Color = Color3.fromRGB(165, 120, 75); latteSpill.Material = Enum.Material.SmoothPlastic
latteSpill.Anchored = true; latteSpill.CanCollide = false; latteSpill.Transparency = 1
latteSpill.CFrame = CFrame.new(4, latteFloorY + 0.05, -10) * CFrame.Angles(0, 0, math.rad(90)); latteSpill.Parent = latteModel

local STATUS, STATUS_COL, WALL_LABELS = {}, {}, {}
for i = 1, 4 do
	local s = workspace:FindFirstChild("StatusScreen" .. i, true)
	if s and s:IsA("BasePart") then
		table.insert(STATUS, s); STATUS_COL[s] = s.Color
		for _, face in ipairs({Enum.NormalId.Front, Enum.NormalId.Back}) do
			local sg = Instance.new("SurfaceGui"); sg.Face = face; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
			sg.PixelsPerStud = 40; sg.Enabled = false; sg.Parent = s
			local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.fromScale(1, 1); lbl.BackgroundColor3 = RED
			lbl.Font = Enum.Font.GothamBlack; lbl.TextScaled = true; lbl.TextColor3 = Color3.new(1, 1, 1); lbl.Text = "LOGIN FROZEN"
			lbl.Parent = sg
			table.insert(WALL_LABELS, {gui = sg, lbl = lbl})
		end
	end
end

----------------------------------------------------------------- GUI (9:16 stage, centred)
local gui = Instance.new("ScreenGui"); gui.IgnoreGuiInset = true; gui.ResetOnSpawn = false; gui.DisplayOrder = 10
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; gui.Parent = player.PlayerGui
local stage = Instance.new("Frame"); stage.AnchorPoint = Vector2.new(0.5, 0.5); stage.Position = UDim2.fromScale(0.5, 0.5)
stage.Size = UDim2.fromScale(1, 1); stage.BackgroundTransparency = 1; stage.Parent = gui
local ar = Instance.new("UIAspectRatioConstraint"); ar.AspectRatio = 9 / 16; ar.Parent = stage

local card = Instance.new("Frame"); card.Size = UDim2.fromScale(1, 1); card.BackgroundColor3 = Color3.new(0, 0, 0)
card.BackgroundTransparency = 1; card.BorderSizePixel = 0; card.Parent = gui
local endLabel = Instance.new("TextLabel"); endLabel.Size = UDim2.fromScale(0.9, 0.2); endLabel.Position = UDim2.fromScale(0.05, 0.2)
endLabel.BackgroundTransparency = 1; endLabel.Font = Enum.Font.GothamBlack; endLabel.TextScaled = true
endLabel.TextColor3 = Color3.new(1, 1, 1); endLabel.Text = "Retrying a flake hides fire."; endLabel.Visible = false; endLabel.Parent = stage

local flash = Instance.new("Frame"); flash.Size = UDim2.fromScale(1, 1); flash.BackgroundColor3 = RED
flash.BackgroundTransparency = 1; flash.BorderSizePixel = 0; flash.Parent = gui

local banner = Instance.new("TextLabel"); banner.AnchorPoint = Vector2.new(0.5, 0); banner.Position = UDim2.fromScale(0.5, 0.08)
banner.Size = UDim2.fromScale(0.84, 0.07); banner.BackgroundColor3 = RED; banner.Font = Enum.Font.GothamBlack
banner.TextScaled = true; banner.TextColor3 = Color3.new(1, 1, 1); banner.Text = "CLIENT LOGIN FROZEN"
banner.Visible = false; banner.Parent = stage
Instance.new("UICorner", banner).CornerRadius = UDim.new(0.2, 0)

local ciBanner = Instance.new("TextLabel"); ciBanner.AnchorPoint = Vector2.new(0.5, 0); ciBanner.Position = UDim2.fromScale(0.5, 0.165)
ciBanner.Size = UDim2.fromScale(0.76, 0.065); ciBanner.BackgroundColor3 = GOLD; ciBanner.Font = Enum.Font.GothamBlack
ciBanner.TextScaled = true; ciBanner.TextColor3 = DARK; ciBanner.Text = "CI PAUSED: RACE BUG"
ciBanner.Visible = false; ciBanner.Parent = stage
Instance.new("UICorner", ciBanner).CornerRadius = UDim.new(0.2, 0)

local black = Instance.new("Frame"); black.Size = UDim2.fromScale(1, 1); black.BackgroundColor3 = Color3.new(0, 0, 0)
black.BorderSizePixel = 0; black.Visible = false; black.Parent = gui
local cd = Instance.new("TextLabel"); cd.Size = UDim2.fromScale(1, 0.25); cd.Position = UDim2.fromScale(0, 0.375)
cd.BackgroundTransparency = 1; cd.Font = Enum.Font.GothamBlack; cd.TextScaled = true; cd.TextColor3 = Color3.new(1, 1, 1); cd.Text = ""; cd.Parent = black

----------------------------------------------------------------- state (pure functions of t)
local SYMS = {"OK", "X", "?", "!!"}
local function setWheels(n, s1, s2, s3, c1, c2, c3, strokeCol)
	local r = REEL[n]
	local syms = {s1, s2, s3}
	local cols = {c1, c2, c3}
	for i = 1, 3 do
		r.wheels[i].Text = syms[i]
		r.wheels[i].TextColor3 = cols[i]
	end
	r.stroke.Color = strokeCol
end

local function updateReels(t)
	for _, n in ipairs(ALL) do
		REEL[n].part.CFrame = CFrame.new(headPos(n) + V(0, 2.75, 0))
	end

	-- Mia & Leo: calm triple green
	setWheels("Mia", "OK", "OK", "OK", GREEN, GREEN, GREEN, GREEN)
	setWheels("Leo", "OK", "OK", "OK", GREEN, GREEN, GREEN, GREEN)

	-- Sam: spins briefly at L[4], then locks cleanly onto triple green
	if t >= SAM_SPIN and t < SAM_SPIN + 1.4 then
		local idx = math.floor(t * 14) % #SYMS + 1
		setWheels("Sam", SYMS[idx], SYMS[(idx % #SYMS) + 1], "OK", GOLD, GOLD, GREEN, GOLD)
	else
		setWheels("Sam", "OK", "OK", "OK", GREEN, GREEN, GREEN, GREEN)
	end

	-- Ravi: rerun slamming -> fails -> spin 4 triple green -> catches fire -> three screaming red skulls
	local rr = REEL.Ravi
	rr.fire.Enabled = (t >= FIRE and t < PAUSE)
	if t < RERUN then
		setWheels("Ravi", "OK", "X", "OK", GREEN, RED, GREEN, GOLD)
	elseif t < THIRD then
		local spin = (math.floor(t * 10) % 4 == 0)
		if spin then
			local idx = math.floor(t * 18) % #SYMS + 1
			setWheels("Ravi", SYMS[idx], SYMS[(idx + 1) % #SYMS + 1], SYMS[(idx + 2) % #SYMS + 1], ORANGE, ORANGE, ORANGE, ORANGE)
		else
			setWheels("Ravi", "X", "X", "OK", RED, RED, GREEN, RED)
		end
	elseif t < FOURTH then
		if t < FOURTH - 0.9 then
			local idx = math.floor(t * 20) % #SYMS + 1
			setWheels("Ravi", SYMS[idx], SYMS[(idx + 1) % #SYMS + 1], SYMS[(idx + 2) % #SYMS + 1], GOLD, GOLD, GOLD, GOLD)
		else
			setWheels("Ravi", "OK", "X", "OK", GREEN, RED, GREEN, RED)
		end
	elseif t < FIRE then
		setWheels("Ravi", "OK", "OK", "OK", GREEN, GREEN, GREEN, GREEN)
	elseif t < SKULLS then
		local idx = math.floor(t * 22) % #SYMS + 1
		setWheels("Ravi", SYMS[idx], "!!", SYMS[(idx + 1) % #SYMS + 1], ORANGE, RED, ORANGE, ORANGE)
	else
		local pulse = (math.sin(t * 18) > 0) and RED or Color3.fromRGB(255, 110, 90)
		setWheels("Ravi", "DEAD", "DEAD", "DEAD", pulse, pulse, pulse, RED)
	end
end

local function events(t)
	-- Ravi at corner desk (-8, -10); Sam (-20, -2); Mia (-26, 14); Leo sprints from pantry at SPRINT
	put("Ravi", -8, -10, 180)
	put("Sam", -20, -2, 90)
	put("Mia", -26, 14, 180)
	if t < SPRINT then
		put("Leo", 32, -20, -90)
		latteCup.CFrame = CFrame.new(30.8, groundAt(32, -20) + 3.2, -20) * CFrame.Angles(0, 0, math.rad(90))
		latteSpill.Transparency = 1
	else
		local spU = smooth((t - SPRINT) / 1.4)
		put("Leo", lerp(32, 2, spU), lerp(-20, -10, spU), -90)
		local dropU = smooth((t - (SPRINT + 0.5)) / 0.35)
		latteCup.CFrame = CFrame.new(4.2, lerp(latteFloorY + 3.0, latteFloorY + 0.3, dropU), -10) * CFrame.Angles(0, math.rad(35), math.rad(15))
		latteSpill.Transparency = (t >= SPRINT + 0.75) and 0 or 1
	end

	updateReels(t)

	rerunLbl.Text = (t >= PAUSE) and "CI PAUSED" or ((t >= MERGE and t < FIRE) and "MERGED!" or "RERUN CI")
	rerunLbl.BackgroundColor3 = (t >= PAUSE) and GOLD or ((t >= MERGE and t < FIRE) and GREEN or ORANGE)

	-- Monitor wall freezes at FREEZE
	local frozen = (t >= FREEZE)
	for _, s in ipairs(STATUS) do s.Color = frozen and RED or STATUS_COL[s] end
	for _, w in ipairs(WALL_LABELS) do
		w.gui.Enabled = frozen
		w.lbl.Text = (t >= PAUSE) and "CI PAUSED: RACE BUG" or "CLIENT LOGIN FROZEN"
		w.lbl.BackgroundColor3 = (t >= PAUSE) and GOLD or RED
		w.lbl.TextColor3 = (t >= PAUSE) and DARK or Color3.new(1, 1, 1)
	end

	flash.BackgroundTransparency = (t >= SKULLS and t < NEVER) and (0.76 + 0.18 * math.sin((t - SKULLS) * 12) ^ 2) or 1
	banner.Visible = (frozen and t < NEVER)
	ciBanner.Visible = (t >= PAUSE and t < NEVER)

	card.BackgroundTransparency = t >= NEVER and (1 - 0.88 * easeOut((t - NEVER) / 0.5)) or 1
	endLabel.Visible = t >= NEVER
end

----------------------------------------------------------------- SHOTS
local shots = {}
local function shot(t0, enter, update) table.insert(shots, {t0 = t0, enter = enter, update = update}) end
local function idleAll() for _, n in ipairs(ALL) do play(n, "idle") end end

-- L1 wide aerial, slot reels overhead
shot(L[1], idleAll, function(t, lt, d)
	cam.FieldOfView = 56
	cam.CFrame = camPath(V(-42.1, 53.6, 71.3), V(-40.6, 51.1, 68.1), V(-9.8, 0.4, 3.8), V(-9.8, 0.4, 3.8), smooth(lt / d))
end)
-- L2 reliable tests lock onto three green checkmarks
shot(L[2], function() play("Mia", "idle") end, function(t, lt, d)
	local hp = headPos("Mia")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(-3.5, 1.4, 8.5), hp + V(-2, 1.6, 5.5), hp + V(0, 1.5, 0), hp + V(0, 1.8, 0), smooth(lt / d))
end)
-- L3 Mia's reel stays calm while she sips coffee
shot(L[3], function() play("Mia", "idle") end, function(t, lt, d)
	local hp = headPos("Mia")
	cam.FieldOfView = 46
	cam.CFrame = camPath(hp + V(2.5, 1.2, 7.5), hp + V(1.6, 1.4, 5.4), hp + V(0, 1.0, 0), hp + V(0, 1.3, 0), smooth(lt / d))
end)
-- L4 Sam watches his spin once, then settle cleanly
shot(L[4], function() play("Sam", "idle") end, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 50
	cam.CFrame = camPath(hp + V(4, 1.2, 8.5), hp + V(2.4, 1.6, 5.5), hp + V(0, 1.4, 0), hp + V(0, 1.8, 0), smooth(lt / d))
end)
-- L5 Ravi keeps slamming rerun at his corner cubicle
shot(L[5], function() play("Ravi", "idle") end, function(t, lt, d)
	local hp = headPos("Ravi")
	cam.FieldOfView = 52
	cam.CFrame = camPath(hp + V(6, 1.4, 9), hp + V(4, 1.5, 6), hp + V(0, 1.0, 0), hp + V(0, 1.2, 0), smooth(lt / d))
end)
-- L6 His login test failed twice from timing drift
shot(L[6], function() play("Ravi", "idle") end, function(t, lt, d)
	local hp = headPos("Ravi")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(-5, 1.6, 6), hp + V(-3.5, 1.8, 4.4), hp + V(0, 1.6, 0), hp + V(0, 1.9, 0), smooth(lt / d))
end)
-- L7 Third time works
shot(L[7], function() play("Ravi", "idle") end, function(t, lt, d)
	local hp = headPos("Ravi")
	cam.FieldOfView = 46
	cam.CFrame = camPath(hp + V(3.5, 1.8, 6.5), hp + V(2.2, 2.0, 4.6), hp + V(0, 1.8, 0), hp + V(0, 2.0, 0), smooth(lt / d))
end)
-- L8 Fourth spin finally lands triple green
shot(L[8], function() play("Ravi", "idle") end, function(t, lt, d)
	local hp = headPos("Ravi")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(-2, 1.8, 6), hp + V(0.5, 2.0, 4.8), hp + V(0, 1.8, 0), hp + V(0, 2.0, 0), smooth(lt / d))
	if t >= FOURTH then once("fourth", function() burst(hp + V(0, 2.8, 0), 35, GREEN) end) end
end)
-- L9 Ravi cheers and merges before the client demo
shot(L[9], function() play("Ravi", "idle") end, function(t, lt, d)
	local hp = headPos("Ravi")
	cam.FieldOfView = 52
	cam.CFrame = camPath(hp + V(5, 1.2, 8), hp + V(3, 1.4, 6), hp + V(0, 0.9, 0), hp + V(0, 1.2, 0), smooth(lt / d))
end)
-- L10 Five minutes later, his slot reel catches fire
shot(L[10], function() play("Ravi", "idle") end, function(t, lt, d)
	local hp = headPos("Ravi")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(4.5, 1.8, 7.5), hp + V(2.8, 2.1, 5.2), hp + V(0, 2.0, 0), hp + V(0, 2.4, 0), smooth(lt / d))
	if t >= FIRE then once("fire", function() burst(hp + V(0, 2.8, 0), 50, ORANGE) end) end
end)
-- L11 All three wheels slam onto screaming red skulls
shot(L[11], function() play("Ravi", "idle") end, function(t, lt, d)
	local hp = headPos("Ravi")
	local amp = 0.22 * (1 - smooth(lt / 0.7))
	cam.FieldOfView = 46
	cam.CFrame = shake(camPath(hp + V(-3.5, 1.8, 6.2), hp + V(-2, 2.1, 4.4), hp + V(0, 2.0, 0), hp + V(0, 2.2, 0), smooth(lt / d)), amp, t)
	if t >= SKULLS then once("skulls", function() burst(hp + V(0, 2.8, 0), 60, RED) end) end
end)
-- L12 On the monitor wall, live client login freezes
shot(L[12], idleAll, function(t, lt, d)
	local a = lerp(-0.45, 0.45, smooth(lt / d))
	cam.FieldOfView = 62
	cam.CFrame = look(V(-12, 4, -6) + V(math.sin(a) * 46, 14, math.cos(a) * 46), V(-12, 6, -14))
end)
-- L13 Leo sprints from the pantry dropping his latte
shot(L[13], function() play("Leo", "walk", 2.0) end, function(t, lt, d)
	local hp = headPos("Leo")
	play("Leo", lt < 1.4 and "walk" or "idle", 2.0)
	cam.FieldOfView = 54
	cam.CFrame = look(hp + V(-4, 2.0, 9.5), hp + V(0, 0.4, 0))
	if lt >= 0.75 then once("latte", function() burst(V(4.2, latteFloorY + 0.5, -10), 25, Color3.fromRGB(235, 225, 210)) end) end
end)
-- L14 Ravi groans, It passed four tries ago, honestly!
shot(L[14], function() play("Ravi", "idle") end, function(t, lt, d)
	local hp = headPos("Ravi")
	cam.FieldOfView = 46
	cam.CFrame = camPath(hp + V(6, 1.4, 4.8), hp + V(4.2, 1.5, 3.4), hp + V(0, 1.1, 0), hp + V(0, 1.2, 0), smooth(lt / d))
end)
-- L15 Mia pauses CI and points at the race bug
shot(L[15], function() play("Mia", "point") end, function(t, lt, d)
	local hp = headPos("Mia")
	cam.FieldOfView = 54
	cam.CFrame = camPath(hp + V(4, 1.0, 10), hp + V(2.4, 1.2, 7.5), hp + V(0, 1.0, 0), hp + V(0, 1.2, 0), smooth(lt / d))
end)
-- L16 pull-back, end card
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
