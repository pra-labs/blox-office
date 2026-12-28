-- Ep42 "The Zombie Recurring Call" cinematic (LocalScript in StarterPlayer.StarterPlayerScripts, office_base_v2)
-- Zones: conference_room (primary), dev_floor (secondary) | Lighting Preset: dim_focus
-- Overhead device: floating pale green skull calendar icon above each head (erupts when a canceled recurring series resurrects)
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
local END_T = 48.975

-- Line starts (VO seconds, 16 locked lines from preview/vo_timing.json)
local L = {0.00, 4.08, 7.70, 10.36, 12.68, 15.52, 18.90, 22.24, 25.16, 27.94, 30.74, 33.78, 37.14, 40.76, 43.60, 46.86}
local MIA_CLEAR = L[3]      -- "Mia clears hers cleanly inside her cubicle."
local SAM_SWEEP = L[4]      -- "Sam sweeps them off the monitor wall."
local TUE_COLD = L[6]       -- "Then Tuesday struck ten, and lights flickered cold."
local MUG_SKULL = L[7]      -- "A green skull burst out of Ravi's pantry mug."
local MORE_POP = L[8]       -- "More skulls popped above Leo, Sam, and Mia."
local CHAIRS_DRIFT = L[9]   -- "Our rolling chairs drifted toward the meeting zone."
local DEL_TODAY = L[11]     -- "Sam tapped Delete Today, and two skulls regrew."
local LEAVE_SER = L[12]     -- "Leo hit Leave Series while skulls laughed louder."
local WALL_APRIL = L[13]    -- "The wall flashed, Waiting for organizer from April."
local MIA_PURGE = L[14]     -- "Mia grabbed the keyboard and purged the series."
local POP_VANISH = L[15]    -- "Every green skull popped cleanly into thin air."
local END_CARD = L[16]      -- "Delete the series, not just today."

local ZOMBIE_GREEN = Color3.fromRGB(132, 245, 138)
local PALE_GREEN = Color3.fromRGB(178, 255, 184)
local TEAL = Color3.fromRGB(36, 198, 192)
local RED = Color3.fromRGB(240, 56, 70)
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

----------------------------------------------------------------- v2 lighting (dim_focus preset) & DOF
local function ensureLightEffect(cls, name)
	local ex = Lighting:FindFirstChild(name)
	if not ex then ex = Instance.new(cls); ex.Name = name; ex.Parent = Lighting end
	return ex
end
local v2Dof = ensureLightEffect("DepthOfFieldEffect", "V2DepthOfField")
local v2Bloom = ensureLightEffect("BloomEffect", "V2Bloom")
local v2CC = ensureLightEffect("ColorCorrectionEffect", "V2ColorCorrection")
v2Dof.Enabled = true
v2Dof.NearIntensity = 0

local function applyLightingState(t)
	local flicker = (t >= TUE_COLD and t < MUG_SKULL) and (math.sin(t * 28) * 0.25) or 0
	local focusU = (t >= TUE_COLD and t < POP_VANISH) and smooth((t - TUE_COLD) / 0.9) or ((t >= POP_VANISH) and (1 - smooth((t - POP_VANISH) / 1.0)) or 0.35)
	Lighting.ClockTime = lerp(14.5, 19.5, focusU)
	Lighting.Brightness = math.max(0.6, lerp(2.4, 1.4, focusU) + flicker)
	Lighting.ExposureCompensation = lerp(0.1, -0.1, focusU)
	Lighting.Ambient = Color3.fromRGB(90, 96, 110):Lerp(Color3.fromRGB(62, 72, 98), focusU)
	Lighting.OutdoorAmbient = Color3.fromRGB(110, 120, 140):Lerp(Color3.fromRGB(45, 55, 82), focusU)
	v2CC.TintColor = Color3.fromRGB(255, 252, 246):Lerp(Color3.fromRGB(224, 236, 255), focusU)
	v2Bloom.Intensity = lerp(0.25, 0.35, focusU)
end

local dofCur = {dist = 17, rad = 9, far = 0.30}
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
	local p = Instance.new("Part"); p.Name = name or "SkullBurst"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false
	p.Transparency = 1; p.Size = V(1, 1, 1); p.Position = pos; p.Parent = fx
	local e = Instance.new("ParticleEmitter"); e.Rate = 0; e.TimeScale = SPEED; e.LightEmission = 0.85
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(color or ZOMBIE_GREEN)
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.36), NumberSequenceKeypoint.new(1, 0)})
	e.Speed = NumberRange.new(5, 11); e.SpreadAngle = Vector2.new(180, 180); e.Lifetime = NumberRange.new(0.45, 0.9); e.Drag = 4
	e.Parent = p; e:Emit(count or 45); Debris:AddItem(p, 4 / SPEED)
end
local fired = {}
local function once(key, fn) if not fired[key] then fired[key] = true; fn() end end

-- Overhead ZombieSkullGui
local SKULL_GUI = {}
for _, n in ipairs(ALL) do
	local head = C[n]:WaitForChild("Head")
	local bb = Instance.new("BillboardGui"); bb.Name = "ZombieSkullGui"; bb.Adornee = head; bb.Size = UDim2.fromOffset(108, 84)
	bb.StudsOffset = V(0, 3.0, 0); bb.AlwaysOnTop = true; bb.Parent = head
	local fr = Instance.new("Frame"); fr.Size = UDim2.fromScale(1, 1); fr.BackgroundColor3 = Color3.fromRGB(16, 40, 22)
	fr.BackgroundTransparency = 0.2; fr.BorderSizePixel = 0; fr.Parent = bb
	Instance.new("UICorner", fr).CornerRadius = UDim.new(0.28, 0)
	local st = Instance.new("UIStroke"); st.Thickness = 3.5; st.Color = PALE_GREEN; st.Parent = fr
	local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.fromScale(0.84, 0.84); lbl.Position = UDim2.fromScale(0.05, 0.08)
	lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.GothamBlack; lbl.TextScaled = true; lbl.TextColor3 = PALE_GREEN
	lbl.Text = "Q1 SYNC"; lbl.Parent = fr
	SKULL_GUI[n] = {gui = bb, frame = fr, stroke = st, lbl = lbl}
end

-- 6 3D ZombieSkull orbs (ZombieSkull3D_1..6)
local SKULLS = {}
for i = 1, 6 do
	local p = Instance.new("Part"); p.Name = "ZombieSkull3D_" .. i; p.Shape = Enum.PartType.Ball
	p.Anchored = true; p.CanCollide = false; p.Size = V(1.6, 1.6, 1.6); p.Material = Enum.Material.Neon
	p.Color = ZOMBIE_GREEN; p.Transparency = 1; p.Parent = fx
	SKULLS[i] = p
end

local mug = Instance.new("Part"); mug.Name = "PantryMugProp"; mug.Anchored = true; mug.CanCollide = false
mug.Size = V(0.75, 0.95, 0.75); mug.Position = V(6, 3.6, 33.5); mug.Color = Color3.fromRGB(242, 244, 248)
mug.Material = Enum.Material.SmoothPlastic; mug.Parent = fx

local wallProp = Instance.new("Part"); wallProp.Name = "OrganizerWallProp"; wallProp.Anchored = true; wallProp.CanCollide = false
wallProp.Size = V(11, 5, 0.35); wallProp.Position = V(-42, 6.2, -14.5); wallProp.Color = Color3.fromRGB(16, 26, 22)
wallProp.Material = Enum.Material.SmoothPlastic; wallProp.Parent = fx
local wallSG = Instance.new("SurfaceGui"); wallSG.Face = Enum.NormalId.Front; wallSG.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
wallSG.PixelsPerStud = 46; wallSG.Parent = wallProp
local wallLbl = Instance.new("TextLabel"); wallLbl.Size = UDim2.fromScale(1, 1); wallLbl.BackgroundColor3 = Color3.fromRGB(14, 26, 20)
wallLbl.Font = Enum.Font.GothamBlack; wallLbl.TextScaled = true; wallLbl.TextColor3 = ZOMBIE_GREEN; wallLbl.Text = "RECURRING: Q1 SYNC (DORMANT)"; wallLbl.Parent = wallSG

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
endLabel.TextColor3 = Color3.new(1, 1, 1); endLabel.Text = "DELETE THE SERIES, NOT JUST TODAY."; endLabel.Visible = false; endLabel.Parent = stage

local banner = Instance.new("TextLabel"); banner.AnchorPoint = Vector2.new(0.5, 0); banner.Position = UDim2.fromScale(0.5, 0.08); banner.Size = UDim2.fromScale(0.84, 0.07)
banner.BackgroundColor3 = Color3.fromRGB(28, 130, 58); banner.Font = Enum.Font.GothamBlack; banner.TextScaled = true; banner.TextColor3 = Color3.new(1, 1, 1)
banner.Text = "WAITING FOR ORGANIZER (APRIL)"; banner.Visible = false; banner.Parent = stage
Instance.new("UICorner", banner).CornerRadius = UDim.new(0.2, 0)

local black = Instance.new("Frame"); black.Size = UDim2.fromScale(1, 1); black.BackgroundColor3 = Color3.new(0, 0, 0); black.BorderSizePixel = 0; black.ZIndex = 10; black.Visible = false; black.Parent = gui
local cd = Instance.new("TextLabel"); cd.Size = UDim2.fromScale(1, 0.25); cd.Position = UDim2.fromScale(0, 0.375); cd.BackgroundTransparency = 1; cd.Font = Enum.Font.GothamBlack
cd.TextScaled = true; cd.TextColor3 = Color3.new(1, 1, 1); cd.Text = ""; cd.Parent = black

----------------------------------------------------------------- state (pure function of t)
local function events(t)
	applyLightingState(t)
	local activeHaunt = t >= MUG_SKULL and t < POP_VANISH
	local driftU = (t >= CHAIRS_DRIFT) and smooth((t - CHAIRS_DRIFT) / 2.6) or 0

	if t < MIA_CLEAR then
		put("Sam", -42, -2, 0); put("Leo", -48, -8, 180); put("Mia", -38, 4, -90); put("Ravi", -46, 4, 90)
	elseif t < TUE_COLD then
		put("Sam", 0, -4, 0); put("Leo", 10, -4, 0); put("Mia", -10, 6, 180); put("Ravi", 6, 36, 180)
	elseif t < CHAIRS_DRIFT then
		put("Sam", -10, -4, 0); put("Leo", 10, -4, 0); put("Mia", -10, 6, 180); put("Ravi", 6, 36, 180)
	else
		put("Sam", lerp(-10, -42, driftU), lerp(-4, -2, driftU), 0)
		put("Leo", lerp(10, -48, driftU), lerp(-4, -8, driftU), 180)
		put("Mia", lerp(-10, -38, driftU), lerp(6, 4, driftU), -90)
		put("Ravi", lerp(6, -46, driftU), lerp(36, 4, driftU), 90)
	end

	for _, n in ipairs(ALL) do
		local g = SKULL_GUI[n]
		g.gui.Enabled = t < END_CARD
		if activeHaunt then
			g.lbl.Text = (t >= DEL_TODAY) and "SKULL x2!!" or "ZOMBIE CALL!"
			g.stroke.Color = ZOMBIE_GREEN
			g.lbl.TextColor3 = ZOMBIE_GREEN
			g.gui.StudsOffset = V(0, 3.0 + math.sin(t * 7) * 0.18, 0)
		elseif t >= POP_VANISH then
			g.lbl.Text = "PURGED"
			g.stroke.Color = TEAL
			g.lbl.TextColor3 = TEAL
		else
			g.lbl.Text = (t >= MIA_CLEAR and t < TUE_COLD) and "CLEARED" or "DORMANT"
			g.stroke.Color = PALE_GREEN
			g.lbl.TextColor3 = PALE_GREEN
		end
	end

	-- 3D ZombieSkull3D_1..6
	local skullBase = (t < CHAIRS_DRIFT) and (mug.Position + V(0, 1.8, 0)) or V(-42, 6.2, -2)
	local skullCount = (t >= DEL_TODAY) and 6 or ((t >= MORE_POP) and 4 or ((t >= MUG_SKULL) and 1 or 0))
	if not activeHaunt then skullCount = 0 end
	for i = 1, 6 do
		local s = SKULLS[i]
		s.Transparency = (i <= skullCount) and 0.15 or 1
		local ang = t * 2.4 + i * (math.pi * 2 / 6)
		local r = (i == 1 and t < MORE_POP) and 0.1 or 4.2
		s.Position = skullBase + V(math.cos(ang) * r, math.sin(t * 4 + i) * 0.5, math.sin(ang) * r)
	end

	if t >= WALL_APRIL and t < POP_VANISH then
		wallLbl.Text = "WAITING FOR ORGANIZER\nFROM APRIL"
		wallLbl.TextColor3 = RED
	elseif t >= POP_VANISH then
		wallLbl.Text = "SERIES PURGED\n0 RECURRING SKULLS"
		wallLbl.TextColor3 = TEAL
	else
		wallLbl.Text = "RECURRING: Q1 SYNC"
		wallLbl.TextColor3 = ZOMBIE_GREEN
	end

	banner.Visible = (t >= WALL_APRIL and t < POP_VANISH) and t < END_CARD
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
	setDof(17, 9, 0.30, 0.2)
	cam.CFrame = camPath(V(-32, 6.2, 10), V(-33, 6.2, 9), V(-44, 4.2, -2), V(-44, 4.2, -2), smooth(lt / d))
end)

shot(MIA_CLEAR, function()
	play("Mia", "typing"); play("Sam", "pointing")
end, function(t, lt, d)
	cam.FieldOfView = 48
	setDof(11, 5, 0.32, 0.2)
	if t < SAM_SWEEP then
		cam.CFrame = camPath(V(-10, 5.2, 6), V(-10, 4.9, 8.5), V(-10, 4.2, 6), V(-10, 4.2, 6), smooth(lt / math.max(0.1, SAM_SWEEP - MIA_CLEAR)))
	else
		cam.CFrame = camPath(V(-2, 5.0, 2), V(0, 4.8, -1), V(0, 4.6, -12), V(0, 4.6, -12), smooth((t - SAM_SWEEP) / math.max(0.1, TUE_COLD - SAM_SWEEP)))
	end
end)

shot(TUE_COLD, function()
	play("Ravi", "idle")
end, function(t, lt, d)
	cam.FieldOfView = 46
	setDof(7.5, 3.8, 0.40, 0.2)
	if t >= MUG_SKULL then
		play("Ravi", "shocked_recoil")
		once("mug_erupt", function() burst(mug.Position + V(0, 1.4, 0), 50, ZOMBIE_GREEN, "SkullEruptBurst") end)
	end
	cam.CFrame = camPath(V(6, 5.0, 31), V(4, 4.8, 32.5), V(0, 4.6, 35), V(6, 4.0, 33.5), smooth(lt / d))
end)

shot(MORE_POP, function()
	for _, n in ipairs(ALL) do play(n, "shocked_recoil") end
end, function(t, lt, d)
	cam.FieldOfView = 56
	setDof(14, 7, 0.34, 0.2)
	cam.CFrame = camPath(V(0, 6.2, 14), V(-32, 6.2, 10), V(-26, 4.5, 0), V(-44, 4.2, -2), smooth(lt / d))
end)

shot(DEL_TODAY, function()
	play("Sam", "typing"); play("Leo", "facepalm")
end, function(t, lt, d)
	cam.FieldOfView = 48
	setDof(8.5, 4.2, 0.38, 0.2)
	local cf = camPath(V(-42, 4.6, 8), V(-42, 4.4, 5.5), V(-42, 3.8, -2), V(-42, 4.5, -2), smooth(lt / d))
	cam.CFrame = (t >= LEAVE_SER) and shake(cf, 0.1, t) or cf
end)

shot(WALL_APRIL, function()
	play("Mia", "typing"); play("Leo", "facepalm")
end, function(t, lt, d)
	cam.FieldOfView = 46
	setDof(8, 4, 0.40, 0.2)
	if t >= MIA_PURGE then play("Mia", "pointing") end
	if t >= POP_VANISH then
		once("series_purge", function() burst(V(-42, 6.0, -2), 65, TEAL, "SeriesPurgeBurst") end)
	end
	cam.CFrame = camPath(V(-33, 5.0, -4), V(-35, 5.0, -2), V(-48, 4.4, -8), V(-42, 5.4, -12), smooth(lt / d))
end)

shot(END_CARD, function()
	for _, n in ipairs(ALL) do play(n, "idle") end
end, function(t, lt, d)
	cam.FieldOfView = 56
	setDof(16, 9, 0.46, 0.2)
	cam.CFrame = camPath(V(-33, 6.2, 9), V(-32, 6.2, 10), V(-44, 4.2, -2), V(-44, 4.2, -2), smooth(lt / d))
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
