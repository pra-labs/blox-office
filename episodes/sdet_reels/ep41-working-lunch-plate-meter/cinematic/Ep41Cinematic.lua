-- Ep41 "The Working Lunch" cinematic (LocalScript in StarterPlayer.StarterPlayerScripts, office_base_v2)
-- Zones: pantry (primary), dev_floor (secondary) | Lighting Preset: normal
-- Overhead device: floating golden lunch-plate stamina ring above each head (crumbles into grey dust when booked over noon)
-- Pure function of t = voiceover seconds. Workspace attributes: CineStartAt, Countdown, CineSpeed.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local Lighting = game:GetService("Lighting")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer
local cam = workspace.CurrentCamera
cam.FieldOfView = 54
local SPEED = workspace:GetAttribute("CineSpeed") or 1
local START_AT = workspace:GetAttribute("CineStartAt") or 0
local COUNTDOWN = workspace:GetAttribute("Countdown") or 3
local END_T = 47.546

-- Line starts (VO seconds, 16 locked lines from preview/vo_timing.json)
local L = {0.00, 3.78, 7.22, 10.10, 12.88, 15.70, 18.50, 21.48, 25.48, 28.20, 31.48, 34.90, 37.88, 40.64, 43.30, 46.08}
local RAVI_MICRO = L[3]     -- "Ravi defends his beside the pantry microwave."
local WALL_NOON = L[5]      -- "I always block noon on the monitor wall."
local LEO_BOOK = L[6]       -- "Until Wednesday, when Leo booked twelve to one."
local CRUMBLE = L[8]        -- "Instantly, every golden plate crumbled into gray dust."
local SANDWICH = L[9]       -- "Dust rained straight onto Sam's fresh sandwich."
local FORK_MELT = L[10]     -- "Ravi's fork melted overhead like soft wax."
local BURRITO = L[12]       -- "Leo walked in chewing a burrito without guilt."
local MIA_GLARE = L[14]     -- "Mia stared at his burrito, then the wall."
local SHOVE_OUT = L[15]     -- "Three grey plates shoved Leo straight out."
local END_CARD = L[16]      -- "Never book over lunch hour."

local GOLD = Color3.fromRGB(255, 206, 64)
local GREY = Color3.fromRGB(130, 134, 142)
local TEAL = Color3.fromRGB(36, 198, 192)
local RED = Color3.fromRGB(238, 58, 68)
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

----------------------------------------------------------------- v2 lighting (normal preset) & DOF
local function ensureLightEffect(cls, name)
	local ex = Lighting:FindFirstChild(name)
	if not ex then ex = Instance.new(cls); ex.Name = name; ex.Parent = Lighting end
	return ex
end
local v2Dof = ensureLightEffect("DepthOfFieldEffect", "V2DepthOfField")
local v2Bloom = ensureLightEffect("BloomEffect", "V2Bloom")
local v2CC = ensureLightEffect("ColorCorrectionEffect", "V2ColorCorrection")
Lighting.ClockTime = 14.5
Lighting.Brightness = 2.4
Lighting.ExposureCompensation = 0.1
Lighting.Ambient = Color3.fromRGB(90, 96, 110)
Lighting.OutdoorAmbient = Color3.fromRGB(110, 120, 140)
v2CC.TintColor = Color3.fromRGB(255, 252, 246)
v2Bloom.Intensity = 0.25
v2Dof.Enabled = true
v2Dof.NearIntensity = 0

local dofCur = {dist = 18, rad = 10, far = 0.20}
local function setDof(dist, rad, far, alpha)
	local a = alpha or 0.18
	dofCur.dist = lerp(dofCur.dist, dist, a)
	dofCur.rad = lerp(dofCur.rad, rad, a)
	dofCur.far = lerp(dofCur.far, far, a)
	v2Dof.FocusDistance = dofCur.dist
	v2Dof.InFocusRadius = dofCur.rad
	v2Dof.FarIntensity = dofCur.far
end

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
			if d:IsA("BasePart") and d.Name == "Floor" then table.insert(walk, d) end
		end
	end
end
rpG.FilterDescendantsInstances = walk
local function groundAt(x, z)
	if #walk == 0 then return 0 end
	local r = workspace:Raycast(V(x, 40, z), V(0, -100, 0), rpG)
	return r and r.Position.Y or 0
end

local HIP = {}
for n, m in pairs(C) do local h = m:FindFirstChildOfClass("Humanoid"); HIP[n] = h.HipHeight + m.HumanoidRootPart.Size.Y / 2 end
local function put(n, x, z, yaw)
	C[n]:PivotTo(CFrame.new(x, groundAt(x, z) + HIP[n], z) * CFrame.Angles(0, math.rad(yaw or 0), 0))
end
local function headPos(n) return C[n].Head.Position end

----------------------------------------------------------------- pose helpers & animation
local ANIM = {
	idle = "rbxassetid://507766388",
	walk = "rbxassetid://913402848",
	pointing = "rbxassetid://507770453",
	typing = "rbxassetid://507766388",
	sipping_coffee = "rbxassetid://507766388",
	facepalm = "rbxassetid://507770453",
	shocked_recoil = "rbxassetid://507765644",
}
local cache, tracks = {}, {}
local function track(n, key)
	cache[n] = cache[n] or {}
	if not cache[n][key] then
		local a = Instance.new("Animation"); a.AnimationId = ANIM[key] or ANIM.idle
		local h = C[n]:FindFirstChildOfClass("Humanoid")
		local animator = h:FindFirstChildOfClass("Animator"); if not animator then animator = Instance.new("Animator"); animator.Parent = h end
		local tr = animator:LoadAnimation(a); tr.Looped = (key ~= "shocked_recoil"); cache[n][key] = tr
	end
	return cache[n][key]
end
local function play(n, key, speed)
	local cur = tracks[n]
	if cur and cur.key == key then return end
	if cur then cur.tr:Stop(0.12) end
	local tr = track(n, key)
	tr:Play(0.12); tr:AdjustSpeed((speed or 1) * SPEED)
	tracks[n] = {key = key, tr = tr}
end
do for n in pairs(C) do for k in pairs(ANIM) do track(n, k) end end end

----------------------------------------------------------------- Workspace.CineFX runtime props
local oldFx = workspace:FindFirstChild("CineFX"); if oldFx then oldFx:Destroy() end
local fx = Instance.new("Folder"); fx.Name = "CineFX"; fx.Parent = workspace

local function burst(pos, count, color, name)
	local p = Instance.new("Part"); p.Name = name or "LunchBurst"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false
	p.Transparency = 1; p.Size = V(1, 1, 1); p.Position = pos; p.Parent = fx
	local e = Instance.new("ParticleEmitter"); e.Rate = 0; e.TimeScale = SPEED; e.LightEmission = 0.65
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(color or GREY)
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0)})
	e.Speed = NumberRange.new(4, 10); e.SpreadAngle = Vector2.new(180, 180); e.Lifetime = NumberRange.new(0.45, 0.9); e.Drag = 4
	e.Parent = p; e:Emit(count or 40); Debris:AddItem(p, 4 / SPEED)
end
local fired = {}
local function once(key, fn) if not fired[key] then fired[key] = true; fn() end end

-- Overhead LunchPlateGui
local PLATE_GUI = {}
for _, n in ipairs(ALL) do
	local head = C[n]:WaitForChild("Head")
	local bb = Instance.new("BillboardGui"); bb.Name = "LunchPlateGui"; bb.Adornee = head; bb.Size = UDim2.fromOffset(112, 92)
	bb.StudsOffset = V(0, 3.0, 0); bb.AlwaysOnTop = true; bb.Parent = head
	local ring = Instance.new("Frame"); ring.AnchorPoint = Vector2.new(0.5, 0.5); ring.Position = UDim2.fromScale(0.5, 0.5)
	ring.Size = UDim2.fromScale(0.75, 0.85); ring.BackgroundColor3 = GOLD; ring.BackgroundTransparency = 0.15; ring.BorderSizePixel = 0; ring.Parent = bb
	Instance.new("UICorner", ring).CornerRadius = UDim.new(1, 0)
	local st = Instance.new("UIStroke"); st.Thickness = 4; st.Color = Color3.new(1, 1, 1); st.Parent = ring
	local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.fromScale(0.84, 0.55); lbl.Position = UDim2.fromScale(0.05, 0.22)
	lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.GothamBlack; lbl.TextScaled = true; lbl.TextColor3 = Color3.fromRGB(36, 26, 8)
	lbl.Text = "12:00"; lbl.Parent = ring
	PLATE_GUI[n] = {gui = bb, ring = ring, stroke = st, lbl = lbl}
end

-- Pantry & DevFloor physical props
local micro = Instance.new("Part"); micro.Name = "PantryMicrowaveProp"; micro.Anchored = true; micro.CanCollide = false
micro.Size = V(2.4, 1.5, 1.6); micro.Position = V(5, 4.2, 24.5); micro.Color = Color3.fromRGB(220, 224, 232)
micro.Material = Enum.Material.Metal; micro.Parent = fx

local sandwich = Instance.new("Part"); sandwich.Name = "SamSandwichProp"; sandwich.Anchored = true; sandwich.CanCollide = false
sandwich.Size = V(1.3, 0.55, 1.1); sandwich.Position = V(-4, 3.6, 27); sandwich.Color = Color3.fromRGB(226, 184, 118)
sandwich.Material = Enum.Material.SmoothPlastic; sandwich.Parent = fx

local fork = Instance.new("Part"); fork.Name = "MeltingForkProp"; fork.Anchored = true; fork.CanCollide = false
fork.Size = V(0.35, 2.2, 0.35); fork.Material = Enum.Material.Neon; fork.Color = GOLD; fork.Transparency = 1; fork.Parent = fx

local burrito = Instance.new("Part"); burrito.Name = "BurritoProp"; burrito.Anchored = true; burrito.CanCollide = false
burrito.Size = V(0.65, 0.65, 1.6); burrito.Color = Color3.fromRGB(234, 198, 130); burrito.Material = Enum.Material.SmoothPlastic
burrito.Transparency = 1; burrito.Parent = fx

local wallProp = Instance.new("Part"); wallProp.Name = "MonitorNoonBlockProp"; wallProp.Anchored = true; wallProp.CanCollide = false
wallProp.Size = V(10, 5, 0.35); wallProp.Position = V(0, 6.2, -13); wallProp.Color = Color3.fromRGB(24, 28, 36)
wallProp.Material = Enum.Material.SmoothPlastic; wallProp.Parent = fx
local wallSG = Instance.new("SurfaceGui"); wallSG.Face = Enum.NormalId.Front; wallSG.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
wallSG.PixelsPerStud = 48; wallSG.Parent = wallProp
local wallLbl = Instance.new("TextLabel"); wallLbl.Size = UDim2.fromScale(1, 1); wallLbl.BackgroundColor3 = Color3.fromRGB(26, 24, 16)
wallLbl.Font = Enum.Font.GothamBlack; wallLbl.TextScaled = true; wallLbl.TextColor3 = GOLD; wallLbl.Text = "12:00 - 13:00\nLUNCH BLOCKED"; wallLbl.Parent = wallSG

----------------------------------------------------------------- GUI (9:16 stage, upper-middle safe end card)
local gui = Instance.new("ScreenGui"); gui.IgnoreGuiInset = true; gui.ResetOnSpawn = false; gui.DisplayOrder = 10
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; gui.Parent = player.PlayerGui

local card = Instance.new("Frame"); card.Size = UDim2.fromScale(1, 1); card.BackgroundColor3 = Color3.new(0, 0, 0); card.BackgroundTransparency = 1
card.BorderSizePixel = 0; card.ZIndex = 2; card.Parent = gui

local stage = Instance.new("Frame"); stage.AnchorPoint = Vector2.new(0.5, 0.5); stage.Position = UDim2.fromScale(0.5, 0.5)
stage.Size = UDim2.fromScale(1, 1); stage.BackgroundTransparency = 1; stage.ZIndex = 3; stage.Parent = gui
local ar = Instance.new("UIAspectRatioConstraint"); ar.AspectRatio = 9 / 16; ar.Parent = stage

local endLabel = Instance.new("TextLabel"); endLabel.Size = UDim2.fromScale(0.88, 0.22); endLabel.Position = UDim2.fromScale(0.06, 0.20)
endLabel.BackgroundTransparency = 1; endLabel.Font = Enum.Font.GothamBlack; endLabel.TextScaled = true; endLabel.TextWrapped = true
endLabel.TextColor3 = Color3.new(1, 1, 1); endLabel.Text = "NEVER BOOK OVER LUNCH HOUR."; endLabel.Visible = false; endLabel.Parent = stage

local banner = Instance.new("TextLabel"); banner.AnchorPoint = Vector2.new(0.5, 0); banner.Position = UDim2.fromScale(0.5, 0.08); banner.Size = UDim2.fromScale(0.84, 0.07)
banner.BackgroundColor3 = RED; banner.Font = Enum.Font.GothamBlack; banner.TextScaled = true; banner.TextColor3 = Color3.new(1, 1, 1)
banner.Text = "WORKING LUNCH SYNC (12:00)"; banner.Visible = false; banner.Parent = stage
Instance.new("UICorner", banner).CornerRadius = UDim.new(0.2, 0)

local black = Instance.new("Frame"); black.Size = UDim2.fromScale(1, 1); black.BackgroundColor3 = Color3.new(0, 0, 0); black.BorderSizePixel = 0; black.ZIndex = 10; black.Visible = false; black.Parent = gui
local cd = Instance.new("TextLabel"); cd.Size = UDim2.fromScale(1, 0.25); cd.Position = UDim2.fromScale(0, 0.375); cd.BackgroundTransparency = 1; cd.Font = Enum.Font.GothamBlack
cd.TextScaled = true; cd.TextColor3 = Color3.new(1, 1, 1); cd.Text = ""; cd.Parent = black

----------------------------------------------------------------- state (pure function of t)
local function events(t)
	local crumbled = t >= CRUMBLE
	local shoveU = (t >= SHOVE_OUT) and smooth((t - SHOVE_OUT) / 1.2) or 0
	v2CC.Saturation = crumbled and -0.35 or 0.08

	-- Pantry slots (primary) + Leo dev_floor slot during inciting
	put("Sam", -4, 30, 0)
	put("Mia", -6, 36, 180)
	put("Ravi", 6, 36, 180)
	if t >= LEO_BOOK and t < BURRITO then
		put("Leo", 10, -4, 0)
	else
		put("Leo", lerp(4, 16, shoveU), lerp(30, 44, shoveU), 0)
	end

	for _, n in ipairs(ALL) do
		local g = PLATE_GUI[n]
		g.gui.Enabled = t < END_CARD
		if crumbled and n ~= "Leo" then
			g.ring.BackgroundColor3 = GREY
			g.stroke.Color = GREY
			g.lbl.Text = "DUST"
			g.lbl.TextColor3 = Color3.new(1, 1, 1)
		elseif n == "Leo" and t >= LEO_BOOK then
			g.ring.BackgroundColor3 = RED
			g.stroke.Color = RED
			g.lbl.Text = "SYNC!"
			g.lbl.TextColor3 = Color3.new(1, 1, 1)
		else
			g.ring.BackgroundColor3 = GOLD
			g.stroke.Color = Color3.new(1, 1, 1)
			g.lbl.Text = "12:00"
			g.lbl.TextColor3 = Color3.fromRGB(36, 26, 8)
		end
	end

	sandwich.Color = (t >= SANDWICH) and GREY or Color3.fromRGB(226, 184, 118)
	fork.Transparency = (t >= FORK_MELT and t < BURRITO) and 0.1 or 1
	local meltU = (t >= FORK_MELT) and smooth((t - FORK_MELT) / 2.2) or 0
	fork.CFrame = CFrame.new(headPos("Ravi") + V(0, 2.2 - meltU * 0.8, 0)) * CFrame.Angles(meltU * 1.1, 0, meltU * 0.5)

	burrito.Transparency = (t >= BURRITO and t < END_CARD) and 0 or 1
	burrito.CFrame = CFrame.new(headPos("Leo") + V(0, -0.35, -0.8)) * CFrame.Angles(0, math.rad(25), 0)

	if t >= LEO_BOOK then
		wallLbl.Text = "12:00 - 13:00\nOPTIONAL WORKING LUNCH SYNC"
		wallLbl.TextColor3 = RED
	else
		wallLbl.Text = "12:00 - 13:00\nLUNCH BLOCKED"
		wallLbl.TextColor3 = GOLD
	end

	banner.Visible = (t >= LEO_BOOK and t < SHOVE_OUT) and t < END_CARD
	card.BackgroundTransparency = t >= END_CARD and (1 - 0.88 * easeOut((t - END_CARD) / 0.5)) or 1
	endLabel.Visible = t >= END_CARD
end

----------------------------------------------------------------- SHOTS (7 tight 9:16 shots)
local shots = {}
local function shot(t0, enter, update) table.insert(shots, {t0 = t0, enter = enter, update = update}) end

shot(L[1], function()
	for _, n in ipairs(ALL) do play(n, "idle") end
end, function(t, lt, d)
	cam.FieldOfView = 56
	setDof(18, 10, 0.20, 0.2)
	cam.CFrame = camPath(V(-12, 6.0, 41), V(-10, 5.8, 39), V(4, 4.2, 30), V(4, 4.2, 30), smooth(lt / d))
end)

shot(RAVI_MICRO, function()
	play("Ravi", "idle"); play("Mia", "typing")
end, function(t, lt, d)
	cam.FieldOfView = 48
	setDof(11, 5.5, 0.25, 0.2)
	if t < WALL_NOON then
		cam.CFrame = camPath(V(0, 4.8, 39), V(2, 4.7, 36), V(0, 4.2, 26), V(4, 4.2, 26), smooth(lt / math.max(0.1, WALL_NOON - RAVI_MICRO)))
	else
		cam.CFrame = camPath(V(-2, 5.0, 2), V(0, 4.8, -1), V(0, 4.6, -12), V(0, 4.6, -12), smooth((t - WALL_NOON) / math.max(0.1, LEO_BOOK - WALL_NOON)))
	end
end)

shot(LEO_BOOK, function()
	play("Leo", "pointing")
end, function(t, lt, d)
	cam.FieldOfView = 46
	setDof(8.5, 4.5, 0.32, 0.2)
	cam.CFrame = camPath(V(10, 5.2, 6), V(10, 4.8, 2.5), V(10, 4.2, -6), V(10, 4.4, -4), smooth(lt / d))
end)

shot(CRUMBLE, function()
	play("Sam", "facepalm"); play("Ravi", "shocked_recoil")
end, function(t, lt, d)
	cam.FieldOfView = 46
	setDof(7.5, 4, 0.36, 0.2)
	once("dust_crumble", function() burst(headPos("Sam") + V(0, 2.4, 0), 50, GREY, "GreyDustCrumbleBurst") end)
	cam.CFrame = shake(camPath(V(6, 5.0, 31), V(4, 4.8, 32.5), V(0, 4.6, 35), V(-3, 4.0, 28), smooth(lt / d)), 0.14 * (1 - smooth(lt / 1.2)), t)
end)

shot(FORK_MELT, function()
	play("Ravi", "facepalm"); play("Mia", "facepalm")
end, function(t, lt, d)
	cam.FieldOfView = 48
	setDof(9.5, 4.5, 0.34, 0.2)
	cam.CFrame = camPath(V(-10, 4.8, 36), V(-7, 4.8, 35), V(6, 4.2, 34), V(6, 4.6, 36), smooth(lt / d))
end)

shot(BURRITO, function()
	play("Leo", "idle"); play("Mia", "pointing")
end, function(t, lt, d)
	cam.FieldOfView = 50
	setDof(8, 4, 0.38, 0.2)
	if t >= SHOVE_OUT then
		play("Leo", "shocked_recoil")
		once("plate_shove", function() burst(headPos("Leo") + V(0, 1.5, 0), 50, GREY, "PlateShoveBurst") end)
	end
	cam.CFrame = camPath(V(0, 4.8, 39), V(0, 5.0, 41), V(0, 4.2, 26), V(6, 4.4, 34), smooth(lt / d))
end)

shot(END_CARD, function()
	for _, n in ipairs(ALL) do play(n, "idle") end
end, function(t, lt, d)
	cam.FieldOfView = 56
	setDof(16, 9, 0.44, 0.2)
	cam.CFrame = camPath(V(-10, 5.8, 39), V(-12, 6.0, 41), V(4, 4.2, 30), V(4, 4.2, 30), smooth(lt / d))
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
	s.update(t, t - s.t0, math.max(0.05, d))
end)
