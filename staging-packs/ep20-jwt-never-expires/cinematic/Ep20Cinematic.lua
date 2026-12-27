-- Ep20 "The Immortal Token" cinematic (LocalScript in StarterPlayer.StarterPlayerScripts)
-- Overhead device: floating session hourglass trickling cyan sand that freezes into a glowing gold infinity loop when tokens never expire.
-- Pure function of t = voiceover seconds. Workspace attributes: CineStartAt, Countdown, CineSpeed.
-- Timings: line starts from staging-packs/ep20-jwt-never-expires/preview/vo_timing.json (word starts).

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer
local cam = workspace.CurrentCamera
local SPEED = workspace:GetAttribute("CineSpeed") or 1
local START_AT = workspace:GetAttribute("CineStartAt") or 0
local COUNTDOWN = workspace:GetAttribute("Countdown") or 3
local END_T = 55.951

-- Line starts (VO seconds, 16 locked lines)
local L = {0.00, 3.76, 7.56, 10.76, 14.08, 16.96, 20.84, 24.90, 27.68, 32.64, 36.34, 39.76, 43.14, 45.96, 49.50, 53.42}
local AUTH_EDIT = L[6]    -- "During auth setup, Leo edits the token expiry line."
local ADD_ZEROS = L[7]    -- "He adds six extra zeros so sessions last decades."
local FREEZE_INF = L[9]   -- "Instantly, his cyan hourglass freezes into solid gold infinity."
local REVOKED = L[10]     -- "Revoked intern laptops stay logged into prod forever."
local TEST_BOT = L[11]    -- "A deleted test bot starts editing live billing tables."
local WALL_SCREAM = L[12] -- "The monitor wall screams with ghost admin sessions."
local FORCE_FAIL = L[13]  -- "Sam hits Force Logout, yet nothing happens."
local STICKY_2099 = L[15] -- "Leo hides his sticky note reading Year 2099."
local END_CARD = L[16]    -- "Immortal tokens outlive your best firewalls."

local CYAN = Color3.fromRGB(70, 235, 255)
local TEAL = Color3.fromRGB(40, 200, 200)
local GOLD = Color3.fromRGB(255, 210, 55)
local RED = Color3.fromRGB(240, 48, 62)
local DARK = Color3.fromRGB(24, 28, 38)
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
	local p = Instance.new("Part"); p.Name = name or "SessionBurst"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false
	p.Transparency = 1; p.Size = V(1, 1, 1); p.Position = pos; p.Parent = fx
	local e = Instance.new("ParticleEmitter"); e.Rate = 0; e.TimeScale = SPEED; e.LightEmission = 0.85
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(color or GOLD)
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0)})
	e.Speed = NumberRange.new(4, 10); e.SpreadAngle = Vector2.new(180, 180); e.Lifetime = NumberRange.new(0.45, 0.95); e.Drag = 4
	e.Parent = p; e:Emit(n or 40); Debris:AddItem(p, 4 / SPEED)
end
local fired = {}
local function once(key, fn) if not fired[key] then fired[key] = true; fn() end end

----------------------------------------------------------------- overhead session hourglass BillboardGuis
local HOURGLASS = {}
local function makeHourglass(n, col)
	local head = C[n]:WaitForChild("Head")
	local bb = Instance.new("BillboardGui"); bb.Name = "SessionHourglass"; bb.Adornee = head; bb.Size = UDim2.fromOffset(124, 108)
	bb.StudsOffset = V(0, 3.0, 0); bb.AlwaysOnTop = true; bb.Parent = head

	local shell = Instance.new("Frame"); shell.AnchorPoint = Vector2.new(0.5, 0.5); shell.Position = UDim2.fromScale(0.5, 0.5)
	shell.Size = UDim2.fromScale(0.84, 0.84); shell.BackgroundColor3 = DARK; shell.BackgroundTransparency = 0.2; shell.BorderSizePixel = 0; shell.Parent = bb
	Instance.new("UICorner", shell).CornerRadius = UDim.new(0.24, 0)
	local st = Instance.new("UIStroke"); st.Thickness = 4; st.Color = col; st.Parent = shell

	local topBulb = Instance.new("Frame"); topBulb.AnchorPoint = Vector2.new(0.5, 0); topBulb.Position = UDim2.fromScale(0.5, 0.14)
	topBulb.Size = UDim2.fromScale(0.36, 0.28); topBulb.BackgroundColor3 = col; topBulb.BackgroundTransparency = 0.15; topBulb.BorderSizePixel = 0; topBulb.Parent = shell
	Instance.new("UICorner", topBulb).CornerRadius = UDim.new(0.35, 0)

	local botBulb = Instance.new("Frame"); botBulb.AnchorPoint = Vector2.new(0.5, 1); botBulb.Position = UDim2.fromScale(0.5, 0.72)
	botBulb.Size = UDim2.fromScale(0.36, 0.26); botBulb.BackgroundColor3 = col; botBulb.BackgroundTransparency = 0.15; botBulb.BorderSizePixel = 0; botBulb.Parent = shell
	Instance.new("UICorner", botBulb).CornerRadius = UDim.new(0.35, 0)

	local stream = Instance.new("Frame"); stream.AnchorPoint = Vector2.new(0.5, 0.5); stream.Position = UDim2.fromScale(0.5, 0.43)
	stream.Size = UDim2.fromScale(0.08, 0.18); stream.BackgroundColor3 = col; stream.BorderSizePixel = 0; stream.Parent = shell

	local loopL = Instance.new("Frame"); loopL.AnchorPoint = Vector2.new(0.5, 0.5); loopL.Position = UDim2.fromScale(0.34, 0.42)
	loopL.Size = UDim2.fromScale(0.32, 0.34); loopL.BackgroundTransparency = 1; loopL.Visible = false; loopL.Parent = shell
	Instance.new("UICorner", loopL).CornerRadius = UDim.new(0.5, 0)
	local loopLS = Instance.new("UIStroke"); loopLS.Thickness = 6; loopLS.Color = GOLD; loopLS.Parent = loopL

	local loopR = Instance.new("Frame"); loopR.AnchorPoint = Vector2.new(0.5, 0.5); loopR.Position = UDim2.fromScale(0.66, 0.42)
	loopR.Size = UDim2.fromScale(0.32, 0.34); loopR.BackgroundTransparency = 1; loopR.Visible = false; loopR.Parent = shell
	Instance.new("UICorner", loopR).CornerRadius = UDim.new(0.5, 0)
	local loopRS = Instance.new("UIStroke"); loopRS.Thickness = 6; loopRS.Color = GOLD; loopRS.Parent = loopR

	local ttl = Instance.new("TextLabel"); ttl.AnchorPoint = Vector2.new(0.5, 1); ttl.Position = UDim2.fromScale(0.5, 0.96)
	ttl.Size = UDim2.fromScale(0.92, 0.22); ttl.BackgroundTransparency = 1; ttl.Font = Enum.Font.GothamBlack
	ttl.TextScaled = true; ttl.TextColor3 = col; ttl.Text = "15m"; ttl.Parent = shell

	HOURGLASS[n] = {
		gui = bb, shell = shell, stroke = st, topBulb = topBulb, botBulb = botBulb,
		stream = stream, loopL = loopL, loopR = loopR, ttl = ttl, col = col
	}
end
makeHourglass("Sam", CYAN)
makeHourglass("Leo", CYAN)
makeHourglass("Mia", TEAL)
makeHourglass("Ravi", CYAN)

----------------------------------------------------------------- runtime CineFX 3D props
local laptopProp = Instance.new("Part"); laptopProp.Name = "RevokedLaptopProp"; laptopProp.Anchored = true; laptopProp.CanCollide = false
laptopProp.Size = V(2.4, 1.5, 1.8); laptopProp.Material = Enum.Material.Neon; laptopProp.Color = GOLD
laptopProp.Position = V(-16, 4.2, 6); laptopProp.Transparency = 1; laptopProp.Parent = fx
local laptopBB = Instance.new("BillboardGui"); laptopBB.Adornee = laptopProp; laptopBB.Size = UDim2.fromOffset(170, 56)
laptopBB.StudsOffset = V(0, 1.8, 0); laptopBB.AlwaysOnTop = true; laptopBB.Enabled = false; laptopBB.Parent = laptopProp
local laptopTxt = Instance.new("TextLabel"); laptopTxt.Size = UDim2.fromScale(1, 1); laptopTxt.BackgroundColor3 = Color3.fromRGB(48, 12, 16)
laptopTxt.Font = Enum.Font.GothamBlack; laptopTxt.TextScaled = true; laptopTxt.TextColor3 = GOLD; laptopTxt.Text = "REVOKED INTERN: LOGGED IN"
laptopTxt.Parent = laptopBB; Instance.new("UICorner", laptopTxt).CornerRadius = UDim.new(0.2, 0)

local botProp = Instance.new("Part"); botProp.Name = "DeletedTestBotProp"; botProp.Anchored = true; botProp.CanCollide = false
botProp.Size = V(1.8, 1.8, 1.8); botProp.Material = Enum.Material.Neon; botProp.Color = RED
botProp.Position = V(-4, 4.5, 8); botProp.Transparency = 1; botProp.Parent = fx
local botBB = Instance.new("BillboardGui"); botBB.Adornee = botProp; botBB.Size = UDim2.fromOffset(175, 56)
botBB.StudsOffset = V(0, 2.0, 0); botBB.AlwaysOnTop = true; botBB.Enabled = false; botBB.Parent = botProp
local botTxt = Instance.new("TextLabel"); botTxt.Size = UDim2.fromScale(1, 1); botTxt.BackgroundColor3 = Color3.fromRGB(52, 8, 14)
botTxt.Font = Enum.Font.GothamBlack; botTxt.TextScaled = true; botTxt.TextColor3 = Color3.fromRGB(255, 130, 130)
botTxt.Text = "TEST BOT: EDITING BILLING"; botTxt.Parent = botBB; Instance.new("UICorner", botTxt).CornerRadius = UDim.new(0.2, 0)

local stickyProp = Instance.new("Part"); stickyProp.Name = "StickyNote2099Prop"; stickyProp.Anchored = true; stickyProp.CanCollide = false
stickyProp.Size = V(1.4, 1.4, 0.15); stickyProp.Material = Enum.Material.SmoothPlastic; stickyProp.Color = Color3.fromRGB(255, 235, 100)
stickyProp.Position = V(-8, 4.8, -11.5); stickyProp.Transparency = 1; stickyProp.Parent = fx
local stickySG = Instance.new("SurfaceGui"); stickySG.Face = Enum.NormalId.Front; stickySG.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
stickySG.PixelsPerStud = 60; stickySG.Enabled = false; stickySG.Parent = stickyProp
local stickyLbl = Instance.new("TextLabel"); stickyLbl.Size = UDim2.fromScale(1, 1); stickyLbl.BackgroundColor3 = Color3.fromRGB(255, 235, 100)
stickyLbl.Font = Enum.Font.GothamBlack; stickyLbl.TextScaled = true; stickyLbl.TextColor3 = Color3.fromRGB(30, 30, 30); stickyLbl.Text = "EXP:\n2099"; stickyLbl.Parent = stickySG

----------------------------------------------------------------- office props & monitor wall
local LEO_CUBE = workspace:FindFirstChild("Cubicle_Leo", true)
local SCREEN = LEO_CUBE and LEO_CUBE:FindFirstChild("MonScreen", true)
local LEO_GUIS = {}
if SCREEN then
	for _, face in ipairs({Enum.NormalId.Front, Enum.NormalId.Back}) do
		local sg = Instance.new("SurfaceGui"); sg.Face = face; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 60; sg.Enabled = false; sg.Parent = SCREEN
		local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundColor3 = Color3.fromRGB(20, 24, 34); t.Font = Enum.Font.GothamBlack
		t.TextScaled = true; t.TextColor3 = CYAN; t.Text = "exp = 15m"; t.Parent = sg
		table.insert(LEO_GUIS, {sg = sg, lbl = t})
	end
end

local STATUS, STATUS_COL, WALL_GUIS = {}, {}, {}
for i = 1, 4 do
	local s = workspace:FindFirstChild("StatusScreen" .. i, true)
	if s and s:IsA("BasePart") then
		table.insert(STATUS, s); STATUS_COL[s] = s.Color
		local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Front; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 50; sg.Enabled = false; sg.Parent = s
		local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundColor3 = Color3.fromRGB(48, 10, 14); t.Font = Enum.Font.GothamBlack
		t.TextScaled = true; t.TextColor3 = GOLD; t.Text = "GHOST ADMIN SESSIONS: INF"; t.Parent = sg
		table.insert(WALL_GUIS, {sg = sg, lbl = t})
	end
end

local wallFallback = Instance.new("Part"); wallFallback.Name = "GhostAdminWallProp"; wallFallback.Anchored = true; wallFallback.CanCollide = false
wallFallback.Size = V(11, 5, 0.4); wallFallback.Position = V(-12, 8, -16); wallFallback.Color = RED; wallFallback.Material = Enum.Material.Neon
wallFallback.Transparency = 1; wallFallback.Parent = fx
local wallSG = Instance.new("SurfaceGui"); wallSG.Face = Enum.NormalId.Front; wallSG.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; wallSG.PixelsPerStud = 45; wallSG.Enabled = false; wallSG.Parent = wallFallback
local wallLbl = Instance.new("TextLabel"); wallLbl.Size = UDim2.fromScale(1, 1); wallLbl.BackgroundColor3 = Color3.fromRGB(44, 10, 14); wallLbl.Font = Enum.Font.GothamBlack
wallLbl.TextScaled = true; wallLbl.TextColor3 = GOLD; wallLbl.Text = "GHOST ADMIN SESSIONS  |  EXP 2099"; wallLbl.Parent = wallSG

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
endLabel.Text = "IMMORTAL TOKENS OUTLIVE YOUR BEST FIREWALLS."; endLabel.Visible = false; endLabel.Parent = stage

local banner = Instance.new("TextLabel"); banner.AnchorPoint = Vector2.new(0.5, 0); banner.Position = UDim2.fromScale(0.5, 0.08); banner.Size = UDim2.fromScale(0.84, 0.07)
banner.BackgroundColor3 = RED; banner.Font = Enum.Font.GothamBlack; banner.TextScaled = true; banner.TextColor3 = Color3.new(1, 1, 1)
banner.Text = "GHOST ADMIN SESSIONS"; banner.Visible = false; banner.Parent = stage
Instance.new("UICorner", banner).CornerRadius = UDim.new(0.2, 0)

local badge = Instance.new("TextLabel"); badge.AnchorPoint = Vector2.new(0.5, 0.5); badge.Position = UDim2.fromScale(0.5, 0.22); badge.Size = UDim2.fromScale(0.76, 0.075)
badge.BackgroundColor3 = Color3.fromRGB(40, 26, 12); badge.Font = Enum.Font.GothamBlack; badge.TextScaled = true; badge.TextColor3 = GOLD
badge.Text = "FORCE LOGOUT: 0 KILLED"; badge.Visible = false; badge.Parent = stage
Instance.new("UICorner", badge).CornerRadius = UDim.new(0.2, 0)

local black = Instance.new("Frame"); black.Size = UDim2.fromScale(1, 1); black.BackgroundColor3 = Color3.new(0, 0, 0); black.BorderSizePixel = 0; black.ZIndex = 10; black.Visible = false; black.Parent = gui
local cd = Instance.new("TextLabel"); cd.Size = UDim2.fromScale(1, 0.25); cd.Position = UDim2.fromScale(0, 0.375); cd.BackgroundTransparency = 1; cd.Font = Enum.Font.GothamBlack
cd.TextScaled = true; cd.TextColor3 = Color3.new(1, 1, 1); cd.Text = ""; cd.Parent = black

----------------------------------------------------------------- state (pure functions of t)
local function hourglassState(t)
	local cycle = (t * 0.45) % 1
	local leoFrozen = t >= FREEZE_INF
	for _, n in ipairs(ALL) do
		local h = HOURGLASS[n]
		h.gui.Enabled = t < END_CARD
		if n == "Leo" and leoFrozen then
			h.stroke.Color = GOLD
			h.topBulb.Visible = false
			h.botBulb.Visible = false
			h.stream.Visible = false
			h.loopL.Visible = true
			h.loopR.Visible = true
			h.ttl.Text = "INF 2099"
			h.ttl.TextColor3 = GOLD
			h.gui.StudsOffset = V(0, 3.1 + math.sin(t * 5) * 0.12, 0)
		else
			h.stroke.Color = h.col
			h.topBulb.Visible = true
			h.botBulb.Visible = true
			h.stream.Visible = true
			h.loopL.Visible = false
			h.loopR.Visible = false
			h.topBulb.Size = UDim2.fromScale(0.36, lerp(0.26, 0.06, cycle))
			h.botBulb.Size = UDim2.fromScale(0.36, lerp(0.06, 0.26, cycle))
			h.stream.BackgroundTransparency = 0.2 + 0.4 * math.abs(math.sin(t * 10))
			h.ttl.Text = "15m"
			h.ttl.TextColor3 = h.col
			h.gui.StudsOffset = V(0, 3.0, 0)
		end
	end
end

local function events(t)
	hourglassState(t)
	put("Sam", -24, -10, 180)
	put("Leo", -8, -10, 180)
	put("Mia", -26, 14, 180)
	put("Ravi", 28, -18, 180)

	-- Leo monitor surface
	for _, item in ipairs(LEO_GUIS) do
		item.sg.Enabled = t >= AUTH_EDIT and t < END_CARD
		if t >= FORCE_FAIL then
			item.lbl.Text = "FORCE LOGOUT\nIGNORED (2099)"
			item.lbl.TextColor3 = RED
		elseif t >= ADD_ZEROS then
			item.lbl.Text = "exp: 15000000m\nFOREVER"
			item.lbl.TextColor3 = GOLD
		else
			item.lbl.Text = "exp: 15m"
			item.lbl.TextColor3 = CYAN
		end
	end

	-- Revoked laptop & test bot props
	local lapOn = t >= REVOKED and t < END_CARD
	laptopProp.Transparency = lapOn and 0.15 or 1
	laptopBB.Enabled = lapOn
	laptopProp.Position = V(-16, 4.2 + math.sin(t * 4) * 0.2, 6)

	local botOn = t >= TEST_BOT and t < END_CARD
	botProp.Transparency = botOn and 0.15 or 1
	botBB.Enabled = botOn
	botProp.CFrame = CFrame.new(-4, 4.5 + math.sin(t * 5) * 0.25, 8) * CFrame.Angles(0, t * 2.2, 0)

	-- Sticky note 2099 hides down at L15
	local hideU = t >= STICKY_2099 and smooth((t - STICKY_2099) / 1.2) or 0
	local noteOn = t >= ADD_ZEROS and t < END_CARD
	stickyProp.Transparency = noteOn and lerp(0, 1, hideU) or 1
	stickySG.Enabled = noteOn and hideU < 0.85
	stickyProp.Position = V(-8, lerp(4.8, 2.8, hideU), -11.5)

	-- Monitor wall alarm
	local wallOn = t >= WALL_SCREAM and t < END_CARD
	for _, s in ipairs(STATUS) do s.Color = wallOn and RED or STATUS_COL[s] end
	for _, w in ipairs(WALL_GUIS) do
		w.sg.Enabled = wallOn
		w.lbl.Text = t >= FORCE_FAIL and "FORCE LOGOUT FAILED\nGHOST SESSIONS: INF" or "GHOST ADMIN SESSIONS"
	end
	wallFallback.Transparency = (#STATUS == 0 and wallOn) and 0.18 or 1
	wallSG.Enabled = (#STATUS == 0 and wallOn)
	wallLbl.Text = t >= FORCE_FAIL and "FORCE LOGOUT: 0 KILLED  |  2099" or "GHOST ADMIN SESSIONS: INF"

	flash.BackgroundTransparency = (t >= WALL_SCREAM and t < END_CARD) and (0.72 + 0.2 * math.sin((t - WALL_SCREAM) * 10) ^ 2) or 1
	banner.Visible = wallOn and t < END_CARD
	badge.Visible = t >= FORCE_FAIL and t < END_CARD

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
	cam.CFrame = camPath(hp + V(3.5, 1.8, 8.5), hp + V(2, 2.0, 5.5), hp + V(0, 2.0, 0), hp + V(0, 2.2, 0), smooth(lt / d))
end)
shot(L[3], function() play("Mia", "point") end, function(t, lt, d)
	local hp = headPos("Mia")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(-3.8, 1.2, 8.5), hp + V(-2, 1.4, 6), hp + V(0, 1.2, 0), hp + V(0, 1.4, 0), smooth(lt / d))
end)
shot(L[4], idleAll, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 52
	cam.CFrame = camPath(hp + V(6, 1.8, 10), hp + V(4, 1.6, 7), hp + V(4, 1.2, -3), hp + V(4, 1.4, -4), smooth(lt / d))
end)
shot(L[5], idleAll, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 50
	cam.CFrame = camPath(hp + V(5, 1.2, 8), hp + V(3.5, 1.3, 6), hp + V(0, 0.9, 0), hp + V(0, 1.1, 0), smooth(lt / d))
end)
shot(L[6], idleAll, function(t, lt, d)
	local mp = SCREEN and SCREEN.Position or headPos("Leo") + V(0, 0, -2)
	cam.FieldOfView = 46
	cam.CFrame = camPath(mp + V(6, 2, 10), mp + V(3.8, 1.4, 7.5), mp, mp, smooth(lt / d))
end)
shot(L[7], idleAll, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(-5, 1.4, 7.5), hp + V(-3.2, 1.5, 5.4), hp + V(0, 1.0, 0), hp + V(0, 1.1, 0), smooth(lt / d))
end)
shot(L[8], function() idleAll(); play("Leo", "point") end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 50
	cam.CFrame = camPath(hp + V(5.5, 1.4, 7), hp + V(4, 1.5, 5.2), hp + V(0, 1.1, 0), hp + V(0, 1.2, 0), smooth(lt / d))
end)
shot(L[9], idleAll, function(t, lt, d)
	local hp = headPos("Leo")
	local amp = 0.2 * (1 - smooth(lt / 0.7))
	cam.FieldOfView = 48
	cam.CFrame = shake(camPath(hp + V(4, 2.2, 7.5), hp + V(2.4, 2.6, 5.2), hp + V(0, 2.2, 0), hp + V(0, 2.4, 0), smooth(lt / d)), amp, t)
	if t >= FREEZE_INF then once("freeze_inf", function() burst(hp + V(0, 3.0, 0), 55, GOLD, "HourglassFreezeBurst") end) end
end)
shot(L[10], idleAll, function(t, lt, d)
	local p = laptopProp.Position
	cam.FieldOfView = 50
	cam.CFrame = camPath(p + V(6, 2, 10), p + V(4, 1.6, 7), p, p, smooth(lt / d))
end)
shot(L[11], idleAll, function(t, lt, d)
	local p = botProp.Position
	cam.FieldOfView = 50
	cam.CFrame = camPath(p + V(-5, 2, 9), p + V(-3, 1.6, 6.5), p, p, smooth(lt / d))
end)
shot(L[12], idleAll, function(t, lt, d)
	local a = lerp(-0.45, 0.45, smooth(lt / d))
	cam.FieldOfView = 62
	cam.CFrame = look(V(-12, 4, -6) + V(math.sin(a) * 44, 14, math.cos(a) * 44), V(-12, 6, -14))
	if t >= WALL_SCREAM then once("ghost_wall", function() burst(V(-12, 8, -14), 50, RED, "GhostSessionBurst") end) end
end)
shot(L[13], function() play("Sam", "point") end, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(4.8, 1.2, 8.2), hp + V(3.0, 1.4, 5.8), hp + V(0, 1.0, 0), hp + V(0, 1.2, 0), smooth(lt / d))
end)
shot(L[14], function() play("Sam", "point") end, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 46
	cam.CFrame = camPath(hp + V(-4.8, 1.4, 7.2), hp + V(-3.2, 1.5, 5.2), hp + V(0, 1.1, 0), hp + V(0, 1.2, 0), smooth(lt / d))
end)
shot(L[15], idleAll, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 46
	cam.CFrame = camPath(hp + V(4.2, 1.2, 6.8), hp + V(2.8, 1.3, 4.8), hp + V(0, 0.6, -0.8), hp + V(0, 0.8, -0.8), smooth(lt / d))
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
