-- Ep28 "The Missing Index" cinematic (LocalScript in StarterPlayer.StarterPlayerScripts)
-- Overhead device: Floating Query Scanner Lens above each head that shines a thin green laser on indexed lookups and swells into a blinding red searchlight during full-table scans.
-- Pure function of t = voiceover seconds. Workspace attributes: CineStartAt, Countdown, CineSpeed.
-- Timings: line starts from staging-packs/ep28-the-missing-index/preview/vo_timing.json (word starts).

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer
local cam = workspace.CurrentCamera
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
	local p = Instance.new("Part"); p.Name = name or "IndexBurst"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false
	p.Transparency = 1; p.Size = V(1, 1, 1); p.Position = pos; p.Parent = fx
	local e = Instance.new("ParticleEmitter"); e.Rate = 0; e.TimeScale = SPEED; e.LightEmission = 0.85
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(color or RED)
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0)})
	e.Speed = NumberRange.new(5, 12); e.SpreadAngle = Vector2.new(180, 180); e.Lifetime = NumberRange.new(0.4, 0.9); e.Drag = 4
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

	local tag = Instance.new("TextLabel"); tag.Size = UDim2.fromScale(0.9, 0.7); tag.Position = UDim2.fromScale(0.05, 0.15)
	tag.BackgroundTransparency = 1; tag.Font = Enum.Font.GothamBlack; tag.TextScaled = true; tag.TextColor3 = col; tag.Text = "IDX"; tag.Parent = ring

	LENS[n] = {gui = bb, ring = ring, stroke = st, beam = beam, tag = tag, col = col}
end
makeLens("Sam", GREEN)
makeLens("Leo", GREEN)
makeLens("Mia", TEAL)
makeLens("Ravi", YELLOW)

-- Sweeping 3D red searchlight beam in CineFX for Leo's full-table scan
local sweepOrigin = Instance.new("Part"); sweepOrigin.Name = "RedSearchlightBeam"; sweepOrigin.Anchored = true; sweepOrigin.CanCollide = false; sweepOrigin.CanQuery = false
sweepOrigin.Size = V(2.2, 2.2, 42); sweepOrigin.Material = Enum.Material.Neon; sweepOrigin.Color = RED; sweepOrigin.Transparency = 1; sweepOrigin.Parent = fx

local idxNoteProp = Instance.new("Part"); idxNoteProp.Name = "CreateIndexTapeProp"; idxNoteProp.Anchored = true; idxNoteProp.CanCollide = false; idxNoteProp.CanQuery = false
idxNoteProp.Size = V(3.2, 1.4, 0.15); idxNoteProp.Material = Enum.Material.SmoothPlastic; idxNoteProp.Color = Color3.fromRGB(255, 224, 90); idxNoteProp.Transparency = 1; idxNoteProp.Parent = fx
local idxNoteSG = Instance.new("SurfaceGui"); idxNoteSG.Face = Enum.NormalId.Front; idxNoteSG.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; idxNoteSG.PixelsPerStud = 60; idxNoteSG.Enabled = false; idxNoteSG.Parent = idxNoteProp
local idxNoteLbl = Instance.new("TextLabel"); idxNoteLbl.Size = UDim2.fromScale(1, 1); idxNoteLbl.BackgroundColor3 = Color3.fromRGB(255, 224, 90)
idxNoteLbl.Font = Enum.Font.GothamBlack; idxNoteLbl.TextScaled = true; idxNoteLbl.TextColor3 = DARK; idxNoteLbl.Text = "CREATE INDEX\nON users(email);"; idxNoteLbl.Parent = idxNoteSG

----------------------------------------------------------------- office props & monitor wall
local LEO_CUBE = workspace:FindFirstChild("Cubicle_Leo", true)
local SCREEN = LEO_CUBE and LEO_CUBE:FindFirstChild("MonScreen", true)
local LEO_GUIS = {}
if SCREEN then
	for _, face in ipairs({Enum.NormalId.Front, Enum.NormalId.Back}) do
		local sg = Instance.new("SurfaceGui"); sg.Face = face; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 60; sg.Enabled = false; sg.Parent = SCREEN
		local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundColor3 = DARK; t.Font = Enum.Font.GothamBlack
		t.TextScaled = true; t.TextColor3 = GREEN; t.Text = "SEARCH /users\n80M ROWS"; t.Parent = sg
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
		t.TextScaled = true; t.TextColor3 = Color3.fromRGB(255, 115, 120); t.Text = "CPU 100%\nSEQ SCAN 80M"; t.Parent = sg
		table.insert(WALL_GUIS, sg)
	end
end

local wallFallback = Instance.new("Part"); wallFallback.Name = "CpuPeggedWallProp"; wallFallback.Anchored = true; wallFallback.CanCollide = false
wallFallback.Size = V(10, 5, 0.4); wallFallback.Position = V(-12, 8, -16); wallFallback.Color = RED; wallFallback.Material = Enum.Material.Neon
wallFallback.Transparency = 1; wallFallback.Parent = fx
local wallSG = Instance.new("SurfaceGui"); wallSG.Face = Enum.NormalId.Front; wallSG.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; wallSG.PixelsPerStud = 45; wallSG.Enabled = false; wallSG.Parent = wallFallback
local wallLbl = Instance.new("TextLabel"); wallLbl.Size = UDim2.fromScale(1, 1); wallLbl.BackgroundColor3 = Color3.fromRGB(46, 8, 12); wallLbl.Font = Enum.Font.GothamBlack
wallLbl.TextScaled = true; wallLbl.TextColor3 = Color3.fromRGB(255, 115, 120); wallLbl.Text = "CPU: 100%  |  FULL TABLE SCAN (80M ROWS)"; wallLbl.Parent = wallSG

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
endLabel.Font = Enum.Font.GothamBlack; endLabel.TextScaled = true; endLabel.TextColor3 = Color3.new(1, 1, 1); endLabel.Text = "ALWAYS INDEX BEFORE YOU QUERY."; endLabel.Visible = false; endLabel.Parent = stage

local banner = Instance.new("TextLabel"); banner.AnchorPoint = Vector2.new(0.5, 0); banner.Position = UDim2.fromScale(0.5, 0.08); banner.Size = UDim2.fromScale(0.84, 0.07)
banner.BackgroundColor3 = RED; banner.Font = Enum.Font.GothamBlack; banner.TextScaled = true; banner.TextColor3 = Color3.new(1, 1, 1); banner.Text = "CPU 100% — NO INDEX"; banner.Visible = false; banner.Parent = stage
Instance.new("UICorner", banner).CornerRadius = UDim.new(0.2, 0)

local badge = Instance.new("TextLabel"); badge.AnchorPoint = Vector2.new(0.5, 0.5); badge.Position = UDim2.fromScale(0.5, 0.22); badge.Size = UDim2.fromScale(0.76, 0.075)
badge.BackgroundColor3 = Color3.fromRGB(20, 44, 40); badge.Font = Enum.Font.GothamBlack; badge.TextScaled = true; badge.TextColor3 = GREEN
badge.Text = "B-TREE INDEX ACTIVE"; badge.Visible = false; badge.Parent = stage
Instance.new("UICorner", badge).CornerRadius = UDim.new(0.2, 0)

local black = Instance.new("Frame"); black.Size = UDim2.fromScale(1, 1); black.BackgroundColor3 = Color3.new(0, 0, 0); black.BorderSizePixel = 0; black.ZIndex = 10; black.Visible = false; black.Parent = gui
local cd = Instance.new("TextLabel"); cd.Size = UDim2.fromScale(1, 0.25); cd.Position = UDim2.fromScale(0, 0.375); cd.BackgroundTransparency = 1; cd.Font = Enum.Font.GothamBlack
cd.TextScaled = true; cd.TextColor3 = Color3.new(1, 1, 1); cd.Text = ""; cd.Parent = black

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
			l.stroke.Color = YELLOW
			l.beam.BackgroundColor3 = YELLOW
			l.beam.BackgroundTransparency = alpha
			l.tag.Text = "SCAN?"
			l.tag.TextColor3 = YELLOW
		elseif n == "Leo" then
			if leoRed then
				l.stroke.Color = RED
				l.beam.BackgroundColor3 = RED
				l.beam.BackgroundTransparency = 0.05
				l.ring.Size = UDim2.fromOffset(lerp(66, 124, swellU), lerp(32, 54, swellU))
				l.beam.Size = UDim2.fromOffset(lerp(5, 42, swellU), 58)
				l.tag.Text = "80M!"
				l.tag.TextColor3 = RED
			elseif leoFixed then
				l.stroke.Color = GREEN
				l.beam.BackgroundColor3 = GREEN
				l.beam.BackgroundTransparency = 0.15
				l.ring.Size = UDim2.fromOffset(66, 32)
				l.beam.Size = UDim2.fromOffset(5, 52)
				l.tag.Text = "B-TREE"
				l.tag.TextColor3 = GREEN
			else
				l.stroke.Color = GREEN
				l.beam.BackgroundColor3 = GREEN
				l.beam.BackgroundTransparency = 0.15
				l.ring.Size = UDim2.fromOffset(66, 32)
				l.beam.Size = UDim2.fromOffset(5, 52)
				l.tag.Text = "10 ROWS"
				l.tag.TextColor3 = GREEN
			end
		elseif n == "Mia" then
			l.stroke.Color = TEAL
			l.beam.BackgroundColor3 = TEAL
			l.tag.Text = "TEAL"
			l.tag.TextColor3 = TEAL
		else
			l.stroke.Color = GREEN
			l.beam.BackgroundColor3 = GREEN
			l.tag.Text = "SQL"
			l.tag.TextColor3 = GREEN
		end
	end

	-- 3D sweeping red searchlight beam in Workspace.CineFX
	local leoHead = headPos("Leo") + V(0, 2.8, 0)
	local sweepActive = t >= SEARCHLIGHT and t < VANISH
	sweepOrigin.Transparency = sweepActive and 0.35 or 1
	if sweepActive then
		local yaw = math.sin((t - SEARCHLIGHT) * 3.1) * 1.35
		local pitch = -0.18 + math.sin(t * 2.2) * 0.08
		local rot = CFrame.Angles(0, yaw, 0) * CFrame.Angles(pitch, 0, 0)
		sweepOrigin.CFrame = CFrame.new(leoHead) * rot * CFrame.new(0, 0, -21)
	end
end

local function events(t)
	lensState(t)
	local miaStep = smooth((t - CREATE_IDX) / 1.4)
	local miaX = (t < CREATE_IDX) and -26 or lerp(-26, -12, miaStep)
	local miaZ = (t < CREATE_IDX) and 14 or lerp(14, -8, miaStep)

	put("Sam", -22, -2, 180)
	put("Leo", -8, -10, 180)
	put("Mia", miaX, miaZ, (t >= CREATE_IDX) and 130 or 180)
	put("Ravi", 32, -20, 180)

	local cpuOn = t >= CPU_RED and t < VANISH
	for _, item in ipairs(LEO_GUIS) do
		item.sg.Enabled = t >= FULL_SCAN and t < END_CARD
		if t >= VANISH then
			item.lbl.Text = "B-TREE INDEX\n0.4 ms OK"
			item.lbl.TextColor3 = GREEN
		elseif t >= CREATE_IDX then
			item.lbl.Text = "CREATE INDEX\nBUILDING..."
			item.lbl.TextColor3 = YELLOW
		elseif t >= SEARCHLIGHT then
			item.lbl.Text = "CHECKOUT\nFROZEN!"
			item.lbl.TextColor3 = RED
		else
			item.lbl.Text = "QUERY 80M\nNO INDEX"
			item.lbl.TextColor3 = Color3.fromRGB(255, 190, 80)
		end
	end

	local tapeActive = t >= CREATE_IDX and t < END_CARD
	idxNoteProp.Transparency = tapeActive and 0 or 1
	idxNoteSG.Enabled = tapeActive
	if SCREEN then
		idxNoteProp.CFrame = SCREEN.CFrame * CFrame.new(0, 0, 0.35)
	else
		idxNoteProp.CFrame = CFrame.new(-8, groundAt(-8, -10) + 4.5, -13)
	end

	for _, s in ipairs(STATUS) do s.Color = cpuOn and RED or STATUS_COL[s] end
	for _, sg in ipairs(WALL_GUIS) do sg.Enabled = cpuOn end
	wallFallback.Transparency = (#STATUS == 0 and cpuOn) and 0.15 or 1
	wallSG.Enabled = (#STATUS == 0 and cpuOn)

	flash.BackgroundTransparency = (t >= SEARCHLIGHT and t < VANISH) and (0.72 + 0.2 * math.sin((t - SEARCHLIGHT) * 10) ^ 2) or 1
	banner.Visible = (t >= SEARCHLIGHT and t < VANISH)
	badge.Visible = t >= VANISH and t < END_CARD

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
	cam.CFrame = camPath(hp + V(4.2, 1.4, 8.5), hp + V(2.4, 1.6, 5.5), hp + V(0, 1.2, 0), hp + V(0, 1.4, 0), smooth(lt / d))
end)
shot(L[3], function() play("Sam", "idle") end, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 46
	cam.CFrame = camPath(hp + V(-4, 1.2, 8), hp + V(-2.2, 1.4, 5.8), hp + V(0, 1.0, 0), hp + V(0, 1.2, 0), smooth(lt / d))
end)
shot(L[4], function() play("Ravi", "idle") end, function(t, lt, d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 56
	cam.CFrame = camPath(V(16, 9, -4), V(22, 7, -12), rp + V(0, 1, 0), rp + V(0, 1.2, 0), smooth(lt / d))
end)
shot(L[5], function() play("Mia", "idle") end, function(t, lt, d)
	local hp = headPos("Mia")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(-3.5, 1.4, 8.5), hp + V(-2, 1.5, 6), hp + V(0, 1.1, 0), hp + V(0, 1.3, 0), smooth(lt / d))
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
	cam.CFrame = camPath(hp + V(6.5, 1.2, 2.6), hp + V(5.2, 1.4, 2.0), hp + V(0, 1.0, 0), hp + V(0, 1.1, 0), smooth(lt / d))
end)
shot(L[9], function() play("Leo", "idle") end, function(t, lt, d)
	local hp = headPos("Leo")
	local amp = 0.24 * (1 - smooth(lt / 0.7))
	cam.FieldOfView = 52
	cam.CFrame = shake(camPath(hp + V(4.5, 1.8, 8.5), hp + V(3.2, 2.2, 6.2), hp + V(0, 1.5, 0), hp + V(0, 1.8, 0), smooth(lt / d)), amp, t)
	if t >= SEARCHLIGHT then once("searchlight_burst", function() burst(hp + V(0, 3, 0), 50, RED, "SearchlightBurst") end) end
end)
shot(L[10], idleAll, function(t, lt, d)
	cam.FieldOfView = 62
	cam.CFrame = camPath(V(8, 12, 12), V(-30, 16, 20), V(-8, 3, -6), V(-18, 3, 0), smooth(lt / d))
end)
shot(L[11], idleAll, function(t, lt, d)
	local a = lerp(-0.45, 0.45, smooth(lt / d))
	cam.FieldOfView = 62
	cam.CFrame = look(V(-12, 4, -6) + V(math.sin(a) * 44, 14, math.cos(a) * 44), V(-12, 6, -14))
end)
shot(L[12], function() play("Sam", "idle") end, function(t, lt, d)
	local rp = headPos("Ravi")
	local sp = headPos("Sam")
	cam.FieldOfView = 54
	cam.CFrame = camPath(sp + V(4, 1.4, 8), rp + V(-6, 2, 9), sp + V(0, 1, 0), rp + V(0, 1, 0), smooth(lt / d))
end)
shot(L[13], function() play("Leo", "point") end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(-6.5, 1.4, 4.5), hp + V(-4.5, 1.5, 3.2), hp + V(0, 1.1, 0), hp + V(0, 1.2, 0), smooth(lt / d))
end)
shot(L[14], function() play("Mia", "point") end, function(t, lt, d)
	local mp = SCREEN and SCREEN.Position or headPos("Leo") + V(0, 0, -3)
	cam.FieldOfView = 48
	cam.CFrame = camPath(mp + V(5, 1.8, 9), mp + V(3.2, 1.5, 6.5), mp, mp, smooth(lt / d))
end)
shot(L[15], idleAll, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 54
	cam.CFrame = camPath(hp + V(4, 2.2, 10), hp + V(6, 3.4, 13), hp + V(0, 1.8, 0), hp + V(0, 2.0, 0), smooth(lt / d))
	if t >= VANISH then once("index_fixed", function() burst(hp + V(0, 3, 0), 55, GREEN, "BTreeFixBurst") end) end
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
