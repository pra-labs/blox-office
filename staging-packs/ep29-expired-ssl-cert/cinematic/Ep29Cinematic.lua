-- Ep29 "The Midnight Cert" cinematic (LocalScript in StarterPlayer.StarterPlayerScripts)
-- Overhead device: Floating SSL padlock seal that glows emerald green when valid and snaps into a spinning crimson NOT SECURE siren upon expiry.
-- Pure function of t = voiceover seconds. Workspace attributes: CineStartAt, Countdown, CineSpeed.
-- Timings: line starts from staging-packs/ep29-expired-ssl-cert/preview/vo_timing.json (word starts).

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer
local cam = workspace.CurrentCamera
local SPEED = workspace:GetAttribute("CineSpeed") or 1
local START_AT = workspace:GetAttribute("CineStartAt") or 0
local COUNTDOWN = workspace:GetAttribute("Countdown") or 3
local END_T = 49.189

-- Line starts (VO seconds, 16 locked lines)
local L = {0.00, 3.86, 7.60, 9.98, 12.80, 15.90, 19.44, 23.06, 26.10, 28.70, 32.56, 35.34, 38.52, 41.18, 44.14, 46.74}
local STICKY_ON = L[5]    -- "Ravi sticks a dusty reminder note on his"
local BLINK_1S = L[7]     -- "He spots Ravi's padlock blinking one second left"
local SNAP = L[9]         -- "Midnight hits, and Ravi's padlock snaps in half"
local SIREN = L[10]       -- "A spinning red siren screams NOT SECURE overhead"
local WALL_RED = L[11]    -- "Every screen on the monitor wall flashes red"
local BOUNCE = L[12]      -- "Live shoppers bounce off checkout like bricks"
local RAVI_RUN = L[13]    -- "Ravi sprints out of the pantry dropping chips"
local HOLD_NOTE = L[15]   -- "Mia holds up Ravi's yellow sticky note"
local END_CARD = L[16]    -- "Certs expire faster than sticky notes."

local EMERALD = Color3.fromRGB(48, 225, 130)
local YELLOW = Color3.fromRGB(255, 220, 75)
local TEAL = Color3.fromRGB(40, 200, 200)
local CRIMSON = Color3.fromRGB(235, 32, 52)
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
	local p = Instance.new("Part"); p.Name = name or "CertBurst"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false
	p.Transparency = 1; p.Size = V(1, 1, 1); p.Position = pos; p.Parent = fx
	local e = Instance.new("ParticleEmitter"); e.Rate = 0; e.TimeScale = SPEED; e.LightEmission = 0.85
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(color or CRIMSON)
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0)})
	e.Speed = NumberRange.new(5, 12); e.SpreadAngle = Vector2.new(180, 180); e.Lifetime = NumberRange.new(0.4, 0.9); e.Drag = 4
	e.Parent = p; e:Emit(n or 45); Debris:AddItem(p, 4 / SPEED)
end
local fired = {}
local function once(key, fn) if not fired[key] then fired[key] = true; fn() end end

----------------------------------------------------------------- overhead SSL padlocks (BillboardGui)
local PADLOCK = {}
local function makePadlock(n, col)
	local head = C[n]:WaitForChild("Head")
	local bb = Instance.new("BillboardGui"); bb.Name = "SslPadlock"; bb.Adornee = head; bb.Size = UDim2.fromOffset(128, 108)
	bb.StudsOffset = V(0, 2.9, 0); bb.AlwaysOnTop = true; bb.Parent = head

	local shackle = Instance.new("Frame"); shackle.AnchorPoint = Vector2.new(0.5, 0.5); shackle.Position = UDim2.fromScale(0.5, 0.28)
	shackle.Size = UDim2.fromOffset(42, 34); shackle.BackgroundTransparency = 1; shackle.Parent = bb
	Instance.new("UICorner", shackle).CornerRadius = UDim.new(0.5, 0)
	local sst = Instance.new("UIStroke"); sst.Thickness = 6; sst.Color = col; sst.Parent = shackle

	local body = Instance.new("Frame"); body.AnchorPoint = Vector2.new(0.5, 0.5); body.Position = UDim2.fromScale(0.5, 0.58)
	body.Size = UDim2.fromOffset(74, 48); body.BackgroundColor3 = DARK; body.BorderSizePixel = 0; body.Parent = bb
	Instance.new("UICorner", body).CornerRadius = UDim.new(0.22, 0)
	local bst = Instance.new("UIStroke"); bst.Thickness = 5; bst.Color = col; bst.Parent = body

	local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.fromScale(0.92, 0.72); lbl.Position = UDim2.fromScale(0.04, 0.14)
	lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.GothamBlack; lbl.TextScaled = true; lbl.TextColor3 = col; lbl.Text = "SSL OK"; lbl.Parent = body

	local sticky = Instance.new("TextLabel"); sticky.AnchorPoint = Vector2.new(0.5, 0.5); sticky.Position = UDim2.fromScale(0.84, 0.72)
	sticky.Size = UDim2.fromOffset(36, 30); sticky.Rotation = 12; sticky.BackgroundColor3 = YELLOW; sticky.Font = Enum.Font.GothamBlack
	sticky.TextScaled = true; sticky.TextColor3 = DARK; sticky.Text = "RENEW"; sticky.Visible = false; sticky.Parent = bb

	PADLOCK[n] = {gui = bb, shackle = shackle, sstroke = sst, body = body, bstroke = bst, lbl = lbl, sticky = sticky, col = col}
end
makePadlock("Sam", EMERALD)
makePadlock("Leo", EMERALD)
makePadlock("Mia", TEAL)
makePadlock("Ravi", EMERALD)

-- Spinning crimson siren orb + Mia's held sticky note prop in CineFX
local sirenPart = Instance.new("Part"); sirenPart.Name = "NotSecureSiren"; sirenPart.Shape = Enum.PartType.Cylinder; sirenPart.Anchored = true
sirenPart.CanCollide = false; sirenPart.CanQuery = false; sirenPart.Size = V(0.8, 3.2, 3.2); sirenPart.Material = Enum.Material.Neon
sirenPart.Color = CRIMSON; sirenPart.Transparency = 1; sirenPart.Parent = fx

local stickyProp = Instance.new("Part"); stickyProp.Name = "RaviStickyNoteProp"; stickyProp.Anchored = true; stickyProp.CanCollide = false; stickyProp.CanQuery = false
stickyProp.Size = V(1.6, 1.6, 0.1); stickyProp.Material = Enum.Material.SmoothPlastic; stickyProp.Color = YELLOW; stickyProp.Transparency = 1; stickyProp.Parent = fx
local stickySG = Instance.new("SurfaceGui"); stickySG.Face = Enum.NormalId.Front; stickySG.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; stickySG.PixelsPerStud = 60; stickySG.Enabled = false; stickySG.Parent = stickyProp
local stickyTxt = Instance.new("TextLabel"); stickyTxt.Size = UDim2.fromScale(1, 1); stickyTxt.BackgroundColor3 = YELLOW; stickyTxt.Font = Enum.Font.GothamBlack
stickyTxt.TextScaled = true; stickyTxt.TextColor3 = DARK; stickyTxt.Text = "TODO:\nRENEW CERT"; stickyTxt.Parent = stickySG

----------------------------------------------------------------- office props & monitor wall
local MIA_CUBE = workspace:FindFirstChild("Cubicle_Mia", true) or workspace:FindFirstChild("Cubicle_Leo", true)
local SCREEN = MIA_CUBE and MIA_CUBE:FindFirstChild("MonScreen", true)
local CHECKOUT_GUIS = {}
if SCREEN then
	for _, face in ipairs({Enum.NormalId.Front, Enum.NormalId.Back}) do
		local sg = Instance.new("SurfaceGui"); sg.Face = face; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 60; sg.Enabled = false; sg.Parent = SCREEN
		local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundColor3 = DARK; t.Font = Enum.Font.GothamBlack
		t.TextScaled = true; t.TextColor3 = EMERALD; t.Text = "TLS 1.3\nVALID CERT"; t.Parent = sg
		table.insert(CHECKOUT_GUIS, {sg = sg, lbl = t})
	end
end

local STATUS, STATUS_COL, WALL_GUIS = {}, {}, {}
for i = 1, 4 do
	local s = workspace:FindFirstChild("StatusScreen" .. i, true)
	if s and s:IsA("BasePart") then
		table.insert(STATUS, s); STATUS_COL[s] = s.Color
		local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Front; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 50; sg.Enabled = false; sg.Parent = s
		local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundColor3 = Color3.fromRGB(48, 8, 16); t.Font = Enum.Font.GothamBlack
		t.TextScaled = true; t.TextColor3 = Color3.fromRGB(255, 115, 125); t.Text = "NOT SECURE\nCERT EXPIRED"; t.Parent = sg
		table.insert(WALL_GUIS, sg)
	end
end

local wallFallback = Instance.new("Part"); wallFallback.Name = "ExpiredCertWallProp"; wallFallback.Anchored = true; wallFallback.CanCollide = false
wallFallback.Size = V(10, 5, 0.4); wallFallback.Position = V(-12, 8, -16); wallFallback.Color = CRIMSON; wallFallback.Material = Enum.Material.Neon
wallFallback.Transparency = 1; wallFallback.Parent = fx
local wallSG = Instance.new("SurfaceGui"); wallSG.Face = Enum.NormalId.Front; wallSG.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; wallSG.PixelsPerStud = 45; wallSG.Enabled = false; wallSG.Parent = wallFallback
local wallLbl = Instance.new("TextLabel"); wallLbl.Size = UDim2.fromScale(1, 1); wallLbl.BackgroundColor3 = Color3.fromRGB(46, 8, 16); wallLbl.Font = Enum.Font.GothamBlack
wallLbl.TextScaled = true; wallLbl.TextColor3 = Color3.fromRGB(255, 115, 125); wallLbl.Text = "NOT SECURE  |  ERR_CERT_DATE_INVALID"; wallLbl.Parent = wallSG

----------------------------------------------------------------- GUI (9:16 stage, centred)
local gui = Instance.new("ScreenGui"); gui.IgnoreGuiInset = true; gui.ResetOnSpawn = false; gui.DisplayOrder = 10
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; gui.Parent = player.PlayerGui

local flash = Instance.new("Frame"); flash.Size = UDim2.fromScale(1, 1); flash.BackgroundColor3 = CRIMSON; flash.BackgroundTransparency = 1
flash.BorderSizePixel = 0; flash.ZIndex = 1; flash.Parent = gui

local card = Instance.new("Frame"); card.Size = UDim2.fromScale(1, 1); card.BackgroundColor3 = Color3.new(0, 0, 0); card.BackgroundTransparency = 1
card.BorderSizePixel = 0; card.ZIndex = 2; card.Parent = gui

local stage = Instance.new("Frame"); stage.AnchorPoint = Vector2.new(0.5, 0.5); stage.Position = UDim2.fromScale(0.5, 0.5)
stage.Size = UDim2.fromScale(1, 1); stage.BackgroundTransparency = 1; stage.ZIndex = 3; stage.Parent = gui
local ar = Instance.new("UIAspectRatioConstraint"); ar.AspectRatio = 9 / 16; ar.Parent = stage

local endLabel = Instance.new("TextLabel"); endLabel.Size = UDim2.fromScale(0.9, 0.2); endLabel.Position = UDim2.fromScale(0.05, 0.2); endLabel.BackgroundTransparency = 1
endLabel.Font = Enum.Font.GothamBlack; endLabel.TextScaled = true; endLabel.TextColor3 = Color3.new(1, 1, 1); endLabel.Text = "CERTS EXPIRE FASTER THAN STICKY NOTES."; endLabel.Visible = false; endLabel.Parent = stage

local banner = Instance.new("TextLabel"); banner.AnchorPoint = Vector2.new(0.5, 0); banner.Position = UDim2.fromScale(0.5, 0.08); banner.Size = UDim2.fromScale(0.84, 0.07)
banner.BackgroundColor3 = CRIMSON; banner.Font = Enum.Font.GothamBlack; banner.TextScaled = true; banner.TextColor3 = Color3.new(1, 1, 1); banner.Text = "NOT SECURE — 00:00"; banner.Visible = false; banner.Parent = stage
Instance.new("UICorner", banner).CornerRadius = UDim.new(0.2, 0)

local clockTag = Instance.new("TextLabel"); clockTag.AnchorPoint = Vector2.new(0.5, 0.5); clockTag.Position = UDim2.fromScale(0.5, 0.22); clockTag.Size = UDim2.fromScale(0.68, 0.07)
clockTag.BackgroundColor3 = DARK; clockTag.Font = Enum.Font.GothamBlack; clockTag.TextScaled = true; clockTag.TextColor3 = YELLOW
clockTag.Text = "11:59:59 PM"; clockTag.Visible = false; clockTag.Parent = stage
Instance.new("UICorner", clockTag).CornerRadius = UDim.new(0.2, 0)

local black = Instance.new("Frame"); black.Size = UDim2.fromScale(1, 1); black.BackgroundColor3 = Color3.new(0, 0, 0); black.BorderSizePixel = 0; black.ZIndex = 10; black.Visible = false; black.Parent = gui
local cd = Instance.new("TextLabel"); cd.Size = UDim2.fromScale(1, 0.25); cd.Position = UDim2.fromScale(0, 0.375); cd.BackgroundTransparency = 1; cd.Font = Enum.Font.GothamBlack
cd.TextScaled = true; cd.TextColor3 = Color3.new(1, 1, 1); cd.Text = ""; cd.Parent = black

----------------------------------------------------------------- state (pure functions of t)
local function padlockState(t)
	local snapped = t >= SNAP
	local blink = (math.sin(t * 18) > 0)
	for _, n in ipairs(ALL) do
		local p = PADLOCK[n]
		if n == "Ravi" then
			p.sticky.Visible = t >= STICKY_ON and not snapped
			if snapped then
				local spin = (t >= SIREN) and math.sin((t - SIREN) * 14) * 12 or 0
				p.body.Rotation = spin
				p.shackle.Position = UDim2.fromScale(0.5, 0.14)
				p.shackle.Rotation = -28
				p.bstroke.Color = CRIMSON
				p.sstroke.Color = CRIMSON
				p.lbl.Text = "NOT SECURE"
				p.lbl.TextColor3 = CRIMSON
			elseif t >= BLINK_1S then
				local col = blink and YELLOW or CRIMSON
				p.bstroke.Color = col
				p.sstroke.Color = col
				p.lbl.Text = "1s LEFT"
				p.lbl.TextColor3 = col
			else
				p.bstroke.Color = EMERALD
				p.sstroke.Color = EMERALD
				p.lbl.Text = "SSL OK"
				p.lbl.TextColor3 = EMERALD
			end
		else
			p.bstroke.Color = p.col
			p.sstroke.Color = p.col
			p.lbl.Text = (n == "Sam" and "AUTO" or "VALID")
			p.lbl.TextColor3 = p.col
		end
	end

	local sirenActive = t >= SIREN and t < END_CARD
	sirenPart.Transparency = sirenActive and (0.15 + 0.25 * math.sin(t * 18) ^ 2) or 1
	if sirenActive then
		local rp = headPos("Ravi") + V(0, 3.6, 0)
		sirenPart.CFrame = CFrame.new(rp) * CFrame.Angles(0, t * 7, math.rad(90))
	end
end

local function events(t)
	padlockState(t)
	local raviSprint = smooth((t - RAVI_RUN) / 1.7)
	local raviX = (t < RAVI_RUN) and 30 or lerp(30, -14, raviSprint)
	local raviZ = (t < RAVI_RUN) and -20 or lerp(-20, -4, raviSprint)

	put("Sam", -16, -10, 180)
	put("Leo", 24, -18, 180)
	put("Mia", -24, 10, 180)
	put("Ravi", raviX, raviZ, (t >= RAVI_RUN and raviSprint < 1) and -90 or 180)

	local alarmOn = t >= WALL_RED and t < END_CARD
	for _, item in ipairs(CHECKOUT_GUIS) do
		item.sg.Enabled = t >= L[3] and t < END_CARD
		if t >= BOUNCE then
			item.lbl.Text = "SHOPPERS\nBLOCKED!"
			item.lbl.TextColor3 = CRIMSON
		elseif t >= SNAP then
			item.lbl.Text = "NOT SECURE\n00:00"
			item.lbl.TextColor3 = CRIMSON
		else
			item.lbl.Text = "TLS 1.3\nVALID CERT"
			item.lbl.TextColor3 = EMERALD
		end
	end

	local noteHeld = t >= HOLD_NOTE and t < END_CARD
	stickyProp.Transparency = noteHeld and 0 or 1
	stickySG.Enabled = noteHeld
	if noteHeld then
		stickyProp.CFrame = CFrame.new(headPos("Mia") + V(1.6, -0.5, 2.2)) * CFrame.Angles(0, math.rad(15), math.rad(-8))
	end

	for _, s in ipairs(STATUS) do s.Color = alarmOn and CRIMSON or STATUS_COL[s] end
	for _, sg in ipairs(WALL_GUIS) do sg.Enabled = alarmOn end
	wallFallback.Transparency = (#STATUS == 0 and alarmOn) and 0.15 or 1
	wallSG.Enabled = (#STATUS == 0 and alarmOn)

	flash.BackgroundTransparency = (t >= SIREN and t < END_CARD) and (0.7 + 0.22 * math.sin((t - SIREN) * 11) ^ 2) or 1
	clockTag.Visible = t >= L[6] and t < SNAP
	banner.Visible = t >= SIREN and t < END_CARD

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
	cam.CFrame = camPath(V(-24, 10, 18), V(-18, 8, 12), V(-16, 4, -6), V(-16, 4, -6), smooth(lt / d))
end)
shot(L[3], function() play("Mia", "idle") end, function(t, lt, d)
	local hp = headPos("Mia")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(-3.8, 1.4, 8.5), hp + V(-2.2, 1.5, 5.8), hp + V(0, 1.1, 0), hp + V(0, 1.3, 0), smooth(lt / d))
end)
shot(L[4], function() play("Sam", "idle") end, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 50
	cam.CFrame = camPath(hp + V(4.5, 1.4, 8.5), hp + V(2.8, 1.6, 6), hp + V(0, 1.1, 0), hp + V(0, 1.3, 0), smooth(lt / d))
end)
shot(L[5], function() play("Ravi", "idle") end, function(t, lt, d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 48
	cam.CFrame = camPath(rp + V(4.5, 1.6, 8), rp + V(2.8, 1.8, 5.5), rp + V(0, 1.6, 0), rp + V(0, 1.9, 0), smooth(lt / d))
end)
shot(L[6], function() play("Leo", "idle") end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 52
	cam.CFrame = camPath(hp + V(-5, 1.4, 8.5), hp + V(-3.2, 1.5, 6), hp + V(0, 0.9, 0), hp + V(0, 1.1, 0), smooth(lt / d))
end)
shot(L[7], function() play("Leo", "point") end, function(t, lt, d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 46
	cam.CFrame = camPath(rp + V(3.5, 1.8, 7.5), rp + V(2.0, 2.0, 5.0), rp + V(0, 2.0, 0), rp + V(0, 2.2, 0), smooth(lt / d))
end)
shot(L[8], function() play("Leo", "idle") end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(5.2, 1.3, 4.5), hp + V(3.8, 1.4, 3.2), hp + V(0, 1.0, 0), hp + V(0, 1.1, 0), smooth(lt / d))
end)
shot(L[9], idleAll, function(t, lt, d)
	local rp = headPos("Ravi")
	local amp = 0.25 * (1 - smooth(lt / 0.7))
	cam.FieldOfView = 50
	cam.CFrame = shake(camPath(rp + V(4.2, 1.8, 7.5), rp + V(2.6, 2.2, 5.2), rp + V(0, 1.8, 0), rp + V(0, 2.1, 0), smooth(lt / d)), amp, t)
	if t >= SNAP then once("padlock_snap", function() burst(rp + V(0, 2.9, 0), 50, CRIMSON, "PadlockSnapBurst") end) end
end)
shot(L[10], idleAll, function(t, lt, d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 52
	cam.CFrame = camPath(rp + V(-4, 2.2, 9), rp + V(-2.5, 2.6, 7), rp + V(0, 2.4, 0), rp + V(0, 2.6, 0), smooth(lt / d))
	if t >= SIREN then once("siren_burst", function() burst(rp + V(0, 3.6, 0), 40, CRIMSON, "SirenAlarmBurst") end) end
end)
shot(L[11], idleAll, function(t, lt, d)
	local a = lerp(-0.45, 0.45, smooth(lt / d))
	cam.FieldOfView = 62
	cam.CFrame = look(V(-12, 4, -6) + V(math.sin(a) * 44, 14, math.cos(a) * 44), V(-12, 6, -14))
end)
shot(L[12], idleAll, function(t, lt, d)
	local mp = SCREEN and SCREEN.Position or headPos("Mia") + V(0, 0, -3)
	cam.FieldOfView = 48
	cam.CFrame = camPath(mp + V(6, 2, 10), mp + V(4, 1.5, 7.5), mp, mp, smooth(lt / d))
end)
shot(L[13], function() play("Ravi", "walk") end, function(t, lt, d)
	local rp = headPos("Ravi")
	play("Ravi", lt < 1.7 and "walk" or "idle")
	cam.FieldOfView = 54
	cam.CFrame = look(rp + V(4, 1.8, 10), rp + V(0, 0.6, 0))
end)
shot(L[14], function() play("Ravi", "point") end, function(t, lt, d)
	local rp = headPos("Ravi")
	local sp = headPos("Sam")
	cam.FieldOfView = 52
	cam.CFrame = camPath(rp + V(5, 1.4, 8), sp + V(3, 1.4, 8), sp + V(0, 1, 0), sp + V(0, 1.2, 0), smooth(lt / d))
end)
shot(L[15], function() play("Mia", "point") end, function(t, lt, d)
	local hp = headPos("Mia")
	cam.FieldOfView = 46
	cam.CFrame = camPath(hp + V(4.2, 1.1, 7.2), hp + V(2.8, 1.2, 5.2), hp + V(0.6, 0.4, 0.8), hp + V(0.8, 0.4, 1.0), smooth(lt / d))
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
