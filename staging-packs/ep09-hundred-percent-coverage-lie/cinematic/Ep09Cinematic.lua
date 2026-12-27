-- Ep09 "The 100% Coverage Lie" cinematic (LocalScript in StarterPlayer.StarterPlayerScripts)
-- Overhead device: floating armor shield displaying test coverage percentage; turns from solid gold to soggy cardboard when assertions are fake.
-- Pure function of t = voiceover seconds. Workspace attributes: CineStartAt, Countdown, CineSpeed.
-- Timings: line starts from staging-packs/ep09-hundred-percent-coverage-lie/preview/vo_timing.json (word starts).

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer
local cam = workspace.CurrentCamera
local SPEED = workspace:GetAttribute("CineSpeed") or 1
local START_AT = workspace:GetAttribute("CineStartAt") or 0
local COUNTDOWN = workspace:GetAttribute("Countdown") or 3
local END_T = 53.05

-- Line starts (VO seconds)
local L = {0.00, 3.30, 6.60, 10.54, 14.16, 18.18, 22.00, 25.56, 27.94, 31.48, 35.40, 39.02, 42.06, 44.88, 48.06, 51.16}
local PUSH = L[6]         -- "Leo pushes forty unit tests"
local SWELL = L[7]        -- "His shield swells into blinding gold across cubicles"
local INSPECT = L[8]      -- "Then I inspect his pull request line by line"
local FAKE_ASSERT = L[9]  -- "Every test only checks that true equals true"
local MELT = L[10]        -- "Instantly, Leo's gold shield melts into soggy cardboard"
local SMASH = L[11]       -- "Live customer errors smash straight through his defenses"
local TIMEOUT = L[12]     -- "The monitor wall fills with red checkout timeouts"
local STEP_BACK = L[13]   -- "Sam squints over his desk and steps back"
local DELETE = L[15]      -- "I delete his fake tests and reopen bugs"
local NEVER = L[16]       -- end card: "Coverage without assertions is theater."

local GOLD = Color3.fromRGB(255, 205, 45)
local GOLD_BRIGHT = Color3.fromRGB(255, 238, 120)
local TIN = Color3.fromRGB(130, 136, 146)
local TEAL = Color3.fromRGB(50, 195, 190)
local SILVER = Color3.fromRGB(175, 185, 200)
local CARDBOARD = Color3.fromRGB(165, 125, 80)
local CARDBOARD_EDGE = Color3.fromRGB(110, 82, 50)
local RED = Color3.fromRGB(230, 40, 40)
local DARK = Color3.fromRGB(28, 30, 36)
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
	local e = Instance.new("ParticleEmitter"); e.Rate = 0; e.TimeScale = SPEED; e.LightEmission = 0.55
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(color or GOLD)
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0)})
	e.Speed = NumberRange.new(4, 10); e.SpreadAngle = Vector2.new(180, 180); e.Lifetime = NumberRange.new(0.4, 0.9); e.Drag = 4
	e.Parent = p; e:Emit(n or 40); Debris:AddItem(p, 4 / SPEED)
end
local fired = {}
local function once(key, fn) if not fired[key] then fired[key] = true; fn() end end

----------------------------------------------------------------- overhead coverage shields (BillboardGui + 3D CineFX plates)
local SHIELD = {}
local function makeShield(n, pctText, col)
	local head = C[n]:WaitForChild("Head")
	local bb = Instance.new("BillboardGui"); bb.Name = "CoverageShield"; bb.Adornee = head; bb.Size = UDim2.fromOffset(132, 148)
	bb.StudsOffset = V(0, 3.2, 0); bb.AlwaysOnTop = true; bb.Parent = head

	local plate = Instance.new("Frame"); plate.AnchorPoint = Vector2.new(0.5, 0.5); plate.Position = UDim2.fromScale(0.5, 0.5)
	plate.Size = UDim2.fromScale(0.84, 0.84); plate.BackgroundColor3 = col; plate.BorderSizePixel = 0; plate.Parent = bb
	Instance.new("UICorner", plate).CornerRadius = UDim.new(0.22, 0)
	local st = Instance.new("UIStroke"); st.Thickness = 6; st.Color = Color3.new(1, 1, 1); st.Parent = plate

	local topTag = Instance.new("TextLabel"); topTag.Size = UDim2.fromScale(1, 0.28); topTag.Position = UDim2.fromScale(0, 0.08)
	topTag.BackgroundTransparency = 1; topTag.Font = Enum.Font.GothamBold; topTag.TextScaled = true
	topTag.TextColor3 = DARK; topTag.Text = "COV"; topTag.Parent = plate

	local pct = Instance.new("TextLabel"); pct.Size = UDim2.fromScale(0.92, 0.48); pct.Position = UDim2.fromScale(0.04, 0.36)
	pct.BackgroundTransparency = 1; pct.Font = Enum.Font.GothamBlack; pct.TextScaled = true
	pct.TextColor3 = DARK; pct.Text = pctText; pct.Parent = plate

	local part = Instance.new("Part"); part.Name = "CoverageShield_" .. n
	part.Size = V(2.0, 2.3, 0.24); part.Material = Enum.Material.Metal; part.Color = col
	part.Anchored = true; part.CanCollide = false; part.CanQuery = false; part.CastShadow = false; part.Parent = fx

	SHIELD[n] = {gui = bb, plate = plate, stroke = st, topTag = topTag, pct = pct, part = part}
end
makeShield("Sam", "100%", GOLD)
makeShield("Ravi", "12%", TIN)
makeShield("Mia", "85%", TEAL)
makeShield("Leo", "40%", SILVER)

----------------------------------------------------------------- runtime CineFX props + office wall
local LEO_CUBE = workspace:FindFirstChild("Cubicle_Leo", true)
local MON = LEO_CUBE and LEO_CUBE:FindFirstChild("MonScreen", true)
local PR_PART = Instance.new("Part"); PR_PART.Name = "PRInspectorScreen"; PR_PART.Anchored = true; PR_PART.CanCollide = false
PR_PART.Size = V(4.2, 2.4, 0.16); PR_PART.Color = DARK; PR_PART.Material = Enum.Material.SmoothPlastic
PR_PART.CFrame = (MON and MON.CFrame or CFrame.new(-8, 5, -14)) * CFrame.new(0, 0.8, 0.2); PR_PART.Parent = fx
local prGui = Instance.new("SurfaceGui"); prGui.Face = Enum.NormalId.Front; prGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
prGui.PixelsPerStud = 60; prGui.Enabled = false; prGui.Parent = PR_PART
local prText = Instance.new("TextLabel"); prText.Size = UDim2.fromScale(1, 1); prText.BackgroundColor3 = Color3.fromRGB(22, 26, 34)
prText.Font = Enum.Font.Code; prText.TextScaled = true; prText.TextColor3 = Color3.fromRGB(255, 190, 90)
prText.Text = "assert(true == true)"; prText.Parent = prGui

local BOLTS = {}
local boltContainer = Instance.new("Model"); boltContainer.Name = "CustomerErrorBolts"; boltContainer.Parent = fx
for i = 1, 3 do
	local b = Instance.new("Part"); b.Name = "ErrorBolt" .. i; b.Size = V(0.55, 0.55, 1.8)
	b.Material = Enum.Material.Neon; b.Color = RED; b.Anchored = true; b.CanCollide = false; b.CanQuery = false
	b.Transparency = 1; b.Parent = boltContainer
	table.insert(BOLTS, b)
end

local STATUS, STATUS_COL, WALL_LABELS = {}, {}, {}
for i = 1, 4 do
	local s = workspace:FindFirstChild("StatusScreen" .. i, true)
	if s and s:IsA("BasePart") then
		table.insert(STATUS, s); STATUS_COL[s] = s.Color
		for _, face in ipairs({Enum.NormalId.Front, Enum.NormalId.Back}) do
			local sg = Instance.new("SurfaceGui"); sg.Face = face; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
			sg.PixelsPerStud = 40; sg.Enabled = false; sg.Parent = s
			local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.fromScale(1, 1); lbl.BackgroundColor3 = RED
			lbl.Font = Enum.Font.GothamBlack; lbl.TextScaled = true; lbl.TextColor3 = Color3.new(1, 1, 1); lbl.Text = "CHECKOUT TIMEOUT"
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
endLabel.TextColor3 = Color3.new(1, 1, 1); endLabel.Text = "Coverage without assertions is theater."; endLabel.Visible = false; endLabel.Parent = stage

local flash = Instance.new("Frame"); flash.Size = UDim2.fromScale(1, 1); flash.BackgroundColor3 = RED
flash.BackgroundTransparency = 1; flash.BorderSizePixel = 0; flash.Parent = gui

local banner = Instance.new("TextLabel"); banner.AnchorPoint = Vector2.new(0.5, 0); banner.Position = UDim2.fromScale(0.5, 0.08)
banner.Size = UDim2.fromScale(0.84, 0.07); banner.BackgroundColor3 = RED; banner.Font = Enum.Font.GothamBlack
banner.TextScaled = true; banner.TextColor3 = Color3.new(1, 1, 1); banner.Text = "CHECKOUT TIMEOUTS"
banner.Visible = false; banner.Parent = stage
Instance.new("UICorner", banner).CornerRadius = UDim.new(0.2, 0)

local badge = Instance.new("TextLabel"); badge.AnchorPoint = Vector2.new(0.5, 0); badge.Position = UDim2.fromScale(0.5, 0.165)
badge.Size = UDim2.fromScale(0.76, 0.065); badge.BackgroundColor3 = GOLD; badge.Font = Enum.Font.GothamBlack
badge.TextScaled = true; badge.TextColor3 = DARK; badge.Text = "ASSERT(TRUE == TRUE)"
badge.Visible = false; badge.Parent = stage
Instance.new("UICorner", badge).CornerRadius = UDim.new(0.2, 0)

local black = Instance.new("Frame"); black.Size = UDim2.fromScale(1, 1); black.BackgroundColor3 = Color3.new(0, 0, 0)
black.BorderSizePixel = 0; black.Visible = false; black.Parent = gui
local cd = Instance.new("TextLabel"); cd.Size = UDim2.fromScale(1, 0.25); cd.Position = UDim2.fromScale(0, 0.375)
cd.BackgroundTransparency = 1; cd.Font = Enum.Font.GothamBlack; cd.TextScaled = true; cd.TextColor3 = Color3.new(1, 1, 1); cd.Text = ""; cd.Parent = black

----------------------------------------------------------------- state (pure functions of t)
local function updateShields(t)
	-- Sam: giant 100% gold; Ravi: dented 12% tin; Mia: steady 85% teal
	local function placePart(n, sx, sy, col, mat, tiltDeg)
		local s = SHIELD[n]
		local hp = headPos(n)
		s.part.Size = V(sx, sy, 0.24)
		s.part.Color = col
		s.part.Material = mat
		s.part.CFrame = CFrame.new(hp + V(0, 2.8, 0)) * CFrame.Angles(math.rad(tiltDeg or 0), math.sin(t * 1.3 + #n) * 0.2, 0)
	end

	placePart("Sam", 2.6, 3.0, GOLD, Enum.Material.Metal, 0)
	SHIELD.Sam.plate.Size = UDim2.fromScale(0.95, 0.95)

	placePart("Ravi", 1.35, 1.55, TIN, Enum.Material.Metal, 12)
	SHIELD.Ravi.plate.Size = UDim2.fromScale(0.62, 0.66)
	SHIELD.Ravi.plate.Rotation = -8

	placePart("Mia", 2.1, 2.4, TEAL, Enum.Material.Metal, 0)

	-- Leo's shield arc: 40% silver -> swells to blinding 100% gold -> melts into soggy cardboard -> deleted
	local ls = SHIELD.Leo
	if t >= DELETE then
		ls.gui.Enabled = false
		ls.part.Transparency = 1
	else
		ls.gui.Enabled = true
		ls.part.Transparency = 0
		if t < PUSH then
			ls.plate.BackgroundColor3 = SILVER
			ls.stroke.Color = Color3.new(1, 1, 1)
			ls.plate.Size = UDim2.fromScale(0.76, 0.78)
			ls.plate.Rotation = 0
			ls.topTag.Text = "COV"
			ls.pct.Text = "40%"
			placePart("Leo", 1.8, 2.0, SILVER, Enum.Material.Metal, 0)
		elseif t < MELT then
			local sw = smooth((t - SWELL) / 0.8)
			local sc = (t >= SWELL) and lerp(0.84, 1.0, sw) or 0.82
			local col = (t >= SWELL) and GOLD_BRIGHT or GOLD
			ls.plate.BackgroundColor3 = col
			ls.stroke.Color = Color3.new(1, 1, 1)
			ls.plate.Size = UDim2.fromScale(sc, sc)
			ls.plate.Rotation = 0
			ls.topTag.Text = "COV"
			ls.pct.Text = (t >= SWELL) and "100%" or string.format("%d%%", math.floor(lerp(40, 100, smooth((t - PUSH) / (SWELL - PUSH)))))
			local pScale = (t >= SWELL) and lerp(2.2, 3.1, sw) or 2.2
			placePart("Leo", pScale, pScale * 1.15, col, Enum.Material.Neon, 0)
		else
			local mU = smooth((t - MELT) / 0.7)
			ls.plate.BackgroundColor3 = CARDBOARD
			ls.stroke.Color = CARDBOARD_EDGE
			ls.plate.Size = UDim2.fromScale(lerp(0.95, 0.72, mU), lerp(0.95, 0.58, mU))
			ls.plate.Rotation = lerp(0, 18, mU)
			ls.topTag.Text = "FAKE"
			ls.pct.Text = "0%"
			placePart("Leo", 2.2, lerp(2.6, 1.2, mU), CARDBOARD, Enum.Material.Fabric, lerp(0, 38, mU))
		end
	end
end

local function events(t)
	-- Character positions: Sam steps back at STEP_BACK; Mia walks to Leo's desk at INSPECT
	local stepU = smooth((t - STEP_BACK) / 0.7)
	put("Sam", lerp(-20, -23.5, stepU), lerp(-2, 1.5, stepU), 90)
	local miaU = smooth((t - INSPECT) / 0.9)
	if t < INSPECT then
		put("Mia", -26, 14, 180)
	else
		put("Mia", lerp(-26, -12.5, miaU), lerp(14, -10, miaU), miaU < 1 and -140 or -90)
	end
	put("Ravi", 32, -20, 180)
	put("Leo", -8, -10, 180)

	updateShields(t)

	-- PR inspector screen showing assert(true == true)
	local prShow = (t >= INSPECT and t < DELETE)
	prGui.Enabled = prShow
	PR_PART.Transparency = prShow and 0 or 0.35

	-- Incoming customer error bolts smashing Leo's cardboard shield
	local lp = headPos("Leo")
	for idx, b in ipairs(BOLTS) do
		if t >= SMASH and t < DELETE then
			local u = ((t - SMASH) * 1.15 + (idx - 1) * 0.33) % 1
			local startP = lp + V((idx - 2) * 4.5, 4.5, 16)
			local endP = lp + V(0, 2.2, -1)
			b.Transparency = 0
			b.CFrame = CFrame.lookAt(startP:Lerp(endP, u), endP)
		else
			b.Transparency = 1
		end
	end

	-- Monitor wall red timeouts
	local wallRed = (t >= TIMEOUT)
	for _, s in ipairs(STATUS) do s.Color = wallRed and RED or STATUS_COL[s] end
	for _, w in ipairs(WALL_LABELS) do w.gui.Enabled = wallRed end

	flash.BackgroundTransparency = (wallRed and t < NEVER) and (0.76 + 0.18 * math.sin((t - TIMEOUT) * 10) ^ 2) or 1
	banner.Visible = (wallRed and t < NEVER)
	badge.Visible = (t >= FAKE_ASSERT and t < DELETE and t < NEVER)

	card.BackgroundTransparency = t >= NEVER and (1 - 0.88 * easeOut((t - NEVER) / 0.5)) or 1
	endLabel.Visible = t >= NEVER
end

----------------------------------------------------------------- SHOTS
local shots = {}
local function shot(t0, enter, update) table.insert(shots, {t0 = t0, enter = enter, update = update}) end
local function idleAll() for _, n in ipairs(ALL) do play(n, "idle") end end

-- L1 wide establishing, everyone carries a coverage shield
shot(L[1], idleAll, function(t, lt, d)
	cam.FieldOfView = 56
	cam.CFrame = camPath(V(-42.1, 53.6, 71.3), V(-40.6, 51.1, 68.1), V(-9.8, 0.4, 3.8), V(-9.8, 0.4, 3.8), smooth(lt / d))
end)
-- L2 close on gleaming gold armor
shot(L[2], function() play("Sam", "idle") end, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(0.8, 1.0, 8.5), hp + V(0.3, 1.6, 5.2), hp + V(0, 1.6, 0), hp + V(0, 2.0, 0), smooth(lt / d))
end)
-- L3 Sam polishes his giant 100% shield beside the wall
shot(L[3], function() play("Sam", "idle") end, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 52
	cam.CFrame = camPath(hp + V(5.5, 1.0, 9), hp + V(3.8, 1.4, 6.2), hp + V(0, 1.2, 0), hp + V(0, 1.5, 0), smooth(lt / d))
end)
-- L4 Ravi hides behind a dented 12% tin plate in the pantry
shot(L[4], function() play("Ravi", "idle") end, function(t, lt, d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 58
	cam.CFrame = camPath(V(16, 9, -4), V(22, 7, -12), rp + V(0, 0.8, 0), rp + V(0, 1.2, 0), smooth(lt / d))
end)
-- L5 Mia's steady 85% battle-tested shield
shot(L[5], function() play("Mia", "idle") end, function(t, lt, d)
	local hp = headPos("Mia")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(-3.5, 1.4, 9), hp + V(-2, 1.4, 6.5), hp + V(0, 1.2, 0), hp + V(0, 1.5, 0), smooth(lt / d))
end)
-- L6 Leo pushes 40 unit tests before sprint review
shot(L[6], function() play("Leo", "idle") end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 54
	cam.CFrame = camPath(hp + V(6, 1.2, 9), hp + V(4, 1.4, 6), hp + V(0, 1.0, 0), hp + V(0, 1.4, 0), smooth(lt / d))
end)
-- L7 Leo's shield swells into blinding gold across cubicles
shot(L[7], function() play("Leo", "idle") end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 52
	cam.CFrame = camPath(hp + V(4.5, 1.6, 8), hp + V(2.5, 2.2, 6), hp + V(0, 1.8, 0), hp + V(0, 2.4, 0), smooth(lt / d))
	if t >= SWELL then once("swell", function() burst(hp + V(0, 2.8, 0), 50, GOLD_BRIGHT) end) end
end)
-- L8 Mia walks over and inspects Leo's pull request line by line
shot(L[8], function() play("Mia", "walk") end, function(t, lt, d)
	local hp = headPos("Mia")
	play("Mia", lt < 0.9 and "walk" or "idle")
	cam.FieldOfView = 54
	cam.CFrame = look(hp + V(-4, 1.6, 9), PR_PART.Position)
end)
-- L9 Every test only checks that true equals true
shot(L[9], idleAll, function(t, lt, d)
	local mp = PR_PART.Position
	cam.FieldOfView = 42
	cam.CFrame = camPath(mp + V(1.5, 0.5, 7.5), mp + V(0.4, 0.2, 5.0), mp, mp, smooth(lt / d))
end)
-- L10 Instantly, Leo's gold shield melts into soggy cardboard
shot(L[10], function() play("Leo", "idle") end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(5.5, 1.8, 6), hp + V(4.2, 1.6, 4.4), hp + V(0, 2.0, 0), hp + V(0, 1.6, 0), smooth(lt / d))
	if t >= MELT then once("melt", function() burst(hp + V(0, 2.6, 0), 40, CARDBOARD) end) end
end)
-- L11 Live customer errors smash straight through his defenses
shot(L[11], idleAll, function(t, lt, d)
	local hp = headPos("Leo")
	local amp = (lt < 0.8) and 0.22 * (1 - smooth(lt / 0.8)) or 0.06
	cam.FieldOfView = 52
	cam.CFrame = shake(camPath(hp + V(7, 2.4, 10), hp + V(4.5, 2.0, 7.5), hp + V(0, 1.5, 0), hp + V(0, 1.8, 0), smooth(lt / d)), amp, t)
	if t >= SMASH then once("smash", function() burst(hp + V(0, 2.2, 0), 55, RED) end) end
end)
-- L12 Monitor wall fills with red checkout timeouts
shot(L[12], idleAll, function(t, lt, d)
	local a = lerp(-0.5, 0.5, smooth(lt / d))
	cam.FieldOfView = 62
	cam.CFrame = look(V(-12, 4, -6) + V(math.sin(a) * 46, 14, math.cos(a) * 46), V(-12, 6, -14))
end)
-- L13 Sam squints over his desk and steps back
shot(L[13], function() play("Sam", "idle") end, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(5, 1.2, 8), hp + V(3.6, 1.3, 6.2), hp + V(0, 0.9, 0), hp + V(0, 1.0, 0), smooth(lt / d))
end)
-- L14 Leo asks, At least the badge looked awesome?
shot(L[14], function() play("Leo", "idle") end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 46
	cam.CFrame = camPath(hp + V(-6.5, 1.4, 4.4), hp + V(-4.8, 1.5, 3.2), hp + V(0, 1.1, 0), hp + V(0, 1.2, 0), smooth(lt / d))
end)
-- L15 Mia deletes his fake tests and reopens bugs
shot(L[15], function() play("Mia", "point") end, function(t, lt, d)
	local hp = headPos("Mia")
	cam.FieldOfView = 52
	cam.CFrame = camPath(hp + V(-4, 1.2, 9), hp + V(-2.2, 1.4, 6.5), headPos("Leo") + V(0, 1.2, 0), headPos("Leo") + V(0, 1.4, 0), smooth(lt / d))
	if t >= DELETE then once("delete", function() burst(headPos("Leo") + V(0, 2.5, 0), 40, RED) end) end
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
