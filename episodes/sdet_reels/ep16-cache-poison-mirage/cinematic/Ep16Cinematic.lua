-- Ep16 "The Cache Mirage" cinematic (LocalScript in StarterPlayer.StarterPlayerScripts)
-- Overhead device: floating truth mirror above each head (crisp live UI when fresh; cracks into flickering pixel ghosts on stale cache).
-- Pure function of t = voiceover seconds. Workspace attributes: CineStartAt, Countdown, CineSpeed.
-- Timings: line starts from staging-packs/ep16-cache-poison-mirage/preview/vo_timing.json (word starts).

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer
local cam = workspace.CurrentCamera
local SPEED = workspace:GetAttribute("CineSpeed") or 1
local START_AT = workspace:GetAttribute("CineStartAt") or 0
local COUNTDOWN = workspace:GetAttribute("Countdown") or 3
local END_T = 51.386

-- Line starts (VO seconds, 16 locked lines)
local L = {0.00, 3.32, 6.18, 10.10, 13.44, 16.24, 18.92, 22.02, 25.50, 29.10, 32.46, 36.06, 39.24, 42.76, 45.70, 48.82}
local CRACK = L[9]        -- "Leo's mirror cracks into flickering pixel ghosts"
local WALL_BREAK = L[10]  -- "Broken pricing tables return across the monitor wall"
local RAVI_YELL = L[12]   -- "Ravi yells, Wait, my screen shows the old bug!"
local FREEZE = L[13]      -- "Leo rushes back, hits hard refresh, and freezes"
local PURGE = L[15]       -- "I purge the CDN cache and clear his mirror"
local END_CARD = L[16]    -- "Always verify in fresh incognito."

local CYAN = Color3.fromRGB(90, 240, 255)
local TEAL = Color3.fromRGB(40, 200, 200)
local GREEN = Color3.fromRGB(92, 255, 140)
local MAGENTA = Color3.fromRGB(255, 65, 170)
local RED = Color3.fromRGB(230, 40, 40)
local DARK = Color3.fromRGB(26, 28, 36)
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
	local p = Instance.new("Part"); p.Name = name or "CacheBurst"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false
	p.Transparency = 1; p.Size = V(1, 1, 1); p.Position = pos; p.Parent = fx
	local e = Instance.new("ParticleEmitter"); e.Rate = 0; e.TimeScale = SPEED; e.LightEmission = 0.7
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(color or CYAN)
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0)})
	e.Speed = NumberRange.new(4, 10); e.SpreadAngle = Vector2.new(180, 180); e.Lifetime = NumberRange.new(0.4, 0.9); e.Drag = 4
	e.Parent = p; e:Emit(n or 40); Debris:AddItem(p, 4 / SPEED)
end
local fired = {}
local function once(key, fn) if not fired[key] then fired[key] = true; fn() end end

----------------------------------------------------------------- overhead truth mirrors
local MIRROR = {}
local function makeMirror(n, accent)
	local head = C[n]:WaitForChild("Head")
	local bb = Instance.new("BillboardGui"); bb.Name = "TruthMirror"; bb.Adornee = head; bb.Size = UDim2.fromOffset(156, 92)
	bb.StudsOffset = V(0, 3.0, 0); bb.AlwaysOnTop = true; bb.Parent = head

	local frame = Instance.new("Frame"); frame.Size = UDim2.fromScale(1, 1); frame.BackgroundColor3 = Color3.fromRGB(16, 28, 38)
	frame.BackgroundTransparency = 0.12; frame.Parent = bb
	Instance.new("UICorner", frame).CornerRadius = UDim.new(0.16, 0)
	local st = Instance.new("UIStroke"); st.Thickness = 5; st.Color = accent; st.Parent = frame

	local bar = Instance.new("Frame"); bar.Size = UDim2.fromScale(0.84, 0.22); bar.Position = UDim2.fromScale(0.08, 0.14)
	bar.BackgroundColor3 = accent; bar.BorderSizePixel = 0; bar.Parent = frame
	Instance.new("UICorner", bar).CornerRadius = UDim.new(0.3, 0)

	local label = Instance.new("TextLabel"); label.Size = UDim2.fromScale(0.86, 0.44); label.Position = UDim2.fromScale(0.07, 0.44)
	label.BackgroundTransparency = 1; label.Font = Enum.Font.GothamBlack; label.TextScaled = true
	label.TextColor3 = Color3.new(1, 1, 1); label.Text = "LIVE $49"; label.Parent = frame

	local crack1 = Instance.new("Frame"); crack1.Size = UDim2.new(1.05, 0, 0, 4); crack1.AnchorPoint = Vector2.new(0.5, 0.5)
	crack1.Position = UDim2.fromScale(0.5, 0.5); crack1.Rotation = 26; crack1.BackgroundColor3 = MAGENTA; crack1.BorderSizePixel = 0
	crack1.Visible = false; crack1.Parent = frame
	local crack2 = Instance.new("Frame"); crack2.Size = UDim2.new(0.95, 0, 0, 4); crack2.AnchorPoint = Vector2.new(0.5, 0.5)
	crack2.Position = UDim2.fromScale(0.52, 0.48); crack2.Rotation = -34; crack2.BackgroundColor3 = RED; crack2.BorderSizePixel = 0
	crack2.Visible = false; crack2.Parent = frame

	local ghosts = {}
	for i = 1, 8 do
		local g = Instance.new("Frame"); g.Size = UDim2.fromOffset(18, 12); g.AnchorPoint = Vector2.new(0.5, 0.5)
		g.Position = UDim2.fromScale(0.5, 0.5); g.BackgroundColor3 = (i % 2 == 0) and MAGENTA or CYAN
		g.BorderSizePixel = 0; g.Visible = false; g.Parent = bb
		ghosts[i] = g
	end

	MIRROR[n] = {gui = bb, frame = frame, stroke = st, bar = bar, label = label, crack1 = crack1, crack2 = crack2, ghosts = ghosts, accent = accent}
end
makeMirror("Sam", GREEN)
makeMirror("Leo", CYAN)
makeMirror("Mia", TEAL)
makeMirror("Ravi", Color3.fromRGB(255, 220, 70))

----------------------------------------------------------------- office props & runtime CineFX wall
local LEO_CUBE = workspace:FindFirstChild("Cubicle_Leo", true)
local SCREEN = LEO_CUBE and LEO_CUBE:FindFirstChild("MonScreen", true)
local LEO_GUIS = {}
if SCREEN then
	for _, face in ipairs({Enum.NormalId.Front, Enum.NormalId.Back}) do
		local sg = Instance.new("SurfaceGui"); sg.Face = face; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 60; sg.Enabled = false; sg.Parent = SCREEN
		local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundColor3 = DARK; t.Font = Enum.Font.GothamBlack
		t.TextScaled = true; t.TextColor3 = CYAN; t.Text = "200 OK\nCACHE HIT"; t.Parent = sg
		table.insert(LEO_GUIS, {sg = sg, lbl = t})
	end
end

local STATUS, STATUS_COL, WALL_GUIS = {}, {}, {}
for i = 1, 4 do
	local s = workspace:FindFirstChild("StatusScreen" .. i, true)
	if s and s:IsA("BasePart") then
		table.insert(STATUS, s); STATUS_COL[s] = s.Color
		local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Front; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 50; sg.Enabled = false; sg.Parent = s
		local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundColor3 = Color3.fromRGB(45, 10, 20); t.Font = Enum.Font.GothamBlack
		t.TextScaled = true; t.TextColor3 = Color3.fromRGB(255, 110, 140); t.Text = "$0.00\nSTALE CACHE"; t.Parent = sg
		table.insert(WALL_GUIS, sg)
	end
end

local wallFallback = Instance.new("Part"); wallFallback.Name = "BrokenPricingWallProp"; wallFallback.Anchored = true; wallFallback.CanCollide = false
wallFallback.Size = V(10, 5, 0.4); wallFallback.Position = V(-12, 8, -16); wallFallback.Color = DARK; wallFallback.Material = Enum.Material.Neon
wallFallback.Transparency = 1; wallFallback.Parent = fx
local wallSG = Instance.new("SurfaceGui"); wallSG.Face = Enum.NormalId.Front; wallSG.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; wallSG.PixelsPerStud = 45; wallSG.Enabled = false; wallSG.Parent = wallFallback
local wallLbl = Instance.new("TextLabel"); wallLbl.Size = UDim2.fromScale(1, 1); wallLbl.BackgroundColor3 = Color3.fromRGB(36, 10, 26); wallLbl.Font = Enum.Font.GothamBlack
wallLbl.TextScaled = true; wallLbl.TextColor3 = Color3.fromRGB(255, 95, 130); wallLbl.Text = "PRICING: $0.00  |  OVERLAP ERROR"; wallLbl.Parent = wallSG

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
endLabel.Font = Enum.Font.GothamBlack; endLabel.TextScaled = true; endLabel.TextColor3 = Color3.new(1, 1, 1); endLabel.Text = "ALWAYS VERIFY IN FRESH INCOGNITO."; endLabel.Visible = false; endLabel.Parent = stage

local banner = Instance.new("TextLabel"); banner.AnchorPoint = Vector2.new(0.5, 0); banner.Position = UDim2.fromScale(0.5, 0.08); banner.Size = UDim2.fromScale(0.84, 0.07)
banner.BackgroundColor3 = RED; banner.Font = Enum.Font.GothamBlack; banner.TextScaled = true; banner.TextColor3 = Color3.new(1, 1, 1); banner.Text = "STALE CACHE: $0 PRICES"; banner.Visible = false; banner.Parent = stage
Instance.new("UICorner", banner).CornerRadius = UDim.new(0.2, 0)

local badge = Instance.new("TextLabel"); badge.AnchorPoint = Vector2.new(0.5, 0.5); badge.Position = UDim2.fromScale(0.5, 0.22); badge.Size = UDim2.fromScale(0.76, 0.075)
badge.BackgroundColor3 = Color3.fromRGB(28, 32, 46); badge.Font = Enum.Font.GothamBlack; badge.TextScaled = true; badge.TextColor3 = CYAN
badge.Text = "INCOGNITO MODE"; badge.Visible = false; badge.Parent = stage
Instance.new("UICorner", badge).CornerRadius = UDim.new(0.2, 0)

local black = Instance.new("Frame"); black.Size = UDim2.fromScale(1, 1); black.BackgroundColor3 = Color3.new(0, 0, 0); black.BorderSizePixel = 0; black.ZIndex = 10; black.Visible = false; black.Parent = gui
local cd = Instance.new("TextLabel"); cd.Size = UDim2.fromScale(1, 0.25); cd.Position = UDim2.fromScale(0, 0.375); cd.BackgroundTransparency = 1; cd.Font = Enum.Font.GothamBlack
cd.TextScaled = true; cd.TextColor3 = Color3.new(1, 1, 1); cd.Text = ""; cd.Parent = black

----------------------------------------------------------------- state (pure functions of t)
local function mirrorState(t)
	local leoCracked = t >= CRACK and t < PURGE
	local raviStale = t >= RAVI_YELL and t < PURGE
	for _, n in ipairs(ALL) do
		local m = MIRROR[n]
		local stale = (n == "Leo" and leoCracked) or (n == "Ravi" and raviStale)
		local flick = (math.sin(t * 29) + math.cos(t * 43)) > 0.1
		m.crack1.Visible = stale
		m.crack2.Visible = stale
		if stale then
			m.stroke.Color = flick and MAGENTA or RED
			m.bar.BackgroundColor3 = RED
			m.label.Text = flick and "$0.00 ???" or "STALE UI"
			m.label.TextColor3 = Color3.fromRGB(255, 130, 160)
			m.frame.BackgroundTransparency = flick and 0.12 or 0.38
		else
			m.stroke.Color = m.accent
			m.bar.BackgroundColor3 = m.accent
			m.label.Text = (n == "Mia") and "INCOGNITO" or "LIVE $49"
			m.label.TextColor3 = Color3.new(1, 1, 1)
			m.frame.BackgroundTransparency = 0.12
		end
		local u = (n == "Leo") and (t - CRACK) or (t - RAVI_YELL)
		for i, g in ipairs(m.ghosts) do
			g.Visible = stale
			if stale then
				local ang = math.rad(i * 45) + u * 3.5
				local rad = 36 + 18 * math.sin(u * 6 + i)
				g.Position = UDim2.new(0.5, math.cos(ang) * rad, 0.5, math.sin(ang) * rad * 0.7)
				g.BackgroundTransparency = ((i + math.floor(t * 16)) % 2 == 0) and 0.1 or 0.65
			end
		end
	end
end

local function events(t)
	mirrorState(t)
	local wallBroken = t >= WALL_BREAK and t < PURGE
	local leoAtPantry = smooth((t - L[7]) / (L[8] - L[7]))
	local leoRushesBack = smooth((t - FREEZE) / 1.4)
	local leoX = (t < L[7]) and -8 or ((t < FREEZE) and lerp(-8, 22, leoAtPantry) or lerp(22, -8, leoRushesBack))
	local leoZ = (t < L[7]) and -10 or ((t < FREEZE) and lerp(-10, -18, leoAtPantry) or lerp(-18, -10, leoRushesBack))
	local leoYaw = (t >= L[7] and t < FREEZE and leoAtPantry < 1) and 105 or 180

	put("Sam", -24, -2, 180)
	put("Leo", leoX, leoZ, leoYaw)
	put("Mia", -26, 14, 180)
	put("Ravi", 32, -20, 180)

	for _, item in ipairs(LEO_GUIS) do
		item.sg.Enabled = t >= L[6] and t < END_CARD
		if wallBroken then
			item.lbl.Text = "HARD REFRESH\n$0.00 ERROR"
			item.lbl.TextColor3 = RED
		else
			item.lbl.Text = (t >= PURGE) and "CDN PURGED\nLIVE $49" or "200 OK\nCACHE HIT"
			item.lbl.TextColor3 = (t >= PURGE) and GREEN or CYAN
		end
	end
	for _, s in ipairs(STATUS) do s.Color = wallBroken and RED or STATUS_COL[s] end
	for _, sg in ipairs(WALL_GUIS) do sg.Enabled = wallBroken end
	wallFallback.Transparency = (#STATUS == 0 and wallBroken) and 0.15 or 1
	wallSG.Enabled = (#STATUS == 0 and wallBroken)

	flash.BackgroundTransparency = (wallBroken and t < END_CARD) and (0.68 + 0.22 * math.sin((t - WALL_BREAK) * 9) ^ 2) or 1
	banner.Visible = wallBroken and t < END_CARD
	badge.Visible = ((t >= L[8] and t < CRACK) or (t >= PURGE and t < END_CARD))
	badge.Text = (t >= PURGE) and "CDN CACHE PURGED" or "FRESH INCOGNITO"
	badge.TextColor3 = (t >= PURGE) and GREEN or CYAN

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
	local hp = headPos("Leo")
	cam.FieldOfView = 50
	cam.CFrame = camPath(hp + V(2, 1.4, 9), hp + V(0.5, 1.6, 5.5), hp + V(0, 1.5, 0), hp + V(0, 1.8, 0), smooth(lt / d))
end)
shot(L[3], function() play("Mia", "idle") end, function(t, lt, d)
	local hp = headPos("Mia")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(-3.5, 1.2, 8.5), hp + V(-2, 1.4, 6), hp + V(0, 1.2, 0), hp + V(0, 1.4, 0), smooth(lt / d))
end)
shot(L[4], function() play("Sam", "idle") end, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 50
	cam.CFrame = camPath(hp + V(4, 1.2, 9), hp + V(2, 1.4, 6.2), hp + V(0, 1.2, 0), hp + V(0, 1.4, 0), smooth(lt / d))
end)
shot(L[5], function() play("Leo", "idle") end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 52
	cam.CFrame = camPath(hp + V(5, 1.2, 8), hp + V(3.5, 1.3, 6), hp + V(0, 0.7, 0), hp + V(0, 0.9, 0), smooth(lt / d))
end)
shot(L[6], function() play("Leo", "idle") end, function(t, lt, d)
	local mp = SCREEN and SCREEN.Position or V(-8, 5, -15)
	cam.FieldOfView = 48
	cam.CFrame = camPath(mp + V(6, 2.2, 11), mp + V(4, 1.6, 8.5), mp, mp, smooth(lt / d))
end)
shot(L[7], function() play("Leo", "walk") end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 56
	cam.CFrame = look(hp + V(-4, 2, 10), hp + V(0, 1, 0))
end)
shot(L[8], function() idleAll(); play("Mia", "point") end, function(t, lt, d)
	local hp = headPos("Mia")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(3.8, 1.2, 8), hp + V(2.2, 1.3, 5.8), hp + V(0, 1.1, 0), hp + V(0, 1.3, 0), smooth(lt / d))
end)
shot(L[9], idleAll, function(t, lt, d)
	local hp = headPos("Leo")
	local amp = 0.18 * (1 - smooth(lt / 0.7))
	cam.FieldOfView = 48
	cam.CFrame = shake(camPath(hp + V(5.5, 1.8, 7), hp + V(3.5, 2.1, 4.8), hp + V(0, 1.8, 0), hp + V(0, 2.0, 0), smooth(lt / d)), amp, t)
	if t >= CRACK then once("mirror_crack", function() burst(hp + V(0, 3, 0), 45, MAGENTA, "MirrorCrackShards") end) end
end)
shot(L[10], idleAll, function(t, lt, d)
	local a = lerp(-0.45, 0.45, smooth(lt / d))
	cam.FieldOfView = 62
	cam.CFrame = look(V(-12, 4, -6) + V(math.sin(a) * 44, 14, math.cos(a) * 44), V(-12, 6, -14))
end)
shot(L[11], idleAll, function(t, lt, d)
	local target = (#STATUS > 0 and STATUS[1].Position) or wallFallback.Position
	cam.FieldOfView = 50
	cam.CFrame = camPath(target + V(8, 2, 16), target + V(-4, 1, 13), target, target, smooth(lt / d))
end)
shot(L[12], function() play("Ravi", "point") end, function(t, lt, d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 50
	cam.CFrame = camPath(rp + V(-5.5, 1.6, 8), rp + V(-3.5, 1.6, 5.5), rp + V(0, 1.2, 0), rp + V(0, 1.4, 0), smooth(lt / d))
end)
shot(L[13], function() play("Leo", "walk") end, function(t, lt, d)
	local hp = headPos("Leo")
	play("Leo", lt < 1.4 and "walk" or "idle")
	cam.FieldOfView = 50
	cam.CFrame = look(hp + V(5, 1.5, 7.5), hp + V(0, 1.2, 0))
end)
shot(L[14], function() play("Leo", "idle") end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 46
	cam.CFrame = camPath(hp + V(-6.2, 1.3, 4.8), hp + V(-4.4, 1.5, 3.4), hp + V(0, 1.3, 0), hp + V(0, 1.5, 0), smooth(lt / d))
end)
shot(L[15], function() play("Mia", "point") end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 54
	cam.CFrame = camPath(hp + V(4, 1.8, 10), hp + V(2, 2.0, 7.5), hp + V(0, 2.0, 0), hp + V(0, 2.2, 0), smooth(lt / d))
	if t >= PURGE then once("cdn_purge", function() burst(hp + V(0, 3, 0), 50, CYAN, "CDNPurgeBurst") end) end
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
