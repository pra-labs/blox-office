-- Ep29 "The Midnight Cert" cinematic (v2: office_base_v2.rbxl, LocalScript in StarterPlayer.StarterPlayerScripts)
-- Zones: server_room (primary), pantry (secondary) | Lighting Preset: alert_red
-- Overhead device: Floating SSL padlock seal (emerald green when valid; spinning crimson NOT SECURE siren on expiry).
-- Pure function of t = voiceover seconds. Workspace attributes: CineStartAt, Countdown, CineSpeed.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local Lighting = game:GetService("Lighting")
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
local CRIMSON = Color3.fromRGB(235, 36, 56)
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

----------------------------------------------------------------- v2 lighting & V2DepthOfField (alert_red)
local function ensureEffect(className, name)
	local ex = Lighting:FindFirstChild(name)
	if not ex then ex = Instance.new(className); ex.Name = name; ex.Parent = Lighting end
	return ex
end

pcall(function() Lighting.Technology = Enum.Technology.Future end)
Lighting.ClockTime = 21.0
Lighting.Brightness = 1.6
Lighting.ExposureCompensation = -0.05
Lighting.Ambient = Color3.fromRGB(120, 42, 42)
Lighting.OutdoorAmbient = Color3.fromRGB(60, 20, 25)
local v2Bloom = ensureEffect("BloomEffect", "V2Bloom")
v2Bloom.Intensity = 0.55
local v2CC = ensureEffect("ColorCorrectionEffect", "V2ColorCorrection")
v2CC.TintColor = Color3.fromRGB(255, 196, 196)
local v2Dof = ensureEffect("DepthOfFieldEffect", "V2DepthOfField")
v2Dof.Enabled = true
local function setDof(focusDist, radius, farInt, nearInt)
	v2Dof.FocusDistance = focusDist
	v2Dof.InFocusRadius = radius
	v2Dof.FarIntensity = farInt
	v2Dof.NearIntensity = nearInt or 0
end
setDof(18, 10, 0.30, 0)

----------------------------------------------------------------- world + cast
local castF = workspace:WaitForChild("Cast")
local officeV2 = workspace:FindFirstChild("OfficeV2")
local officeBase = workspace:FindFirstChild("OfficeBase")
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
if officeV2 then
	for _, d in ipairs(officeV2:GetDescendants()) do
		if d:IsA("BasePart") and d.Name == "Floor" then table.insert(walk, d) end
	end
end
if officeBase and officeBase:FindFirstChild("Floor") then table.insert(walk, officeBase.Floor) end
rpG.FilterDescendantsInstances = walk
local function groundAt(x, z)
	if #walk == 0 then return 0 end
	local r = workspace:Raycast(V(x, 80, z), V(0, -200, 0), rpG)
	return r and r.Position.Y or 0
end

local HIP = {}
for n, m in pairs(C) do local h = m:FindFirstChildOfClass("Humanoid"); HIP[n] = h.HipHeight + m.HumanoidRootPart.Size.Y / 2 end
local function put(n, x, z, yaw)
	C[n]:PivotTo(CFrame.new(x, groundAt(x, z) + HIP[n], z) * CFrame.Angles(0, math.rad(yaw or 0), 0))
end
local function headPos(n) return C[n].Head.Position end

----------------------------------------------------------------- animation (pose_helpers)
local ANIM = {
	idle = "rbxassetid://507766388",
	walk = "rbxassetid://913402848",
	point = "rbxassetid://507770453",
	pointing = "rbxassetid://507770453",
	typing = "rbxassetid://507766388",
	sipping_coffee = "rbxassetid://507766388",
	facepalm = "rbxassetid://507766388",
	shocked_recoil = "rbxassetid://507770453",
}
local cache, tracks = {}, {}
local function track(n, key)
	cache[n] = cache[n] or {}
	if not cache[n][key] then
		local a = Instance.new("Animation"); a.AnimationId = ANIM[key] or ANIM.idle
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

----------------------------------------------------------------- fx (runtime Workspace.CineFX)
local oldFx = workspace:FindFirstChild("CineFX")
if oldFx then oldFx:Destroy() end
local fx = Instance.new("Folder"); fx.Name = "CineFX"; fx.Parent = workspace

local function burst(pos, n, color, name)
	local p = Instance.new("Part"); p.Name = name or "CertBurst"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false
	p.Transparency = 1; p.Size = V(1, 1, 1); p.Position = pos; p.Parent = fx
	local e = Instance.new("ParticleEmitter"); e.Rate = 0; e.TimeScale = SPEED; e.LightEmission = 0.85
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(color or CRIMSON)
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0)})
	e.Speed = NumberRange.new(5, 12); e.SpreadAngle = Vector2.new(180, 180); e.Lifetime = NumberRange.new(0.45, 0.95); e.Drag = 4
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
	lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.GothamBlack; lbl.TextScaled = true; TextWrapped = true; lbl.TextColor3 = col; lbl.Text = "SSL OK"; lbl.Parent = body

	local sticky = Instance.new("TextLabel"); sticky.AnchorPoint = Vector2.new(0.5, 0.5); sticky.Position = UDim2.fromScale(0.84, 0.72)
	sticky.Size = UDim2.fromOffset(36, 30); sticky.Rotation = 12; sticky.BackgroundColor3 = YELLOW; sticky.Font = Enum.Font.GothamBlack
	sticky.TextScaled = true; TextWrapped = true; sticky.TextColor3 = DARK; sticky.Text = "RENEW"; sticky.Visible = false; sticky.Parent = bb

	PADLOCK[n] = {gui = bb, shackle = shackle, sstroke = sst, body = body, bstroke = bst, lbl = lbl, sticky = sticky, col = col}
end
makePadlock("Sam", EMERALD)
makePadlock("Leo", EMERALD)
makePadlock("Mia", TEAL)
makePadlock("Ravi", EMERALD)

local sirenPart = Instance.new("Part"); sirenPart.Name = "NotSecureSiren"; sirenPart.Shape = Enum.PartType.Cylinder; sirenPart.Anchored = true
sirenPart.CanCollide = false; sirenPart.CanQuery = false; sirenPart.Size = V(0.8, 3.2, 3.2); sirenPart.Material = Enum.Material.Neon
sirenPart.Color = CRIMSON; sirenPart.Transparency = 1; sirenPart.Parent = fx

local stickyProp = Instance.new("Part"); stickyProp.Name = "RaviStickyNoteProp"; stickyProp.Anchored = true; stickyProp.CanCollide = false; stickyProp.CanQuery = false
stickyProp.Size = V(1.6, 1.6, 0.1); stickyProp.Material = Enum.Material.SmoothPlastic; stickyProp.Color = YELLOW; stickyProp.Transparency = 1; stickyProp.Parent = fx
local stickySG = Instance.new("SurfaceGui"); stickySG.Face = Enum.NormalId.Front; stickySG.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; stickySG.PixelsPerStud = 60; stickySG.Enabled = false; stickySG.Parent = stickyProp
local stickyTxt = Instance.new("TextLabel"); stickyTxt.Size = UDim2.fromScale(1, 1); stickyTxt.BackgroundColor3 = YELLOW; stickyTxt.Font = Enum.Font.GothamBlack
stickyTxt.TextScaled = true; TextWrapped = true; stickyTxt.TextColor3 = DARK; stickyTxt.Text = "TODO:\nRENEW CERT"; stickyTxt.Parent = stickySG

----------------------------------------------------------------- office props & monitor wall (server_room enclosed shell)
local MIA_CUBE = workspace:FindFirstChild("Cubicle_Mia", true) or workspace:FindFirstChild("Cubicle_Leo", true)
local SCREEN = MIA_CUBE and MIA_CUBE:FindFirstChild("MonScreen", true)
local CHECKOUT_GUIS = {}
if SCREEN then
	for _, face in ipairs({Enum.NormalId.Front, Enum.NormalId.Back}) do
		local sg = Instance.new("SurfaceGui"); sg.Face = face; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 60; sg.Enabled = false; sg.Parent = SCREEN
		local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundColor3 = DARK; t.Font = Enum.Font.GothamBlack
		t.TextScaled = true; TextWrapped = true; t.TextColor3 = EMERALD; t.Text = "TLS 1.3\nVALID CERT"; t.Parent = sg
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
		t.TextScaled = true; TextWrapped = true; t.TextColor3 = Color3.fromRGB(255, 115, 125); t.Text = "NOT SECURE\nCERT EXPIRED"; t.Parent = sg
		table.insert(WALL_GUIS, sg)
	end
end

local wallFallback = Instance.new("Part"); wallFallback.Name = "ExpiredCertWallProp"; wallFallback.Anchored = true; wallFallback.CanCollide = false; wallFallback.CanQuery = false
wallFallback.Size = V(10, 5, 0.4); wallFallback.Position = V(42, 6.2, -14); wallFallback.Color = CRIMSON; wallFallback.Material = Enum.Material.Neon
wallFallback.Transparency = 1; wallFallback.Parent = fx
local wallSG = Instance.new("SurfaceGui"); wallSG.Face = Enum.NormalId.Front; wallSG.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; wallSG.PixelsPerStud = 45; wallSG.Enabled = false; wallSG.Parent = wallFallback
local wallLbl = Instance.new("TextLabel"); wallLbl.Size = UDim2.fromScale(1, 1); wallLbl.BackgroundColor3 = Color3.fromRGB(46, 8, 16); wallLbl.Font = Enum.Font.GothamBlack
wallLbl.TextScaled = true; TextWrapped = true; wallLbl.TextColor3 = Color3.fromRGB(255, 115, 125); wallLbl.Text = "NOT SECURE  |  ERR_CERT_DATE_INVALID"; wallLbl.Parent = wallSG

----------------------------------------------------------------- GUI (9:16 stage, upper-middle end-card safe band)
local gui = Instance.new("ScreenGui"); gui.IgnoreGuiInset = true; gui.ResetOnSpawn = false; gui.DisplayOrder = 10
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; gui.Parent = player.PlayerGui

local flash = Instance.new("Frame"); flash.Size = UDim2.fromScale(1, 1); flash.BackgroundColor3 = CRIMSON; flash.BackgroundTransparency = 1
flash.BorderSizePixel = 0; flash.ZIndex = 1; flash.Parent = gui

local card = Instance.new("Frame"); card.Size = UDim2.fromScale(1, 1); card.BackgroundColor3 = Color3.new(0, 0, 0); card.BackgroundTransparency = 1
card.BorderSizePixel = 0; card.ZIndex = 2; card.Parent = gui

local stage = Instance.new("Frame"); stage.AnchorPoint = Vector2.new(0.5, 0.5); stage.Position = UDim2.fromScale(0.5, 0.5)
stage.Size = UDim2.fromScale(1, 1); stage.BackgroundTransparency = 1; stage.ZIndex = 3; stage.Parent = gui
local ar = Instance.new("UIAspectRatioConstraint"); ar.AspectRatio = 9 / 16; ar.Parent = stage

local endLabel = Instance.new("TextLabel"); endLabel.Size = UDim2.fromScale(0.84, 0.2); endLabel.Position = UDim2.fromScale(0.08, 0.22); endLabel.BackgroundTransparency = 1
endLabel.Font = Enum.Font.GothamBlack; endLabel.TextScaled = true; TextWrapped = true; endLabel.TextColor3 = Color3.new(1, 1, 1); endLabel.Text = "CERTS EXPIRE FASTER THAN STICKY NOTES."; endLabel.Visible = false; endLabel.Parent = stage

local banner = Instance.new("TextLabel"); banner.AnchorPoint = Vector2.new(0.5, 0); banner.Position = UDim2.fromScale(0.5, 0.08); banner.Size = UDim2.fromScale(0.84, 0.07)
banner.BackgroundColor3 = CRIMSON; banner.Font = Enum.Font.GothamBlack; banner.TextScaled = true; TextWrapped = true; banner.TextColor3 = Color3.new(1, 1, 1); banner.Text = "NOT SECURE — 00:00"; banner.Visible = false; banner.Parent = stage
Instance.new("UICorner", banner).CornerRadius = UDim.new(0.2, 0)

local clockTag = Instance.new("TextLabel"); clockTag.AnchorPoint = Vector2.new(0.5, 0.5); clockTag.Position = UDim2.fromScale(0.5, 0.22); clockTag.Size = UDim2.fromScale(0.68, 0.07)
clockTag.BackgroundColor3 = DARK; clockTag.Font = Enum.Font.GothamBlack; clockTag.TextScaled = true; TextWrapped = true; clockTag.TextColor3 = YELLOW
clockTag.Text = "11:59:59 PM"; clockTag.Visible = false; clockTag.Parent = stage
Instance.new("UICorner", clockTag).CornerRadius = UDim.new(0.2, 0)

local black = Instance.new("Frame"); black.Size = UDim2.fromScale(1, 1); black.BackgroundColor3 = Color3.new(0, 0, 0); black.BorderSizePixel = 0; black.ZIndex = 10; black.Visible = false; black.Parent = gui
local cd = Instance.new("TextLabel"); cd.Size = UDim2.fromScale(1, 0.25); cd.Position = UDim2.fromScale(0, 0.375); cd.BackgroundTransparency = 1; cd.Font = Enum.Font.GothamBlack
cd.TextScaled = true; TextWrapped = true; cd.TextColor3 = Color3.new(1, 1, 1); cd.Text = ""; cd.Parent = black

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
				p.bstroke.Color = CRIMSON; p.sstroke.Color = CRIMSON
				p.lbl.Text = "NOT SECURE"; p.lbl.TextColor3 = CRIMSON
			elseif t >= BLINK_1S then
				local col = blink and YELLOW or CRIMSON
				p.bstroke.Color = col; p.sstroke.Color = col
				p.lbl.Text = "1s LEFT"; p.lbl.TextColor3 = col
			else
				p.bstroke.Color = EMERALD; p.sstroke.Color = EMERALD
				p.lbl.Text = "SSL OK"; p.lbl.TextColor3 = EMERALD
			end
		else
			p.bstroke.Color = p.col; p.sstroke.Color = p.col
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
	-- Exact office_v2_zones.json cast_slots (server_room primary + pantry secondary)
	local raviSprint = smooth((t - RAVI_RUN) / 1.7)
	local raviX = (t < RAVI_RUN) and 6 or lerp(6, 45, raviSprint)
	local raviZ = (t < RAVI_RUN) and 36 or lerp(36, 6, raviSprint)

	put("Sam", 40, -2, 0)
	put("Leo", 4, 30, 0)
	put("Mia", 39, 6, 180)
	put("Ravi", raviX, raviZ, (t >= RAVI_RUN and raviSprint < 1) and -60 or 180)

	padlockState(t)

	local alarmOn = t >= WALL_RED and t < END_CARD
	for _, item in ipairs(CHECKOUT_GUIS) do
		item.sg.Enabled = t >= L[3] and t < END_CARD
		if t >= BOUNCE then
			item.lbl.Text = "SHOPPERS\nBLOCKED!"; item.lbl.TextColor3 = CRIMSON
		elseif t >= SNAP then
			item.lbl.Text = "NOT SECURE\n00:00"; item.lbl.TextColor3 = CRIMSON
		else
			item.lbl.Text = "TLS 1.3\nVALID CERT"; item.lbl.TextColor3 = EMERALD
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

----------------------------------------------------------------- SHOTS (7 tight 9:16 v2 shots)
local shots = {}
local function shot(t0, enter, update) table.insert(shots, {t0 = t0, enter = enter, update = update}) end

-- Shot 1: 01_HOOK (L1-L4) server_room.wide -> server_room.aisle_push
shot(L[1], function()
	play("Sam", "typing"); play("Mia", "typing"); play("Leo", "idle"); play("Ravi", "idle")
end, function(t, lt, d)
	local u = smooth(lt / d)
	cam.FieldOfView = lerp(54, 48, u)
	cam.CFrame = camPath(V(42, 5.8, 12), V(42, 4.8, 6), V(42, 4.2, -6), V(42, 4.6, -12), u)
	setDof(lerp(18, 10, u), 10, 0.30)
end)

-- Shot 2: 02_RULE (L5-L8) pantry.wide -> pantry.reaction_cu (Ravi sticky note, Leo snacks, 1s left)
shot(L[5], function()
	play("Leo", "sipping_coffee"); play("Ravi", "idle")
end, function(t, lt, d)
	local u = smooth(lt / d)
	if t >= BLINK_1S then play("Leo", "pointing") end
	cam.FieldOfView = lerp(52, 46, u)
	cam.CFrame = camPath(V(-12, 6.0, 41), V(6, 5.0, 31), V(4, 4.2, 30), V(6, 4.2, 36), u)
	setDof(lerp(18, 7, u), 6, 0.38)
end)

-- Shot 3: 03_INCITING (L9-L10) pantry.reaction_cu -> pantry.table_chat (midnight snap + siren)
shot(L[9], function()
	play("Ravi", "shocked_recoil")
end, function(t, lt, d)
	local rp = headPos("Ravi")
	if t >= SNAP then once("padlock_snap", function() burst(rp + V(0, 2.9, 0), 50, CRIMSON, "PadlockSnapBurst") end) end
	if t >= SIREN then once("siren_burst", function() burst(rp + V(0, 3.6, 0), 40, CRIMSON, "SirenAlarmBurst") end) end
	local u = smooth(lt / d)
	local amp = 0.24 * (1 - smooth(lt / 0.7))
	cam.FieldOfView = lerp(48, 52, u)
	cam.CFrame = shake(camPath(V(6, 5.0, 31), V(-10, 4.8, 36), V(6, 4.6, 36), V(6, 4.6, 36), u), amp, t)
	setDof(lerp(7, 16, u), 7, 0.36)
end)

-- Shot 4: 04_ESCALATE (L11-L12) server_room.aisle_push -> server_room.rack_closeup
shot(L[11], function()
	play("Sam", "facepalm"); play("Mia", "shocked_recoil")
end, function(t, lt, d)
	local u = smooth(lt / d)
	cam.FieldOfView = lerp(56, 48, u)
	cam.CFrame = camPath(V(42, 4.8, 6), V(36, 4.8, -2), V(42, 4.6, -12), V(48, 4.6, -6), u)
	setDof(lerp(14, 10, u), 8, 0.34)
end)

-- Shot 5: 05_CLIMAX_A (L13-L14) server_room.low_hero -> server_room.wide (Ravi sprints in)
shot(L[13], function()
	play("Ravi", "walk"); play("Sam", "facepalm")
end, function(t, lt, d)
	local u = smooth(lt / d)
	if lt >= 1.7 then play("Ravi", "pointing") end
	cam.FieldOfView = 52
	cam.CFrame = camPath(V(42, 2.8, 10), V(42, 5.8, 12), V(42, 5.2, -6), V(42, 4.2, -2), u)
	setDof(lerp(11, 15, u), 8, 0.32)
end)

-- Shot 6: 05_CLIMAX_B (L15) server_room.rack_closeup -> Mia holding Ravi's sticky note
shot(L[15], function()
	play("Mia", "pointing")
end, function(t, lt, d)
	local u = smooth(lt / d)
	cam.FieldOfView = 46
	cam.CFrame = camPath(V(36, 4.8, -2), V(39, 4.8, 1), V(39, 4.4, 6), V(39, 4.4, 6), u)
	setDof(7.5, 5, 0.42)
end)

-- Shot 7: 06_ENDCARD (L16) server_room.wide centered lockoff
shot(L[16], function()
	for _, n in ipairs(ALL) do play(n, "idle") end
end, function(t, lt, d)
	local u = smooth(lt / d)
	cam.FieldOfView = 54
	cam.CFrame = camPath(V(42, 5.8, 12), V(42, 7.0, 16), V(42, 4.2, -6), V(42, 4.2, -6), u)
	setDof(20, 14, 0.30)
end)

----------------------------------------------------------------- main loop
table.sort(shots, function(a, b) return a.t0 < b.t0 end)
cam.CameraType = Enum.CameraType.Scriptable
cam.FieldOfView = 54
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
