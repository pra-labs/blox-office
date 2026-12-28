-- Ep49 "Camera-Off Mystery" cinematic (LocalScript in StarterPlayer.StarterPlayerScripts)
-- Base map: base-map/office_base_v2.rbxl | Primary zone: conference_room | Secondary zone: pantry | Preset: normal
-- Overhead device: Floating resolution badge above each head (4K to 144p) that degrades the character into a blocky grey cube.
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
local END_T = 50.085

-- Line starts (VO seconds, 16 locked lines from preview/vo_timing.json)
local L = {0.00, 3.54, 6.40, 9.46, 12.58, 16.50, 19.06, 22.72, 26.10, 30.70, 34.02, 37.08, 40.60, 42.90, 45.52, 48.30}
local SAM_SNACKS = L[5]   -- "Sam only drops to 720p near pantry snacks."
local LEO_OFF = L[6]      -- "Then Leo swore off webcams forever."
local DIP_480 = L[7]      -- "Week one, his badge dipped to blurry 480p."
local BLOCKY_W2 = L[8]    -- "Week two, his face turned blocky around the edges."
local ALLHANDS_144 = L[9] -- "By Friday's all-hands, Leo flashed crimson 144p."
local SHED_POLY = L[11]   -- "Saying Can you hear me? cost another polygon."
local CUBE_COLL = L[12]   -- "On meeting six, Leo collapsed into one grey cube."
local ROLL_PANTRY = L[13] -- "The cube rolled out into the pantry."
local STILL_MUTE = L[15]  -- "A muffled beep answered: Still on mute."
local END_CARD = L[16]    -- "Stay off camera, become a cube."

local BLUE_4K = Color3.fromRGB(64, 180, 255)
local AMBER = Color3.fromRGB(255, 192, 56)
local RED = Color3.fromRGB(242, 42, 54)
local GREY = Color3.fromRGB(145, 152, 165)
local DARK = Color3.fromRGB(22, 24, 34)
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
local function camPath(p0, p1, a0, a1, u) return look(p0:Lerp(p1, u), a0:Lerp(a1, u)) end

----------------------------------------------------------------- v2 lighting & V2DepthOfField (normal)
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

pcall(function() Lighting.Technology = Enum.Technology.Future end)
Lighting.ClockTime = 14.5
Lighting.Brightness = 2.4
Lighting.ExposureCompensation = 0.1
Lighting.Ambient = Color3.fromRGB(90, 96, 110)
Lighting.OutdoorAmbient = Color3.fromRGB(110, 120, 140)
v2Bloom.Intensity = 0.25; v2Bloom.Size = 24; v2Bloom.Threshold = 1.6
v2CC.TintColor = Color3.fromRGB(255, 252, 246)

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
			if d.Name == "BugCounter" or d.Name == "ResolutionBadgeBeacon" then d:Destroy() end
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
	local p = Instance.new("Part"); p.Name = name or "PolygonShedBurst"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false
	p.Transparency = 1; p.Size = V(1, 1, 1); p.Position = pos; p.Parent = fx
	local e = Instance.new("ParticleEmitter"); e.Rate = 0; e.TimeScale = SPEED; e.LightEmission = 0.65
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(color or GREY)
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.55), NumberSequenceKeypoint.new(1, 0)})
	e.Speed = NumberRange.new(5, 13); e.SpreadAngle = Vector2.new(180, 180); e.Lifetime = NumberRange.new(0.45, 0.9); e.Drag = 3
	e.Parent = p; e:Emit(n or 45); Debris:AddItem(p, 4 / SPEED)
end
local fired = {}
local function once(key, fn) if not fired[key] then fired[key] = true; fn() end end

-- 1. ResolutionBadgeBeacon
local BADGE = {}
for _, n in ipairs(ALL) do
	local head = C[n]:WaitForChild("Head")
	local bb = Instance.new("BillboardGui"); bb.Name = "ResolutionBadgeBeacon"; bb.Adornee = head; bb.Size = UDim2.fromOffset(118, 56)
	bb.StudsOffset = V(0, 2.75, 0); bb.AlwaysOnTop = true; bb.Parent = head

	local pill = Instance.new("Frame"); pill.AnchorPoint = Vector2.new(0.5, 0.5); pill.Position = UDim2.fromScale(0.5, 0.5)
	pill.Size = UDim2.fromOffset(92, 42); pill.BackgroundColor3 = DARK; pill.BorderSizePixel = 0; pill.Parent = bb
	Instance.new("UICorner", pill).CornerRadius = UDim.new(0.25, 0)
	local st = Instance.new("UIStroke"); st.Thickness = 4; st.Color = BLUE_4K; st.Parent = pill

	local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.fromScale(0.84, 0.84); lbl.Position = UDim2.fromScale(0.05, 0.08)
	lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.GothamBlack; lbl.TextScaled = true; TextWrapped = true; lbl.TextColor3 = BLUE_4K; lbl.Text = "4K"; lbl.Parent = pill

	BADGE[n] = {gui = bb, pill = pill, stroke = st, lbl = lbl}
end

-- 2. ProjectorAllHandsWall (conference room whiteboard wall [-42, 6.2, -14.5])
local projWall = Instance.new("Part"); projWall.Name = "ProjectorAllHandsWall"; projWall.Anchored = true; projWall.CanCollide = false
projWall.Size = V(12, 5.2, 0.4); projWall.Position = V(-42, 6.2, -14.5); projWall.Color = DARK; projWall.Material = Enum.Material.Neon
projWall.Transparency = 0.05; projWall.Parent = fx
local projSG = Instance.new("SurfaceGui"); projSG.Face = Enum.NormalId.Front; projSG.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
projSG.PixelsPerStud = 42; projSG.Parent = projWall
local projLbl = Instance.new("TextLabel"); projLbl.Size = UDim2.fromScale(1, 1); projLbl.BackgroundColor3 = DARK
projLbl.Font = Enum.Font.GothamBlack; projLbl.TextScaled = true; TextWrapped = true; projLbl.TextColor3 = BLUE_4K; projLbl.Text = "ALL-HANDS CALL\n4K STREAM"; projLbl.Parent = projSG

-- 3. LeoGreyCubeProp
local leoCube = Instance.new("Part"); leoCube.Name = "LeoGreyCubeProp"; leoCube.Anchored = true; leoCube.CanCollide = false
leoCube.Size = V(2.6, 2.6, 2.6); leoCube.Color = GREY; leoCube.Material = Enum.Material.SmoothPlastic
leoCube.Position = V(-48, 1.3, -8); leoCube.Transparency = 1; leoCube.Parent = fx
local cubeBB = Instance.new("BillboardGui"); cubeBB.Adornee = leoCube; cubeBB.Size = UDim2.fromOffset(130, 52)
cubeBB.StudsOffset = V(0, 2.2, 0); cubeBB.AlwaysOnTop = true; cubeBB.Enabled = false; cubeBB.Parent = leoCube
local cubeLbl = Instance.new("TextLabel"); cubeLbl.Size = UDim2.fromScale(1, 1); cubeLbl.BackgroundColor3 = DARK
cubeLbl.Font = Enum.Font.GothamBlack; cubeLbl.TextScaled = true; TextWrapped = true; cubeLbl.TextColor3 = RED; cubeLbl.Text = "STILL ON MUTE"; cubeLbl.Parent = cubeBB
Instance.new("UICorner", cubeLbl).CornerRadius = UDim.new(0.2, 0)

-- 4. PantrySnackProp (pantry [-10, 3.6, 26])
local snackProp = Instance.new("Part"); snackProp.Name = "PantrySnackProp"; snackProp.Anchored = true; snackProp.CanCollide = false
snackProp.Size = V(1.6, 0.8, 1.2); snackProp.Color = Color3.fromRGB(240, 195, 95); snackProp.Material = Enum.Material.SmoothPlastic
snackProp.Position = V(-4, 3.5, 28.5); snackProp.Parent = fx

----------------------------------------------------------------- GUI (9:16 stage, upper-middle safe band)
local gui = Instance.new("ScreenGui"); gui.IgnoreGuiInset = true; gui.ResetOnSpawn = false; gui.DisplayOrder = 10
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; gui.Parent = player.PlayerGui

local card = Instance.new("Frame"); card.Size = UDim2.fromScale(1, 1); card.BackgroundColor3 = Color3.new(0, 0, 0); card.BackgroundTransparency = 1
card.BorderSizePixel = 0; card.ZIndex = 2; card.Parent = gui

local stage = Instance.new("Frame"); stage.AnchorPoint = Vector2.new(0.5, 0.5); stage.Position = UDim2.fromScale(0.5, 0.5)
stage.Size = UDim2.fromScale(1, 1); stage.BackgroundTransparency = 1; stage.ZIndex = 3; stage.Parent = gui
local ar = Instance.new("UIAspectRatioConstraint"); ar.AspectRatio = 9 / 16; ar.Parent = stage

local endLabel = Instance.new("TextLabel"); endLabel.AnchorPoint = Vector2.new(0.5, 0.5); endLabel.Position = UDim2.fromScale(0.5, 0.30)
endLabel.Size = UDim2.fromScale(0.88, 0.18); endLabel.BackgroundTransparency = 1; endLabel.Font = Enum.Font.GothamBlack
endLabel.TextScaled = true; TextWrapped = true; endLabel.TextColor3 = Color3.new(1, 1, 1); endLabel.Text = "STAY OFF CAMERA, BECOME A CUBE."; endLabel.Visible = false; endLabel.Parent = stage

local banner = Instance.new("TextLabel"); banner.AnchorPoint = Vector2.new(0.5, 0); banner.Position = UDim2.fromScale(0.5, 0.08); banner.Size = UDim2.fromScale(0.84, 0.07)
banner.BackgroundColor3 = RED; banner.Font = Enum.Font.GothamBlack; banner.TextScaled = true; TextWrapped = true; banner.TextColor3 = Color3.new(1, 1, 1)
banner.Text = "LEO: CRIMSON 144p"; banner.Visible = false; banner.Parent = stage
Instance.new("UICorner", banner).CornerRadius = UDim.new(0.2, 0)

local black = Instance.new("Frame"); black.Size = UDim2.fromScale(1, 1); black.BackgroundColor3 = Color3.new(0, 0, 0); black.BorderSizePixel = 0; black.ZIndex = 10; black.Visible = false; black.Parent = gui
local cd = Instance.new("TextLabel"); cd.Size = UDim2.fromScale(1, 0.25); cd.Position = UDim2.fromScale(0, 0.375); cd.BackgroundTransparency = 1; cd.Font = Enum.Font.GothamBlack
cd.TextScaled = true; TextWrapped = true; cd.TextColor3 = Color3.new(1, 1, 1); cd.Text = ""; cd.Parent = black

----------------------------------------------------------------- state (pure function of t)
local function events(t)
	if t >= SAM_SNACKS and t < LEO_OFF then
		putZone("Sam", "pantry")
	else
		putZone("Sam", "conference_room")
	end
	if t >= ROLL_PANTRY and t < END_CARD then
		put("Mia", -3.2, 31.5, -135)
	else
		putZone("Mia", "conference_room")
	end
	putZone("Ravi", "conference_room")

	-- Hide Leo rig under floor once collapsed into grey cube
	if t >= CUBE_COLL then
		put("Leo", -48, -8, 180, -30)
	else
		putZone("Leo", "conference_room")
	end

	-- Resolution badges
	for _, n in ipairs(ALL) do
		local b = BADGE[n]
		if n == "Sam" and t >= SAM_SNACKS and t < LEO_OFF then
			b.lbl.Text = "720p"; b.stroke.Color = AMBER; b.lbl.TextColor3 = AMBER
		elseif n == "Leo" then
			b.gui.Enabled = t < CUBE_COLL
			if t >= ALLHANDS_144 then
				b.lbl.Text = "144p!"; b.stroke.Color = RED; b.lbl.TextColor3 = RED
			elseif t >= BLOCKY_W2 then
				b.lbl.Text = "240p"; b.stroke.Color = AMBER; b.lbl.TextColor3 = AMBER
			elseif t >= DIP_480 then
				b.lbl.Text = "480p"; b.stroke.Color = AMBER; b.lbl.TextColor3 = AMBER
			else
				b.lbl.Text = "4K"; b.stroke.Color = BLUE_4K; b.lbl.TextColor3 = BLUE_4K
			end
		else
			b.lbl.Text = "4K"; b.stroke.Color = BLUE_4K; b.lbl.TextColor3 = BLUE_4K
		end
	end

	-- Leo Grey Cube position & roll into pantry
	if t >= CUBE_COLL then
		leoCube.Transparency = 0
		cubeBB.Enabled = t >= STILL_MUTE and t < END_CARD
		if t >= ROLL_PANTRY then
			local u = smooth((t - ROLL_PANTRY) / 2.2)
			local cx = lerp(-2, 0, u)
			local cz = lerp(26, 31, u)
			leoCube.CFrame = CFrame.new(cx, 1.3, cz) * CFrame.Angles(u * 8, 0, u * 4)
		else
			leoCube.CFrame = CFrame.new(-48, 1.3, -8)
		end
	else
		leoCube.Transparency = 1
		cubeBB.Enabled = false
	end

	if t >= CUBE_COLL then
		projLbl.Text = "ALL-HANDS:\nLEO = 0 POLYGONS"; projLbl.TextColor3 = RED
	elseif t >= ALLHANDS_144 then
		projLbl.Text = "LEO: 144p CRITICAL"; projLbl.TextColor3 = RED
	elseif t >= DIP_480 then
		projLbl.Text = "LEO WEBCAM: OFF\nRES DROPPING"; projLbl.TextColor3 = AMBER
	else
		projLbl.Text = "ALL-HANDS CALL\n4K STREAM"; projLbl.TextColor3 = BLUE_4K
	end

	banner.Visible = (t >= ALLHANDS_144 and t < END_CARD)
	banner.Text = (t >= CUBE_COLL) and "0 POLYGONS: GREY CUBE" or "LEO: CRIMSON 144p"
	card.BackgroundTransparency = t >= END_CARD and (1 - 0.88 * easeOut((t - END_CARD) / 0.5)) or 1
	endLabel.Visible = t >= END_CARD
end

----------------------------------------------------------------- 8 SHOTS (matched to cinematic/shots.md)
local shots = {}
local function shot(t0, enter, update) table.insert(shots, {t0 = t0, enter = enter, update = update}) end

shot(L[1], function()
	play("Mia", "typing"); play("Sam", "idle"); play("Leo", "idle"); play("Ravi", "idle")
end, function(t, lt, d)
	cam.FieldOfView = 54
	cam.CFrame = camPath(V(-32, 6.2, 10), V(-32, 6.2, 9.5), V(-44, 4.4, -2), V(-44, 4.4, -2), smooth(lt / d))
	updateDof(V(-44, 4.4, -2), 14, 0.22, lt)
end)

shot(L[4], function()
	play("Sam", "sipping_coffee")
end, function(t, lt, d)
	if t < SAM_SNACKS then
		cam.FieldOfView = 48
		cam.CFrame = camPath(V(-35, 5.2, 4), V(-38, 5.0, 2), V(-46, 4.4, 4), V(-46, 4.4, 4), smooth(lt / (SAM_SNACKS - L[4])))
		updateDof(V(-46, 4.4, 4), 7, 0.28, lt)
	else
		cam.FieldOfView = 48
		cam.CFrame = camPath(V(-12, 6.0, 41), V(-10, 5.4, 38), V(-4, 4.5, 30), V(-4, 4.5, 30), smooth((t - SAM_SNACKS) / (LEO_OFF - SAM_SNACKS)))
		updateDof(V(-4, 4.6, 30), 7, 0.28, lt)
	end
end)

shot(L[6], function()
	play("Leo", "pointing")
end, function(t, lt, d)
	if t >= DIP_480 then play("Leo", "idle") end
	cam.FieldOfView = 46
	cam.CFrame = camPath(V(-35, 5.2, 4), V(-39, 5.0, -1), V(-48, 4.6, -8), V(-48, 4.6, -8), smooth(lt / d))
	updateDof(V(-48, 4.6, -8), 6, 0.32, lt)
	if t >= DIP_480 then once("shed_480", function() burst(headPos("Leo"), 25, AMBER) end) end
end)

shot(L[8], function()
	play("Leo", "shocked_recoil")
end, function(t, lt, d)
	cam.FieldOfView = 44
	cam.CFrame = camPath(V(-33, 5.0, -4), V(-38, 4.9, -5.5), V(-48, 4.6, -8), V(-48, 4.6, -8), smooth(lt / d))
	updateDof(V(-48, 4.6, -8), 5, 0.38, lt)
	if t >= ALLHANDS_144 then once("shed_144", function() burst(headPos("Leo"), 40, RED) end) end
end)

shot(L[10], function()
	play("Leo", "idle")
end, function(t, lt, d)
	cam.FieldOfView = 42
	cam.CFrame = camPath(V(-42, 4.6, 8), V(-45, 4.7, 0), V(-48, 4.5, -8), V(-48, 4.5, -8), smooth(lt / d))
	updateDof(V(-48, 4.5, -8), 4.5, 0.42, lt)
	if t >= SHED_POLY then once("shed_poly", function() burst(headPos("Leo"), 45, GREY) end) end
end)

shot(L[12], function()
	play("Mia", "shocked_recoil"); play("Sam", "facepalm")
end, function(t, lt, d)
	cam.FieldOfView = 48
	cam.CFrame = camPath(V(-40, 4.4, -1), V(-43, 4.0, -3), V(-48, 3.2, -8), V(-48, 2.5, -8), smooth(lt / d))
	updateDof(V(-48, 2.5, -8), 5, 0.40, lt)
	once("cube_collapse", function() burst(V(-48, 2.5, -8), 60, GREY) end)
end)

shot(L[13], function()
	play("Mia", "pointing")
end, function(t, lt, d)
	cam.FieldOfView = 46
	cam.CFrame = camPath(V(-10, 4.8, 36), V(-6, 4.0, 35), V(0, 2.8, 31), V(0, 2.4, 31), smooth(lt / d))
	updateDof(V(0, 2.4, 31), 5, 0.42, lt)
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
