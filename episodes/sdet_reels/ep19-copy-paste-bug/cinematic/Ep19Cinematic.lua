-- Ep19 "The Copy-Paste Clone" cinematic (LocalScript in StarterPlayer.StarterPlayerScripts)
-- Overhead / hologram device: translucent ghost clone behind the engineer that multiplies into 10 screaming red clones when untested snippet code is pasted.
-- Pure function of t = voiceover seconds. Workspace attributes: CineStartAt, Countdown, CineSpeed.
-- Timings: line starts from staging-packs/ep19-copy-paste-bug/preview/vo_timing.json (word starts).

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer
local cam = workspace.CurrentCamera
local SPEED = workspace:GetAttribute("CineSpeed") or 1
local START_AT = workspace:GetAttribute("CineStartAt") or 0
local COUNTDOWN = workspace:GetAttribute("Countdown") or 3
local END_T = 49.445

-- Line starts (VO seconds, 16 locked lines)
local L = {0.00, 3.58, 6.20, 9.24, 12.16, 15.14, 17.94, 21.76, 25.50, 28.02, 32.14, 35.22, 37.82, 41.46, 44.32, 47.38}
local FADE_RULE = L[2]    -- "Review and test it, and the ghost fades"
local SPAWN_GHOST = L[7]  -- "Instantly, a glowing red ghost floats behind him"
local REJECTS = L[8]      -- "Whenever real users type valid emails, it rejects"
local CLONE_SPLIT = L[9]  -- "Suddenly, Ravi's ghost splits into ten screaming clones"
local AISLE_CLONES = L[10]-- "Red holograms block every aisle across the floor"
local WALL_ZERO = L[11]   -- "On the monitor wall, zero users can register"
local LEO_SHOCK = L[12]   -- "Leo steps from the meeting room in shock"
local CLEAN_SWAP = L[14]  -- "I swap his regex for three clean checks"
local VANISH = L[15]      -- "The screaming clones pop and vanish into air"
local END_CARD = L[16]    -- "Understand every line you paste."

local CYAN = Color3.fromRGB(90, 235, 255)
local TEAL = Color3.fromRGB(40, 200, 200)
local RED = Color3.fromRGB(245, 42, 62)
local CRIMSON = Color3.fromRGB(190, 24, 42)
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
	local p = Instance.new("Part"); p.Name = name or "GhostBurst"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false
	p.Transparency = 1; p.Size = V(1, 1, 1); p.Position = pos; p.Parent = fx
	local e = Instance.new("ParticleEmitter"); e.Rate = 0; e.TimeScale = SPEED; e.LightEmission = 0.8
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(color or RED)
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0)})
	e.Speed = NumberRange.new(5, 11); e.SpreadAngle = Vector2.new(180, 180); e.Lifetime = NumberRange.new(0.4, 0.9); e.Drag = 4
	e.Parent = p; e:Emit(n or 40); Debris:AddItem(p, 4 / SPEED)
end
local fired = {}
local function once(key, fn) if not fired[key] then fired[key] = true; fn() end end

----------------------------------------------------------------- overhead ghost clone BillboardGuis
local GHOST_GUI = {}
local function makeGhostGui(n, col)
	local head = C[n]:WaitForChild("Head")
	local bb = Instance.new("BillboardGui"); bb.Name = "GhostClone"; bb.Adornee = head; bb.Size = UDim2.fromOffset(118, 96)
	bb.StudsOffset = V(0, 2.9, 0); bb.AlwaysOnTop = true; bb.Parent = head

	local body = Instance.new("Frame"); body.AnchorPoint = Vector2.new(0.5, 0.5); body.Position = UDim2.fromScale(0.5, 0.52)
	body.Size = UDim2.fromScale(0.68, 0.82); body.BackgroundColor3 = col; body.BackgroundTransparency = 0.25; body.BorderSizePixel = 0; body.Parent = bb
	Instance.new("UICorner", body).CornerRadius = UDim.new(0.42, 0)
	local st = Instance.new("UIStroke"); st.Thickness = 4; st.Color = col; st.Parent = body

	local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.fromScale(0.9, 0.55); lbl.Position = UDim2.fromScale(0.05, 0.22)
	lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.GothamBlack; lbl.TextScaled = true; lbl.TextColor3 = Color3.new(1, 1, 1)
	lbl.Text = "</>"; lbl.Parent = body

	GHOST_GUI[n] = {gui = bb, body = body, stroke = st, lbl = lbl, col = col}
end
makeGhostGui("Sam", CYAN)
makeGhostGui("Leo", CYAN)
makeGhostGui("Mia", TEAL)
makeGhostGui("Ravi", CYAN)

----------------------------------------------------------------- 10 screaming 3D hologram clones in CineFX
local CLONES = {}
local CLONE_OFFSETS = {
	V(0, 0.4, 3.6),
	V(-4.5, 0.5, 2.4),
	V(4.5, 0.5, 2.4),
	V(-8, 0.6, 5.5),
	V(8, 0.6, 5.5),
	V(-14, 0.5, 10),
	V(-22, 0.5, 8),
	V(-30, 0.5, 12),
	V(-12, 0.5, 18),
	V(-24, 0.5, 20),
}
for i = 1, 10 do
	local m = Instance.new("Model"); m.Name = "RedHologramClone_" .. i; m.Parent = fx
	local torso = Instance.new("Part"); torso.Name = "Torso"; torso.Anchored = true; torso.CanCollide = false; torso.CanQuery = false
	torso.Size = V(2.1, 2.6, 1.1); torso.Material = Enum.Material.Neon; torso.Color = RED; torso.Transparency = 1; torso.Parent = m
	local hd = Instance.new("Part"); hd.Name = "Head"; hd.Shape = Enum.PartType.Ball; hd.Anchored = true; hd.CanCollide = false; hd.CanQuery = false
	hd.Size = V(1.3, 1.3, 1.3); hd.Material = Enum.Material.Neon; hd.Color = RED; hd.Transparency = 1; hd.Parent = m

	local faceBB = Instance.new("BillboardGui"); faceBB.Adornee = hd; faceBB.Size = UDim2.fromOffset(90, 44)
	faceBB.StudsOffset = V(0, 1.3, 0); faceBB.AlwaysOnTop = true; faceBB.Enabled = false; faceBB.Parent = hd
	local fTxt = Instance.new("TextLabel"); fTxt.Size = UDim2.fromScale(1, 1); fTxt.BackgroundColor3 = CRIMSON; fTxt.BackgroundTransparency = 0.2
	fTxt.Font = Enum.Font.GothamBlack; fTxt.TextScaled = true; fTxt.TextColor3 = Color3.new(1, 1, 1); fTxt.Text = "REJECT!"; fTxt.Parent = faceBB
	Instance.new("UICorner", fTxt).CornerRadius = UDim.new(0.25, 0)

	CLONES[i] = {model = m, torso = torso, head = hd, bb = faceBB, txt = fTxt, offset = CLONE_OFFSETS[i]}
end

----------------------------------------------------------------- office props & wall
local RAVI_CUBE = workspace:FindFirstChild("Cubicle_Ravi", true) or workspace:FindFirstChild("Cubicle_Leo", true)
local SCREEN = RAVI_CUBE and RAVI_CUBE:FindFirstChild("MonScreen", true)
local RAVI_GUIS = {}
if SCREEN then
	for _, face in ipairs({Enum.NormalId.Front, Enum.NormalId.Back}) do
		local sg = Instance.new("SurfaceGui"); sg.Face = face; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 60; sg.Enabled = false; sg.Parent = SCREEN
		local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundColor3 = Color3.fromRGB(22, 24, 34); t.Font = Enum.Font.GothamBlack
		t.TextScaled = true; t.TextColor3 = RED; t.Text = "/^([a-z0-9]{1,8})@/"; t.Parent = sg
		table.insert(RAVI_GUIS, {sg = sg, lbl = t})
	end
end

local STATUS, STATUS_COL, WALL_GUIS = {}, {}, {}
for i = 1, 4 do
	local s = workspace:FindFirstChild("StatusScreen" .. i, true)
	if s and s:IsA("BasePart") then
		table.insert(STATUS, s); STATUS_COL[s] = s.Color
		local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Front; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 50; sg.Enabled = false; sg.Parent = s
		local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundColor3 = Color3.fromRGB(48, 8, 16); t.Font = Enum.Font.GothamBlack
		t.TextScaled = true; t.TextColor3 = Color3.fromRGB(255, 110, 125); t.Text = "0 SIGNUPS\nEMAIL REJECTED"; t.Parent = sg
		table.insert(WALL_GUIS, sg)
	end
end

local wallFallback = Instance.new("Part"); wallFallback.Name = "ZeroSignupWallProp"; wallFallback.Anchored = true; wallFallback.CanCollide = false
wallFallback.Size = V(10, 5, 0.4); wallFallback.Position = V(-12, 8, -16); wallFallback.Color = CRIMSON; wallFallback.Material = Enum.Material.Neon
wallFallback.Transparency = 1; wallFallback.Parent = fx
local wallSG = Instance.new("SurfaceGui"); wallSG.Face = Enum.NormalId.Front; wallSG.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; wallSG.PixelsPerStud = 45; wallSG.Enabled = false; wallSG.Parent = wallFallback
local wallLbl = Instance.new("TextLabel"); wallLbl.Size = UDim2.fromScale(1, 1); wallLbl.BackgroundColor3 = Color3.fromRGB(46, 8, 16); wallLbl.Font = Enum.Font.GothamBlack
wallLbl.TextScaled = true; wallLbl.TextColor3 = Color3.fromRGB(255, 110, 120); wallLbl.Text = "REGISTER: 0 USERS  |  VALID EMAIL REJECTED"; wallLbl.Parent = wallSG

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
endLabel.Font = Enum.Font.GothamBlack; endLabel.TextScaled = true; endLabel.TextColor3 = Color3.new(1, 1, 1); endLabel.Text = "UNDERSTAND EVERY LINE YOU PASTE."; endLabel.Visible = false; endLabel.Parent = stage

local banner = Instance.new("TextLabel"); banner.AnchorPoint = Vector2.new(0.5, 0); banner.Position = UDim2.fromScale(0.5, 0.08); banner.Size = UDim2.fromScale(0.84, 0.07)
banner.BackgroundColor3 = RED; banner.Font = Enum.Font.GothamBlack; banner.TextScaled = true; banner.TextColor3 = Color3.new(1, 1, 1); banner.Text = "0 USERS CAN REGISTER"; banner.Visible = false; banner.Parent = stage
Instance.new("UICorner", banner).CornerRadius = UDim.new(0.2, 0)

local badge = Instance.new("TextLabel"); badge.AnchorPoint = Vector2.new(0.5, 0.5); badge.Position = UDim2.fromScale(0.5, 0.22); badge.Size = UDim2.fromScale(0.76, 0.075)
badge.BackgroundColor3 = Color3.fromRGB(20, 42, 46); badge.Font = Enum.Font.GothamBlack; badge.TextScaled = true; badge.TextColor3 = TEAL
badge.Text = "3 CLEAN CHECKS"; badge.Visible = false; badge.Parent = stage
Instance.new("UICorner", badge).CornerRadius = UDim.new(0.2, 0)

local black = Instance.new("Frame"); black.Size = UDim2.fromScale(1, 1); black.BackgroundColor3 = Color3.new(0, 0, 0); black.BorderSizePixel = 0; black.ZIndex = 10; black.Visible = false; black.Parent = gui
local cd = Instance.new("TextLabel"); cd.Size = UDim2.fromScale(1, 0.25); cd.Position = UDim2.fromScale(0, 0.375); cd.BackgroundTransparency = 1; cd.Font = Enum.Font.GothamBlack
cd.TextScaled = true; cd.TextColor3 = Color3.new(1, 1, 1); cd.Text = ""; cd.Parent = black

----------------------------------------------------------------- state (pure functions of t)
local function ghostState(t)
	local fadeU = clamp01((t - FADE_RULE) / 2.2)
	local raviHaunted = t >= SPAWN_GHOST and t < VANISH
	local raviMulti = t >= CLONE_SPLIT and t < VANISH
	for _, n in ipairs(ALL) do
		local g = GHOST_GUI[n]
		if n == "Ravi" then
			g.gui.Enabled = true
			if raviHaunted then
				g.body.BackgroundColor3 = RED
				g.stroke.Color = RED
				g.body.BackgroundTransparency = 0.12
				g.stroke.Transparency = 0
				g.lbl.Text = raviMulti and "x10 !!" or "PASTE!"
				g.gui.StudsOffset = V(math.sin(t * 14) * (raviMulti and 0.35 or 0.1), 2.9 + math.sin(t * 4) * 0.2, 0)
			else
				local transp = (t >= VANISH) and clamp01((t - VANISH) / 0.6) or ((t >= FADE_RULE and t < L[4]) and fadeU or 0.25)
				g.body.BackgroundColor3 = CYAN
				g.stroke.Color = CYAN
				g.body.BackgroundTransparency = lerp(0.25, 1, transp)
				g.stroke.Transparency = transp
				g.lbl.Text = "</>"
				g.gui.StudsOffset = V(0, 2.9, 0)
			end
		else
			local transp = (t >= FADE_RULE) and lerp(0.25, 0.92, fadeU) or 0.25
			g.body.BackgroundTransparency = transp
			g.stroke.Transparency = (t >= FADE_RULE) and lerp(0, 0.85, fadeU) or 0
			g.gui.Enabled = t < L[5]
		end
	end

	-- 3D hologram clones in CineFX
	local raviPos = V(6, groundAt(6, -12) + 3.2, -12)
	for i, cl in ipairs(CLONES) do
		local active = (i == 1 and raviHaunted) or (i >= 2 and raviMulti)
		local spreadU = (i >= 2 and t >= AISLE_CLONES) and smooth((t - AISLE_CLONES) / 1.5) or ((i >= 2 and t >= CLONE_SPLIT) and smooth((t - CLONE_SPLIT) / 0.9) * 0.45 or 0)
		local target = raviPos + cl.offset * (i == 1 and 1 or spreadU)
		local bob = math.sin(t * 6 + i) * 0.35
		local pos = V(target.X, target.Y + bob, target.Z)
		local cf = CFrame.new(pos) * CFrame.Angles(0, t * (i % 2 == 0 and 1.2 or -1.2), 0)
		cl.torso.CFrame = cf
		cl.head.CFrame = cf * CFrame.new(0, 2.1, 0)
		cl.torso.Transparency = active and 0.32 or 1
		cl.head.Transparency = active and 0.25 or 1
		cl.bb.Enabled = active and t < END_CARD
		cl.txt.Text = (i % 2 == 0) and "SCREAM!" or "REJECT!"
	end
end

local function events(t)
	ghostState(t)
	local leoStep = smooth((t - LEO_SHOCK) / 1.5)
	put("Sam", -26, -2, 180)
	put("Leo", lerp(-8, -14, leoStep), lerp(-10, -2, leoStep), 90)
	put("Mia", -26, 14, 180)
	put("Ravi", 6, -12, 180)

	local wallAlert = t >= WALL_ZERO and t < VANISH
	for _, item in ipairs(RAVI_GUIS) do
		item.sg.Enabled = t >= L[5] and t < END_CARD
		if t >= CLEAN_SWAP then
			item.lbl.Text = "3 CLEAN CHECKS\nVALID OK"
			item.lbl.TextColor3 = TEAL
		elseif t >= REJECTS then
			item.lbl.Text = "VALID EMAIL\nREJECTED!"
			item.lbl.TextColor3 = RED
		else
			item.lbl.Text = "/^([a-z0-9]{1,8})@/"
			item.lbl.TextColor3 = Color3.fromRGB(255, 190, 90)
		end
	end

	for _, s in ipairs(STATUS) do s.Color = wallAlert and RED or STATUS_COL[s] end
	for _, sg in ipairs(WALL_GUIS) do sg.Enabled = wallAlert end
	wallFallback.Transparency = (#STATUS == 0 and wallAlert) and 0.15 or 1
	wallSG.Enabled = (#STATUS == 0 and wallAlert)

	flash.BackgroundTransparency = (t >= CLONE_SPLIT and t < VANISH) and (0.72 + 0.2 * math.sin((t - CLONE_SPLIT) * 10) ^ 2) or 1
	banner.Visible = wallAlert and t < END_CARD
	badge.Visible = t >= CLEAN_SWAP and t < END_CARD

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
shot(L[3], function() play("Mia", "point") end, function(t, lt, d)
	local hp = headPos("Mia")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(-3.8, 1.2, 8.5), hp + V(-2, 1.4, 6), hp + V(0, 1.1, 0), hp + V(0, 1.3, 0), smooth(lt / d))
end)
shot(L[4], function() play("Ravi", "idle") end, function(t, lt, d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 52
	cam.CFrame = camPath(rp + V(5, 1.4, 9), rp + V(3, 1.5, 6), rp + V(0, 0.9, 0), rp + V(0, 1.1, 0), smooth(lt / d))
end)
shot(L[5], function() play("Ravi", "idle") end, function(t, lt, d)
	local mp = SCREEN and SCREEN.Position or headPos("Ravi") + V(0, 0, -3)
	cam.FieldOfView = 46
	cam.CFrame = camPath(mp + V(6, 2, 10), mp + V(4, 1.5, 8), mp, mp, smooth(lt / d))
end)
shot(L[6], function() play("Ravi", "idle") end, function(t, lt, d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 48
	cam.CFrame = camPath(rp + V(-5, 1.2, 7), rp + V(-3.4, 1.4, 5.2), rp + V(0, 0.8, 0), rp + V(0, 1.0, 0), smooth(lt / d))
end)
shot(L[7], idleAll, function(t, lt, d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 52
	cam.CFrame = camPath(rp + V(4.5, 1.6, 8.5), rp + V(2.8, 1.8, 6.2), rp + V(0, 1.2, 2), rp + V(0, 1.4, 2.5), smooth(lt / d))
	if t >= SPAWN_GHOST then once("spawn_red_ghost", function() burst(rp + V(0, 1.5, 3), 35, RED, "RedGhostSpawnBurst") end) end
end)
shot(L[8], idleAll, function(t, lt, d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 48
	cam.CFrame = camPath(rp + V(-5.5, 1.4, 6), rp + V(-4, 1.5, 4.5), rp + V(0, 0.9, 0), rp + V(0, 1.1, 0), smooth(lt / d))
end)
shot(L[9], idleAll, function(t, lt, d)
	local rp = headPos("Ravi")
	local amp = 0.22 * (1 - smooth(lt / 0.8))
	cam.FieldOfView = 56
	cam.CFrame = shake(camPath(rp + V(2, 3, 12), rp + V(4, 4, 16), rp + V(0, 1, 2), rp + V(0, 1, 3), smooth(lt / d)), amp, t)
	if t >= CLONE_SPLIT then once("clone_split", function() burst(rp + V(0, 2, 3), 55, RED, "CloneSplitBurst") end) end
end)
shot(L[10], idleAll, function(t, lt, d)
	cam.FieldOfView = 62
	cam.CFrame = camPath(V(10, 12, 14), V(-34, 16, 22), V(-8, 2, -2), V(-16, 2, 2), smooth(lt / d))
end)
shot(L[11], idleAll, function(t, lt, d)
	local a = lerp(-0.45, 0.45, smooth(lt / d))
	cam.FieldOfView = 62
	cam.CFrame = look(V(-12, 4, -6) + V(math.sin(a) * 44, 14, math.cos(a) * 44), V(-12, 6, -14))
end)
shot(L[12], function() play("Leo", "walk") end, function(t, lt, d)
	local hp = headPos("Leo")
	play("Leo", lt < 1.5 and "walk" or "idle")
	cam.FieldOfView = 50
	cam.CFrame = camPath(hp + V(5, 1.4, 8), hp + V(3.2, 1.5, 5.8), hp + V(0, 1.0, 0), hp + V(0, 1.2, 0), smooth(lt / d))
end)
shot(L[13], function() idleAll(); play("Ravi", "point") end, function(t, lt, d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 48
	cam.CFrame = camPath(rp + V(4.8, 1.4, 7.5), rp + V(3.2, 1.5, 5.4), rp + V(0, 1.1, 0), rp + V(0, 1.2, 0), smooth(lt / d))
end)
shot(L[14], function() play("Mia", "point") end, function(t, lt, d)
	local hp = headPos("Mia")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(4, 1.2, 8.2), hp + V(2.4, 1.4, 5.8), hp + V(0, 1.0, 0), hp + V(0, 1.2, 0), smooth(lt / d))
end)
shot(L[15], idleAll, function(t, lt, d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 56
	cam.CFrame = camPath(rp + V(4, 3, 13), rp + V(6, 5, 17), rp + V(-4, 1.5, 2), rp + V(-6, 1.5, 2), smooth(lt / d))
	if t >= VANISH then once("clones_vanish", function() burst(rp + V(0, 2, 3), 65, TEAL, "CloneVanishBurst") end) end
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
