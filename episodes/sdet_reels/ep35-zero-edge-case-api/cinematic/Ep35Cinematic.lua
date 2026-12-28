-- Ep35 "The Negative Discount API" cinematic (LocalScript in StarterPlayer.StarterPlayerScripts)
-- Base map: base-map/office_base_v2.rbxl | Zones: dev_floor (primary), pantry (secondary) | Preset: normal
-- Overhead device: Floating glowing boundary arch (BoundaryArchBeacon) — solid steel when validated or shatters into coin rain.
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
local END_T = 53.178

-- Line starts (VO seconds, 16 locked lines from preview/vo_timing.json)
local L = {0.00, 3.46, 7.18, 10.66, 13.36, 17.00, 20.26, 23.76, 27.24, 31.20, 35.10, 38.02, 41.20, 44.18, 48.06, 51.16}
local RAVI_SHIPS = L[4]  -- "Ravi ships our coupon service in one hour."
local SOAP_BUBBLE = L[6] -- "His boundary arch looks thin as soap bubbles."
local SEND_MINUS = L[9]  -- "I open my API tool sending minus five hundred."
local ARCH_POPS = L[10]  -- "Instantly, Ravi's bubble arch pops into gold coins."
local STORE_PAYS = L[11] -- "On the monitor wall, our store pays customers."
local COFFEE_FRZ = L[13] -- "Ravi freezes mid-sip beside the coffee machine."
local SERVER_LIM = L[15] -- "I enforce strict server limits on every field."
local END_CARD = L[16]   -- "Never trust raw client inputs."

local STEEL = Color3.fromRGB(165, 198, 235)
local BUBBLE = Color3.fromRGB(140, 235, 255)
local GOLD = Color3.fromRGB(255, 204, 48)
local RED = Color3.fromRGB(242, 48, 62)
local GREEN = Color3.fromRGB(78, 235, 145)
local DARK = Color3.fromRGB(24, 28, 38)
local ALL = {"Sam", "Leo", "Mia", "Ravi"}

pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false) end)
local char = player.Character or player.CharacterAdded:Wait()
char:WaitForChild("HumanoidRootPart").Anchored = true
char:PivotTo(CFrame.new(0, -400, 400))

----------------------------------------------------------------- v2 lighting + V2DepthOfField (normal)
local function ensureEffect(cls, name)
	local ex = Lighting:FindFirstChild(name)
	if not ex then
		ex = Instance.new(cls)
		ex.Name = name
		ex.Parent = Lighting
	end
	return ex
end

Lighting.ClockTime = 14.5
Lighting.Brightness = 2.4
Lighting.ExposureCompensation = 0.1
Lighting.Ambient = Color3.fromRGB(90, 96, 110)
Lighting.OutdoorAmbient = Color3.fromRGB(110, 120, 140)

local v2Bloom = ensureEffect("BloomEffect", "V2Bloom")
v2Bloom.Intensity = 0.25
local v2CC = ensureEffect("ColorCorrectionEffect", "V2ColorCorrection")
v2CC.TintColor = Color3.fromRGB(255, 252, 246)
local v2Dof = ensureEffect("DepthOfFieldEffect", "V2DepthOfField")
v2Dof.Enabled = true
v2Dof.NearIntensity = 0.0

local function setDof(focusDist, inFocusRadius, farIntensity)
	v2Dof.FocusDistance = focusDist
	v2Dof.InFocusRadius = inFocusRadius
	v2Dof.FarIntensity = farIntensity or 0.22
end

----------------------------------------------------------------- helpers
local function clamp01(x) return math.clamp(x, 0, 1) end
local function smooth(x) x = clamp01(x) return x * x * (3 - 2 * x) end
local function easeOut(x) x = clamp01(x) return 1 - (1 - x) ^ 3 end
local function lerp(a, b, u) return a + (b - a) * u end
local function V(x, y, z) return Vector3.new(x, y, z) end
local function look(from, at) return CFrame.lookAt(from, at) end
local function camPath(p0, p1, a0, a1, u) return look(p0:Lerp(p1, u), a0:Lerp(a1, u)) end

----------------------------------------------------------------- world + cast (office_v2_zones.json)
local castF = workspace:WaitForChild("Cast")
local officeBase = workspace:FindFirstChild("OfficeBase")
local officeV2 = workspace:FindFirstChild("OfficeV2")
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
if officeBase and officeBase:FindFirstChild("Floor") then table.insert(walk, officeBase.Floor) end
if officeV2 then
	for _, d in ipairs(officeV2:GetDescendants()) do
		if d:IsA("BasePart") and d.Name == "Floor" then table.insert(walk, d) end
	end
end
rpG.FilterDescendantsInstances = walk
local function groundAt(x, z)
	if #walk == 0 then return 0 end
	local r = workspace:Raycast(V(x, 80, z), V(0, -200, 0), rpG)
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

----------------------------------------------------------------- pose_helpers
local ANIM = {
	idle = "rbxassetid://507766388",
	walk = "rbxassetid://913402848",
	point = "rbxassetid://507770453",
	typing = "rbxassetid://507766388",
	sipping_coffee = "rbxassetid://507766388",
	facepalm = "rbxassetid://507766388",
	shocked_recoil = "rbxassetid://507766388",
	pointing = "rbxassetid://507770453",
}
local cache, tracks = {}, {}
local function track(n, key)
	cache[n] = cache[n] or {}
	local id = ANIM[key] or ANIM.idle
	if not cache[n][id] then
		local a = Instance.new("Animation"); a.AnimationId = id
		local h = C[n]:FindFirstChildOfClass("Humanoid")
		local animator = h:FindFirstChildOfClass("Animator")
		if not animator then animator = Instance.new("Animator"); animator.Parent = h end
		local tr = animator:LoadAnimation(a); tr.Looped = true; cache[n][id] = tr
	end
	return cache[n][id]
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
	for n in pairs(C) do track(n, "idle"); track(n, "walk"); track(n, "pointing") end
end

----------------------------------------------------------------- runtime CineFX props
local fx = Instance.new("Folder"); fx.Name = "CineFX"; fx.Parent = workspace
local function burst(pos, n, color, name)
	local p = Instance.new("Part"); p.Name = name; p.Anchored = true; p.CanCollide = false; p.CanQuery = false
	p.Transparency = 1; p.Size = V(1, 1, 1); p.Position = pos; p.Parent = fx
	local e = Instance.new("ParticleEmitter"); e.Rate = 0; e.TimeScale = SPEED; e.LightEmission = 0.85
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(color or GOLD)
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.45), NumberSequenceKeypoint.new(1, 0)})
	e.Speed = NumberRange.new(6, 15); e.SpreadAngle = Vector2.new(180, 180); e.Lifetime = NumberRange.new(0.5, 1.1); e.Drag = 3
	e.Parent = p; e:Emit(n or 65); Debris:AddItem(p, 4 / SPEED)
end
local fired = {}
local function once(key, fn) if not fired[key] then fired[key] = true; fn() end end

-- BoundaryArchBeacon BillboardGui
local ARCH = {}
local function makeArch(n, col)
	local head = C[n]:WaitForChild("Head")
	local bb = Instance.new("BillboardGui"); bb.Name = "BoundaryArchBeacon"; bb.Adornee = head
	bb.Size = UDim2.fromOffset(136, 88); bb.StudsOffset = V(0, 3.0, 0); bb.AlwaysOnTop = true; bb.Parent = head

	local frame = Instance.new("Frame"); frame.AnchorPoint = Vector2.new(0.5, 0.5); frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.Size = UDim2.fromOffset(112, 64); frame.BackgroundColor3 = DARK; frame.BorderSizePixel = 0; frame.Parent = bb
	Instance.new("UICorner", frame).CornerRadius = UDim.new(0.45, 0)
	local st = Instance.new("UIStroke"); st.Thickness = 5; st.Color = col; st.Parent = frame

	local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.fromScale(0.92, 0.8); lbl.Position = UDim2.fromScale(0.04, 0.1)
	lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.GothamBlack; lbl.TextScaled = true; TextWrapped = true; lbl.TextColor3 = col; lbl.Text = "STEEL OK"; lbl.Parent = frame

	ARCH[n] = {gui = bb, frame = frame, stroke = st, lbl = lbl, col = col}
end
makeArch("Sam", STEEL)
makeArch("Leo", STEEL)
makeArch("Mia", STEEL)
makeArch("Ravi", STEEL)

-- Minus500TerminalProp near Mia [-10, 4.4, 3.5]
local termProp = Instance.new("Part"); termProp.Name = "Minus500TerminalProp"; termProp.Anchored = true; termProp.CanCollide = false
termProp.Size = V(3.6, 2.2, 0.25); termProp.Position = V(-10, 4.6, 3.2); termProp.Color = DARK
termProp.Material = Enum.Material.SmoothPlastic; termProp.Transparency = 1; termProp.Parent = fx
local termSG = Instance.new("SurfaceGui"); termSG.Face = Enum.NormalId.Back; termSG.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
termSG.PixelsPerStud = 55; termSG.Enabled = false; termSG.Parent = termProp
local termLbl = Instance.new("TextLabel"); termLbl.Size = UDim2.fromScale(1, 1); termLbl.BackgroundColor3 = DARK
termLbl.Font = Enum.Font.GothamBlack; termLbl.TextScaled = true; TextWrapped = true; termLbl.TextColor3 = RED; termLbl.Text = "POST /coupon\ncode: -500"; termLbl.Parent = termSG

-- CoffeeMachineProp in pantry near EspressoCounter [0, 3.8, 24.5]
local coffeeProp = Instance.new("Part"); coffeeProp.Name = "CoffeeMachineProp"; coffeeProp.Anchored = true; coffeeProp.CanCollide = false
coffeeProp.Size = V(2.0, 2.4, 1.8); coffeeProp.Position = V(0, 4.2, 24.5); coffeeProp.Color = Color3.fromRGB(48, 52, 60)
coffeeProp.Material = Enum.Material.Metal; coffeeProp.Transparency = 0.05; coffeeProp.Parent = fx

-- WalletDrainWallProp on dev_floor monitor wall [0, 5.2, -12]
local wallProp = Instance.new("Part"); wallProp.Name = "WalletDrainWallProp"; wallProp.Anchored = true; wallProp.CanCollide = false
wallProp.Size = V(10, 4.8, 0.35); wallProp.Position = V(0, 5.2, -12); wallProp.Color = DARK
wallProp.Material = Enum.Material.SmoothPlastic; wallProp.Transparency = 0.08; wallProp.Parent = fx
local wallSG = Instance.new("SurfaceGui"); wallSG.Face = Enum.NormalId.Front; wallSG.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
wallSG.PixelsPerStud = 48; wallSG.Enabled = true; wallSG.Parent = wallProp
local wallLbl = Instance.new("TextLabel"); wallLbl.Size = UDim2.fromScale(1, 1); wallLbl.BackgroundColor3 = DARK
wallLbl.Font = Enum.Font.GothamBlack; wallLbl.TextScaled = true; TextWrapped = true; wallLbl.TextColor3 = STEEL; wallLbl.Text = "WALLET: $50,000"; wallLbl.Parent = wallSG

----------------------------------------------------------------- GUI (9:16 stage + upper-middle end-card safe band)
local gui = Instance.new("ScreenGui"); gui.IgnoreGuiInset = true; gui.ResetOnSpawn = false; gui.DisplayOrder = 10
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; gui.Parent = player.PlayerGui

local card = Instance.new("Frame"); card.Size = UDim2.fromScale(1, 1); card.BackgroundColor3 = Color3.new(0, 0, 0); card.BackgroundTransparency = 1
card.BorderSizePixel = 0; card.ZIndex = 2; card.Parent = gui

local stage = Instance.new("Frame"); stage.AnchorPoint = Vector2.new(0.5, 0.5); stage.Position = UDim2.fromScale(0.5, 0.5)
stage.Size = UDim2.fromScale(1, 1); stage.BackgroundTransparency = 1; stage.ZIndex = 3; stage.Parent = gui
local ar = Instance.new("UIAspectRatioConstraint"); ar.AspectRatio = 9 / 16; ar.Parent = stage

local endLabel = Instance.new("TextLabel")
endLabel.AnchorPoint = Vector2.new(0.5, 0.5); endLabel.Position = UDim2.fromScale(0.5, 0.24); endLabel.Size = UDim2.fromScale(0.88, 0.16)
endLabel.BackgroundTransparency = 1; endLabel.Font = Enum.Font.GothamBlack; endLabel.TextScaled = true; TextWrapped = true
endLabel.TextColor3 = Color3.new(1, 1, 1); endLabel.Text = "NEVER TRUST RAW CLIENT INPUTS."; endLabel.Visible = false; endLabel.Parent = stage

local banner = Instance.new("TextLabel"); banner.AnchorPoint = Vector2.new(0.5, 0); banner.Position = UDim2.fromScale(0.5, 0.08); banner.Size = UDim2.fromScale(0.84, 0.07)
banner.BackgroundColor3 = RED; banner.Font = Enum.Font.GothamBlack; banner.TextScaled = true; TextWrapped = true; banner.TextColor3 = Color3.new(1, 1, 1)
banner.Text = "DISCOUNT: -$500 (WALLET DRAIN)"; banner.Visible = false; banner.Parent = stage
Instance.new("UICorner", banner).CornerRadius = UDim.new(0.2, 0)

local black = Instance.new("Frame"); black.Size = UDim2.fromScale(1, 1); black.BackgroundColor3 = Color3.new(0, 0, 0); black.BorderSizePixel = 0; black.ZIndex = 10; black.Visible = false; black.Parent = gui
local cd = Instance.new("TextLabel"); cd.Size = UDim2.fromScale(1, 0.25); cd.Position = UDim2.fromScale(0, 0.375); cd.BackgroundTransparency = 1; cd.Font = Enum.Font.GothamBlack
cd.TextScaled = true; TextWrapped = true; cd.TextColor3 = Color3.new(1, 1, 1); cd.Text = ""; cd.Parent = black

----------------------------------------------------------------- state (pure function of t)
local function updateArches(t)
	for _, n in ipairs(ALL) do
		local a = ARCH[n]
		if n == "Ravi" then
			if t >= SERVER_LIM then
				a.stroke.Color = GREEN; a.lbl.TextColor3 = GREEN; a.lbl.Text = "SERVER OK"
				a.stroke.Thickness = 6
			elseif t >= ARCH_POPS then
				a.stroke.Color = GOLD; a.lbl.TextColor3 = RED; a.lbl.Text = "POPPED!"
				a.stroke.Thickness = 3
			elseif t >= RAVI_SHIPS then
				a.stroke.Color = BUBBLE; a.lbl.TextColor3 = BUBBLE
				a.lbl.Text = (t >= SOAP_BUBBLE) and "BUBBLE!" or "NO CHECKS"
				a.stroke.Thickness = 2
			else
				a.stroke.Color = STEEL; a.lbl.TextColor3 = STEEL; a.lbl.Text = "STEEL OK"
				a.stroke.Thickness = 5
			end
		elseif n == "Mia" then
			a.stroke.Color = (t >= SERVER_LIM) and GREEN or STEEL
			a.lbl.TextColor3 = a.stroke.Color
			a.lbl.Text = (t >= SERVER_LIM) and "LOCKED!" or "TEST -1"
		else
			a.stroke.Color = (t >= STORE_PAYS and t < SERVER_LIM) and RED or STEEL
			a.lbl.TextColor3 = a.stroke.Color; a.lbl.Text = "STEEL OK"
		end
	end
end

local function events(t)
	updateArches(t)

	put("Sam", -10, -4, 0)
	put("Leo", 10, -4, 0)
	put("Mia", -10, 6, 180)
	if t >= COFFEE_FRZ and t < SERVER_LIM then
		put("Ravi", 2, 29, 0) -- beside CoffeeMachineProp in pantry
	else
		put("Ravi", 10, 6, 180)
	end

	local termOn = t >= SEND_MINUS and t < STORE_PAYS
	termProp.Transparency = termOn and 0.08 or 1
	termSG.Enabled = termOn

	if t >= SERVER_LIM then
		wallLbl.Text = "SERVER LIMITS:\nREJECTED (-500)"; wallLbl.TextColor3 = GREEN
	elseif t >= STORE_PAYS then
		local drain = math.floor(lerp(50000, -12400, clamp01((t - STORE_PAYS) / 7.5)))
		wallLbl.Text = string.format("PAYING CUSTOMERS!\nWALLET: $%d", drain)
		wallLbl.TextColor3 = RED
	else
		wallLbl.Text = "COUPON API:\nWAITING"; wallLbl.TextColor3 = STEEL
	end

	banner.Visible = (t >= ARCH_POPS and t < SERVER_LIM)
	card.BackgroundTransparency = t >= END_CARD and (1 - 0.88 * easeOut((t - END_CARD) / 0.5)) or 1
	endLabel.Visible = t >= END_CARD
end

----------------------------------------------------------------- 7 SHOTS (exact office_v2_zones.json coordinates + V2DepthOfField)
local shots = {}
local function shot(t0, enter, update) table.insert(shots, {t0 = t0, enter = enter, update = update}) end

-- Shot 1: 01_HOOK (dev_floor.wide [0,7.5,20] -> [0,6.2,14], look_at [0,4.2,-4])
shot(L[1], function()
	play("Sam", "typing"); play("Leo", "idle"); play("Mia", "typing"); play("Ravi", "typing")
end, function(t, lt, d)
	local u = smooth(lt / d)
	cam.FieldOfView = lerp(54, 50, u)
	cam.CFrame = camPath(V(-10, 5.8, 17), V(-10, 5.8, 17), V(-10, 5.3, 6), V(-10, 5.3, 6), u)
	setDof(lerp(24, 18, u), 14, 0.22)
end)

-- Shot 2: 02_RULE (dev_floor.medium_leo [10,5.2,6] -> [6,4.8,12], look_at Ravi)
shot(L[4], function()
	play("Ravi", "typing")
end, function(t, lt, d)
	local u = smooth(lt / d)
	local rp = headPos("Ravi")
	cam.FieldOfView = lerp(48, 44, u)
	cam.CFrame = camPath(V(10, 5.2, 14), V(6, 4.8, 12), rp + V(0, 0.8, 0), rp + V(0, 1.2, 0), u)
	setDof(9, 6, 0.34)
end)

-- Shot 3: 03_INCITING (Leo leaning -> Mia sending -500 on Minus500TerminalProp)
shot(L[7], function()
	play("Leo", "pointing"); play("Ravi", "idle"); play("Mia", "typing")
end, function(t, lt, d)
	cam.FieldOfView = 46
	if t < SEND_MINUS then
		cam.CFrame = camPath(V(-10, 5.2, 6), V(4, 5.0, 2), V(10, 4.4, -4), V(10, 4.4, 6), smooth(lt / 6.0))
		setDof(12, 7, 0.30)
	else
		local mp = headPos("Mia")
		cam.CFrame = camPath(V(-4, 4.8, 12), V(-7, 4.8, 10), mp + V(0, 0.6, 0), V(-10, 4.6, 3.2), smooth((t - SEND_MINUS) / 3.0))
		setDof(8, 5, 0.38)
	end
end)

-- Shot 4: 04_ESCALATE_A (GoldCoinRainBurst -> WalletDrainWallProp)
shot(L[10], function()
	play("Ravi", "shocked_recoil"); play("Sam", "facepalm")
end, function(t, lt, d)
	local u = smooth(lt / d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 52
	cam.CFrame = camPath(V(6, 4.8, 12), V(0, 4.8, -1), rp + V(0, 1.2, 0), V(0, 5.2, -12), u)
	setDof(lerp(11, 16, u), 8, 0.28)
	if t >= ARCH_POPS then once("coin_rain", function() burst(rp + V(0, 3.0, 0), 70, GOLD, "GoldCoinRainBurst") end) end
end)

-- Shot 5: 04_ESCALATE_B (pantry.espresso_counter [0,4.8,39] -> pantry.reaction_cu [6,5.0,31])
shot(L[13], function()
	play("Ravi", "sipping_coffee")
end, function(t, lt, d)
	local u = smooth(lt / d)
	cam.FieldOfView = 44
	cam.CFrame = camPath(V(0, 4.8, 39), V(6, 5.0, 31), V(2, 4.4, 29), V(2, 4.6, 29), u)
	setDof(7, 5, 0.40)
end)

-- Shot 6: 05_CLIMAX (Mia locking strict server limits)
shot(L[15], function()
	play("Mia", "pointing")
end, function(t, lt, d)
	local u = smooth(lt / d)
	local mp = headPos("Mia")
	cam.FieldOfView = 46
	cam.CFrame = camPath(V(-10, 5.2, 12), V(-6, 4.9, 12), mp + V(0, 0.8, 0), mp + V(0, 1.1, 0), u)
	setDof(8, 6, 0.35)
	if t >= SERVER_LIM then once("server_lock", function() burst(mp + V(0, 3.0, 0), 55, GREEN, "ServerLockBurst") end) end
end)

-- Shot 7: 06_ENDCARD (dev_floor.wide centered lockoff, upper-middle safe band)
shot(L[16], function()
	for _, n in ipairs(ALL) do play(n, "idle") end
end, function(t, lt, d)
	local u = smooth(lt / d)
	cam.FieldOfView = 54
	cam.CFrame = camPath(V(-10, 5.8, 17), V(0, 8.2, 22), V(-10, 5.3, 6), V(-10, 5.3, 6), u)
	setDof(24, 16, 0.22)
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
	local d = math.max(0.05, (shots[i + 1] and shots[i + 1].t0 or END_T) - s.t0)
	s.update(t, t - s.t0, d)
end)
