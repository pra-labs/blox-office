-- Ep31 "The Live Schema Migration" cinematic (LocalScript in StarterPlayer.StarterPlayerScripts)
-- Overhead device: Floating Migration Hardhat Beacon above each head that glows steady amber during safe online steps and explodes into spinning red sirens on blocking table rewrites.
-- Pure function of t = voiceover seconds. Workspace attributes: CineStartAt, Countdown, CineSpeed.
-- Timings: line starts from staging-packs/ep31-the-live-schema-migration/preview/vo_timing.json (word starts).

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer
local cam = workspace.CurrentCamera
local SPEED = workspace:GetAttribute("CineSpeed") or 1
local START_AT = workspace:GetAttribute("CineStartAt") or 0
local COUNTDOWN = workspace:GetAttribute("Countdown") or 3
local END_T = 54.074

-- Line starts (VO seconds, 16 locked lines)
local L = {0.00, 3.72, 7.70, 11.86, 15.18, 19.28, 23.02, 26.44, 29.78, 33.32, 36.60, 39.92, 42.98, 46.20, 49.06, 51.98}
local GIANT_MIG = L[6]    -- "At peak noon, Leo runs one giant migration"
local REWRITE_40M = L[7]  -- "It rewrites a column across forty million rows"
local EXPLODE_RED = L[9]  -- "Instantly, his amber hardhat explodes into red sirens"
local DISK_SMOKE = L[10]  -- "Disk smoke pours over cubicles and the monitor wall"
local WRITE_FAIL = L[11]  -- "Every write fails while replica lag climbs minutes"
local TWO_PCT = L[13]     -- "Leo squints through sparks, 'Wait... two percent done!'"
local KILL_DUAL = L[14]   -- "I kill the rewrite and stage dual writes"
local NEVER_ALL = L[15]   -- "Never rewrite millions of live rows at once"
local END_CARD = L[16]    -- "Migrate safely in small steps."

local AMBER = Color3.fromRGB(255, 192, 56)
local TEAL = Color3.fromRGB(40, 200, 200)
local RED = Color3.fromRGB(242, 42, 54)
local GREEN = Color3.fromRGB(80, 235, 145)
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
	local p = Instance.new("Part"); p.Name = name or "MigrationBurst"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false
	p.Transparency = 1; p.Size = V(1, 1, 1); p.Position = pos; p.Parent = fx
	local e = Instance.new("ParticleEmitter"); e.Rate = 0; e.TimeScale = SPEED; e.LightEmission = 0.85
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(color or RED)
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0)})
	e.Speed = NumberRange.new(5, 13); e.SpreadAngle = Vector2.new(180, 180); e.Lifetime = NumberRange.new(0.4, 0.9); e.Drag = 4
	e.Parent = p; e:Emit(n or 50); Debris:AddItem(p, 4 / SPEED)
end
local fired = {}
local function once(key, fn) if not fired[key] then fired[key] = true; fn() end end

----------------------------------------------------------------- overhead migration hardhat beacons (BillboardGui)
local BEACON = {}
local function makeBeacon(n, col)
	local head = C[n]:WaitForChild("Head")
	local bb = Instance.new("BillboardGui"); bb.Name = "MigrationBeacon"; bb.Adornee = head; bb.Size = UDim2.fromOffset(132, 92)
	bb.StudsOffset = V(0, 2.9, 0); bb.AlwaysOnTop = true; bb.Parent = head

	local dome = Instance.new("Frame"); dome.AnchorPoint = Vector2.new(0.5, 0.5); dome.Position = UDim2.fromScale(0.5, 0.48)
	dome.Size = UDim2.fromOffset(72, 44); dome.BackgroundColor3 = DARK; dome.BorderSizePixel = 0; dome.Parent = bb
	Instance.new("UICorner", dome).CornerRadius = UDim.new(0.5, 0)
	local dst = Instance.new("UIStroke"); dst.Thickness = 5; dst.Color = col; dst.Parent = dome

	local brim = Instance.new("Frame"); brim.AnchorPoint = Vector2.new(0.5, 0.5); brim.Position = UDim2.fromScale(0.5, 0.68)
	brim.Size = UDim2.fromOffset(92, 10); brim.BackgroundColor3 = col; brim.BorderSizePixel = 0; brim.Parent = bb
	Instance.new("UICorner", brim).CornerRadius = UDim.new(0.5, 0)

	local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.fromScale(0.92, 0.72); lbl.Position = UDim2.fromScale(0.04, 0.12)
	lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.GothamBlack; lbl.TextScaled = true; lbl.TextColor3 = col; lbl.Text = "ONLINE"; lbl.Parent = dome

	BEACON[n] = {gui = bb, dome = dome, stroke = dst, brim = brim, lbl = lbl, col = col}
end
makeBeacon("Sam", AMBER)
makeBeacon("Leo", AMBER)
makeBeacon("Mia", TEAL)
makeBeacon("Ravi", AMBER)

-- Spinning red sirens & disk smoke emitters in Workspace.CineFX
local sirenSpinner = Instance.new("Part"); sirenSpinner.Name = "LockSirenBeacon"; sirenSpinner.Shape = Enum.PartType.Cylinder; sirenSpinner.Anchored = true
sirenSpinner.CanCollide = false; sirenSpinner.CanQuery = false; sirenSpinner.Size = V(0.9, 3.2, 3.2); sirenSpinner.Material = Enum.Material.Neon
sirenSpinner.Color = RED; sirenSpinner.Transparency = 1; sirenSpinner.Parent = fx

local diskSmoke = Instance.new("Part"); diskSmoke.Name = "DiskSmokeCloud"; diskSmoke.Anchored = true; diskSmoke.CanCollide = false; diskSmoke.CanQuery = false
diskSmoke.Transparency = 1; diskSmoke.Size = V(16, 2, 12); diskSmoke.Position = V(-8, 6, -12); diskSmoke.Parent = fx
local smokeEmit = Instance.new("ParticleEmitter"); smokeEmit.Rate = 0; smokeEmit.TimeScale = SPEED
smokeEmit.Texture = "rbxasset://textures/particles/smoke_main.dds"; smokeEmit.Color = ColorSequence.new(Color3.fromRGB(45, 45, 52))
smokeEmit.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 2.0), NumberSequenceKeypoint.new(1, 5.5)})
smokeEmit.Speed = NumberRange.new(3, 7); smokeEmit.SpreadAngle = Vector2.new(60, 60); smokeEmit.Lifetime = NumberRange.new(1.4, 2.8); smokeEmit.Parent = diskSmoke

----------------------------------------------------------------- office props & monitor wall
local LEO_CUBE = workspace:FindFirstChild("Cubicle_Leo", true)
local SCREEN = LEO_CUBE and LEO_CUBE:FindFirstChild("MonScreen", true)
local LEO_GUIS = {}
if SCREEN then
	for _, face in ipairs({Enum.NormalId.Front, Enum.NormalId.Back}) do
		local sg = Instance.new("SurfaceGui"); sg.Face = face; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 60; sg.Enabled = false; sg.Parent = SCREEN
		local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundColor3 = DARK; t.Font = Enum.Font.GothamBlack
		t.TextScaled = true; t.TextColor3 = AMBER; t.Text = "ALTER TABLE\n40M ROWS"; t.Parent = sg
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
		t.TextScaled = true; t.TextColor3 = Color3.fromRGB(255, 120, 125); t.Text = "WRITE FAILED\nLAG: 6m 40s"; t.Parent = sg
		table.insert(WALL_GUIS, sg)
	end
end

local wallFallback = Instance.new("Part"); wallFallback.Name = "ReplicaLagWallProp"; wallFallback.Anchored = true; wallFallback.CanCollide = false
wallFallback.Size = V(10, 5, 0.4); wallFallback.Position = V(-12, 8, -16); wallFallback.Color = RED; wallFallback.Material = Enum.Material.Neon
wallFallback.Transparency = 1; wallFallback.Parent = fx
local wallSG = Instance.new("SurfaceGui"); wallSG.Face = Enum.NormalId.Front; wallSG.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; wallSG.PixelsPerStud = 45; wallSG.Enabled = false; wallSG.Parent = wallFallback
local wallLbl = Instance.new("TextLabel"); wallLbl.Size = UDim2.fromScale(1, 1); wallLbl.BackgroundColor3 = Color3.fromRGB(46, 8, 12); wallLbl.Font = Enum.Font.GothamBlack
wallLbl.TextScaled = true; wallLbl.TextColor3 = Color3.fromRGB(255, 120, 125); wallLbl.Text = "WRITES FAILING  |  REPLICA LAG: 8 MIN"; wallLbl.Parent = wallSG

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
endLabel.Font = Enum.Font.GothamBlack; endLabel.TextScaled = true; endLabel.TextColor3 = Color3.new(1, 1, 1); endLabel.Text = "MIGRATE SAFELY IN SMALL STEPS."; endLabel.Visible = false; endLabel.Parent = stage

local banner = Instance.new("TextLabel"); banner.AnchorPoint = Vector2.new(0.5, 0); banner.Position = UDim2.fromScale(0.5, 0.08); banner.Size = UDim2.fromScale(0.84, 0.07)
banner.BackgroundColor3 = RED; banner.Font = Enum.Font.GothamBlack; banner.TextScaled = true; banner.TextColor3 = Color3.new(1, 1, 1); banner.Text = "TABLE LOCKED — 2% DONE"; banner.Visible = false; banner.Parent = stage
Instance.new("UICorner", banner).CornerRadius = UDim.new(0.2, 0)

local badge = Instance.new("TextLabel"); badge.AnchorPoint = Vector2.new(0.5, 0.5); badge.Position = UDim2.fromScale(0.5, 0.22); badge.Size = UDim2.fromScale(0.76, 0.075)
badge.BackgroundColor3 = Color3.fromRGB(20, 42, 46); badge.Font = Enum.Font.GothamBlack; badge.TextScaled = true; badge.TextColor3 = TEAL
badge.Text = "DUAL WRITES STAGED"; badge.Visible = false; badge.Parent = stage
Instance.new("UICorner", badge).CornerRadius = UDim.new(0.2, 0)

local black = Instance.new("Frame"); black.Size = UDim2.fromScale(1, 1); black.BackgroundColor3 = Color3.new(0, 0, 0); black.BorderSizePixel = 0; black.ZIndex = 10; black.Visible = false; black.Parent = gui
local cd = Instance.new("TextLabel"); cd.Size = UDim2.fromScale(1, 0.25); cd.Position = UDim2.fromScale(0, 0.375); cd.BackgroundTransparency = 1; cd.Font = Enum.Font.GothamBlack
cd.TextScaled = true; cd.TextColor3 = Color3.new(1, 1, 1); cd.Text = ""; cd.Parent = black

----------------------------------------------------------------- state (pure functions of t)
local function beaconState(t)
	local exploded = t >= EXPLODE_RED and t < KILL_DUAL
	for _, n in ipairs(ALL) do
		local b = BEACON[n]
		if n == "Leo" then
			if exploded then
				local flashCol = (math.sin(t * 20) > 0) and RED or Color3.fromRGB(255, 110, 45)
				b.stroke.Color = flashCol
				b.brim.BackgroundColor3 = flashCol
				b.dome.Rotation = math.sin(t * 16) * 14
				b.lbl.Text = "LOCKED!"
				b.lbl.TextColor3 = RED
			elseif t >= KILL_DUAL then
				b.stroke.Color = TEAL
				b.brim.BackgroundColor3 = TEAL
				b.dome.Rotation = 0
				b.lbl.Text = "DUAL-WR"
				b.lbl.TextColor3 = TEAL
			else
				b.stroke.Color = AMBER
				b.brim.BackgroundColor3 = AMBER
				b.dome.Rotation = 0
				b.lbl.Text = (t >= GIANT_MIG) and "40M RUN" or "ONLINE"
				b.lbl.TextColor3 = AMBER
			end
		else
			b.stroke.Color = b.col
			b.brim.BackgroundColor3 = b.col
			b.lbl.Text = (n == "Sam" and "PHASES" or (n == "Mia" and "GUARD" or "STAGE"))
			b.lbl.TextColor3 = b.col
		end
	end

	local sirenOn = exploded and t < END_CARD
	sirenSpinner.Transparency = sirenOn and (0.15 + 0.25 * math.sin(t * 18) ^ 2) or 1
	if sirenOn then
		local lp = headPos("Leo") + V(0, 3.6, 0)
		sirenSpinner.CFrame = CFrame.new(lp) * CFrame.Angles(0, t * 7, math.rad(90))
	end
end

local function events(t)
	beaconState(t)
	local miaMove = smooth((t - KILL_DUAL) / 1.4)
	local miaX = (t < KILL_DUAL) and -24 or lerp(-24, -12, miaMove)
	local miaZ = (t < KILL_DUAL) and 10 or lerp(10, -8, miaMove)

	put("Sam", -20, -2, 180)
	put("Leo", -8, -10, 180)
	put("Mia", miaX, miaZ, (t >= KILL_DUAL) and 130 or 180)
	put("Ravi", 32, -20, 180)

	smokeEmit.Rate = (t >= DISK_SMOKE and t < KILL_DUAL) and 35 or 0

	for _, item in ipairs(LEO_GUIS) do
		item.sg.Enabled = t >= GIANT_MIG and t < END_CARD
		if t >= KILL_DUAL then
			item.lbl.Text = "KILLED!\nDUAL WRITES"
			item.lbl.TextColor3 = GREEN
		elseif t >= EXPLODE_RED then
			item.lbl.Text = "BLOCKING LOCK\n2% DONE..."
			item.lbl.TextColor3 = RED
		elseif t >= REWRITE_40M then
			item.lbl.Text = "REWRITE COL\n40M ROWS"
			item.lbl.TextColor3 = AMBER
		else
			item.lbl.Text = "GIANT SCRIPT\nNOON PEAK"
			item.lbl.TextColor3 = AMBER
		end
	end

	local wallAlert = t >= WRITE_FAIL and t < KILL_DUAL
	for _, s in ipairs(STATUS) do s.Color = wallAlert and RED or STATUS_COL[s] end
	for _, sg in ipairs(WALL_GUIS) do sg.Enabled = wallAlert end
	wallFallback.Transparency = (#STATUS == 0 and wallAlert) and 0.15 or 1
	wallSG.Enabled = (#STATUS == 0 and wallAlert)

	flash.BackgroundTransparency = (t >= EXPLODE_RED and t < KILL_DUAL) and (0.7 + 0.22 * math.sin((t - EXPLODE_RED) * 11) ^ 2) or 1
	banner.Visible = (t >= EXPLODE_RED and t < KILL_DUAL)
	badge.Visible = t >= KILL_DUAL and t < END_CARD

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
	cam.FieldOfView = 54
	cam.CFrame = camPath(V(-24, 10, 18), V(-18, 8, 12), V(-14, 4, -6), V(-14, 4, -6), smooth(lt / d))
end)
shot(L[3], function() play("Sam", "idle") end, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(4.2, 1.4, 8.5), hp + V(2.4, 1.6, 5.5), hp + V(0, 1.1, 0), hp + V(0, 1.3, 0), smooth(lt / d))
end)
shot(L[4], function() play("Ravi", "idle") end, function(t, lt, d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 56
	cam.CFrame = camPath(V(16, 9, -4), V(22, 7, -12), rp + V(0, 1, 0), rp + V(0, 1.2, 0), smooth(lt / d))
end)
shot(L[5], function() play("Mia", "idle") end, function(t, lt, d)
	local hp = headPos("Mia")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(-3.8, 1.4, 8.5), hp + V(-2.2, 1.5, 5.8), hp + V(0, 1.1, 0), hp + V(0, 1.3, 0), smooth(lt / d))
end)
shot(L[6], function() play("Leo", "idle") end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 52
	cam.CFrame = camPath(hp + V(5.5, 1.2, 8.5), hp + V(3.8, 1.3, 6), hp + V(0, 0.8, 0), hp + V(0, 1.0, 0), smooth(lt / d))
end)
shot(L[7], idleAll, function(t, lt, d)
	local mp = SCREEN and SCREEN.Position or headPos("Leo") + V(0, 0, -3)
	cam.FieldOfView = 46
	cam.CFrame = camPath(mp + V(6.5, 2.2, 11), mp + V(4.2, 1.5, 8.5), mp, mp, smooth(lt / d))
end)
shot(L[8], function() play("Leo", "idle") end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(6.2, 1.3, 2.8), hp + V(4.8, 1.4, 2.0), hp + V(0, 1.0, 0), hp + V(0, 1.1, 0), smooth(lt / d))
end)
shot(L[9], idleAll, function(t, lt, d)
	local hp = headPos("Leo")
	local amp = 0.28 * (1 - smooth(lt / 0.7))
	cam.FieldOfView = 52
	cam.CFrame = shake(camPath(hp + V(4.5, 1.8, 8.5), hp + V(3.0, 2.2, 6.0), hp + V(0, 1.6, 0), hp + V(0, 1.9, 0), smooth(lt / d)), amp, t)
	if t >= EXPLODE_RED then once("hardhat_explode", function() burst(hp + V(0, 3, 0), 60, RED, "HardhatExplodeBurst") end) end
end)
shot(L[10], idleAll, function(t, lt, d)
	cam.FieldOfView = 60
	cam.CFrame = camPath(V(6, 11, 12), V(-26, 13, 18), V(-8, 4, -8), V(-12, 4, -12), smooth(lt / d))
end)
shot(L[11], idleAll, function(t, lt, d)
	local a = lerp(-0.45, 0.45, smooth(lt / d))
	cam.FieldOfView = 62
	cam.CFrame = look(V(-12, 4, -6) + V(math.sin(a) * 44, 14, math.cos(a) * 44), V(-12, 6, -14))
end)
shot(L[12], idleAll, function(t, lt, d)
	local sp = headPos("Sam")
	local rp = headPos("Ravi")
	cam.FieldOfView = 54
	cam.CFrame = camPath(sp + V(4, 1.4, 8), rp + V(-5, 2, 8), sp + V(0, 1, 0), rp + V(0, 1, 0), smooth(lt / d))
end)
shot(L[13], function() play("Leo", "idle") end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(-6, 1.4, 4.5), hp + V(-4.2, 1.5, 3.2), hp + V(0, 1.1, 0), hp + V(0, 1.2, 0), smooth(lt / d))
	if t >= TWO_PCT then once("squint_sparks", function() burst(hp + V(0, 2.5, -1), 35, AMBER, "SparkShowerBurst") end) end
end)
shot(L[14], function() play("Mia", "point") end, function(t, lt, d)
	local hp = headPos("Mia")
	cam.FieldOfView = 50
	cam.CFrame = camPath(hp + V(4, 1.2, 8.2), hp + V(2.4, 1.4, 5.8), hp + V(0, 1.1, 0), hp + V(0, 1.3, 0), smooth(lt / d))
	if t >= KILL_DUAL then once("dual_writes", function() burst(headPos("Leo") + V(0, 3, 0), 50, TEAL, "DualWriteBurst") end) end
end)
shot(L[15], idleAll, function(t, lt, d)
	cam.FieldOfView = 56
	cam.CFrame = camPath(V(-14, 7, 6), V(-24, 12, 16), V(-10, 2, -6), V(-12, 2, -6), smooth(lt / d))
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
