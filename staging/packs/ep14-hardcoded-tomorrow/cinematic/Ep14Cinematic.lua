-- Ep14 "Hardcoded Tomorrow" cinematic (LocalScript in StarterPlayer.StarterPlayerScripts)
-- Overhead device: floating digital date tile above the head. Crisp cyan when dynamic/frozen safely;
-- bright green while valid, then flashes burning siren-red when midnight strikes Jan 1st.
-- Pure function of t = voiceover seconds. Workspace attributes: CineStartAt, Countdown, CineSpeed.
-- Timings: line starts from staging-packs/ep14-hardcoded-tomorrow/preview/vo_timing.json (word starts).

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer
local cam = workspace.CurrentCamera
local SPEED = workspace:GetAttribute("CineSpeed") or 1
local START_AT = workspace:GetAttribute("CineStartAt") or 0
local COUNTDOWN = workspace:GetAttribute("Countdown") or 3
local END_T = 51.898

-- Line starts (VO seconds)
local L = {0.00, 3.48, 6.90, 10.10, 12.90, 16.42, 20.36, 23.98, 26.32, 30.12, 34.10, 37.14, 41.02, 43.68, 46.86, 49.96}
local DEC_30 = L[5]       -- Ravi builds holiday promo tests on December 30th
local HARDCODE = L[6]     -- He hardcodes tomorrow's date inside 12 coupon checks
local ALL_GREEN = L[7]    -- All week, his suite stays gleaming bright green
local MIDNIGHT = L[9]     -- Midnight strikes on January 1st at 12
local SIREN_RED = L[10]   -- Instantly, Ravi's date tile turns burning siren red
local COUPON_FAIL = L[11] -- Every coupon test fails across the monitor wall
local BUILDS_LOCK = L[12] -- Automated builds lock across all four cubicle rows
local FIX_REL = L[15]     -- Mia replaces fixed string with relative dates
local ENDCARD = L[16]     -- "Never hardcode today in tests."

local CYAN = Color3.fromRGB(48, 235, 255)
local GREEN = Color3.fromRGB(70, 245, 130)
local SIREN = Color3.fromRGB(255, 32, 42)
local DARK_BG = Color3.fromRGB(14, 22, 32)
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

-- Safely strip any existing BugCounter GUIs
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
	local e = Instance.new("ParticleEmitter"); e.Rate = 0; e.TimeScale = SPEED; e.LightEmission = 0.7
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(color or SIREN)
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0)})
	e.Speed = NumberRange.new(5, 11); e.SpreadAngle = Vector2.new(180, 180); e.Lifetime = NumberRange.new(0.4, 0.9); e.Drag = 4
	e.Parent = p; e:Emit(n or 45); Debris:AddItem(p, 4 / SPEED)
end
local fired = {}
local function once(key, fn) if not fired[key] then fired[key] = true; fn() end end

-- Runtime Oat Milk carton prop in pantry for Ravi (L8) & Midnight Clock wall display (L9)
local OAT_CARTON = part("PantryOatMilkCarton", V(0.7, 1.3, 0.7), Color3.fromRGB(242, 236, 220), Enum.Material.SmoothPlastic)
OAT_CARTON.Position = V(33.2, groundAt(33.2, -20) + 3.2, -20.5)

local CLOCK_PANEL = part("MidnightClockPanel", V(5.5, 2.2, 0.3), DARK_BG, Enum.Material.SmoothPlastic)
CLOCK_PANEL.Position = V(-12, 11.5, -14.5)
local clockSg = Instance.new("SurfaceGui"); clockSg.Face = Enum.NormalId.Front; clockSg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; clockSg.PixelsPerStud = 60; clockSg.Parent = CLOCK_PANEL
local clockLbl = Instance.new("TextLabel"); clockLbl.Size = UDim2.fromScale(1, 1); clockLbl.BackgroundTransparency = 1; clockLbl.Font = Enum.Font.GothamBlack
clockLbl.TextScaled = true; clockLbl.TextColor3 = CYAN; clockLbl.Text = "DEC 30  14:20"; clockLbl.Parent = clockSg

----------------------------------------------------------------- overhead glowing date tiles
local TILES = {}
local function makeTile(n)
	local head = C[n]:WaitForChild("Head")
	local tile3d = part("DateTile_" .. n, V(2.4, 0.95, 0.25), CYAN, Enum.Material.Neon)

	local bb = Instance.new("BillboardGui"); bb.Name = "DateTile"; bb.Adornee = head; bb.Size = UDim2.fromOffset(170, 62)
	bb.StudsOffset = V(0, 3.0, 0); bb.AlwaysOnTop = true; bb.Parent = head

	local frame = Instance.new("Frame"); frame.Size = UDim2.fromScale(1, 1); frame.BackgroundColor3 = DARK_BG; frame.BackgroundTransparency = 0.08; frame.Parent = bb
	Instance.new("UICorner", frame).CornerRadius = UDim.new(0.22, 0)
	local st = Instance.new("UIStroke"); st.Thickness = 4; st.Color = CYAN; st.Parent = frame

	local txt = Instance.new("TextLabel"); txt.Size = UDim2.fromScale(0.9, 0.8); txt.Position = UDim2.fromScale(0.05, 0.1)
	txt.BackgroundTransparency = 1; txt.Font = Enum.Font.GothamBlack; txt.TextScaled = true; txt.TextColor3 = CYAN
	txt.Text = "DYNAMIC"; txt.Parent = frame

	TILES[n] = {tile3d = tile3d, bb = bb, frame = frame, stroke = st, text = txt}
end
for _, n in ipairs(ALL) do makeTile(n) end

----------------------------------------------------------------- office props
local LEO_CUBE = workspace:FindFirstChild("Cubicle_Leo", true)
local SCREEN = LEO_CUBE and LEO_CUBE:FindFirstChild("MonScreen", true)
local SCREEN_GUIS = {}
if SCREEN then
	for _, face in ipairs({Enum.NormalId.Front, Enum.NormalId.Back}) do
		local sg = Instance.new("SurfaceGui"); sg.Face = face; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 60; sg.Enabled = false; sg.Parent = SCREEN
		local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundColor3 = DARK_BG; t.Font = Enum.Font.GothamBlack
		t.TextScaled = true; t.TextColor3 = GREEN; t.Text = "COUPONS: 12/12 PASS"; t.Parent = sg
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

local flash = Instance.new("Frame"); flash.Size = UDim2.fromScale(1, 1); flash.BackgroundColor3 = SIREN; flash.BackgroundTransparency = 1
flash.BorderSizePixel = 0; flash.ZIndex = 2; flash.Parent = gui

local card = Instance.new("Frame"); card.Size = UDim2.fromScale(1, 1); card.BackgroundColor3 = Color3.new(0, 0, 0); card.BackgroundTransparency = 1
card.BorderSizePixel = 0; card.ZIndex = 3; card.Parent = gui

local stage = Instance.new("Frame"); stage.AnchorPoint = Vector2.new(0.5, 0.5); stage.Position = UDim2.fromScale(0.5, 0.5)
stage.Size = UDim2.fromScale(1, 1); stage.BackgroundTransparency = 1; stage.ZIndex = 5; stage.Parent = gui
local ar = Instance.new("UIAspectRatioConstraint"); ar.AspectRatio = 9 / 16; ar.Parent = stage

local clockHud = Instance.new("TextLabel"); clockHud.AnchorPoint = Vector2.new(0.5, 0); clockHud.Position = UDim2.fromScale(0.5, 0.08); clockHud.Size = UDim2.fromScale(0.76, 0.075)
clockHud.BackgroundColor3 = DARK_BG; clockHud.Font = Enum.Font.GothamBlack; clockHud.TextScaled = true; clockHud.TextColor3 = CYAN
clockHud.Text = "JAN 01  00:00:00"; clockHud.Visible = false; clockHud.Parent = stage
Instance.new("UICorner", clockHud).CornerRadius = UDim.new(0.16, 0)
local hudSt = Instance.new("UIStroke"); hudSt.Thickness = 3; hudSt.Color = CYAN; hudSt.Parent = clockHud

local lockBanner = Instance.new("TextLabel"); lockBanner.AnchorPoint = Vector2.new(0.5, 0.5); lockBanner.Position = UDim2.fromScale(0.5, 0.21); lockBanner.Size = UDim2.fromScale(0.8, 0.075)
lockBanner.BackgroundColor3 = SIREN; lockBanner.Font = Enum.Font.GothamBlack; lockBanner.TextScaled = true; lockBanner.TextColor3 = Color3.new(1, 1, 1)
lockBanner.Text = "CI BUILDS LOCKED"; lockBanner.Visible = false; lockBanner.Parent = stage
Instance.new("UICorner", lockBanner).CornerRadius = UDim.new(0.18, 0)

local endLabel = Instance.new("TextLabel"); endLabel.Size = UDim2.fromScale(0.9, 0.2); endLabel.Position = UDim2.fromScale(0.05, 0.2); endLabel.BackgroundTransparency = 1
endLabel.Font = Enum.Font.GothamBlack; endLabel.TextScaled = true; endLabel.TextWrapped = true; endLabel.TextColor3 = Color3.new(1, 1, 1)
endLabel.Text = "NEVER HARDCODE TODAY IN TESTS."; endLabel.Visible = false; endLabel.Parent = stage

local black = Instance.new("Frame"); black.Size = UDim2.fromScale(1, 1); black.BackgroundColor3 = Color3.new(0, 0, 0); black.BorderSizePixel = 0
black.Visible = false; black.ZIndex = 10; black.Parent = gui
local cd = Instance.new("TextLabel"); cd.Size = UDim2.fromScale(1, 0.25); cd.Position = UDim2.fromScale(0, 0.375); cd.BackgroundTransparency = 1; cd.Font = Enum.Font.GothamBlack
cd.TextScaled = true; cd.TextColor3 = Color3.new(1, 1, 1); cd.Text = ""; cd.Parent = black

----------------------------------------------------------------- state (pure functions of t)
local function tileState(t)
	local expired = t >= SIREN_RED and t < FIX_REL
	local sirenPulse = (math.sin(t * 14) > 0)
	for _, n in ipairs(ALL) do
		local tl = TILES[n]
		local hp = headPos(n)
		tl.tile3d.Position = hp + V(0, 3.0, 0)
		local col = CYAN
		local txt = "DYNAMIC"
		if n == "Mia" then
			txt = t >= L[3] and "CLOCK FROZEN" or "DYNAMIC"
		elseif n == "Sam" then
			txt = expired and "BUILD LOCK" or "DYNAMIC"
			col = expired and SIREN or CYAN
		elseif n == "Leo" then
			txt = expired and "LINE 9 BUG" or "DYNAMIC"
			col = expired and SIREN or CYAN
		elseif n == "Ravi" then
			if t >= FIX_REL then
				col = CYAN; txt = "TODAY + 1D"
			elseif expired then
				col = sirenPulse and SIREN or Color3.fromRGB(160, 15, 25)
				txt = "EXPIRED 12/31"
			elseif t >= ALL_GREEN then
				col = GREEN; txt = "12/12 GREEN"
			elseif t >= HARDCODE then
				col = GREEN; txt = "FIXED: 12-31"
			elseif t >= DEC_30 then
				col = CYAN; txt = "DEC 30"
			end
		end
		tl.tile3d.Color = col
		tl.stroke.Color = col
		tl.text.TextColor3 = col
		tl.text.Text = txt
	end
end

local function events(t)
	local sam_u = smooth((t - L[3]) / (L[4] - L[3]))
	put("Sam", lerp(-26, -14, sam_u), -2, sam_u < 1 and 90 or 180)
	put("Mia", -26, 14, 180)
	put("Leo", -8, -10, 180)
	local ravi_u = t >= L[8] and smooth((t - L[8]) / 1.5) or 0
	put("Ravi", lerp(10, 32, ravi_u), lerp(-10, -20, ravi_u), 180)

	tileState(t)

	-- Clock panel & HUD
	local postMidnight = t >= SIREN_RED
	if t >= FIX_REL then
		clockLbl.Text = "JAN 01  RELATIVE OK"; clockLbl.TextColor3 = CYAN
		clockHud.Text = "JAN 01  RELATIVE OK"; clockHud.TextColor3 = CYAN; hudSt.Color = CYAN
	elseif postMidnight then
		clockLbl.Text = "JAN 01  00:00:00"; clockLbl.TextColor3 = SIREN
		clockHud.Text = "JAN 01  00:00:00"; clockHud.TextColor3 = SIREN; hudSt.Color = SIREN
	elseif t >= MIDNIGHT then
		clockLbl.Text = "DEC 31  23:59:59"; clockLbl.TextColor3 = Color3.fromRGB(255, 220, 80)
		clockHud.Text = "DEC 31  23:59:59"; clockHud.TextColor3 = Color3.fromRGB(255, 220, 80); hudSt.Color = Color3.fromRGB(255, 220, 80)
	else
		clockLbl.Text = "DEC 30  14:20:00"; clockLbl.TextColor3 = CYAN
	end

	-- Monitors
	for _, item in ipairs(SCREEN_GUIS) do
		item.sg.Enabled = t >= HARDCODE and t < ENDCARD
		if t >= FIX_REL then
			item.lbl.Text = "RELATIVE DATE PASS"; item.lbl.TextColor3 = CYAN
		elseif t >= L[13] then
			item.lbl.Text = "LINE 9: '12-31' FAIL"; item.lbl.TextColor3 = SIREN
		elseif t >= COUPON_FAIL then
			item.lbl.Text = "0/12 COUPONS FAIL"; item.lbl.TextColor3 = SIREN
		else
			item.lbl.Text = "COUPONS: 12/12 PASS"; item.lbl.TextColor3 = GREEN
		end
	end

	local alarmOn = t >= SIREN_RED and t < FIX_REL
	for _, s in ipairs(STATUS) do
		s.Color = alarmOn and SIREN or (t >= FIX_REL and CYAN or STATUS_COL[s])
	end
	flash.BackgroundTransparency = (alarmOn and t < ENDCARD) and (0.68 + 0.22 * math.sin((t - SIREN_RED) * 12) ^ 2) or 1

	clockHud.Visible = t >= MIDNIGHT and t < ENDCARD
	lockBanner.Visible = t >= BUILDS_LOCK and t < FIX_REL and t < ENDCARD

	card.BackgroundTransparency = t >= ENDCARD and (1 - 0.88 * easeOut((t - ENDCARD) / 0.5)) or 1
	endLabel.Visible = t >= ENDCARD
end

----------------------------------------------------------------- SHOTS
local shots = {}
local function shot(t0, enter, update) table.insert(shots, {t0 = t0, enter = enter, update = update}) end
local function idleAll() for _, n in ipairs(ALL) do play(n, "idle") end end

-- L1 wide aerial, all four glowing date tiles visible
shot(L[1], idleAll, function(t, lt, d)
	cam.FieldOfView = 56
	cam.CFrame = camPath(V(-42.1, 53.6, 71.3), V(-40.6, 51.1, 68.1), V(-9.8, 0.4, 3.8), V(-9.8, 0.4, 3.8), smooth(lt / d))
end)
-- L2 Dynamic clocks keep numbers crisp bright cyan
shot(L[2], idleAll, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(1.2, 1.5, 8.5), hp + V(0.4, 1.8, 5.5), hp + V(0, 1.8, 0), hp + V(0, 2.0, 0), smooth(lt / d))
end)
-- L3 Mia freezes test clocks safely in setup
shot(L[3], function() play("Mia", "idle"); play("Sam", "walk") end, function(t, lt, d)
	local hp = headPos("Mia")
	play("Sam", t < L[4] and "walk" or "idle")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(-3.5, 1.5, 8.8), hp + V(-2, 1.7, 6.2), hp + V(0, 1.5, 0), hp + V(0, 1.8, 0), smooth(lt / d))
end)
-- L4 Sam checks his date tile before approving billing
shot(L[4], function() play("Sam", "point", 0.7) end, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(3.5, 1.4, 8), hp + V(2, 1.6, 5.5), hp + V(0, 1.5, 0), hp + V(0, 1.7, 0), smooth(lt / d))
end)
-- L5 Ravi builds holiday promo tests on December 30th
shot(L[5], function() play("Ravi", "idle") end, function(t, lt, d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 52
	cam.CFrame = camPath(rp + V(6, 1.6, 9), rp + V(4, 1.6, 6.5), rp + V(0, 1.2, 0), rp + V(0, 1.5, 0), smooth(lt / d))
end)
-- L6 He hardcodes tomorrow's date inside 12 coupon checks
shot(L[6], function() play("Ravi", "idle") end, function(t, lt, d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 48
	cam.CFrame = camPath(rp + V(-4.5, 1.6, 7), rp + V(-3, 1.8, 5.2), rp + V(0, 1.8, 0), rp + V(0, 2.0, 0), smooth(lt / d))
end)
-- L7 All week, his suite stays gleaming bright green
shot(L[7], function() play("Ravi", "idle") end, function(t, lt, d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 48
	cam.CFrame = camPath(rp + V(3.8, 2.0, 6.0), rp + V(2.5, 2.2, 4.6), rp + V(0, 2.0, 0), rp + V(0, 2.2, 0), smooth(lt / d))
end)
-- L8 Ravi brags in the pantry pouring oat milk
shot(L[8], function() play("Ravi", "walk") end, function(t, lt, d)
	local rp = headPos("Ravi")
	play("Ravi", lt < 1.5 and "walk" or "point", 0.9)
	cam.FieldOfView = 54
	cam.CFrame = camPath(V(18, 8, -4), V(24, 6.5, -12), rp + V(0, 0.8, 0), rp + V(0, 1.0, 0), smooth(lt / d))
end)
-- L9 Midnight strikes on January 1st at 12
shot(L[9], idleAll, function(t, lt, d)
	local cp = CLOCK_PANEL.Position
	cam.FieldOfView = 48
	cam.CFrame = camPath(cp + V(0, -1, 14), cp + V(0, 0, 9.5), cp, cp, smooth(lt / d))
end)
-- L10 Instantly, Ravi's date tile turns burning siren red
shot(L[10], function() play("Ravi", "idle") end, function(t, lt, d)
	local rp = headPos("Ravi")
	local amp = 0.2 * (1 - smooth(lt / 0.6))
	cam.FieldOfView = 48
	cam.CFrame = shake(camPath(rp + V(4.2, 2.2, 5.5), rp + V(2.8, 2.4, 4.5), rp + V(0, 2.2, 0), rp + V(0, 2.3, 0), smooth(lt / d)), amp, t)
	once("siren_burst", function() burst(rp + V(0, 3.0, 0), 50, SIREN) end)
end)
-- L11 Every coupon test fails across the monitor wall
shot(L[11], idleAll, function(t, lt, d)
	local a = lerp(-0.45, 0.45, smooth(lt / d))
	cam.FieldOfView = 62
	cam.CFrame = look(V(-12, 4, -6) + V(math.sin(a) * 44, 14, math.cos(a) * 44), V(-12, 6, -14))
end)
-- L12 Automated builds lock across all four cubicle rows
shot(L[12], idleAll, function(t, lt, d)
	cam.FieldOfView = 58
	cam.CFrame = camPath(V(-34, 16, 18), V(-18, 13, 10), V(-12, 2, -6), V(-10, 2, -8), smooth(lt / d))
end)
-- L13 Leo squints hard and points at line nine
shot(L[13], function() play("Leo", "point", 0.8) end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 46
	cam.CFrame = camPath(hp + V(6, 1.4, 5.5), hp + V(4.2, 1.5, 4.0), hp + V(0, 1.0, 0), hp + V(0, 1.1, 0), smooth(lt / d))
end)
-- L14 Ravi whispers, "Who knew January comes so fast?"
shot(L[14], function() play("Ravi", "idle") end, function(t, lt, d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 46
	cam.CFrame = camPath(rp + V(-6, 1.4, 4.5), rp + V(-4.4, 1.5, 3.5), rp + V(0, 1.1, 0), rp + V(0, 1.2, 0), smooth(lt / d))
end)
-- L15 Mia replaces fixed string with relative dates
shot(L[15], function() play("Mia", "point", 0.8) end, function(t, lt, d)
	local hp = headPos("Mia")
	cam.FieldOfView = 50
	cam.CFrame = camPath(hp + V(3.5, 1.3, 9.5), hp + V(2, 1.5, 6.8), hp + V(0, 1.2, 0), hp + V(0, 1.4, 0), smooth(lt / d))
	once("relative_fix", function() burst(headPos("Ravi") + V(0, 3.0, 0), 40, CYAN) end)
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
