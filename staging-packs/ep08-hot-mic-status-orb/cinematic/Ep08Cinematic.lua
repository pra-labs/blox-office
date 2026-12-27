-- Ep08 "The Hot Mic Orb" cinematic (LocalScript in StarterPlayer.StarterPlayerScripts)
-- Overhead device: floating mute status orb above each head (cool blue when muted, pulsing neon crimson when live).
-- Ravi's orb flips bright pulsing crimson at L[9] while his pantry laptop is open; slams shut at L[14].
-- Pure function of t = voiceover seconds. Workspace attributes: CineStartAt, Countdown, CineSpeed.
-- Timings: line starts from staging-packs/ep08-hot-mic-status-orb/preview/vo_timing.json (word starts).

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer
local cam = workspace.CurrentCamera
local SPEED = workspace:GetAttribute("CineSpeed") or 1
local START_AT = workspace:GetAttribute("CineStartAt") or 0
local COUNTDOWN = workspace:GetAttribute("Countdown") or 3
local END_T = 49.231

-- Line starts (VO seconds)
local L = {0.00, 3.36, 6.02, 9.26, 12.14, 15.22, 18.64, 21.68, 24.96, 27.62, 31.40, 34.30, 38.12, 41.26, 44.76, 47.64}
local RULE_LIVE = L[3]    -- "Pulsing crimson means the call hears every whisper"
local ROADMAP = L[7]      -- "Leo projected his roadmap onto the monitor wall"
local FLIP = L[9]         -- "Nobody saw Ravi's orb flip bright pulsing crimson"
local BOOM = L[10]        -- "His voice boomed across every speaker on the floor"
local SINK = L[11]        -- "Leo froze while Sam sank under his desk"
local POINT = L[13]       -- "Mia pointed wildly at the glowing ball overhead"
local SLAM = L[14]        -- "Ravi looked up, gasped, and slammed his laptop shut"
local LEFT = L[15]        -- "The wall blinked, Ravi has left the call"
local NEVER = L[16]       -- end card: "Check the orb before speaking."

local COOL_BLUE = Color3.fromRGB(70, 175, 255)
local CRIMSON = Color3.fromRGB(255, 35, 65)
local DARK = Color3.fromRGB(24, 28, 36)
local SLATE = Color3.fromRGB(40, 50, 72)
local OFF_GRAY = Color3.fromRGB(65, 70, 80)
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

----------------------------------------------------------------- world + cast
local castF = workspace:WaitForChild("Cast")
local office = workspace:WaitForChild("OfficeBase")
local C = {}
for _, n in ipairs(ALL) do
	C[n] = castF:WaitForChild(n)
	C[n]:WaitForChild("Humanoid"); C[n]:WaitForChild("HumanoidRootPart"); C[n]:WaitForChild("Head")
end

-- Safely strip any pre-existing BugCounter GUIs from base map / cast
for _, n in ipairs(ALL) do
	pcall(function()
		for _, d in ipairs(C[n]:GetDescendants()) do
			if d.Name:find("BugCounter") and (d:IsA("BillboardGui") or d:IsA("SurfaceGui") or d:IsA("ScreenGui")) then
				d:Destroy()
			end
		end
	end)
end
pcall(function()
	local pg = player:FindFirstChild("PlayerGui")
	if pg then
		for _, g in ipairs(pg:GetDescendants()) do
			if g.Name:find("BugCounter") and (g:IsA("ScreenGui") or g:IsA("BillboardGui")) then
				g:Destroy()
			end
		end
	end
end)

local rpG = RaycastParams.new(); rpG.FilterType = Enum.RaycastFilterType.Include
local walk = {}
if office:FindFirstChild("Floor") then table.insert(walk, office.Floor) end
rpG.FilterDescendantsInstances = walk
local function groundAt(x, z) local r = workspace:Raycast(V(x, 80, z), V(0, -200, 0), rpG) return r and r.Position.Y or 0 end

local HIP = {}
for n, m in pairs(C) do local h = m:FindFirstChildOfClass("Humanoid"); HIP[n] = h.HipHeight + m.HumanoidRootPart.Size.Y / 2 end
local function put(n, x, z, yaw, yOff)
	C[n]:PivotTo(CFrame.new(x, groundAt(x, z) + HIP[n] + (yOff or 0), z) * CFrame.Angles(0, math.rad(yaw or 0), 0))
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

----------------------------------------------------------------- fx
local fx = Instance.new("Folder"); fx.Name = "CineFX"; fx.Parent = workspace
local function burst(pos, n, color)
	local p = Instance.new("Part"); p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.Transparency = 1; p.Size = V(1, 1, 1); p.Position = pos; p.Parent = fx
	local e = Instance.new("ParticleEmitter"); e.Rate = 0; e.TimeScale = SPEED; e.LightEmission = 0.65
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(color or CRIMSON)
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0)})
	e.Speed = NumberRange.new(4, 10); e.SpreadAngle = Vector2.new(180, 180); e.Lifetime = NumberRange.new(0.4, 0.9); e.Drag = 4
	e.Parent = p; e:Emit(n or 40); Debris:AddItem(p, 4 / SPEED)
end
local fired = {}
local function once(key, fn) if not fired[key] then fired[key] = true; fn() end end

----------------------------------------------------------------- overhead mute orbs (BillboardGui + 3D CineFX spheres)
local ORB = {}
local function makeOrb(n)
	local head = C[n]:WaitForChild("Head")
	local bb = Instance.new("BillboardGui"); bb.Name = "MuteOrb"; bb.Adornee = head; bb.Size = UDim2.fromOffset(120, 120)
	bb.StudsOffset = V(0, 3.1, 0); bb.AlwaysOnTop = true; bb.Parent = head

	local ring = Instance.new("Frame"); ring.AnchorPoint = Vector2.new(0.5, 0.5); ring.Position = UDim2.fromScale(0.5, 0.45)
	ring.Size = UDim2.fromOffset(74, 74); ring.BackgroundTransparency = 1; ring.Parent = bb
	Instance.new("UICorner", ring).CornerRadius = UDim.new(1, 0)
	local ringStroke = Instance.new("UIStroke"); ringStroke.Thickness = 4; ringStroke.Color = COOL_BLUE; ringStroke.Transparency = 0.35; ringStroke.Parent = ring

	local core = Instance.new("Frame"); core.AnchorPoint = Vector2.new(0.5, 0.5); core.Position = UDim2.fromScale(0.5, 0.45)
	core.Size = UDim2.fromOffset(52, 52); core.BackgroundColor3 = COOL_BLUE; core.BorderSizePixel = 0; core.Parent = bb
	Instance.new("UICorner", core).CornerRadius = UDim.new(1, 0)
	local coreStroke = Instance.new("UIStroke"); coreStroke.Thickness = 3; coreStroke.Color = Color3.new(1, 1, 1); coreStroke.Transparency = 0.4; coreStroke.Parent = core

	local tag = Instance.new("TextLabel"); tag.AnchorPoint = Vector2.new(0.5, 1); tag.Position = UDim2.fromScale(0.5, 0.98)
	tag.Size = UDim2.fromOffset(88, 24); tag.BackgroundColor3 = DARK; tag.Font = Enum.Font.GothamBlack; tag.TextScaled = true
	tag.TextColor3 = COOL_BLUE; tag.Text = "MUTED"; tag.Parent = bb
	Instance.new("UICorner", tag).CornerRadius = UDim.new(0.3, 0)

	local part = Instance.new("Part"); part.Name = "MuteOrb_" .. n; part.Shape = Enum.PartType.Ball
	part.Size = V(1.15, 1.15, 1.15); part.Material = Enum.Material.Neon; part.Color = COOL_BLUE
	part.Anchored = true; part.CanCollide = false; part.CanQuery = false; part.CastShadow = false; part.Parent = fx
	local light = Instance.new("PointLight"); light.Color = COOL_BLUE; light.Range = 7; light.Brightness = 0.9; light.Parent = part

	ORB[n] = {gui = bb, ring = ring, ringStroke = ringStroke, core = core, tag = tag, part = part, light = light}
end
for _, n in ipairs(ALL) do makeOrb(n) end

----------------------------------------------------------------- runtime CineFX props + office wall
local pantryFloorY = groundAt(32, -20)
local laptopPivot = CFrame.new(32, pantryFloorY + 3.0, -22.2) * CFrame.Angles(0, math.rad(180), 0)
local laptopModel = Instance.new("Model"); laptopModel.Name = "PantryLaptop"; laptopModel.Parent = fx

local lapBase = Instance.new("Part"); lapBase.Name = "LaptopBase"; lapBase.Anchored = true; lapBase.CanCollide = false
lapBase.Size = V(2.4, 0.14, 1.6); lapBase.Color = Color3.fromRGB(48, 52, 60); lapBase.Material = Enum.Material.SmoothPlastic
lapBase.CFrame = laptopPivot; lapBase.Parent = laptopModel

local lapScreen = Instance.new("Part"); lapScreen.Name = "LaptopScreen"; lapScreen.Anchored = true; lapScreen.CanCollide = false
lapScreen.Size = V(2.4, 1.5, 0.1); lapScreen.Color = Color3.fromRGB(30, 34, 42); lapScreen.Material = Enum.Material.SmoothPlastic
lapScreen.Parent = laptopModel
local lapGui = Instance.new("SurfaceGui"); lapGui.Face = Enum.NormalId.Front; lapGui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
lapGui.PixelsPerStud = 60; lapGui.Parent = lapScreen
local lapLabel = Instance.new("TextLabel"); lapLabel.Size = UDim2.fromScale(1, 1); lapLabel.BackgroundColor3 = Color3.fromRGB(18, 22, 30)
lapLabel.Font = Enum.Font.GothamBlack; lapLabel.TextScaled = true; lapLabel.TextColor3 = COOL_BLUE; lapLabel.Text = "CALL ACTIVE"; lapLabel.Parent = lapGui

local speakerPulse = Instance.new("Part"); speakerPulse.Name = "SpeakerPulse"; speakerPulse.Shape = Enum.PartType.Cylinder
speakerPulse.Anchored = true; speakerPulse.CanCollide = false; speakerPulse.CanQuery = false; speakerPulse.CastShadow = false
speakerPulse.Material = Enum.Material.Neon; speakerPulse.Color = CRIMSON; speakerPulse.Transparency = 1
speakerPulse.Size = V(0.15, 4, 4); speakerPulse.CFrame = CFrame.new(-10, groundAt(-10, -4) + 0.2, -4) * CFrame.Angles(0, 0, math.rad(90))
speakerPulse.Parent = fx

local STATUS, STATUS_COL, WALL_LABELS = {}, {}, {}
for i = 1, 4 do
	local s = workspace:FindFirstChild("StatusScreen" .. i, true)
	if s and s:IsA("BasePart") then
		table.insert(STATUS, s); STATUS_COL[s] = s.Color
		for _, face in ipairs({Enum.NormalId.Front, Enum.NormalId.Back}) do
			local sg = Instance.new("SurfaceGui"); sg.Face = face; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
			sg.PixelsPerStud = 40; sg.Enabled = false; sg.Parent = s
			local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.fromScale(1, 1); lbl.BackgroundColor3 = SLATE
			lbl.Font = Enum.Font.GothamBlack; lbl.TextScaled = true; lbl.TextColor3 = Color3.new(1, 1, 1); lbl.Text = ""
			lbl.Parent = sg
			table.insert(WALL_LABELS, {gui = sg, lbl = lbl})
		end
	end
end

----------------------------------------------------------------- GUI (9:16 stage, centred)
local gui = Instance.new("ScreenGui"); gui.IgnoreGuiInset = true; gui.ResetOnSpawn = false; gui.DisplayOrder = 10
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; gui.Parent = player.PlayerGui
local stage = Instance.new("Frame"); stage.AnchorPoint = Vector2.new(0.5, 0.5); stage.Position = UDim2.fromScale(0.5, 0.5)
stage.Size = UDim2.fromScale(1, 1); stage.BackgroundTransparency = 1; stage.Parent = gui
local ar = Instance.new("UIAspectRatioConstraint"); ar.AspectRatio = 9 / 16; ar.Parent = stage

local card = Instance.new("Frame"); card.Size = UDim2.fromScale(1, 1); card.BackgroundColor3 = Color3.new(0, 0, 0)
card.BackgroundTransparency = 1; card.BorderSizePixel = 0; card.Parent = gui
local endLabel = Instance.new("TextLabel"); endLabel.Size = UDim2.fromScale(0.9, 0.2); endLabel.Position = UDim2.fromScale(0.05, 0.2)
endLabel.BackgroundTransparency = 1; endLabel.Font = Enum.Font.GothamBlack; endLabel.TextScaled = true
endLabel.TextColor3 = Color3.new(1, 1, 1); endLabel.Text = "Check the orb before speaking."; endLabel.Visible = false; endLabel.Parent = stage

local flash = Instance.new("Frame"); flash.Size = UDim2.fromScale(1, 1); flash.BackgroundColor3 = CRIMSON
flash.BackgroundTransparency = 1; flash.BorderSizePixel = 0; flash.Parent = gui

local banner = Instance.new("TextLabel"); banner.AnchorPoint = Vector2.new(0.5, 0); banner.Position = UDim2.fromScale(0.5, 0.08)
banner.Size = UDim2.fromScale(0.82, 0.07); banner.BackgroundColor3 = CRIMSON; banner.Font = Enum.Font.GothamBlack
banner.TextScaled = true; banner.TextColor3 = Color3.new(1, 1, 1); banner.Text = "HOT MIC: RAVI (LIVE)"
banner.Visible = false; banner.Parent = stage
Instance.new("UICorner", banner).CornerRadius = UDim.new(0.2, 0)

local leftBanner = Instance.new("TextLabel"); leftBanner.AnchorPoint = Vector2.new(0.5, 0); leftBanner.Position = UDim2.fromScale(0.5, 0.165)
leftBanner.Size = UDim2.fromScale(0.84, 0.07); leftBanner.BackgroundColor3 = Color3.fromRGB(35, 38, 48); leftBanner.Font = Enum.Font.GothamBlack
leftBanner.TextScaled = true; leftBanner.TextColor3 = Color3.new(1, 1, 1); leftBanner.Text = "RAVI HAS LEFT THE CALL"
leftBanner.Visible = false; leftBanner.Parent = stage
Instance.new("UICorner", leftBanner).CornerRadius = UDim.new(0.2, 0)

local black = Instance.new("Frame"); black.Size = UDim2.fromScale(1, 1); black.BackgroundColor3 = Color3.new(0, 0, 0)
black.BorderSizePixel = 0; black.Visible = false; black.Parent = gui
local cd = Instance.new("TextLabel"); cd.Size = UDim2.fromScale(1, 0.25); cd.Position = UDim2.fromScale(0, 0.375)
cd.BackgroundTransparency = 1; cd.Font = Enum.Font.GothamBlack; cd.TextScaled = true; cd.TextColor3 = Color3.new(1, 1, 1); cd.Text = ""; cd.Parent = black

----------------------------------------------------------------- state (pure functions of t)
local function updateOrbs(t)
	local demoCrimson = (t >= RULE_LIVE and t < L[4])
	local raviLive = (t >= FLIP and t < LEFT)
	local raviOff = (t >= LEFT)

	for _, n in ipairs(ALL) do
		local o = ORB[n]
		local isCrimson = (n == "Leo" and demoCrimson) or (n == "Ravi" and raviLive)
		local isOff = (n == "Ravi" and raviOff)
		local col = isOff and OFF_GRAY or (isCrimson and CRIMSON or COOL_BLUE)
		local bob = math.sin(t * 2.6 + (#n)) * 0.18
		local hp = headPos(n)

		o.part.Position = hp + V(0, 2.75 + bob, 0)
		o.part.Color = col
		o.light.Color = col
		o.core.BackgroundColor3 = col
		o.ringStroke.Color = col
		o.tag.TextColor3 = col
		o.tag.Text = isOff and "OFF" or (isCrimson and "LIVE" or "MUTED")

		if isCrimson then
			local pulse = 0.5 + 0.5 * math.sin((t - FLIP) * 14)
			local sz = lerp(52, 66, pulse)
			o.core.Size = UDim2.fromOffset(sz, sz)
			local rsz = lerp(70, 108, (t * 2.2) % 1)
			o.ring.Size = UDim2.fromOffset(rsz, rsz)
			o.ringStroke.Transparency = lerp(0.1, 0.9, (t * 2.2) % 1)
			o.part.Size = V(1.35 + 0.25 * pulse, 1.35 + 0.25 * pulse, 1.35 + 0.25 * pulse)
			o.light.Brightness = 1.6 + 1.4 * pulse
		else
			o.core.Size = UDim2.fromOffset(52, 52)
			o.ring.Size = UDim2.fromOffset(74, 74)
			o.ringStroke.Transparency = isOff and 0.8 or 0.4
			o.part.Size = V(1.15, 1.15, 1.15)
			o.light.Brightness = isOff and 0.1 or 0.85
		end
	end
end

local function events(t)
	-- Character placement (Sam sinks under his desk at SINK)
	local sinkU = smooth((t - SINK) / 0.65)
	local samYOff = (t >= SINK) and lerp(0, -2.5, sinkU) or 0
	put("Sam", -20, -2, 90, samYOff)
	put("Mia", -26, 14, 180)
	put("Leo", -8, -10, 180)
	put("Ravi", 32, -20, 180)

	updateOrbs(t)

	-- Pantry laptop open -> slams shut at SLAM
	local slamU = smooth((t - SLAM) / 0.22)
	local lidDeg = (t >= SLAM) and lerp(-105, -2, slamU) or -105
	local hinge = laptopPivot * CFrame.new(0, 0.07, -0.78)
	lapScreen.CFrame = hinge * CFrame.Angles(math.rad(lidDeg), 0, 0) * CFrame.new(0, 0.75, 0)
	lapLabel.Text = (t >= FLIP and t < SLAM) and "MIC LIVE!" or "CALL ACTIVE"
	lapLabel.TextColor3 = (t >= FLIP and t < SLAM) and CRIMSON or COOL_BLUE

	-- Monitor wall states
	local showWall = (t >= ROADMAP)
	local wallCol = SLATE
	local wallText = "Q3 ROADMAP"
	if t >= LEFT then
		wallCol = DARK
		wallText = "RAVI HAS LEFT THE CALL"
	elseif t >= BOOM then
		wallCol = CRIMSON
		wallText = "AUDIO LIVE: RAVI"
	end
	for _, s in ipairs(STATUS) do s.Color = showWall and wallCol or STATUS_COL[s] end
	for _, w in ipairs(WALL_LABELS) do
		w.gui.Enabled = showWall
		w.lbl.BackgroundColor3 = wallCol
		w.lbl.Text = wallText
	end

	-- Floor speaker shockwave during BOOM..SLAM
	if t >= BOOM and t < SLAM then
		local u = ((t - BOOM) * 1.4) % 1
		local rad = lerp(4, 38, u)
		speakerPulse.Size = V(0.12, rad, rad)
		speakerPulse.Transparency = lerp(0.25, 1, u)
	else
		speakerPulse.Transparency = 1
	end

	-- Banners & flashes (all hidden before NEVER so end card is clean)
	local hotOn = (t >= BOOM and t < LEFT)
	flash.BackgroundTransparency = hotOn and (0.72 + 0.2 * math.sin((t - BOOM) * 12) ^ 2) or 1
	banner.Visible = (t >= FLIP and t < LEFT and t < NEVER)
	leftBanner.Visible = (t >= LEFT and t < NEVER)

	-- End card
	card.BackgroundTransparency = t >= NEVER and (1 - 0.88 * easeOut((t - NEVER) / 0.5)) or 1
	endLabel.Visible = t >= NEVER
end

----------------------------------------------------------------- SHOTS
local shots = {}
local function shot(t0, enter, update) table.insert(shots, {t0 = t0, enter = enter, update = update}) end
local function idleAll() for _, n in ipairs(ALL) do play(n, "idle") end end

-- L1 wide aerial establishing everyone with floating mute orbs
shot(L[1], idleAll, function(t, lt, d)
	cam.FieldOfView = 56
	cam.CFrame = camPath(V(-42.1, 53.6, 71.3), V(-40.6, 51.1, 68.1), V(-9.8, 0.4, 3.8), V(-9.8, 0.4, 3.8), smooth(lt / d))
end)
-- L2 close on Sam's cool blue orb
shot(L[2], function() play("Sam", "idle") end, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(0.8, 1.0, 8.5), hp + V(0.3, 1.6, 5.2), hp + V(0, 1.2, 0), hp + V(0, 1.8, 0), smooth(lt / d))
end)
-- L3 pulsing crimson rule demo
shot(L[3], function() play("Leo", "idle") end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 46
	cam.CFrame = camPath(hp + V(3.5, 1.6, 8), hp + V(2.0, 1.9, 5.5), hp + V(0, 1.6, 0), hp + V(0, 1.8, 0), smooth(lt / d))
end)
-- L4 Sam checks his blue orb inside his cubicle
shot(L[4], function() play("Sam", "idle") end, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 52
	cam.CFrame = camPath(hp + V(6, 0.8, 9), hp + V(4.2, 1.2, 6.4), hp + V(0, 0.8, 0), hp + V(0, 1.3, 0), smooth(lt / d))
end)
-- L5 Mia watches hers closely during morning reviews
shot(L[5], function() play("Mia", "idle") end, function(t, lt, d)
	local hp = headPos("Mia")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(-3.5, 1.4, 9), hp + V(-2, 1.4, 6.5), hp + V(0, 0.9, 0), hp + V(0, 1.2, 0), smooth(lt / d))
end)
-- L6 Wednesday, Ravi joins from the office pantry
shot(L[6], function() play("Ravi", "idle") end, function(t, lt, d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 58
	cam.CFrame = camPath(V(16, 9, -4), V(22, 7, -12), rp, rp, smooth(lt / d))
end)
-- L7 Leo projects his roadmap onto the monitor wall
shot(L[7], function() play("Leo", "idle") end, function(t, lt, d)
	cam.FieldOfView = 56
	cam.CFrame = camPath(V(-4, 7, 10), V(-12, 8, 6), V(-12, 6, -14), V(-12, 6, -14), smooth(lt / d))
end)
-- L8 Ravi whispers to Mia about the ugly charts
shot(L[8], function() play("Ravi", "idle") end, function(t, lt, d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 48
	cam.CFrame = camPath(rp + V(-5.5, 1.2, 6.5), rp + V(-3.8, 1.4, 4.8), rp + V(0, 0.4, 0), rp + V(0, 0.8, 0), smooth(lt / d))
end)
-- L9 Nobody saw Ravi's orb flip bright pulsing crimson
shot(L[9], function() play("Ravi", "idle") end, function(t, lt, d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 44
	cam.CFrame = camPath(rp + V(2.5, 2.2, 6.5), rp + V(1.2, 2.4, 4.2), rp + V(0, 2.0, 0), rp + V(0, 2.3, 0), smooth(lt / d))
	if t >= FLIP then once("flip", function() burst(rp + V(0, 2.8, 0), 45, CRIMSON) end) end
end)
-- L10 Voice booms across every speaker on the floor
shot(L[10], idleAll, function(t, lt, d)
	local amp = 0.18 * (1 - smooth(lt / 0.8))
	local a = lerp(-0.45, 0.45, smooth(lt / d))
	cam.FieldOfView = 62
	cam.CFrame = shake(look(V(-12, 4, -6) + V(math.sin(a) * 44, 15, math.cos(a) * 44), V(-12, 5, -10)), amp, t)
	if t >= BOOM then once("boom", function() burst(V(-10, 4, -4), 50, CRIMSON) end) end
end)
-- L11 Leo freezes while Sam sinks under his desk
shot(L[11], idleAll, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 50
	cam.CFrame = camPath(V(-12, 5, 8), V(-15, 4.5, 5), hp + V(0, 0.5, 0), hp + V(0, 0.2, 0), smooth(lt / d))
end)
-- L12 Ravi keeps talking in the pantry
shot(L[12], function() play("Ravi", "idle") end, function(t, lt, d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 46
	cam.CFrame = camPath(rp + V(-5, 1.4, 6), rp + V(-3.2, 1.6, 4.4), rp + V(0, 1.2, 0), rp + V(0, 1.6, 0), smooth(lt / d))
end)
-- L13 Mia points wildly at the glowing ball overhead
shot(L[13], function() play("Mia", "point") end, function(t, lt, d)
	local hp = headPos("Mia")
	cam.FieldOfView = 50
	cam.CFrame = camPath(hp + V(4.5, 1.2, 9), hp + V(2.5, 1.4, 6.2), hp + V(0, 0.8, 0), hp + V(0, 1.3, 0), smooth(lt / d))
end)
-- L14 Ravi looks up, gasps, and slams his laptop shut
shot(L[14], function() play("Ravi", "idle") end, function(t, lt, d)
	local rp = headPos("Ravi")
	local amp = (t >= SLAM and lt < 0.5) and 0.22 * (1 - smooth(lt / 0.5)) or 0
	cam.FieldOfView = 48
	cam.CFrame = shake(camPath(rp + V(4, 1.8, 7), rp + V(2.4, 1.4, 5), rp + V(0, 1.2, 0), rp - V(0, 0.5, 1), smooth(lt / d)), amp, t)
	if t >= SLAM then once("slam", function() burst(laptopPivot.Position, 35, Color3.fromRGB(220, 220, 230)) end) end
end)
-- L15 Monitor wall blinks: Ravi has left the call
shot(L[15], idleAll, function(t, lt, d)
	cam.FieldOfView = 54
	cam.CFrame = camPath(V(-14, 7, 10), V(-12, 6.5, 4), V(-12, 6, -14), V(-12, 6, -14), smooth(lt / d))
end)
-- L16 pull-back, end card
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
