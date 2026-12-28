-- Ep50 "The 4:58 PM Calendar Invite" cinematic (LocalScript in StarterPlayer.StarterPlayerScripts)
-- Base map: base-map/office_base_v2.rbxl | Primary zone: conference_room | Secondary zone: pantry | Preset: normal
-- Overhead device: Floating calendar grid above each head with green free blocks that slam blood red when booked.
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
local END_T = 51.322

-- Line starts (VO seconds, 16 locked lines from preview/vo_timing.json)
local L = {0.00, 3.26, 6.84, 9.36, 12.20, 15.16, 20.12, 23.42, 27.40, 30.24, 33.78, 37.28, 40.54, 43.46, 46.90, 49.90}
local ALL_GREEN = L[6]    -- "At 4:58 PM, all four grids glowed glorious green."
local LEO_TOPIC = L[7]    -- "Then Leo remembered one tiny forgotten topic."
local QUICK_ALIGN = L[9]  -- "He named the meeting: Quick Alignment."
local SLAM_RED = L[10]    -- "Instantly, four green grids slammed into blood red."
local BLINDS_DROP = L[11] -- "Cubicle blinds dropped and every screen locked down."
local RAVI_COLL = L[12]   -- "Ravi collapsed dramatically onto the pantry floor."
local SAM_GLASS = L[13]   -- "Sam glared through the glass in pure betrayal."
local MIA_CANCEL = L[14]  -- "Mia walked over, canceled it, and restored the green."
local END_CARD = L[16]    -- "Never book at four fifty-eight."

local GREEN = Color3.fromRGB(64, 224, 128)
local RED = Color3.fromRGB(220, 28, 42)
local DARK = Color3.fromRGB(20, 24, 32)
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

----------------------------------------------------------------- v2 lighting & V2DepthOfField (normal -> blood red slam -> restored)
local function ensureEffect(className, name)
	local ex = Lighting:FindFirstChild(name)
	if not ex then
		ex = Instance.new(className)
		ex.Name = name
		ex.Parent = Lighting
	end
	return ex
end

local v2Bloom = ensureEffect("BloomEffect", "V2Bloom")
local v2CC = ensureEffect("ColorCorrectionEffect", "V2ColorCorrection")
local v2Dof = ensureEffect("DepthOfFieldEffect", "V2DepthOfField")

local function applyLightingState(redMix)
	local u = clamp01(redMix or 0)
	pcall(function() Lighting.Technology = Enum.Technology.Future end)
	Lighting.ClockTime = lerp(14.5, 21.0, u)
	Lighting.Brightness = lerp(2.4, 1.6, u)
	Lighting.ExposureCompensation = lerp(0.1, -0.05, u)
	Lighting.Ambient = Color3.fromRGB(90, 96, 110):Lerp(Color3.fromRGB(120, 42, 42), u)
	Lighting.OutdoorAmbient = Color3.fromRGB(110, 120, 140):Lerp(Color3.fromRGB(60, 20, 25), u)
	v2Bloom.Intensity = lerp(0.25, 0.55, u)
	v2Bloom.Size = 24
	v2Bloom.Threshold = 1.6
	v2CC.TintColor = Color3.fromRGB(255, 252, 246):Lerp(Color3.fromRGB(255, 196, 196), u)
end
applyLightingState(0)

local curDofRadius, curDofFar = 14, 0.22
local function updateDof(focusPos, targetRadius, targetFar, lt)
	local blend = smooth(lt / 0.35)
	curDofRadius = lerp(curDofRadius, targetRadius or 10, blend)
	curDofFar = lerp(curDofFar, targetFar or 0.22, blend)
	v2Dof.Enabled = true
	v2Dof.FocusDistance = math.max(2, (cam.CFrame.Position - focusPos).Magnitude)
	v2Dof.InFocusRadius = curDofRadius
	v2Dof.FarIntensity = curDofFar
	v2Dof.NearIntensity = 0
end

----------------------------------------------------------------- world + cast (office_v2_zones.json)
local ZONES = {
	conference_room = {
		Sam = {-42, -2, 0}, Leo = {-48, -8, 180}, Mia = {-38, 4, -90}, Ravi = {-46, 4, 90},
	},
	pantry = {
		Sam = {-4, 30, 0}, Leo = {4, 30, 0}, Mia = {-6, 36, 180}, Ravi = {6, 36, 180},
	},
}

local castF = workspace:WaitForChild("Cast")
local office = workspace:FindFirstChild("OfficeBase") or workspace:FindFirstChild("OfficeV2") or workspace:FindFirstChild("Office") or workspace
local officeV2 = workspace:FindFirstChild("OfficeV2")
local castColors = {
	Sam = Color3.fromRGB(34, 64, 128),
	Leo = Color3.fromRGB(214, 158, 46),
	Mia = Color3.fromRGB(28, 156, 152),
	Ravi = Color3.fromRGB(156, 46, 68),
}
local C = {}
for _, n in ipairs(ALL) do
	C[n] = castF:WaitForChild(n)
	C[n]:WaitForChild("Humanoid"); C[n]:WaitForChild("HumanoidRootPart"); C[n]:WaitForChild("Head")
	pcall(function()
		for _, d in ipairs(C[n]:GetDescendants()) do
			if d.Name == "BugCounter" or d.Name == "CalendarGridBeacon" then d:Destroy() end
		end
		local torso = C[n]:FindFirstChild("UpperTorso") or C[n]:FindFirstChild("Torso")
		if torso and torso:IsA("BasePart") then torso.Color = castColors[n] end
	end)
end

local rpG = RaycastParams.new(); rpG.FilterType = Enum.RaycastFilterType.Include
local walk = {}
if office:FindFirstChild("Floor") then table.insert(walk, office.Floor) end
if officeV2 then
	for _, zName in ipairs({"Zone_DevFloor", "Zone_ConferenceRoom", "Zone_ServerRoom", "Zone_Pantry"}) do
		local zf = officeV2:FindFirstChild(zName)
		if zf and zf:FindFirstChild("Floor") then table.insert(walk, zf.Floor) end
	end
end
rpG.FilterDescendantsInstances = walk
local function groundAt(x, z) local r = workspace:Raycast(V(x, 80, z), V(0, -200, 0), rpG) return r and r.Position.Y or 0 end

local HIP = {}
for n, m in pairs(C) do local h = m:FindFirstChildOfClass("Humanoid"); HIP[n] = h.HipHeight + m.HumanoidRootPart.Size.Y / 2 end
local function put(n, x, z, yaw, yOffset)
	C[n]:PivotTo(CFrame.new(x, groundAt(x, z) + HIP[n] + (yOffset or 0), z) * CFrame.Angles(0, math.rad(yaw or 0), 0))
end
local function putZone(n, zoneName, yOffset)
	local s = ZONES[zoneName][n]
	put(n, s[1], s[2], s[3], yOffset)
end
local function headPos(n) return C[n].Head.Position end

----------------------------------------------------------------- pose helpers
local ANIM = {
	idle = "rbxassetid://507766388",
	typing = "rbxassetid://507766388",
	sipping_coffee = "rbxassetid://507766388",
	facepalm = "rbxassetid://507766388",
	shocked_recoil = "rbxassetid://507766388",
	pointing = "rbxassetid://507770453",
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
do for n in pairs(C) do for k in pairs(ANIM) do track(n, k) end end end

----------------------------------------------------------------- fx (Workspace.CineFX runtime props)
local oldFx = workspace:FindFirstChild("CineFX")
if oldFx then oldFx:Destroy() end
local fx = Instance.new("Folder"); fx.Name = "CineFX"; fx.Parent = workspace

local function burst(pos, n, color, name)
	local p = Instance.new("Part"); p.Name = name or "CalendarSlamBurst"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false
	p.Transparency = 1; p.Size = V(1, 1, 1); p.Position = pos; p.Parent = fx
	local e = Instance.new("ParticleEmitter"); e.Rate = 0; e.TimeScale = SPEED; e.LightEmission = 0.9
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(color or RED)
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.45), NumberSequenceKeypoint.new(1, 0)})
	e.Speed = NumberRange.new(6, 15); e.SpreadAngle = Vector2.new(180, 180); e.Lifetime = NumberRange.new(0.45, 0.9); e.Drag = 3
	e.Parent = p; e:Emit(n or 55); Debris:AddItem(p, 4 / SPEED)
end
local fired = {}
local function once(key, fn) if not fired[key] then fired[key] = true; fn() end end

-- 1. CalendarGridBeacon (4-block overhead grid)
local CAL = {}
for _, n in ipairs(ALL) do
	local head = C[n]:WaitForChild("Head")
	local bb = Instance.new("BillboardGui"); bb.Name = "CalendarGridBeacon"; bb.Adornee = head; bb.Size = UDim2.fromOffset(124, 68)
	bb.StudsOffset = V(0, 2.8, 0); bb.AlwaysOnTop = true; bb.Parent = head

	local grid = Instance.new("Frame"); grid.AnchorPoint = Vector2.new(0.5, 0.5); grid.Position = UDim2.fromScale(0.5, 0.5)
	grid.Size = UDim2.fromOffset(100, 48); grid.BackgroundColor3 = DARK; grid.BorderSizePixel = 0; grid.Parent = bb
	Instance.new("UICorner", grid).CornerRadius = UDim.new(0.2, 0)
	local st = Instance.new("UIStroke"); st.Thickness = 4; st.Color = GREEN; st.Parent = grid

	local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.fromScale(0.92, 0.84); lbl.Position = UDim2.fromScale(0.04, 0.08)
	lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.GothamBlack; lbl.TextScaled = true; TextWrapped = true; lbl.TextColor3 = GREEN; lbl.Text = "FREE 5PM"; lbl.Parent = grid

	CAL[n] = {gui = bb, grid = grid, stroke = st, lbl = lbl}
end

-- 2. Clock458WallProp (conference room wall [-42, 7.2, -14.5])
local clockWall = Instance.new("Part"); clockWall.Name = "Clock458WallProp"; clockWall.Anchored = true; clockWall.CanCollide = false
clockWall.Size = V(12, 5.2, 0.4); clockWall.Position = V(-42, 7.2, -14.5); clockWall.Color = DARK; clockWall.Material = Enum.Material.Neon
clockWall.Transparency = 0.05; clockWall.Parent = fx
local clockSG = Instance.new("SurfaceGui"); clockSG.Face = Enum.NormalId.Front; clockSG.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
clockSG.PixelsPerStud = 42; clockSG.Parent = clockWall
local clockLbl = Instance.new("TextLabel"); clockLbl.Size = UDim2.fromScale(1, 1); clockLbl.BackgroundColor3 = DARK
clockLbl.Font = Enum.Font.GothamBlack; clockLbl.TextScaled = true; TextWrapped = true; clockLbl.TextColor3 = GREEN; clockLbl.Text = "4:58 PM\nALL CLEAR"; clockLbl.Parent = clockSG

-- 3. RaviBackpackProp (pantry near Ravi)
local backpackProp = Instance.new("Part"); backpackProp.Name = "RaviBackpackProp"; backpackProp.Anchored = true; backpackProp.CanCollide = false
backpackProp.Size = V(1.6, 2.0, 1.0); backpackProp.Color = Color3.fromRGB(48, 86, 148); backpackProp.Material = Enum.Material.Fabric
backpackProp.Position = V(6, 3.2, 37.2); backpackProp.Parent = fx

-- 4. PartitionBlindsProp (drops along GlassPartition_East at [-26, 7, 0])
local blindsProp = Instance.new("Part"); blindsProp.Name = "PartitionBlindsProp"; blindsProp.Anchored = true; blindsProp.CanCollide = false
blindsProp.Size = V(0.5, 13.0, 30.0); blindsProp.Color = Color3.fromRGB(38, 22, 28); blindsProp.Material = Enum.Material.SmoothPlastic
blindsProp.Position = V(-26, 14.0, 0); blindsProp.Transparency = 1; blindsProp.Parent = fx

----------------------------------------------------------------- GUI (9:16 stage, upper-middle safe band)
local gui = Instance.new("ScreenGui"); gui.IgnoreGuiInset = true; gui.ResetOnSpawn = false; gui.DisplayOrder = 10
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; gui.Parent = player.PlayerGui

local flash = Instance.new("Frame"); flash.Size = UDim2.fromScale(1, 1); flash.BackgroundColor3 = RED; flash.BackgroundTransparency = 1
flash.BorderSizePixel = 0; flash.ZIndex = 1; flash.Parent = gui

local card = Instance.new("Frame"); card.Size = UDim2.fromScale(1, 1); card.BackgroundColor3 = Color3.new(0, 0, 0); card.BackgroundTransparency = 1
card.BorderSizePixel = 0; card.ZIndex = 2; card.Parent = gui

local stage = Instance.new("Frame"); stage.AnchorPoint = Vector2.new(0.5, 0.5); stage.Position = UDim2.fromScale(0.5, 0.5)
stage.Size = UDim2.fromScale(1, 1); stage.BackgroundTransparency = 1; stage.ZIndex = 3; stage.Parent = gui
local ar = Instance.new("UIAspectRatioConstraint"); ar.AspectRatio = 9 / 16; ar.Parent = stage

local endLabel = Instance.new("TextLabel"); endLabel.AnchorPoint = Vector2.new(0.5, 0.5); endLabel.Position = UDim2.fromScale(0.5, 0.30)
endLabel.Size = UDim2.fromScale(0.88, 0.18); endLabel.BackgroundTransparency = 1; endLabel.Font = Enum.Font.GothamBlack
endLabel.TextScaled = true; TextWrapped = true; endLabel.TextColor3 = Color3.new(1, 1, 1); endLabel.Text = "NEVER BOOK AT FOUR FIFTY-EIGHT."; endLabel.Visible = false; endLabel.Parent = stage

local banner = Instance.new("TextLabel"); banner.AnchorPoint = Vector2.new(0.5, 0); banner.Position = UDim2.fromScale(0.5, 0.08); banner.Size = UDim2.fromScale(0.84, 0.07)
banner.BackgroundColor3 = RED; banner.Font = Enum.Font.GothamBlack; banner.TextScaled = true; TextWrapped = true; banner.TextColor3 = Color3.new(1, 1, 1)
banner.Text = "5:00 PM: QUICK ALIGNMENT"; banner.Visible = false; banner.Parent = stage
Instance.new("UICorner", banner).CornerRadius = UDim.new(0.2, 0)

local black = Instance.new("Frame"); black.Size = UDim2.fromScale(1, 1); black.BackgroundColor3 = Color3.new(0, 0, 0); black.BorderSizePixel = 0; black.ZIndex = 10; black.Visible = false; black.Parent = gui
local cd = Instance.new("TextLabel"); cd.Size = UDim2.fromScale(1, 0.25); cd.Position = UDim2.fromScale(0, 0.375); cd.BackgroundTransparency = 1; cd.Font = Enum.Font.GothamBlack
cd.TextScaled = true; TextWrapped = true; cd.TextColor3 = Color3.new(1, 1, 1); cd.Text = ""; cd.Parent = black

----------------------------------------------------------------- state (pure function of t)
local function events(t)
	local lockedRed = t >= SLAM_RED and t < MIA_CANCEL
	applyLightingState(lockedRed and 0.9 or 0)

	if t >= SAM_GLASS and t < MIA_CANCEL then
		put("Sam", -24, 0, 90) -- glaring from east side of GlassPartition_East
	else
		putZone("Sam", "conference_room")
	end
	putZone("Leo", "conference_room")
	if t >= MIA_CANCEL then
		put("Mia", -44, -4, 180)
	else
		putZone("Mia", "conference_room")
	end
	if t >= RAVI_COLL and t < SAM_GLASS then
		put("Ravi", 6, 36, 180, -2.0)
	elseif t >= L[4] and t < ALL_GREEN then
		putZone("Ravi", "pantry")
	elseif t >= RAVI_COLL then
		putZone("Ravi", "pantry")
	else
		putZone("Ravi", "conference_room")
	end

	backpackProp.Transparency = (t >= L[4] and t < RAVI_COLL) and 0 or 1

	for _, n in ipairs(ALL) do
		local c = CAL[n]
		if lockedRed then
			c.stroke.Color = RED
			c.lbl.TextColor3 = RED
			c.lbl.Text = "5PM LOCK!"
		else
			c.stroke.Color = GREEN
			c.lbl.TextColor3 = GREEN
			c.lbl.Text = (t >= MIA_CANCEL) and "CANCELED!" or "FREE 5PM"
		end
	end

	if t >= BLINDS_DROP and t < MIA_CANCEL then
		local drop = smooth((t - BLINDS_DROP) / 0.8)
		blindsProp.Transparency = 0.25
		blindsProp.Position = V(-26, lerp(14.0, 7.0, drop), 0)
	else
		blindsProp.Transparency = 1
	end

	if lockedRed then
		clockLbl.Text = "5:00 PM\nQUICK ALIGNMENT"; clockLbl.BackgroundColor3 = Color3.fromRGB(58, 10, 14); clockLbl.TextColor3 = RED
	elseif t >= MIA_CANCEL then
		clockLbl.Text = "4:59 PM\nFREEDOM RESTORED"; clockLbl.BackgroundColor3 = Color3.fromRGB(16, 44, 28); clockLbl.TextColor3 = GREEN
	else
		clockLbl.Text = "4:58 PM\nALL CLEAR"; clockLbl.BackgroundColor3 = DARK; clockLbl.TextColor3 = GREEN
	end

	local slamFlash = (t >= SLAM_RED and t < SLAM_RED + 0.5)
	flash.BackgroundTransparency = slamFlash and lerp(0.2, 1, smooth((t - SLAM_RED) / 0.5)) or 1
	banner.Visible = lockedRed
	card.BackgroundTransparency = t >= END_CARD and (1 - 0.88 * easeOut((t - END_CARD) / 0.5)) or 1
	endLabel.Visible = t >= END_CARD
end

----------------------------------------------------------------- 8 SHOTS (matched to cinematic/shots.md)
local shots = {}
local function shot(t0, enter, update) table.insert(shots, {t0 = t0, enter = enter, update = update}) end

shot(L[1], function()
	play("Mia", "idle"); play("Leo", "typing"); play("Sam", "idle"); play("Ravi", "idle")
end, function(t, lt, d)
	cam.FieldOfView = 54
	cam.CFrame = camPath(V(-32, 6.2, 10), V(-32, 6.2, 9), V(-44, 4.4, -2), V(-44, 4.4, -2), smooth(lt / d))
	updateDof(V(-44, 4.4, -2), 14, 0.22, lt)
end)

shot(L[4], function()
	play("Ravi", "idle"); play("Sam", "idle")
end, function(t, lt, d)
	cam.FieldOfView = 48
	cam.CFrame = camPath(V(-12, 6.0, 41), V(-4, 5.2, 39), V(6, 4.4, 36), V(6, 4.4, 36), smooth(lt / d))
	updateDof(V(6, 4.4, 36), 7, 0.28, lt)
end)

shot(L[6], function()
	for _, n in ipairs(ALL) do play(n, "idle") end
end, function(t, lt, d)
	cam.FieldOfView = 48
	cam.CFrame = camPath(V(-42, 4.6, 8), V(-42, 5.6, 6), V(-42, 6.8, -14.5), V(-42, 6.8, -14.5), smooth(lt / d))
	updateDof(V(-42, 7.2, -14.5), 10, 0.26, lt)
end)

shot(L[7], function()
	play("Leo", "typing")
end, function(t, lt, d)
	if t >= QUICK_ALIGN then play("Leo", "pointing") end
	cam.FieldOfView = 44
	cam.CFrame = camPath(V(-35, 5.2, 4), V(-40, 4.9, -1), V(-48, 4.6, -8), V(-48, 4.6, -8), smooth(lt / d))
	updateDof(V(-48, 4.6, -8), 5.5, 0.36, lt)
end)

shot(L[10], function()
	for _, n in ipairs(ALL) do play(n, "shocked_recoil") end
end, function(t, lt, d)
	local amp = 0.24 * (1 - smooth(lt / 0.6))
	cam.FieldOfView = 54
	cam.CFrame = shake(camPath(V(-32, 6.2, 10), V(-35, 5.8, 8), V(-42, 4.8, -2), V(-42, 4.8, -2), smooth(lt / d)), amp, t)
	updateDof(V(-42, 4.8, -2), 12, 0.30, lt)
	once("calendar_red_slam", function() burst(V(-42, 5.5, -2), 65, RED) end)
end)

shot(L[12], function()
	play("Ravi", "facepalm")
end, function(t, lt, d)
	cam.FieldOfView = 44
	cam.CFrame = camPath(V(10, 4.8, 41), V(8, 3.6, 39), V(6, 2.2, 36), V(6, 2.2, 36), smooth(lt / d))
	updateDof(V(6, 2.2, 36), 5, 0.40, lt)
end)

shot(L[13], function()
	play("Sam", "shocked_recoil"); play("Mia", "pointing"); play("Leo", "idle")
end, function(t, lt, d)
	cam.FieldOfView = 48
	cam.CFrame = camPath(V(-23, 5.0, 2), V(-34, 5.0, 3), V(-42, 4.6, -4), V(-42, 4.6, -4), smooth(lt / d))
	updateDof(V(-40, 4.6, -2), 7, 0.34, lt)
	if t >= MIA_CANCEL then once("calendar_green_restore", function() burst(V(-44, 5.2, -4), 55, GREEN) end) end
end)

shot(L[16], function()
	for _, n in ipairs(ALL) do play(n, "idle") end
end, function(t, lt, d)
	cam.FieldOfView = 54
	cam.CFrame = camPath(V(-32, 6.2, 10), V(-31, 6.6, 10), V(-44, 4.4, -2), V(-44, 4.4, -2), smooth(lt / d))
	updateDof(V(-44, 4.4, -2), 15, 0.30, lt)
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
