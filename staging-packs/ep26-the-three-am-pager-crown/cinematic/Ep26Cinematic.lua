-- Ep26 "The 3 AM Pager Crown" cinematic (LocalScript in StarterPlayer.StarterPlayerScripts)
-- Overhead device: Floating Pager Crown above each head (peaceful blue halo off-duty, screaming spinning crimson siren when paged at 3:02 AM).
-- Pure function of t = voiceover seconds. Workspace attributes: CineStartAt, Countdown, CineSpeed.
-- Timings: line starts from staging-packs/ep26-the-three-am-pager-crown/preview/vo_timing.json (word starts).

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer
local cam = workspace.CurrentCamera
local SPEED = workspace:GetAttribute("CineSpeed") or 1
local START_AT = workspace:GetAttribute("CineStartAt") or 0
local COUNTDOWN = workspace:GetAttribute("Countdown") or 3
local END_T = 49.637

-- Line starts (VO seconds, 16 locked lines)
local L = {0.00, 3.22, 6.78, 9.44, 12.10, 15.56, 18.60, 21.60, 25.14, 27.54, 31.28, 34.68, 38.16, 41.78, 45.08, 47.94}
local HANDOFF = L[5]        -- "At five PM, Leo hands his crown to Ravi."
local RAVI_HOME = L[7]      -- "Ravi smiles at his cubicle and heads home."
local RING_SNAP = L[8]      -- "At three oh-two AM, Ravi's blue ring snaps."
local SIREN_ERUPT = L[9]    -- "A giant crimson siren erupts above his head."
local WALL_BLEED = L[10]    -- "Across the dark office, the monitor wall bleeds red."
local TABLE_LOCK = L[11]    -- "One forgotten script just locked every checkout table."
local RAVI_SPRINT = L[12]   -- "Ravi sprints back in slippers, clutching cold coffee."
local LEO_TEXT = L[13]      -- "Leo texts from bed: 'Weird, never happened before.'"
local SIREN_DOUBLE = L[14]  -- "The siren doubles and shakes every cubicle wall."
local GIT_BLAME = L[15]     -- "Mia checks git blame and points at Leo."
local END_CARD = L[16]      -- "Quiet shifts never stay quiet."

local BLUE = Color3.fromRGB(72, 175, 255)
local DIM_BLUE = Color3.fromRGB(48, 96, 145)
local TEAL = Color3.fromRGB(40, 200, 200)
local GOLD = Color3.fromRGB(255, 208, 66)
local RED = Color3.fromRGB(245, 36, 56)
local CRIMSON = Color3.fromRGB(168, 16, 32)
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
local function shake(cf, amp, t, f) f = f or 26 return cf * CFrame.new(nz(t * f) * amp, nz(t * f + 40) * amp, 0) end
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
	local p = Instance.new("Part"); p.Name = name or "PagerBurst"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false
	p.Transparency = 1; p.Size = V(1, 1, 1); p.Position = pos; p.Parent = fx
	local e = Instance.new("ParticleEmitter"); e.Rate = 0; e.TimeScale = SPEED; e.LightEmission = 0.85
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(color or RED)
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0)})
	e.Speed = NumberRange.new(5, 12); e.SpreadAngle = Vector2.new(180, 180); e.Lifetime = NumberRange.new(0.45, 0.95); e.Drag = 4
	e.Parent = p; e:Emit(n or 45); Debris:AddItem(p, 4 / SPEED)
end
local fired = {}
local function once(key, fn) if not fired[key] then fired[key] = true; fn() end end

----------------------------------------------------------------- overhead Pager Crown BillboardGuis
local CROWN = {}
local function makeCrown(n, col)
	local head = C[n]:WaitForChild("Head")
	local bb = Instance.new("BillboardGui"); bb.Name = "PagerCrown"; bb.Adornee = head; bb.Size = UDim2.fromOffset(146, 60)
	bb.StudsOffset = V(0, 2.85, 0); bb.AlwaysOnTop = true; bb.Parent = head

	local ring = Instance.new("Frame"); ring.AnchorPoint = Vector2.new(0.5, 0.5); ring.Position = UDim2.fromScale(0.5, 0.55)
	ring.Size = UDim2.fromScale(0.86, 0.68); ring.BackgroundTransparency = 1; ring.Parent = bb
	Instance.new("UICorner", ring).CornerRadius = UDim.new(0.5, 0)
	local st = Instance.new("UIStroke"); st.Thickness = 7; st.Color = col; st.Parent = ring

	local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.fromScale(0.9, 0.72); lbl.Position = UDim2.fromScale(0.05, 0.14)
	lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.GothamBlack; lbl.TextScaled = true; lbl.TextColor3 = col
	lbl.Text = "OFF-DUTY"; lbl.Parent = ring

	CROWN[n] = {gui = bb, ring = ring, stroke = st, lbl = lbl, col = col}
end
makeCrown("Sam", DIM_BLUE)
makeCrown("Leo", GOLD)
makeCrown("Mia", BLUE)
makeCrown("Ravi", BLUE)

----------------------------------------------------------------- 3D Crimson Siren Beacon + Cold Coffee + Bag in CineFX
local sirenBeacon = Instance.new("Part"); sirenBeacon.Name = "PagerSirenBeacon"; sirenBeacon.Shape = Enum.PartType.Cylinder
sirenBeacon.Anchored = true; sirenBeacon.CanCollide = false; sirenBeacon.CanQuery = false
sirenBeacon.Size = V(1.6, 2.2, 2.2); sirenBeacon.Material = Enum.Material.Neon; sirenBeacon.Color = RED
sirenBeacon.Transparency = 1; sirenBeacon.Parent = fx

local sirenBar = Instance.new("Part"); sirenBar.Name = "PagerSirenBeam"; sirenBar.Anchored = true; sirenBar.CanCollide = false; sirenBar.CanQuery = false
sirenBar.Size = V(9.5, 0.7, 0.7); sirenBar.Material = Enum.Material.Neon; sirenBar.Color = RED
sirenBar.Transparency = 1; sirenBar.Parent = fx

local coffeeCup = Instance.new("Part"); coffeeCup.Name = "ColdCoffeeCup"; coffeeCup.Shape = Enum.PartType.Cylinder
coffeeCup.Anchored = true; coffeeCup.CanCollide = false; coffeeCup.CanQuery = false
coffeeCup.Size = V(0.9, 0.65, 0.65); coffeeCup.Material = Enum.Material.SmoothPlastic; coffeeCup.Color = Color3.fromRGB(230, 235, 240)
coffeeCup.Transparency = 1; coffeeCup.Parent = fx

----------------------------------------------------------------- office props & monitor wall
local RAVI_CUBE = workspace:FindFirstChild("Cubicle_Ravi", true) or workspace:FindFirstChild("Cubicle_Leo", true)
local SCREEN = RAVI_CUBE and RAVI_CUBE:FindFirstChild("MonScreen", true)
local RAVI_GUIS = {}
if SCREEN then
	for _, face in ipairs({Enum.NormalId.Front, Enum.NormalId.Back}) do
		local sg = Instance.new("SurfaceGui"); sg.Face = face; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 60; sg.Enabled = false; sg.Parent = SCREEN
		local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundColor3 = Color3.fromRGB(16, 20, 30); t.Font = Enum.Font.GothamBlack
		t.TextScaled = true; t.TextColor3 = RED; t.Text = "03:02 AM\nCHECKOUT LOCKED"; t.Parent = sg
		table.insert(RAVI_GUIS, {sg = sg, lbl = t})
	end
end

local STATUS, STATUS_COL, WALL_GUIS = {}, {}, {}
for i = 1, 4 do
	local s = workspace:FindFirstChild("StatusScreen" .. i, true)
	if s and s:IsA("BasePart") then
		table.insert(STATUS, s); STATUS_COL[s] = s.Color
		local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Front; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 48; sg.Enabled = false; sg.Parent = s
		local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundColor3 = Color3.fromRGB(40, 6, 12); t.Font = Enum.Font.GothamBlack
		t.TextScaled = true; t.TextColor3 = Color3.fromRGB(255, 95, 110); t.Text = "03:02 AM ALERT\nCHECKOUT LOCKED"; t.Parent = sg
		table.insert(WALL_GUIS, sg)
	end
end

local pagerWall = Instance.new("Part"); pagerWall.Name = "PagerWallBleedProp"; pagerWall.Anchored = true; pagerWall.CanCollide = false; pagerWall.CanQuery = false
pagerWall.Size = V(11, 5.5, 0.4); pagerWall.Position = V(-12, 8.5, -16); pagerWall.Color = CRIMSON; pagerWall.Material = Enum.Material.Neon
pagerWall.Transparency = 1; pagerWall.Parent = fx
local wallSG = Instance.new("SurfaceGui"); wallSG.Face = Enum.NormalId.Front; wallSG.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; wallSG.PixelsPerStud = 45; wallSG.Enabled = false; wallSG.Parent = pagerWall
local wallLbl = Instance.new("TextLabel"); wallLbl.Size = UDim2.fromScale(1, 1); wallLbl.BackgroundColor3 = Color3.fromRGB(40, 6, 12); wallLbl.Font = Enum.Font.GothamBlack
wallLbl.TextScaled = true; wallLbl.TextColor3 = Color3.fromRGB(255, 100, 115); wallLbl.Text = "03:02 AM PAGER STORM\nCHECKOUT TABLES LOCKED"; wallLbl.Parent = wallSG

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
endLabel.Text = "QUIET SHIFTS NEVER STAY QUIET."; endLabel.Visible = false; endLabel.Parent = stage

local banner = Instance.new("TextLabel"); banner.AnchorPoint = Vector2.new(0.5, 0); banner.Position = UDim2.fromScale(0.5, 0.08); banner.Size = UDim2.fromScale(0.84, 0.07)
banner.BackgroundColor3 = RED; banner.Font = Enum.Font.GothamBlack; banner.TextScaled = true; banner.TextColor3 = Color3.new(1, 1, 1)
banner.Text = "03:02 AM — CHECKOUT TABLE LOCKED"; banner.Visible = false; banner.Parent = stage
Instance.new("UICorner", banner).CornerRadius = UDim.new(0.2, 0)

local badge = Instance.new("TextLabel"); badge.AnchorPoint = Vector2.new(0.5, 0.5); badge.Position = UDim2.fromScale(0.5, 0.22); badge.Size = UDim2.fromScale(0.76, 0.075)
badge.BackgroundColor3 = Color3.fromRGB(24, 34, 48); badge.Font = Enum.Font.GothamBlack; badge.TextScaled = true; badge.TextColor3 = GOLD
badge.Text = "GIT BLAME -> LEO"; badge.Visible = false; badge.Parent = stage
Instance.new("UICorner", badge).CornerRadius = UDim.new(0.2, 0)

local black = Instance.new("Frame"); black.Size = UDim2.fromScale(1, 1); black.BackgroundColor3 = Color3.new(0, 0, 0); black.BorderSizePixel = 0; black.ZIndex = 10; black.Visible = false; black.Parent = gui
local cd = Instance.new("TextLabel"); cd.Size = UDim2.fromScale(1, 0.25); cd.Position = UDim2.fromScale(0, 0.375); cd.BackgroundTransparency = 1; cd.Font = Enum.Font.GothamBlack
cd.TextScaled = true; cd.TextColor3 = Color3.new(1, 1, 1); cd.Text = ""; cd.Parent = black

----------------------------------------------------------------- state (pure functions of t)
local function crownState(t)
	local handed = t >= HANDOFF
	local snapped = t >= RING_SNAP
	local sirenOn = t >= SIREN_ERUPT
	local doubled = t >= SIREN_DOUBLE

	-- Sam dim blue; Mia calm blue; Leo hands off gold crown at 5 PM
	CROWN.Sam.stroke.Color = DIM_BLUE
	CROWN.Sam.lbl.TextColor3 = DIM_BLUE
	CROWN.Sam.lbl.Text = "DIM"

	CROWN.Mia.stroke.Color = TEAL
	CROWN.Mia.lbl.TextColor3 = TEAL
	CROWN.Mia.lbl.Text = "TEA"

	CROWN.Leo.stroke.Color = handed and BLUE or GOLD
	CROWN.Leo.lbl.TextColor3 = handed and BLUE or GOLD
	CROWN.Leo.lbl.Text = handed and "OFF-DUTY" or "ON-CALL"

	-- Ravi gets crown at handoff, ring snaps at 3:02 AM, crimson siren erupts & doubles
	local r = CROWN.Ravi
	if sirenOn then
		local sz = doubled and UDim2.fromOffset(220, 88) or UDim2.fromOffset(172, 72)
		r.gui.Size = sz
		r.stroke.Color = RED
		r.stroke.Thickness = doubled and 10 or 8
		r.lbl.TextColor3 = RED
		r.lbl.Text = doubled and "3:02 AM !!" or "SIREN!"
		r.gui.StudsOffset = V(math.sin(t * 18) * (doubled and 0.35 or 0.16), 3.1, 0)
	elseif snapped then
		r.stroke.Color = RED
		r.stroke.Transparency = 0.55
		r.lbl.TextColor3 = RED
		r.lbl.Text = "SNAP!"
	elseif handed then
		r.stroke.Color = GOLD
		r.stroke.Transparency = 0
		r.lbl.TextColor3 = GOLD
		r.lbl.Text = "ON-CALL"
	else
		r.stroke.Color = BLUE
		r.stroke.Transparency = 0
		r.lbl.TextColor3 = BLUE
		r.lbl.Text = "OFF-DUTY"
	end

	-- 3D spinning siren beacon above Ravi
	local rp = headPos("Ravi")
	local showSiren = sirenOn and t < END_CARD
	local scale = doubled and 1.65 or 1.0
	sirenBeacon.Size = V(1.6, 2.2, 2.2) * scale
	sirenBeacon.CFrame = CFrame.new(rp + V(0, 4.2, 0)) * CFrame.Angles(0, t * (doubled and 12 or 7), math.rad(90))
	sirenBeacon.Transparency = showSiren and 0.15 or 1

	sirenBar.Size = V(9.5 * scale, 0.7 * scale, 0.7 * scale)
	sirenBar.CFrame = CFrame.new(rp + V(0, 4.2, 0)) * CFrame.Angles(0, t * (doubled and 12 or 7), 0)
	sirenBar.Transparency = showSiren and 0.25 or 1
end

local function events(t)
	-- Positions: Leo walks off after handoff; Ravi heads out then sprints back at 3:02 AM
	local leoLeave = smooth((t - HANDOFF) / 2.0)
	local raviOut = (t >= RAVI_HOME and t < RAVI_SPRINT) and smooth((t - RAVI_HOME) / 1.8) or 0
	local raviBack = (t >= RAVI_SPRINT) and smooth((t - RAVI_SPRINT) / 1.6) or 0
	local raviX = t < RAVI_SPRINT and lerp(6, 24, raviOut) or lerp(24, 6, raviBack)
	local raviZ = t < RAVI_SPRINT and lerp(-12, 8, raviOut) or lerp(8, -12, raviBack)

	put("Sam", -24, -10, 180)
	put("Mia", 32, -20, 180)
	put("Leo", lerp(-8, -28, leoLeave), lerp(-10, 12, leoLeave), leoLeave > 0.1 and 220 or 180)
	put("Ravi", raviX, raviZ, (t >= RAVI_SPRINT and raviBack < 1) and 180 or 180)

	coffeeCup.CFrame = CFrame.new(C.Ravi.HumanoidRootPart.Position + V(1.1, 0.4, -0.8)) * CFrame.Angles(0, 0, math.rad(90))
	coffeeCup.Transparency = (t >= RAVI_SPRINT and t < END_CARD) and 0 or 1

	crownState(t)

	for _, item in ipairs(RAVI_GUIS) do
		item.sg.Enabled = t >= SIREN_ERUPT and t < END_CARD
		if t >= GIT_BLAME then
			item.lbl.Text = "git blame\n-> LEO"
			item.lbl.TextColor3 = GOLD
		elseif t >= LEO_TEXT then
			item.lbl.Text = "LEO TEXT:\n'Weird, never\nhappened before'"
			item.lbl.TextColor3 = Color3.fromRGB(255, 200, 110)
		elseif t >= TABLE_LOCK then
			item.lbl.Text = "FORGOTTEN SCRIPT\nLOCKED CHECKOUT"
			item.lbl.TextColor3 = RED
		else
			item.lbl.Text = "03:02 AM\nPAGER ALERT"
			item.lbl.TextColor3 = RED
		end
	end

	local wallAlert = t >= WALL_BLEED and t < END_CARD
	for _, s in ipairs(STATUS) do s.Color = wallAlert and RED or STATUS_COL[s] end
	for _, sg in ipairs(WALL_GUIS) do sg.Enabled = wallAlert end
	pagerWall.Transparency = (#STATUS == 0 and wallAlert) and 0.15 or 1
	wallSG.Enabled = (#STATUS == 0 and wallAlert)

	flash.BackgroundTransparency = (t >= SIREN_ERUPT and t < END_CARD) and (0.7 + 0.22 * math.sin((t - SIREN_ERUPT) * (t >= SIREN_DOUBLE and 15 or 9)) ^ 2) or 1
	banner.Visible = (t >= TABLE_LOCK and t < END_CARD)
	badge.Visible = (t >= GIT_BLAME and t < END_CARD)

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
	local hp = headPos("Ravi")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(4, 1.4, 8.5), hp + V(2, 1.6, 5.5), hp + V(0, 1.6, 0), hp + V(0, 1.8, 0), smooth(lt / d))
end)
shot(L[3], idleAll, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(4, 1.2, 8.5), hp + V(2.4, 1.4, 6), hp + V(0, 1.1, 0), hp + V(0, 1.3, 0), smooth(lt / d))
end)
shot(L[4], idleAll, function(t, lt, d)
	local mp = headPos("Mia")
	cam.FieldOfView = 52
	cam.CFrame = camPath(V(18, 9, -6), V(23, 7, -12), mp, mp + V(0, 0.8, 0), smooth(lt / d))
end)
shot(L[5], function() play("Leo", "point") end, function(t, lt, d)
	local lp = headPos("Leo")
	local rp = headPos("Ravi")
	cam.FieldOfView = 52
	cam.CFrame = camPath(lp + V(4, 1.8, 10), rp + V(-4, 1.8, 9), lp:Lerp(rp, 0.5) + V(0, 1.4, 0), rp + V(0, 1.6, 0), smooth(lt / d))
end)
shot(L[6], function() play("Leo", "walk") end, function(t, lt, d)
	local lp = headPos("Leo")
	cam.FieldOfView = 50
	cam.CFrame = camPath(lp + V(5, 1.4, 8), lp + V(3.5, 1.5, 6), lp + V(0, 0.8, 0), lp + V(0, 1.0, 0), smooth(lt / d))
end)
shot(L[7], function() play("Ravi", "walk") end, function(t, lt, d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 50
	cam.CFrame = camPath(rp + V(5, 1.4, 8.5), rp + V(3, 1.6, 6.2), rp + V(0, 0.9, 0), rp + V(0, 1.1, 0), smooth(lt / d))
end)
shot(L[8], idleAll, function(t, lt, d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 46
	cam.CFrame = camPath(rp + V(-4.2, 1.8, 6.5), rp + V(-2.8, 2.1, 4.6), rp + V(0, 2.2, 0), rp + V(0, 2.4, 0), smooth(lt / d))
	if t >= RING_SNAP then once("ring_snap", function() burst(rp + V(0, 2.8, 0), 30, BLUE, "CrownSnapBurst") end) end
end)
shot(L[9], idleAll, function(t, lt, d)
	local rp = headPos("Ravi")
	local amp = 0.22 * (1 - smooth(lt / 0.8))
	cam.FieldOfView = 56
	cam.CFrame = shake(camPath(rp + V(3, 2.5, 10), rp + V(4.5, 3.2, 14), rp + V(0, 2.5, 0), rp + V(0, 2.8, 0), smooth(lt / d)), amp, t)
	if t >= SIREN_ERUPT then once("siren_erupt", function() burst(rp + V(0, 3.6, 0), 60, RED, "SirenEruptBurst") end) end
end)
shot(L[10], idleAll, function(t, lt, d)
	local a = lerp(-0.45, 0.45, smooth(lt / d))
	cam.FieldOfView = 62
	cam.CFrame = look(V(-12, 4, -6) + V(math.sin(a) * 44, 14, math.cos(a) * 44), V(-12, 6, -14))
end)
shot(L[11], idleAll, function(t, lt, d)
	local mp = SCREEN and SCREEN.Position or headPos("Ravi") + V(0, 0, -3)
	cam.FieldOfView = 46
	cam.CFrame = camPath(mp + V(6, 2, 10), mp + V(4, 1.5, 8), mp, mp, smooth(lt / d))
end)
shot(L[12], function() play("Ravi", "walk", 1.5) end, function(t, lt, d)
	local rp = headPos("Ravi")
	play("Ravi", lt < 1.6 and "walk" or "idle", 1.5)
	cam.FieldOfView = 52
	cam.CFrame = camPath(rp + V(-6, 1.4, 8), rp + V(-4, 1.5, 5.5), rp + V(0, 0.9, 0), rp + V(0, 1.1, 0), smooth(lt / d))
end)
shot(L[13], idleAll, function(t, lt, d)
	local mp = SCREEN and SCREEN.Position or headPos("Ravi") + V(0, 0, -3)
	cam.FieldOfView = 46
	cam.CFrame = camPath(mp + V(-5, 1.8, 9), mp + V(-3.2, 1.5, 7), mp, mp, smooth(lt / d))
end)
shot(L[14], idleAll, function(t, lt, d)
	local rp = headPos("Ravi")
	local amp = 0.28 * (0.4 + 0.6 * math.sin(t * 14) ^ 2)
	cam.FieldOfView = 58
	cam.CFrame = shake(camPath(rp + V(4, 2.5, 12), rp + V(6, 3.5, 16), rp + V(0, 2.8, 0), rp + V(0, 3.0, 0), smooth(lt / d)), amp, t)
	if t >= SIREN_DOUBLE then once("siren_double", function() burst(rp + V(0, 4.0, 0), 55, RED, "SirenDoubleBurst") end) end
end)
shot(L[15], function() play("Mia", "point") end, function(t, lt, d)
	local mp = headPos("Mia")
	cam.FieldOfView = 48
	cam.CFrame = camPath(mp + V(-4, 1.2, 8.2), mp + V(-2.4, 1.4, 5.8), mp + V(0, 1.0, 0), mp + V(0, 1.2, 0), smooth(lt / d))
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
