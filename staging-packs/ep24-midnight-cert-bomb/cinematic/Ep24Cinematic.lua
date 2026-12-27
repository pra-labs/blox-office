-- Ep24 "The Midnight Cert Bomb" cinematic (LocalScript in StarterPlayer.StarterPlayerScripts)
-- Overhead device: Floating SSL Padlock Timer above each head glowing emerald ("90d") until renewal failure shatters it into crimson shards.
-- Pure function of t = voiceover seconds. Workspace attributes: CineStartAt, Countdown, CineSpeed.
-- Timings: line starts from staging-packs/ep24-midnight-cert-bomb/preview/vo_timing.json (word starts).

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer
local cam = workspace.CurrentCamera
local SPEED = workspace:GetAttribute("CineSpeed") or 1
local START_AT = workspace:GetAttribute("CineStartAt") or 0
local COUNTDOWN = workspace:GetAttribute("Countdown") or 3
local END_T = 52.901

-- Line starts (VO seconds, 16 locked lines)
local L = {0.00, 3.60, 7.52, 10.48, 13.84, 16.98, 20.64, 24.14, 26.96, 30.84, 34.50, 37.82, 41.28, 44.60, 46.86, 50.10}
local RAVI_PAUSED = L[6]    -- "Months ago, Ravi paused auto-renew during a test."
local HIT_ZERO = L[7]       -- "His timer quietly hits zero right before noon."
local DEMO_START = L[8]     -- "Just as Leo demos checkout to everyone."
local SHATTER = L[9]        -- "Instantly, every emerald padlock shatters into red shards."
local SKULL_WALL = L[10]    -- "Giant warning skulls hijack the main monitor wall."
local OUTAGE = L[11]        -- "Customers cannot load staging or live production."
local PEEK_FRIDGE = L[13]   -- "Ravi peeks behind the fridge, 'Didn't that auto-renew?!'"
local MUTED_CRON = L[14]    -- "I point at his muted cron script."
local CERTBOT_FIX = L[15]   -- "I run certbot live and lock renewal forever."
local END_CARD = L[16]      -- "Automate renewals before clocks strike zero."

local EMERALD = Color3.fromRGB(48, 240, 145)
local TEAL = Color3.fromRGB(40, 205, 205)
local AMBER = Color3.fromRGB(255, 196, 55)
local RED = Color3.fromRGB(240, 38, 56)
local CRIMSON = Color3.fromRGB(170, 18, 34)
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
	local p = Instance.new("Part"); p.Name = name or "CertBurst"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false
	p.Transparency = 1; p.Size = V(1, 1, 1); p.Position = pos; p.Parent = fx
	local e = Instance.new("ParticleEmitter"); e.Rate = 0; e.TimeScale = SPEED; e.LightEmission = 0.85
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(color or RED)
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0)})
	e.Speed = NumberRange.new(5, 12); e.SpreadAngle = Vector2.new(180, 180); e.Lifetime = NumberRange.new(0.45, 0.95); e.Drag = 4
	e.Parent = p; e:Emit(n or 45); Debris:AddItem(p, 4 / SPEED)
end
local fired = {}
local function once(key, fn) if not fired[key] then fired[key] = true; fn() end end

----------------------------------------------------------------- overhead SSL Padlock Timer BillboardGuis
local PADLOCK = {}
local function makePadlock(n, baseCol)
	local head = C[n]:WaitForChild("Head")
	local bb = Instance.new("BillboardGui"); bb.Name = "PadlockTimer"; bb.Adornee = head; bb.Size = UDim2.fromOffset(112, 108)
	bb.StudsOffset = V(0, 3.0, 0); bb.AlwaysOnTop = true; bb.Parent = head

	local shackle = Instance.new("Frame"); shackle.AnchorPoint = Vector2.new(0.5, 0); shackle.Position = UDim2.fromScale(0.5, 0.04)
	shackle.Size = UDim2.fromScale(0.46, 0.36); shackle.BackgroundTransparency = 1; shackle.Parent = bb
	Instance.new("UICorner", shackle).CornerRadius = UDim.new(0.5, 0)
	local shStroke = Instance.new("UIStroke"); shStroke.Thickness = 5; shStroke.Color = baseCol; shStroke.Parent = shackle

	local body = Instance.new("Frame"); body.AnchorPoint = Vector2.new(0.5, 0); body.Position = UDim2.fromScale(0.5, 0.30)
	body.Size = UDim2.fromScale(0.74, 0.62); body.BackgroundColor3 = Color3.fromRGB(16, 26, 24); body.BackgroundTransparency = 0.12
	body.BorderSizePixel = 0; body.Parent = bb
	Instance.new("UICorner", body).CornerRadius = UDim.new(0.22, 0)
	local bStroke = Instance.new("UIStroke"); bStroke.Thickness = 4; bStroke.Color = baseCol; bStroke.Parent = body

	local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.fromScale(0.92, 0.72); lbl.Position = UDim2.fromScale(0.04, 0.14)
	lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.GothamBlack; lbl.TextScaled = true; lbl.TextColor3 = baseCol
	lbl.Text = "90d"; lbl.Parent = body

	local shards = {}
	for i = 1, 6 do
		local s = Instance.new("Frame"); s.Size = UDim2.fromOffset(22, 10); s.AnchorPoint = Vector2.new(0.5, 0.5)
		s.Position = UDim2.fromScale(0.5, 0.55); s.BackgroundColor3 = RED; s.BorderSizePixel = 0; s.Visible = false; s.Parent = bb
		shards[i] = s
	end

	PADLOCK[n] = {gui = bb, shackle = shackle, shStroke = shStroke, body = body, bStroke = bStroke, lbl = lbl, shards = shards, baseCol = baseCol}
end
makePadlock("Sam", EMERALD)
makePadlock("Leo", EMERALD)
makePadlock("Mia", TEAL)
makePadlock("Ravi", EMERALD)

----------------------------------------------------------------- runtime CineFX props (pantry fridge + warning wall)
local fridge = Instance.new("Part"); fridge.Name = "FridgeProp"; fridge.Anchored = true; fridge.CanCollide = false; fridge.CanQuery = false
fridge.Size = V(3.4, 7.2, 3.0); fridge.Position = V(35.5, groundAt(35.5, -20) + 3.6, -20)
fridge.Material = Enum.Material.SmoothPlastic; fridge.Color = Color3.fromRGB(220, 228, 236); fridge.Parent = fx
local fridgeLine = Instance.new("Part"); fridgeLine.Name = "FridgeDoorSeam"; fridgeLine.Anchored = true; fridgeLine.CanCollide = false; fridgeLine.CanQuery = false
fridgeLine.Size = V(3.45, 0.14, 3.05); fridgeLine.Position = fridge.Position + V(0, 1.1, 0)
fridgeLine.Material = Enum.Material.Metal; fridgeLine.Color = Color3.fromRGB(110, 120, 130); fridgeLine.Parent = fx

local LEO_CUBE = workspace:FindFirstChild("Cubicle_Leo", true)
local SCREEN = LEO_CUBE and LEO_CUBE:FindFirstChild("MonScreen", true)
local DEMO_GUIS = {}
if SCREEN then
	for _, face in ipairs({Enum.NormalId.Front, Enum.NormalId.Back}) do
		local sg = Instance.new("SurfaceGui"); sg.Face = face; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 60; sg.Enabled = false; sg.Parent = SCREEN
		local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundColor3 = Color3.fromRGB(18, 24, 30); t.Font = Enum.Font.GothamBlack
		t.TextScaled = true; t.TextColor3 = EMERALD; t.Text = "CHECKOUT LIVE"; t.Parent = sg
		table.insert(DEMO_GUIS, {sg = sg, lbl = t})
	end
end

local STATUS, STATUS_COL, WALL_GUIS = {}, {}, {}
for i = 1, 4 do
	local s = workspace:FindFirstChild("StatusScreen" .. i, true)
	if s and s:IsA("BasePart") then
		table.insert(STATUS, s); STATUS_COL[s] = s.Color
		local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Front; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 48; sg.Enabled = false; sg.Parent = s
		local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundColor3 = Color3.fromRGB(36, 6, 12); t.Font = Enum.Font.GothamBlack
		t.TextScaled = true; t.TextColor3 = Color3.fromRGB(255, 95, 110); t.Text = "[X] SSL EXPIRED\nPROD + STAGING DOWN"; t.Parent = sg
		table.insert(WALL_GUIS, sg)
	end
end

local skullWall = Instance.new("Part"); skullWall.Name = "WarningSkullWallProp"; skullWall.Anchored = true; skullWall.CanCollide = false; skullWall.CanQuery = false
skullWall.Size = V(11, 5.5, 0.4); skullWall.Position = V(-12, 8.5, -16); skullWall.Color = CRIMSON; skullWall.Material = Enum.Material.Neon
skullWall.Transparency = 1; skullWall.Parent = fx
local skullSG = Instance.new("SurfaceGui"); skullSG.Face = Enum.NormalId.Front; skullSG.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; skullSG.PixelsPerStud = 45; skullSG.Enabled = false; skullSG.Parent = skullWall
local skullLbl = Instance.new("TextLabel"); skullLbl.Size = UDim2.fromScale(1, 1); skullLbl.BackgroundColor3 = Color3.fromRGB(38, 6, 12); skullLbl.Font = Enum.Font.GothamBlack
skullLbl.TextScaled = true; skullLbl.TextColor3 = Color3.fromRGB(255, 105, 115); skullLbl.Text = "[!] CERT EXPIRED 0d\nERR_CERT_DATE_INVALID"; skullLbl.Parent = skullSG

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
endLabel.Text = "AUTOMATE RENEWALS BEFORE CLOCKS STRIKE ZERO."; endLabel.Visible = false; endLabel.Parent = stage

local banner = Instance.new("TextLabel"); banner.AnchorPoint = Vector2.new(0.5, 0); banner.Position = UDim2.fromScale(0.5, 0.08); banner.Size = UDim2.fromScale(0.84, 0.07)
banner.BackgroundColor3 = RED; banner.Font = Enum.Font.GothamBlack; banner.TextScaled = true; banner.TextColor3 = Color3.new(1, 1, 1)
banner.Text = "SSL EXPIRED: PROD & STAGING DOWN"; banner.Visible = false; banner.Parent = stage
Instance.new("UICorner", banner).CornerRadius = UDim.new(0.2, 0)

local badge = Instance.new("TextLabel"); badge.AnchorPoint = Vector2.new(0.5, 0.5); badge.Position = UDim2.fromScale(0.5, 0.22); badge.Size = UDim2.fromScale(0.76, 0.075)
badge.BackgroundColor3 = Color3.fromRGB(16, 46, 36); badge.Font = Enum.Font.GothamBlack; badge.TextScaled = true; badge.TextColor3 = EMERALD
badge.Text = "CERTBOT AUTO-RENEW LOCKED"; badge.Visible = false; badge.Parent = stage
Instance.new("UICorner", badge).CornerRadius = UDim.new(0.2, 0)

local black = Instance.new("Frame"); black.Size = UDim2.fromScale(1, 1); black.BackgroundColor3 = Color3.new(0, 0, 0); black.BorderSizePixel = 0; black.ZIndex = 10; black.Visible = false; black.Parent = gui
local cd = Instance.new("TextLabel"); cd.Size = UDim2.fromScale(1, 0.25); cd.Position = UDim2.fromScale(0, 0.375); cd.BackgroundTransparency = 1; cd.Font = Enum.Font.GothamBlack
cd.TextScaled = true; cd.TextColor3 = Color3.new(1, 1, 1); cd.Text = ""; cd.Parent = black

----------------------------------------------------------------- state (pure functions of t)
local function padlockState(t)
	local shattered = t >= SHATTER and t < CERTBOT_FIX
	local fixed = t >= CERTBOT_FIX
	for _, n in ipairs(ALL) do
		local p = PADLOCK[n]
		local col = p.baseCol
		local txt = "90d"
		if fixed then
			col = EMERALD
			txt = "90d"
		elseif shattered then
			col = RED
			txt = "0d"
		elseif n == "Ravi" and t >= HIT_ZERO then
			col = RED
			txt = "0d"
		elseif n == "Ravi" and t >= RAVI_PAUSED then
			local days = math.max(1, math.floor(lerp(12, 1, smooth((t - RAVI_PAUSED) / (HIT_ZERO - RAVI_PAUSED)))))
			col = AMBER
			txt = days .. "d"
		end

		p.shStroke.Color = col
		p.bStroke.Color = col
		p.lbl.TextColor3 = col
		p.lbl.Text = txt

		local hideBody = shattered and t > SHATTER + 0.25
		p.body.Visible = not hideBody
		p.shackle.Visible = not hideBody
		p.gui.StudsOffset = V(0, 3.0 + math.sin(t * 3.5) * 0.12, 0)

		for i, s in ipairs(p.shards) do
			local u = t - SHATTER
			s.Visible = shattered
			if shattered then
				local a = math.rad((i - 1) * 60 + 25)
				local d = lerp(0, 44, easeOut(u / 0.85))
				s.Position = UDim2.new(0.5, math.cos(a) * d, 0.55, math.sin(a) * d)
				s.Rotation = (i * 55) + 210 * u
				s.BackgroundTransparency = clamp01(u / 2.8)
			end
		end
	end
end

local function events(t)
	padlockState(t)
	local peekU = smooth((t - PEEK_FRIDGE) / 1.2)
	put("Sam", -26, -2, 180)
	put("Leo", -8, -10, 180)
	put("Mia", -26, 14, 180)
	put("Ravi", lerp(31, 33.4, peekU), lerp(-20, -22.2, peekU), lerp(180, 130, peekU))

	for _, item in ipairs(DEMO_GUIS) do
		item.sg.Enabled = t >= DEMO_START and t < END_CARD
		if t >= CERTBOT_FIX then
			item.lbl.Text = "CERTBOT LIVE\nAUTO-RENEW ON"
			item.lbl.TextColor3 = EMERALD
		elseif t >= MUTED_CRON then
			item.lbl.Text = "# cron muted\n0 0 * * * certbot"
			item.lbl.TextColor3 = AMBER
		elseif t >= SHATTER then
			item.lbl.Text = "SSL EXPIRED!\nERR_CERT_DATE"
			item.lbl.TextColor3 = RED
		else
			item.lbl.Text = "CHECKOUT DEMO\nHTTPS OK"
			item.lbl.TextColor3 = EMERALD
		end
	end

	local wallAlert = t >= SKULL_WALL and t < CERTBOT_FIX
	for _, s in ipairs(STATUS) do s.Color = wallAlert and RED or STATUS_COL[s] end
	for _, sg in ipairs(WALL_GUIS) do sg.Enabled = wallAlert end
	skullWall.Transparency = (#STATUS == 0 and wallAlert) and 0.15 or 1
	skullSG.Enabled = (#STATUS == 0 and wallAlert)

	flash.BackgroundTransparency = (t >= SHATTER and t < CERTBOT_FIX) and (0.7 + 0.2 * math.sin((t - SHATTER) * 10) ^ 2) or 1
	banner.Visible = (t >= OUTAGE and t < CERTBOT_FIX) and t < END_CARD
	badge.Visible = t >= CERTBOT_FIX and t < END_CARD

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
	cam.CFrame = camPath(hp + V(4, 1.4, 8.5), hp + V(2, 1.6, 5.5), hp + V(0, 1.6, 0), hp + V(0, 1.8, 0), smooth(lt / d))
end)
shot(L[3], idleAll, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(-3.8, 1.2, 8.5), hp + V(-2, 1.4, 6), hp + V(0, 1.2, 0), hp + V(0, 1.5, 0), smooth(lt / d))
end)
shot(L[4], function() play("Mia", "point") end, function(t, lt, d)
	local hp = headPos("Mia")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(-3.8, 1.2, 8.5), hp + V(-2, 1.4, 6), hp + V(0, 1.2, 0), hp + V(0, 1.4, 0), smooth(lt / d))
end)
shot(L[5], idleAll, function(t, lt, d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 54
	cam.CFrame = camPath(V(18, 9, -6), V(23, 7, -12), rp, rp + V(0, 1, 0), smooth(lt / d))
end)
shot(L[6], idleAll, function(t, lt, d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 48
	cam.CFrame = camPath(rp + V(-5, 1.4, 7.5), rp + V(-3.2, 1.6, 5.4), rp + V(0, 1.4, 0), rp + V(0, 1.6, 0), smooth(lt / d))
end)
shot(L[7], idleAll, function(t, lt, d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 46
	cam.CFrame = camPath(rp + V(-4, 1.8, 6.2), rp + V(-2.5, 2.2, 4.4), rp + V(0, 2.4, 0), rp + V(0, 2.6, 0), smooth(lt / d))
end)
shot(L[8], idleAll, function(t, lt, d)
	local mp = SCREEN and SCREEN.Position or headPos("Leo") + V(0, 0, -3)
	cam.FieldOfView = 48
	cam.CFrame = camPath(mp + V(6, 2, 11), mp + V(4, 1.5, 8.5), mp, mp, smooth(lt / d))
end)
shot(L[9], idleAll, function(t, lt, d)
	local lp = headPos("Leo")
	local amp = 0.24 * (1 - smooth(lt / 0.8))
	cam.FieldOfView = 54
	cam.CFrame = shake(camPath(lp + V(5, 2, 10), lp + V(3.5, 2.2, 7.5), lp + V(0, 2.2, 0), lp + V(0, 2.4, 0), smooth(lt / d)), amp, t)
	if t >= SHATTER then
		once("cert_shatter", function()
			for _, n in ipairs(ALL) do burst(headPos(n) + V(0, 3, 0), 32, RED, "CertShatterBurst") end
		end)
	end
end)
shot(L[10], idleAll, function(t, lt, d)
	local a = lerp(-0.45, 0.45, smooth(lt / d))
	cam.FieldOfView = 62
	cam.CFrame = look(V(-12, 4, -6) + V(math.sin(a) * 44, 14, math.cos(a) * 44), V(-12, 6, -14))
	if t >= SKULL_WALL then once("skull_wall", function() burst(V(-12, 8, -14), 50, RED, "SkullWallBurst") end) end
end)
shot(L[11], idleAll, function(t, lt, d)
	cam.FieldOfView = 60
	cam.CFrame = camPath(V(-34, 16, 22), V(-10, 12, 14), V(-16, 2, 2), V(-8, 2, -2), smooth(lt / d))
end)
shot(L[12], idleAll, function(t, lt, d)
	local hp = headPos("Sam")
	local lp = headPos("Leo")
	cam.FieldOfView = 54
	cam.CFrame = camPath(hp + V(4, 1.4, 10), lp + V(4, 1.6, 8), hp:Lerp(lp, 0.5) + V(0, 1, 0), lp + V(0, 1, 0), smooth(lt / d))
end)
shot(L[13], function() play("Ravi", "walk") end, function(t, lt, d)
	local rp = headPos("Ravi")
	play("Ravi", lt < 1.2 and "walk" or "idle")
	cam.FieldOfView = 48
	cam.CFrame = camPath(rp + V(-5, 1.4, 7.5), rp + V(-3.5, 1.4, 5.5), rp + V(0, 0.8, 0), rp + V(0, 1.0, 0), smooth(lt / d))
end)
shot(L[14], function() play("Mia", "point") end, function(t, lt, d)
	local hp = headPos("Mia")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(4, 1.2, 8.2), hp + V(2.4, 1.4, 5.8), hp + V(0, 1.0, 0), hp + V(0, 1.2, 0), smooth(lt / d))
end)
shot(L[15], function() idleAll(); play("Mia", "point") end, function(t, lt, d)
	local mp = headPos("Mia")
	cam.FieldOfView = 52
	cam.CFrame = camPath(mp + V(4, 2, 10), mp + V(2.5, 2.2, 7.5), mp + V(0, 2, 0), mp + V(0, 2.2, 0), smooth(lt / d))
	if t >= CERTBOT_FIX then
		once("cert_renew", function()
			for _, n in ipairs(ALL) do burst(headPos(n) + V(0, 3, 0), 30, EMERALD, "CertRenewBurst") end
		end)
	end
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
