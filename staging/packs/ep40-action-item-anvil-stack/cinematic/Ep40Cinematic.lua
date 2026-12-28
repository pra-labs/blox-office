-- Ep40 "The Action Item Stack" cinematic (LocalScript in StarterPlayer.StarterPlayerScripts, office_base_v2)
-- Zones: conference_room (primary), dev_floor (secondary) | Lighting Preset: normal
-- Overhead device: floating stack of glowing green task clipboards above each head (piles 10 -> 15 -> 20 -> 30 onto Mia, then pushed onto Leo)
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
local END_T = 50.17

-- Line starts (VO seconds, 16 locked lines from preview/vo_timing.json)
local L = {0.00, 3.78, 7.04, 10.24, 13.76, 16.52, 20.42, 23.42, 27.22, 29.46, 32.56, 35.52, 38.42, 41.60, 44.82, 48.00}
local LEO_BRAIN = L[3]      -- "Leo loves brainstorming beside the monitor wall."
local MIA_NOTES = L[5]      -- "Meanwhile, Mia takes notes inside her cubicle."
local TEN_WILD = L[6]       -- "During Tuesday's call, Leo pitched ten wild features."
local CRASH_10 = L[8]       -- "Crash! Ten glowing clipboards slammed over Mia's hair."
local RAVI_FIVE = L[9]      -- "Ravi tossed five more tweaks from the pantry."
local THIRTY_STACK = L[10]  -- "Fifteen. Twenty. Thirty clipboards."
local SCRAPE_CEIL = L[11]   -- "Mia's teetering stack scraped the ceiling panels."
local SAM_CATCH = L[12]     -- "Sam caught her chair before she tipped sideways."
local LEO_CLAP = L[13]      -- "Leo clapped happily, Awesome alignment, wrap early!"
local PUSH_TOWER = L[15]    -- "Mia calmly pushed her entire tower onto Leo."
local END_CARD = L[16]      -- "Assign owners, not just ideas."

local GREEN = Color3.fromRGB(72, 235, 128)
local GOLD = Color3.fromRGB(245, 198, 66)
local TEAL = Color3.fromRGB(36, 198, 192)
local RED = Color3.fromRGB(240, 58, 72)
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
local function put(n, x, z, yaw, rollDeg)
	C[n]:PivotTo(CFrame.new(x, groundAt(x, z) + HIP[n], z) * CFrame.Angles(0, math.rad(yaw or 0), math.rad(rollDeg or 0)))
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
	local p = Instance.new("Part"); p.Name = name or "ClipboardBurst"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false
	p.Transparency = 1; p.Size = V(1, 1, 1); p.Position = pos; p.Parent = fx
	local e = Instance.new("ParticleEmitter"); e.Rate = 0; e.TimeScale = SPEED; e.LightEmission = 0.8
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(color or GREEN)
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.38), NumberSequenceKeypoint.new(1, 0)})
	e.Speed = NumberRange.new(5, 11); e.SpreadAngle = Vector2.new(180, 180); e.Lifetime = NumberRange.new(0.45, 0.9); e.Drag = 4
	e.Parent = p; e:Emit(count or 40); Debris:AddItem(p, 4 / SPEED)
end
local fired = {}
local function once(key, fn) if not fired[key] then fired[key] = true; fn() end end

-- Overhead ActionClipboardGui
local CLIP_GUI = {}
for _, n in ipairs(ALL) do
	local head = C[n]:WaitForChild("Head")
	local bb = Instance.new("BillboardGui"); bb.Name = "ActionClipboardGui"; bb.Adornee = head; bb.Size = UDim2.fromOffset(118, 72)
	bb.StudsOffset = V(0, 3.0, 0); bb.AlwaysOnTop = true; bb.Parent = head
	local fr = Instance.new("Frame"); fr.Size = UDim2.fromScale(1, 1); fr.BackgroundColor3 = Color3.fromRGB(20, 44, 30)
	fr.BackgroundTransparency = 0.18; fr.BorderSizePixel = 0; fr.Parent = bb
	Instance.new("UICorner", fr).CornerRadius = UDim.new(0.22, 0)
	local st = Instance.new("UIStroke"); st.Thickness = 3; st.Color = GREEN; st.Parent = fr
	local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.fromScale(0.92, 0.86); lbl.Position = UDim2.fromScale(0.04, 0.07)
	lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.GothamBlack; lbl.TextScaled = true; lbl.TextColor3 = GREEN
	lbl.Text = "TASKS: 0"; lbl.Parent = fr
	CLIP_GUI[n] = {gui = bb, frame = fr, stroke = st, lbl = lbl}
end

-- 30 3D glowing green clipboards (ClipboardTower_1..30)
local BOARDS = {}
for i = 1, 30 do
	local p = Instance.new("Part"); p.Name = "ClipboardTower_" .. i; p.Anchored = true; p.CanCollide = false; p.CanQuery = false
	p.Size = V(2.0, 0.24, 1.5); p.Material = Enum.Material.Neon; p.Color = GREEN; p.Transparency = 1; p.Parent = fx
	BOARDS[i] = p
end

local wallProp = Instance.new("Part"); wallProp.Name = "MonitorWallAlignProp"; wallProp.Anchored = true; wallProp.CanCollide = false
wallProp.Size = V(10, 5, 0.35); wallProp.Position = V(0, 6.2, -13); wallProp.Color = Color3.fromRGB(22, 28, 38)
wallProp.Material = Enum.Material.SmoothPlastic; wallProp.Parent = fx
local wallSG = Instance.new("SurfaceGui"); wallSG.Face = Enum.NormalId.Front; wallSG.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
wallSG.PixelsPerStud = 48; wallSG.Parent = wallProp
local wallLbl = Instance.new("TextLabel"); wallLbl.Size = UDim2.fromScale(1, 1); wallLbl.BackgroundColor3 = Color3.fromRGB(18, 28, 26)
wallLbl.Font = Enum.Font.GothamBlack; wallLbl.TextScaled = true; wallLbl.TextColor3 = GREEN; wallLbl.Text = "ACTION ITEMS: ASSIGNED"; wallLbl.Parent = wallSG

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
endLabel.TextColor3 = Color3.new(1, 1, 1); endLabel.Text = "ASSIGN OWNERS, NOT JUST IDEAS."; endLabel.Visible = false; endLabel.Parent = stage

local banner = Instance.new("TextLabel"); banner.AnchorPoint = Vector2.new(0.5, 0); banner.Position = UDim2.fromScale(0.5, 0.08); banner.Size = UDim2.fromScale(0.84, 0.07)
banner.BackgroundColor3 = RED; banner.Font = Enum.Font.GothamBlack; banner.TextScaled = true; banner.TextColor3 = Color3.new(1, 1, 1)
banner.Text = "MIA: 30 UNASSIGNED TASKS"; banner.Visible = false; banner.Parent = stage
Instance.new("UICorner", banner).CornerRadius = UDim.new(0.2, 0)

local black = Instance.new("Frame"); black.Size = UDim2.fromScale(1, 1); black.BackgroundColor3 = Color3.new(0, 0, 0); black.BorderSizePixel = 0; black.ZIndex = 10; black.Visible = false; black.Parent = gui
local cd = Instance.new("TextLabel"); cd.Size = UDim2.fromScale(1, 0.25); cd.Position = UDim2.fromScale(0, 0.375); cd.BackgroundTransparency = 1; cd.Font = Enum.Font.GothamBlack
cd.TextScaled = true; cd.TextColor3 = Color3.new(1, 1, 1); cd.Text = ""; cd.Parent = black

----------------------------------------------------------------- state (pure function of t)
local function miaBoardCount(t)
	if t < CRASH_10 then return 1
	elseif t < RAVI_FIVE then return 10
	elseif t < THIRTY_STACK then return 15
	elseif t < SCRAPE_CEIL then return 25
	else return 30 end
end

local function events(t)
	local transferred = t >= PUSH_TOWER
	local transferU = transferred and smooth((t - PUSH_TOWER) / 1.1) or 0

	-- Primary conference_room & secondary dev_floor slots
	if t < LEO_BRAIN then
		put("Sam", -42, -2, 0)
		put("Leo", -48, -8, 180)
		put("Mia", -38, 4, -90)
		put("Ravi", -46, 4, 90)
	elseif t < RAVI_FIVE then
		put("Sam", -10, -4, 0)
		put("Leo", -48, -8, 180)
		put("Mia", -10, 6, 180)
		put("Ravi", 6, 36, 180)
	elseif t < LEO_CLAP then
		put("Sam", -10, 3, 180)
		put("Leo", -48, -8, 180)
		put("Mia", -10, 6, 180, (t >= SAM_CATCH) and -6 or -14 * math.sin(t * 5))
		put("Ravi", 6, 36, 180)
	else
		put("Sam", -42, -2, 0)
		put("Leo", -48, -8, 180)
		put("Mia", lerp(-38, -44, transferU), lerp(4, -5, transferU), -90)
		put("Ravi", -46, 4, 90)
	end

	local count = miaBoardCount(t)
	for _, n in ipairs(ALL) do
		local g = CLIP_GUI[n]
		g.gui.Enabled = t < END_CARD
		if n == "Mia" then
			local mc = transferred and 0 or count
			g.lbl.Text = "TASKS: " .. mc
			g.stroke.Color = (mc >= 10) and RED or GREEN
			g.lbl.TextColor3 = (mc >= 10) and RED or GREEN
		elseif n == "Leo" then
			local lc = transferred and 30 or 0
			g.lbl.Text = (lc == 0) and "OWNER: 0" or "TASKS: 30!"
			g.stroke.Color = (lc > 0) and RED or GOLD
			g.lbl.TextColor3 = (lc > 0) and RED or GOLD
		else
			g.lbl.Text = "TASKS: 1"
			g.stroke.Color = GREEN
			g.lbl.TextColor3 = GREEN
		end
	end

	-- Position 3D ClipboardTower_1..30 above Mia (or sliding onto Leo at PUSH_TOWER)
	local miaH = headPos("Mia") + V(0, 2.2, 0)
	local leoH = headPos("Leo") + V(0, 2.2, 0)
	local baseOrigin = miaH:Lerp(leoH, transferU)
	local sway = (t >= THIRTY_STACK and not transferred) and math.sin(t * 4.5) * 0.14 or 0.02
	for i = 1, 30 do
		local b = BOARDS[i]
		local visible = i <= count
		b.Transparency = visible and 0.15 or 1
		b.Color = (count >= 20) and GOLD or GREEN
		if visible then
			local yOff = (i - 1) * 0.28
			local xOff = math.sin(i * 0.9 + t * 2) * 0.12 + sway * i * 0.2
			b.CFrame = CFrame.new(baseOrigin + V(xOff, yOff, 0)) * CFrame.Angles(0, i * 0.18, sway * 0.4)
		end
	end

	wallLbl.Text = transferred and "30 TASKS -> LEO\nOWNERS ASSIGNED!" or string.format("MIA TASKS: %d  |  LEO: 0", count)
	wallLbl.TextColor3 = (count >= 10 and not transferred) and RED or GREEN
	banner.Visible = (count >= 15 and not transferred) and t < END_CARD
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
	cam.CFrame = camPath(V(-32, 6.2, 10), V(-33, 6.0, 9), V(-44, 4.2, -2), V(-44, 4.2, -2), smooth(lt / d))
end)

shot(LEO_BRAIN, function()
	play("Leo", "pointing"); play("Mia", "typing")
end, function(t, lt, d)
	cam.FieldOfView = 48
	setDof(11, 5.5, 0.26, 0.2)
	if t < MIA_NOTES then
		cam.CFrame = camPath(V(-35, 5.2, 4), V(-37, 5.0, 2), V(-48, 4.5, -8), V(-48, 4.5, -8), smooth(lt / math.max(0.1, MIA_NOTES - LEO_BRAIN)))
	else
		cam.CFrame = camPath(V(-10, 5.2, 6), V(-10, 4.9, 8.5), V(-10, 4.2, 6), V(-10, 4.2, 6), smooth((t - MIA_NOTES) / math.max(0.1, TEN_WILD - MIA_NOTES)))
	end
end)

shot(TEN_WILD, function()
	play("Leo", "pointing"); play("Mia", "typing")
end, function(t, lt, d)
	cam.FieldOfView = 48
	setDof(9, 4.5, 0.30, 0.2)
	if t < CRASH_10 then
		cam.CFrame = camPath(V(-33, 5.0, -4), V(-36, 4.9, -5), V(-48, 4.4, -8), V(-48, 4.4, -8), smooth(lt / math.max(0.1, CRASH_10 - TEN_WILD)))
	else
		play("Mia", "facepalm")
		once("slam_10", function() burst(headPos("Mia") + V(0, 2.5, 0), 50, GREEN, "ClipboardSlamBurst") end)
		local u = smooth((t - CRASH_10) / math.max(0.1, RAVI_FIVE - CRASH_10))
		cam.CFrame = shake(camPath(V(-10, 5.2, 9.5), V(-10, 4.9, 8.2), V(-10, 4.8, 6), V(-10, 5.2, 6), u), 0.16 * (1 - u), t)
	end
end)

shot(RAVI_FIVE, function()
	play("Ravi", "pointing"); play("Mia", "shocked_recoil")
end, function(t, lt, d)
	cam.FieldOfView = 54
	setDof(12, 6, 0.28, 0.2)
	if t < THIRTY_STACK then
		cam.CFrame = camPath(V(-10, 4.8, 36), V(-6, 4.8, 35), V(6, 4.2, 34), V(6, 4.2, 34), smooth(lt / math.max(0.1, THIRTY_STACK - RAVI_FIVE)))
	else
		local u = smooth((t - THIRTY_STACK) / math.max(0.1, SAM_CATCH - THIRTY_STACK))
		cam.CFrame = camPath(V(0, 6.2, 14), V(-6, 6.2, 13), V(-10, 5.5, 6), V(-10, 9.5, 6), u)
	end
end)

shot(SAM_CATCH, function()
	play("Sam", "shocked_recoil"); play("Mia", "shocked_recoil")
end, function(t, lt, d)
	cam.FieldOfView = 46
	setDof(7.5, 4, 0.35, 0.2)
	cam.CFrame = camPath(V(-10, 5.2, 9.5), V(-10, 4.6, 8.0), V(-10, 4.2, 6), V(-10, 4.4, 6), smooth(lt / d))
end)

shot(LEO_CLAP, function()
	play("Leo", "idle"); play("Mia", "pointing")
end, function(t, lt, d)
	cam.FieldOfView = 48
	setDof(8.5, 4.5, 0.38, 0.2)
	if t >= PUSH_TOWER then
		play("Leo", "shocked_recoil")
		once("tower_push", function() burst(headPos("Leo") + V(0, 3.0, 0), 60, GOLD, "TowerTransferBurst") end)
	end
	cam.CFrame = camPath(V(-35, 5.2, 4), V(-38, 5.0, 2), V(-48, 4.5, -8), V(-48, 5.5, -8), smooth(lt / d))
end)

shot(END_CARD, function()
	for _, n in ipairs(ALL) do play(n, "idle") end
end, function(t, lt, d)
	cam.FieldOfView = 54
	setDof(14, 8, 0.42, 0.2)
	cam.CFrame = camPath(V(-42, 4.6, 8), V(-42, 5.4, 11), V(-42, 3.8, -2), V(-42, 3.8, -2), smooth(lt / d))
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
	s.update(t, t - s.t0, math.max(0.05, d))
end)
