-- Ep24 "The Midnight Cert Bomb" cinematic (v2 — OfficeV2 enclosed zones + V2DepthOfField)
-- Primary zone: server_room | Secondary zone: pantry | Lighting preset: alert_red
-- Pure function of t = voiceover seconds. Workspace attributes: CineStartAt, Countdown, CineSpeed.
-- Timings: line starts & END_T from staging-packs/ep24-midnight-cert-bomb/preview/vo_timing.json.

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
local function shake(cf, amp, t, f) f = f or 22 return cf * CFrame.new(nz(t * f) * amp, nz(t * f + 40) * amp, 0) end
local function camPath(p0, p1, a0, a1, u) return look(p0:Lerp(p1, u), a0:Lerp(a1, u)) end

----------------------------------------------------------------- v2 lighting preset ("alert_red") + V2DepthOfField
pcall(function() Lighting.Technology = Enum.Technology.Future end)
Lighting.ClockTime = 21.0
Lighting.Brightness = 1.6
Lighting.ExposureCompensation = -0.05
Lighting.Ambient = Color3.fromRGB(120, 42, 42)
Lighting.OutdoorAmbient = Color3.fromRGB(60, 20, 25)

local bloom = Lighting:FindFirstChild("V2Bloom") or Instance.new("BloomEffect", Lighting)
bloom.Name = "V2Bloom"; bloom.Intensity = 0.55; bloom.Size = 24; bloom.Threshold = 1.6

local cc = Lighting:FindFirstChild("V2ColorCorrection") or Instance.new("ColorCorrectionEffect", Lighting)
cc.Name = "V2ColorCorrection"; cc.TintColor = Color3.fromRGB(255, 196, 196)

local dof = Lighting:FindFirstChild("V2DepthOfField")
if not dof then
	dof = Instance.new("DepthOfFieldEffect")
	dof.Name = "V2DepthOfField"
	dof.Parent = Lighting
end
dof.Enabled = true
dof.FocusDistance = 14
dof.InFocusRadius = 10
dof.FarIntensity = 0.30
dof.NearIntensity = 0.0

local function setDof(targetPos, radius, farInt, nearInt)
	local dist = math.clamp((cam.CFrame.Position - targetPos).Magnitude, 3, 90)
	dof.FocusDistance = lerp(dof.FocusDistance, dist, 0.28)
	dof.InFocusRadius = lerp(dof.InFocusRadius, radius or 10, 0.25)
	dof.FarIntensity = lerp(dof.FarIntensity, farInt or 0.30, 0.25)
	dof.NearIntensity = lerp(dof.NearIntensity, nearInt or 0.0, 0.25)
end

----------------------------------------------------------------- world + cast (OfficeV2 zones)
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
for _, root in ipairs({officeV2, officeBase}) do
	if root then
		pcall(function()
			for _, d in ipairs(root:GetDescendants()) do
				if d.Name == "BugCounter" then d:Destroy() end
			end
		end)
	end
end

local rpG = RaycastParams.new(); rpG.FilterType = Enum.RaycastFilterType.Include
local walk = {}
for _, root in ipairs({officeV2, officeBase}) do
	if root then
		for _, d in ipairs(root:GetDescendants()) do
			if d:IsA("BasePart") and d.Name == "Floor" then
				table.insert(walk, d)
			end
		end
	end
end
rpG.FilterDescendantsInstances = walk
local function groundAt(x, z)
	local r = workspace:Raycast(V(x, 12, z), V(0, -40, 0), rpG)
	return r and r.Position.Y or 0
end

local HIP = {}
for n, m in pairs(C) do
	local h = m:FindFirstChildOfClass("Humanoid")
	HIP[n] = h.HipHeight + m.HumanoidRootPart.Size.Y / 2
end
local function put(n, x, z, yaw)
	C[n]:PivotTo(CFrame.new(x, groundAt(x, z) + HIP[n], z) * CFrame.Angles(0, math.rad(yaw or 0), 0))
end
local function headPos(n) return C[n].Head.Position end

----------------------------------------------------------------- animation (v2 pose_helpers)
local ANIM = {
	idle = "rbxassetid://507766388",
	walk = "rbxassetid://913402848",
	pointing = "rbxassetid://507770453",
	typing = "rbxassetid://2506281703",
	sipping_coffee = "rbxassetid://507770239",
	facepalm = "rbxassetid://507770677",
	shocked_recoil = "rbxassetid://507770818",
}
local cache, tracks = {}, {}
local function track(n, key)
	cache[n] = cache[n] or {}
	if not cache[n][key] then
		local ok, tr = pcall(function()
			local a = Instance.new("Animation"); a.AnimationId = ANIM[key] or ANIM.idle
			local h = C[n]:FindFirstChildOfClass("Humanoid")
			local animator = h:FindFirstChildOfClass("Animator") or Instance.new("Animator", h)
			local t = animator:LoadAnimation(a); t.Looped = true
			return t
		end)
		if ok then cache[n][key] = tr end
	end
	return cache[n][key]
end
local function play(n, key, speed)
	key = ANIM[key] and key or "idle"
	local cur = tracks[n]
	if cur and cur.key == key then return end
	if cur and cur.tr then pcall(function() cur.tr:Stop(0.15) end) end
	local tr = track(n, key)
	if tr then
		pcall(function() tr:Play(0.15); tr:AdjustSpeed((speed or 1) * SPEED) end)
		tracks[n] = {key = key, tr = tr}
	end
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
	local old = head:FindFirstChild("PadlockTimer"); if old then old:Destroy() end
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

----------------------------------------------------------------- runtime CineFX props (OfficeV2 pantry fridge + server_room warning wall)
local existingFridge = workspace:FindFirstChild("Fridge", true)
local fridge = Instance.new("Part"); fridge.Name = "FridgeProp"; fridge.Anchored = true; fridge.CanCollide = false; fridge.CanQuery = false
fridge.Size = V(4.0, 7.5, 3.5); fridge.Position = V(14, groundAt(14, 24.5) + 3.75, 24.5)
fridge.Material = Enum.Material.Metal; fridge.Color = Color3.fromRGB(205, 212, 220); fridge.Transparency = existingFridge and 1 or 0; fridge.Parent = fx
local fridgeLine = Instance.new("Part"); fridgeLine.Name = "FridgeDoorSeam"; fridgeLine.Anchored = true; fridgeLine.CanCollide = false; fridgeLine.CanQuery = false
fridgeLine.Size = V(4.05, 0.14, 3.55); fridgeLine.Position = fridge.Position + V(0, 1.1, 0)
fridgeLine.Material = Enum.Material.Metal; fridgeLine.Color = Color3.fromRGB(110, 120, 130); fridgeLine.Transparency = existingFridge and 1 or 0; fridgeLine.Parent = fx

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
skullWall.Size = V(11, 5.5, 0.4); skullWall.Position = V(42, 7.5, -14); skullWall.Color = CRIMSON; skullWall.Material = Enum.Material.Neon
skullWall.Transparency = 1; skullWall.Parent = fx
local skullSG = Instance.new("SurfaceGui"); skullSG.Face = Enum.NormalId.Front; skullSG.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; skullSG.PixelsPerStud = 45; skullSG.Enabled = false; skullSG.Parent = skullWall
local skullLbl = Instance.new("TextLabel"); skullLbl.Size = UDim2.fromScale(1, 1); skullLbl.BackgroundColor3 = Color3.fromRGB(38, 6, 12); skullLbl.Font = Enum.Font.GothamBlack
skullLbl.TextScaled = true; skullLbl.TextColor3 = Color3.fromRGB(255, 105, 115); skullLbl.Text = "[!] CERT EXPIRED 0d\nERR_CERT_DATE_INVALID"; skullLbl.Parent = skullSG

----------------------------------------------------------------- GUI (9:16 stage, upper-middle end-card safe band)
local gui = Instance.new("ScreenGui"); gui.IgnoreGuiInset = true; gui.ResetOnSpawn = false; gui.DisplayOrder = 10
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; gui.Parent = player.PlayerGui

local flash = Instance.new("Frame"); flash.Size = UDim2.fromScale(1, 1); flash.BackgroundColor3 = RED; flash.BackgroundTransparency = 1
flash.BorderSizePixel = 0; flash.ZIndex = 1; flash.Parent = gui

local card = Instance.new("Frame"); card.Size = UDim2.fromScale(1, 1); card.BackgroundColor3 = Color3.new(0, 0, 0); card.BackgroundTransparency = 1
card.BorderSizePixel = 0; card.ZIndex = 2; card.Parent = gui

local stage = Instance.new("Frame"); stage.AnchorPoint = Vector2.new(0.5, 0.5); stage.Position = UDim2.fromScale(0.5, 0.5)
stage.Size = UDim2.fromScale(1, 1); stage.BackgroundTransparency = 1; stage.ZIndex = 3; stage.Parent = gui
local ar = Instance.new("UIAspectRatioConstraint"); ar.AspectRatio = 9 / 16; ar.Parent = stage

local endLabel = Instance.new("TextLabel"); endLabel.Size = UDim2.fromScale(0.90, 0.20); endLabel.Position = UDim2.fromScale(0.05, 0.20); endLabel.BackgroundTransparency = 1
endLabel.Font = Enum.Font.GothamBlack; endLabel.TextScaled = true; endLabel.TextWrapped = true; endLabel.TextColor3 = Color3.new(1, 1, 1)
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
		p.gui.Enabled = t < END_CARD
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
	local peekU = (t >= PEEK_FRIDGE) and smooth((t - PEEK_FRIDGE) / 1.2) or 0
	-- Exact office_v2_zones.json cast_slots: Sam, Leo, Mia in server_room; Ravi in pantry near Fridge
	put("Sam", 40, -2, 0)
	put("Leo", 44, -2, 0)
	put("Mia", 39, 6, 180)
	put("Ravi", lerp(6, 11.5, peekU), lerp(36, 27.0, peekU), lerp(180, 145, peekU))

	-- Poses synced to narration
	if t >= CERTBOT_FIX then
		play("Mia", "typing")
		play("Sam", "idle")
		play("Leo", "idle")
		play("Ravi", "idle")
	elseif t >= MUTED_CRON then
		play("Mia", "pointing")
		play("Ravi", "shocked_recoil")
		play("Sam", "facepalm")
		play("Leo", "shocked_recoil")
	elseif t >= SHATTER then
		play("Sam", "facepalm")
		play("Leo", "shocked_recoil")
		play("Ravi", "shocked_recoil")
		play("Mia", "typing")
	elseif t >= L[4] and t < RAVI_PAUSED then
		play("Mia", "pointing")
		play("Sam", "typing")
		play("Leo", "typing")
		play("Ravi", "idle")
	else
		play("Sam", "typing")
		play("Leo", "typing")
		play("Mia", "typing")
		play("Ravi", "idle")
	end

	if t >= SHATTER then once("cert_shatter", function() burst(headPos("Leo") + V(0, 3, 0), 60, RED, "CertShatterBurst") end) end
	if t >= SKULL_WALL then once("skull_wall", function() burst(skullWall.Position, 55, RED, "SkullWallBurst") end) end
	if t >= CERTBOT_FIX then once("certbot_fix", function() burst(headPos("Mia") + V(0, 3, 0), 55, EMERALD, "CertRenewBurst") end) end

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
	skullWall.Transparency = wallAlert and 0.15 or 1
	skullSG.Enabled = wallAlert

	flash.BackgroundTransparency = (t >= SHATTER and t < CERTBOT_FIX) and (0.7 + 0.2 * math.sin((t - SHATTER) * 10) ^ 2) or 1
	banner.Visible = (t >= OUTAGE and t < CERTBOT_FIX) and t < END_CARD
	badge.Visible = t >= CERTBOT_FIX and t < END_CARD

	card.BackgroundTransparency = t >= END_CARD and (1 - 0.88 * easeOut((t - END_CARD) / 0.5)) or 1
	endLabel.Visible = t >= END_CARD
end

----------------------------------------------------------------- 8 TIGHT 9:16 SHOTS (office_v2_zones.json anchors + V2DepthOfField)
local shots = {}
local function shot(t0, enter, update) table.insert(shots, {t0 = t0, enter = enter, update = update}) end
local function noop() end

-- 01_HOOK: server_room.wide slow push down aisle
shot(L[1], noop, function(t, lt, d)
	cam.FieldOfView = 54
	cam.CFrame = camPath(V(42, 5.8, 12), V(42, 5.4, 8), V(42, 4.2, -6), V(42, 4.2, -6), smooth(lt / d))
	setDof(V(42, 4.2, -6), 14, 0.24, 0)
end)

-- 02_RULE (9.52): server_room.rack_closeup (Mia) -> pantry.espresso_counter (Ravi)
shot(9.52, noop, function(t, lt, d)
	cam.FieldOfView = 48
	if t < L[5] then
		cam.CFrame = camPath(V(36, 4.8, 12), V(38, 4.9, 10), headPos("Mia"), headPos("Mia"), smooth((t - 9.52) / (L[5] - 9.52)))
		setDof(headPos("Mia"), 7, 0.34, 0)
	else
		cam.CFrame = camPath(V(0, 4.8, 39), V(2, 4.9, 41), V(0, 4.2, 26), headPos("Ravi"), smooth((t - L[5]) / (19.04 - L[5])))
		setDof(headPos("Ravi"), 7, 0.34, 0)
	end
end)

-- 03_INCITING (19.04): pantry.reaction_cu (Ravi timer -> 0d) -> server_room.aisle_push (Leo demo)
shot(19.04, noop, function(t, lt, d)
	cam.FieldOfView = 46
	if t < DEMO_START then
		cam.CFrame = camPath(V(6, 5.0, 31), V(6, 5.2, 32), headPos("Ravi") + V(0, 1.4, 0), headPos("Ravi") + V(0, 1.8, 0), smooth((t - 19.04) / (DEMO_START - 19.04)))
		setDof(headPos("Ravi") + V(0, 1.6, 0), 6, 0.36, 0)
	else
		cam.CFrame = camPath(V(42, 4.8, 6), V(43.5, 4.8, 3.5), V(42, 4.6, -12), headPos("Leo"), smooth((t - DEMO_START) / (SHATTER - DEMO_START)))
		setDof(headPos("Leo"), 6, 0.36, 0)
	end
end)

-- 04_SHATTER (26.96): server_room.low_hero + trauma shake as padlocks shatter
shot(SHATTER, noop, function(t, lt, d)
	local amp = 0.24 * (1 - smooth(lt / 0.9))
	cam.FieldOfView = 56
	cam.CFrame = shake(camPath(V(42, 2.8, 10), V(42, 4.2, 12), V(42, 5.2, -6), headPos("Leo") + V(-2, 1.2, 0), smooth(lt / d)), amp, t)
	setDof(headPos("Leo"), 8, 0.34, 0)
end)

-- 05_ESCALATE (30.68): server_room.aisle_push onto WarningSkullWallProp
shot(30.68, noop, function(t, lt, d)
	cam.FieldOfView = 52
	cam.CFrame = camPath(V(42, 4.8, 6), V(42, 5.8, 2), V(42, 4.6, -12), skullWall.Position, smooth(lt / d))
	setDof(skullWall.Position, 10, 0.30, 0)
end)

-- 06_CLIMAX (41.26): pantry.wide pushing onto Fridge & Ravi peeking
shot(41.26, noop, function(t, lt, d)
	cam.FieldOfView = 46
	cam.CFrame = camPath(V(-12, 6.0, 41), V(6, 4.8, 33), V(4, 4.2, 30), headPos("Ravi"), smooth(lt / d))
	setDof(headPos("Ravi"), 6, 0.38, 0)
end)

-- 07_CERTBOT_FIX (44.60): server_room.rack_closeup framing Mia running certbot live
shot(MUTED_CRON, noop, function(t, lt, d)
	cam.FieldOfView = 46
	cam.CFrame = camPath(V(36, 4.8, 13), V(38, 4.9, 10.5), headPos("Mia"), headPos("Mia") + V(0, 0.5, 0), smooth(lt / d))
	setDof(headPos("Mia"), 6, 0.36, 0)
end)

-- 08_ENDCARD (50.30): server_room.wide lockoff with upper-middle end card
shot(50.30, noop, function(t, lt, d)
	cam.FieldOfView = 54
	cam.CFrame = camPath(V(42, 5.8, 12), V(42, 6.6, 16), V(42, 4.2, -6), V(42, 4.2, -6), smooth(lt / d))
	setDof(V(42, 4.2, -6), 12, 0.40, 0)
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
