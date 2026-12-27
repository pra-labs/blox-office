-- Ep11 "The Skipped Test Timebomb" cinematic (LocalScript in StarterPlayer.StarterPlayerScripts)
-- Overhead device: yellow countdown clock labeled SKIP above each head that ticks louder per disabled test and detonates on deploy.
-- Leo skips 10 failing tests at L[6], deploys at L[9], bomb swells at L[10], sirens + free laptop coupon outage at L[11..12], detonates at L[13].
-- Pure function of t = voiceover seconds. Workspace attributes: CineStartAt, Countdown, CineSpeed.
-- Timings: line starts from staging-packs/ep11-skipped-test-timebomb/preview/vo_timing.json (word starts).

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer
local cam = workspace.CurrentCamera
local SPEED = workspace:GetAttribute("CineSpeed") or 1
local START_AT = workspace:GetAttribute("CineStartAt") or 0
local COUNTDOWN = workspace:GetAttribute("Countdown") or 3
local END_T = 50.639

-- Line starts (VO seconds)
local L = {0.00, 3.58, 6.80, 10.24, 13.30, 16.78, 19.32, 22.36, 25.40, 28.14, 31.92, 35.26, 38.92, 42.62, 45.84, 48.70}
local RULE_TICK = L[2]    -- "Disable one test, and a ticking second appears"
local SUITE_RED = L[5]    -- "Release day hits, and Leo's payment suite turns red"
local SKIP_TEN = L[6]     -- "Ten tests fail, so he skips them all"
local DEPLOY = L[9]       -- "Leo waves him off and deploys to staging"
local SWELL = L[10]       -- "Instantly, his yellow clock swells to beach-ball size"
local SIRENS = L[11]      -- "Red sirens flash across the entire monitor wall"
local COUPON = L[12]      -- "Coupon codes start giving away free laptops online"
local DETONATE = L[13]    -- "The yellow bomb detonates into giant warning icons"
local REVERT = L[15]      -- "I revert the build and unskip every test"
local NEVER = L[16]       -- end card: "Skipped tests still fail live."

local YELLOW = Color3.fromRGB(255, 210, 40)
local ORANGE = Color3.fromRGB(255, 135, 30)
local RED = Color3.fromRGB(235, 40, 40)
local GREEN = Color3.fromRGB(92, 255, 140)
local DARK = Color3.fromRGB(26, 26, 32)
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
	local e = Instance.new("ParticleEmitter"); e.Rate = 0; e.TimeScale = SPEED; e.LightEmission = 0.7
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(color or YELLOW)
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.45), NumberSequenceKeypoint.new(1, 0)})
	e.Speed = NumberRange.new(5, 13); e.SpreadAngle = Vector2.new(180, 180); e.Lifetime = NumberRange.new(0.5, 1.1); e.Drag = 3
	e.Parent = p; e:Emit(n or 45); Debris:AddItem(p, 4 / SPEED)
end
local fired = {}
local function once(key, fn) if not fired[key] then fired[key] = true; fn() end end

----------------------------------------------------------------- overhead yellow SKIP clocks / timebombs
local BOMB = {}
local function makeBomb(n)
	local head = C[n]:WaitForChild("Head")
	local bb = Instance.new("BillboardGui"); bb.Name = "SkipClock"; bb.Adornee = head; bb.Size = UDim2.fromOffset(170, 86)
	bb.StudsOffset = V(0, 3.0, 0); bb.AlwaysOnTop = true; bb.Parent = head

	local bg = Instance.new("Frame"); bg.AnchorPoint = Vector2.new(0.5, 0.5); bg.Position = UDim2.fromScale(0.5, 0.5)
	bg.Size = UDim2.fromScale(0.95, 0.92); bg.BackgroundColor3 = DARK; bg.Parent = bb
	Instance.new("UICorner", bg).CornerRadius = UDim.new(0.25, 0)
	local st = Instance.new("UIStroke"); st.Thickness = 6; st.Color = YELLOW; st.Parent = bg

	local tag = Instance.new("TextLabel"); tag.Size = UDim2.fromScale(1, 0.34); tag.Position = UDim2.fromScale(0, 0.05)
	tag.BackgroundTransparency = 1; tag.Font = Enum.Font.GothamBlack; tag.TextScaled = true
	tag.TextColor3 = YELLOW; tag.Text = "SKIP"; tag.Parent = bg

	local clk = Instance.new("TextLabel"); clk.Size = UDim2.fromScale(1, 0.56); clk.Position = UDim2.fromScale(0, 0.38)
	clk.BackgroundTransparency = 1; clk.Font = Enum.Font.GothamBlack; clk.TextScaled = true
	clk.TextColor3 = YELLOW; clk.Text = "00:00"; clk.Parent = bg

	local part = Instance.new("Part"); part.Name = "SkipBomb_" .. n; part.Shape = Enum.PartType.Ball
	part.Size = V(1.1, 1.1, 1.1); part.Material = Enum.Material.Neon; part.Color = YELLOW
	part.Anchored = true; part.CanCollide = false; part.CanQuery = false; part.CastShadow = false; part.Parent = fx

	BOMB[n] = {gui = bb, bg = bg, stroke = st, tag = tag, clk = clk, part = part}
end
for _, n in ipairs(ALL) do makeBomb(n) end

----------------------------------------------------------------- runtime CineFX props + office wall
local LEO_CUBE = workspace:FindFirstChild("Cubicle_Leo", true)
local MON = LEO_CUBE and LEO_CUBE:FindFirstChild("MonScreen", true)
local SUITE_GUIS = {}
if MON then
	for _, face in ipairs({Enum.NormalId.Front, Enum.NormalId.Back}) do
		local sg = Instance.new("SurfaceGui"); sg.Face = face; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		sg.PixelsPerStud = 60; sg.Enabled = false; sg.Parent = MON
		local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.fromScale(1, 1); lbl.BackgroundColor3 = DARK
		lbl.Font = Enum.Font.GothamBlack; lbl.TextScaled = true; lbl.TextColor3 = RED; lbl.Text = "PAYMENT SUITE: 10 FAIL"
		lbl.Parent = sg
		table.insert(SUITE_GUIS, {gui = sg, lbl = lbl})
	end
end

local sirensModel = Instance.new("Model"); sirensModel.Name = "SirenBeacons"; sirensModel.Parent = fx
local SIREN_PARTS = {}
for i, pos in ipairs({V(-24, 14, -14), V(0, 14, -14)}) do
	local sp = Instance.new("Part"); sp.Name = "Siren" .. i; sp.Shape = Enum.PartType.Ball
	sp.Size = V(1.8, 1.8, 1.8); sp.Material = Enum.Material.Neon; sp.Color = RED
	sp.Anchored = true; sp.CanCollide = false; sp.CanQuery = false; sp.Transparency = 1
	sp.Position = pos; sp.Parent = sirensModel
	local pl = Instance.new("PointLight"); pl.Color = RED; pl.Range = 24; pl.Brightness = 0; pl.Parent = sp
	table.insert(SIREN_PARTS, {part = sp, light = pl})
end

local couponWall = Instance.new("Part"); couponWall.Name = "CouponAlertWall"; couponWall.Anchored = true; couponWall.CanCollide = false
couponWall.Size = V(10, 4.5, 0.2); couponWall.Color = DARK; couponWall.Material = Enum.Material.SmoothPlastic
couponWall.CFrame = CFrame.new(-12, 9.5, -13); couponWall.Transparency = 1; couponWall.Parent = fx
local couponGui = Instance.new("SurfaceGui"); couponGui.Face = Enum.NormalId.Front; couponGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
couponGui.PixelsPerStud = 45; couponGui.Enabled = false; couponGui.Parent = couponWall
local couponLbl = Instance.new("TextLabel"); couponLbl.Size = UDim2.fromScale(1, 1); couponLbl.BackgroundColor3 = YELLOW
couponLbl.Font = Enum.Font.GothamBlack; couponLbl.TextScaled = true; couponLbl.TextColor3 = DARK
couponLbl.Text = "COUPON BUG: $0 FREE LAPTOPS!"; couponLbl.Parent = couponGui

local STATUS, STATUS_COL, WALL_LABELS = {}, {}, {}
for i = 1, 4 do
	local s = workspace:FindFirstChild("StatusScreen" .. i, true)
	if s and s:IsA("BasePart") then
		table.insert(STATUS, s); STATUS_COL[s] = s.Color
		for _, face in ipairs({Enum.NormalId.Front, Enum.NormalId.Back}) do
			local sg = Instance.new("SurfaceGui"); sg.Face = face; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
			sg.PixelsPerStud = 40; sg.Enabled = false; sg.Parent = s
			local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.fromScale(1, 1); lbl.BackgroundColor3 = RED
			lbl.Font = Enum.Font.GothamBlack; lbl.TextScaled = true; lbl.TextColor3 = Color3.new(1, 1, 1); lbl.Text = "LIVE OUTAGE"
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
endLabel.TextColor3 = Color3.new(1, 1, 1); endLabel.Text = "Skipped tests still fail live."; endLabel.Visible = false; endLabel.Parent = stage

local flash = Instance.new("Frame"); flash.Size = UDim2.fromScale(1, 1); flash.BackgroundColor3 = RED
flash.BackgroundTransparency = 1; flash.BorderSizePixel = 0; flash.Parent = gui

local banner = Instance.new("TextLabel"); banner.AnchorPoint = Vector2.new(0.5, 0); banner.Position = UDim2.fromScale(0.5, 0.08)
banner.Size = UDim2.fromScale(0.84, 0.07); banner.BackgroundColor3 = RED; banner.Font = Enum.Font.GothamBlack
banner.TextScaled = true; banner.TextColor3 = Color3.new(1, 1, 1); banner.Text = "SKIPPED TESTS: LIVE OUTAGE"
banner.Visible = false; banner.Parent = stage
Instance.new("UICorner", banner).CornerRadius = UDim.new(0.2, 0)

local warnBanner = Instance.new("TextLabel"); warnBanner.AnchorPoint = Vector2.new(0.5, 0); warnBanner.Position = UDim2.fromScale(0.5, 0.165)
warnBanner.Size = UDim2.fromScale(0.80, 0.065); warnBanner.BackgroundColor3 = YELLOW; warnBanner.Font = Enum.Font.GothamBlack
warnBanner.TextScaled = true; warnBanner.TextColor3 = DARK; warnBanner.Text = "FREE LAPTOP COUPON BUG"
warnBanner.Visible = false; warnBanner.Parent = stage
Instance.new("UICorner", warnBanner).CornerRadius = UDim.new(0.2, 0)

local black = Instance.new("Frame"); black.Size = UDim2.fromScale(1, 1); black.BackgroundColor3 = Color3.new(0, 0, 0)
black.BorderSizePixel = 0; black.Visible = false; black.Parent = gui
local cd = Instance.new("TextLabel"); cd.Size = UDim2.fromScale(1, 0.25); cd.Position = UDim2.fromScale(0, 0.375)
cd.BackgroundTransparency = 1; cd.Font = Enum.Font.GothamBlack; cd.TextScaled = true; cd.TextColor3 = Color3.new(1, 1, 1); cd.Text = ""; cd.Parent = black

----------------------------------------------------------------- state (pure functions of t)
local function updateBombs(t)
	-- Mia: 00:00 always; Ravi: 00:00; Sam: 00:01 briefly at L[4] during hardware outage
	for _, n in ipairs({"Mia", "Ravi", "Sam"}) do
		local b = BOMB[n]
		local hp = headPos(n)
		local sec = (n == "Sam" and t >= L[4] and t < L[5]) and 1 or 0
		b.clk.Text = string.format("00:%02d", sec)
		b.part.Position = hp + V(0, 2.7, 0)
		b.part.Size = V(1.0, 1.0, 1.0)
		b.part.Color = (n == "Mia" or sec == 0) and YELLOW or ORANGE
	end

	-- Leo's skip clock / timebomb arc
	local lb = BOMB.Leo
	local lhp = headPos("Leo")
	if t < RULE_TICK then
		lb.tag.Text = "SKIP"
		lb.clk.Text = "00:00"
		lb.stroke.Color = YELLOW
		lb.part.Size = V(1.0, 1.0, 1.0)
		lb.part.Position = lhp + V(0, 2.7, 0)
		lb.part.Color = YELLOW
		lb.part.Transparency = 0
		lb.gui.Size = UDim2.fromOffset(170, 86)
	elseif t < SKIP_TEN then
		lb.tag.Text = "SKIP"
		lb.clk.Text = (t < L[3]) and "00:01" or "00:00"
		lb.stroke.Color = YELLOW
		lb.part.Size = V(1.0, 1.0, 1.0)
		lb.part.Position = lhp + V(0, 2.7, 0)
		lb.part.Color = YELLOW
		lb.part.Transparency = 0
		lb.gui.Size = UDim2.fromOffset(170, 86)
	elseif t < SWELL then
		local rem = math.max(1, math.ceil(10 - (t - SKIP_TEN) * 0.65))
		local beat = math.abs(math.sin(t * 7))
		lb.tag.Text = "SKIP (10)"
		lb.clk.Text = string.format("00:%02d", rem)
		lb.stroke.Color = (beat > 0.6) and ORANGE or YELLOW
		lb.part.Size = V(1.3 + 0.25 * beat, 1.3 + 0.25 * beat, 1.3 + 0.25 * beat)
		lb.part.Position = lhp + V(0, 2.8, 0)
		lb.part.Color = (beat > 0.6) and ORANGE or YELLOW
		lb.part.Transparency = 0
		lb.gui.Size = UDim2.fromOffset(180, 92)
	elseif t < DETONATE then
		local sw = smooth((t - SWELL) / 1.1)
		local bsz = lerp(1.5, 5.4, sw)
		local pulse = 0.5 + 0.5 * math.sin((t - SWELL) * 16)
		lb.tag.Text = "TIMEBOMB!"
		lb.clk.Text = "00:01"
		lb.stroke.Color = (pulse > 0.5) and RED or YELLOW
		lb.part.Size = V(bsz, bsz, bsz)
		lb.part.Position = lhp + V(0, 2.8 + sw * 2.2, 0)
		lb.part.Color = (pulse > 0.5) and ORANGE or YELLOW
		lb.part.Transparency = 0
		lb.gui.Size = UDim2.fromOffset(lerp(180, 260, sw), lerp(92, 130, sw))
	elseif t < REVERT then
		lb.tag.Text = "BOOM!"
		lb.clk.Text = "!! WARN !!"
		lb.stroke.Color = RED
		lb.clk.TextColor3 = RED
		lb.part.Transparency = 1
		lb.gui.Size = UDim2.fromOffset(250, 125)
	else
		lb.tag.Text = "REVERTED"
		lb.clk.Text = "00:00"
		lb.clk.TextColor3 = GREEN
		lb.stroke.Color = GREEN
		lb.part.Size = V(1.0, 1.0, 1.0)
		lb.part.Position = lhp + V(0, 2.7, 0)
		lb.part.Color = GREEN
		lb.part.Transparency = 0
		lb.gui.Size = UDim2.fromOffset(170, 86)
	end
end

local function events(t)
	put("Sam", -20, -2, 90)
	put("Mia", -26, 14, 180)
	put("Ravi", 32, -20, 180)
	put("Leo", -8, -10, 180)

	updateBombs(t)

	-- Leo's cubicle screen: payment suite red at L[5]..L[9], reverted at REVERT
	for _, g in ipairs(SUITE_GUIS) do
		g.gui.Enabled = (t >= SUITE_RED and t < DETONATE) or (t >= REVERT)
		if t >= REVERT then
			g.lbl.Text = "TESTS UNSKIPPED: OK"
			g.lbl.TextColor3 = GREEN
		elseif t >= SKIP_TEN then
			g.lbl.Text = "10 TESTS SKIPPED"
			g.lbl.TextColor3 = YELLOW
		else
			g.lbl.Text = "PAYMENT SUITE: 10 FAIL"
			g.lbl.TextColor3 = RED
		end
	end

	-- Sirens & monitor wall
	local sirenOn = (t >= SIRENS and t < REVERT)
	for _, sp in ipairs(SIREN_PARTS) do
		sp.part.Transparency = sirenOn and 0.1 or 1
		sp.light.Brightness = sirenOn and (1.5 + 1.5 * math.sin((t - SIRENS) * 14) ^ 2) or 0
	end
	for _, s in ipairs(STATUS) do
		s.Color = (t >= REVERT) and GREEN or (sirenOn and RED or STATUS_COL[s])
	end
	for _, w in ipairs(WALL_LABELS) do
		w.gui.Enabled = sirenOn or (t >= REVERT)
		w.lbl.BackgroundColor3 = (t >= REVERT) and Color3.fromRGB(28, 70, 42) or RED
		w.lbl.Text = (t >= REVERT) and "BUILD REVERTED" or "LIVE SIRENS: OUTAGE"
	end

	-- Coupon free laptops wall
	local couponOn = (t >= COUPON and t < REVERT)
	couponWall.Transparency = couponOn and 0 or 1
	couponGui.Enabled = couponOn

	flash.BackgroundTransparency = (sirenOn and t < NEVER) and (0.74 + 0.18 * math.sin((t - SIRENS) * 11) ^ 2) or 1
	banner.Visible = (sirenOn and t < NEVER)
	warnBanner.Visible = (couponOn and t < NEVER)

	card.BackgroundTransparency = t >= NEVER and (1 - 0.88 * easeOut((t - NEVER) / 0.5)) or 1
	endLabel.Visible = t >= NEVER
end

----------------------------------------------------------------- SHOTS
local shots = {}
local function shot(t0, enter, update) table.insert(shots, {t0 = t0, enter = enter, update = update}) end
local function idleAll() for _, n in ipairs(ALL) do play(n, "idle") end end

-- L1 wide establishing, yellow skip clocks overhead
shot(L[1], idleAll, function(t, lt, d)
	cam.FieldOfView = 56
	cam.CFrame = camPath(V(-42.1, 53.6, 71.3), V(-40.6, 51.1, 68.1), V(-9.8, 0.4, 3.8), V(-9.8, 0.4, 3.8), smooth(lt / d))
end)
-- L2 disable one test -> ticking second appears
shot(L[2], function() play("Leo", "idle") end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(4.5, 1.4, 8), hp + V(2.8, 1.8, 5.2), hp + V(0, 1.8, 0), hp + V(0, 2.2, 0), smooth(lt / d))
end)
-- L3 Mia's clock stays zero across every single release
shot(L[3], function() play("Mia", "idle") end, function(t, lt, d)
	local hp = headPos("Mia")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(-3.5, 1.4, 9), hp + V(-2, 1.6, 6.2), hp + V(0, 1.4, 0), hp + V(0, 1.6, 0), smooth(lt / d))
end)
-- L4 Sam only skips tests during hardware outages
shot(L[4], function() play("Sam", "idle") end, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 52
	cam.CFrame = camPath(hp + V(5.5, 1.0, 9), hp + V(3.8, 1.4, 6.2), hp + V(0, 1.2, 0), hp + V(0, 1.4, 0), smooth(lt / d))
end)
-- L5 Release day hits, Leo's payment suite turns red
shot(L[5], function() play("Leo", "idle") end, function(t, lt, d)
	local mp = MON and MON.Position or V(-8, 5, -14)
	cam.FieldOfView = 48
	cam.CFrame = camPath(mp + V(6, 2.5, 11), mp + V(3.5, 1.5, 8.5), mp, mp, smooth(lt / d))
end)
-- L6 Ten tests fail, so he skips them all
shot(L[6], function() play("Leo", "idle") end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 50
	cam.CFrame = camPath(hp + V(6, 1.2, 8.5), hp + V(4, 1.5, 6), hp + V(0, 1.2, 0), hp + V(0, 1.5, 0), smooth(lt / d))
end)
-- L7 His yellow clock ticks louder above his cubicle
shot(L[7], function() play("Leo", "idle") end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 46
	cam.CFrame = camPath(hp + V(-5.5, 1.8, 6), hp + V(-3.8, 2.2, 4.2), hp + V(0, 2.0, 0), hp + V(0, 2.4, 0), smooth(lt / d))
end)
-- L8 Ravi asks from the pantry, Fix those first?
shot(L[8], function() play("Ravi", "idle") end, function(t, lt, d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 56
	cam.CFrame = camPath(V(16, 9, -4), V(22, 7, -12), rp, rp, smooth(lt / d))
end)
-- L9 Leo waves him off and deploys to staging
shot(L[9], function() play("Leo", "idle") end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 50
	cam.CFrame = camPath(hp + V(7, 1.2, 3), hp + V(5.5, 1.4, 2.2), hp + V(0, 1.0, 0), hp + V(0, 1.2, 0), smooth(lt / d))
end)
-- L10 Instantly, his yellow clock swells to beach-ball size
shot(L[10], function() play("Leo", "idle") end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 54
	cam.CFrame = camPath(hp + V(5, 2.0, 8), hp + V(3.2, 3.0, 9.5), hp + V(0, 2.4, 0), hp + V(0, 3.6, 0), smooth(lt / d))
	if t >= SWELL then once("swell11", function() burst(hp + V(0, 3.5, 0), 40, YELLOW) end) end
end)
-- L11 Red sirens flash across the entire monitor wall
shot(L[11], idleAll, function(t, lt, d)
	local a = lerp(-0.5, 0.5, smooth(lt / d))
	cam.FieldOfView = 62
	cam.CFrame = look(V(-12, 4, -6) + V(math.sin(a) * 46, 14, math.cos(a) * 46), V(-12, 6, -14))
end)
-- L12 Coupon codes start giving away free laptops online
shot(L[12], idleAll, function(t, lt, d)
	local cp = couponWall.Position
	cam.FieldOfView = 52
	cam.CFrame = camPath(cp + V(-4, -1, 14), cp + V(2, 0, 11), cp, cp, smooth(lt / d))
end)
-- L13 The yellow bomb detonates into giant warning icons
shot(L[13], function() play("Leo", "idle") end, function(t, lt, d)
	local hp = headPos("Leo")
	local amp = 0.28 * (1 - smooth(lt / 0.8))
	cam.FieldOfView = 56
	cam.CFrame = shake(camPath(hp + V(4, 2.5, 11), hp + V(6, 3.5, 13), hp + V(0, 3.2, 0), hp + V(0, 3.0, 0), smooth(lt / d)), amp, t)
	if t >= DETONATE then
		once("detonate", function()
			burst(hp + V(0, 4.5, 0), 80, YELLOW)
			burst(hp + V(0, 4.5, 0), 60, RED)
		end)
	end
end)
-- L14 Leo mutters, Those tests seemed optional to me
shot(L[14], function() play("Leo", "idle") end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 46
	cam.CFrame = camPath(hp + V(-6.8, 1.4, 4.4), hp + V(-4.8, 1.5, 3.2), hp + V(0, 1.1, 0), hp + V(0, 1.2, 0), smooth(lt / d))
end)
-- L15 Mia reverts the build and unskips every test
shot(L[15], function() play("Mia", "point") end, function(t, lt, d)
	local hp = headPos("Mia")
	cam.FieldOfView = 54
	cam.CFrame = camPath(hp + V(4, 1.0, 10.5), hp + V(2.4, 1.2, 8.0), hp + V(0, 1.0, 0), hp + V(0, 1.2, 0), smooth(lt / d))
	if t >= REVERT then once("revert", function() burst(headPos("Leo") + V(0, 2.8, 0), 35, GREEN) end) end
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
