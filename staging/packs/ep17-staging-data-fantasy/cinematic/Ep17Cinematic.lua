-- Ep17 "Staging Data Fantasy" cinematic (LocalScript in StarterPlayer.StarterPlayerScripts)
-- Overhead device: floating gold crown for realistic test data that turns into crumbling orange rust when messy real inputs arrive.
-- Pure function of t = voiceover seconds. Workspace attributes: CineStartAt, Countdown, CineSpeed.
-- Timings: line starts from staging-packs/ep17-staging-data-fantasy/preview/vo_timing.json (word starts).

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer
local cam = workspace.CurrentCamera
local SPEED = workspace:GetAttribute("CineSpeed") or 1
local START_AT = workspace:GetAttribute("CineStartAt") or 0
local COUNTDOWN = workspace:GetAttribute("Countdown") or 3
local END_T = 51.237

-- Line starts (VO seconds, 16 locked lines)
local L = {0.00, 3.38, 7.00, 10.46, 13.52, 16.68, 20.10, 22.88, 26.52, 30.32, 33.96, 36.60, 39.48, 42.94, 45.64, 49.04}
local SHOPPER = L[7]      -- "Then a real shopper signs up with emojis"
local RUST = L[9]         -- "Sam's golden crown turns into crumbling rust"
local CRASH = L[10]       -- "Orange dust rains down as the API crashes"
local WALL_FAIL = L[11]   -- "On the monitor wall, half our signups fail"
local PATCH = L[14]       -- "I paste fifty messy strings into his suite"
local SHINES = L[15]      -- "his patched crown shines again"
local END_CARD = L[16]    -- "Real users break clean inputs."

local GOLD = Color3.fromRGB(255, 208, 56)
local TEAL = Color3.fromRGB(40, 200, 200)
local RUST_COL = Color3.fromRGB(184, 82, 28)
local RUST_DARK = Color3.fromRGB(115, 52, 24)
local ORANGE = Color3.fromRGB(255, 132, 42)
local RED = Color3.fromRGB(230, 40, 40)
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
	local p = Instance.new("Part"); p.Name = name or "CrownBurst"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false
	p.Transparency = 1; p.Size = V(1, 1, 1); p.Position = pos; p.Parent = fx
	local e = Instance.new("ParticleEmitter"); e.Rate = 0; e.TimeScale = SPEED; e.LightEmission = 0.6
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(color or GOLD)
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0)})
	e.Speed = NumberRange.new(3, 8); e.SpreadAngle = Vector2.new(180, 180); e.Lifetime = NumberRange.new(0.5, 1.1); e.Drag = 3
	e.Parent = p; e:Emit(n or 45); Debris:AddItem(p, 4 / SPEED)
end

local dustAnchor = Instance.new("Part"); dustAnchor.Name = "OrangeRustDust"; dustAnchor.Anchored = true; dustAnchor.CanCollide = false
dustAnchor.Transparency = 1; dustAnchor.Size = V(2, 0.5, 2); dustAnchor.Position = V(0, -100, 0); dustAnchor.Parent = fx
local dustEmit = Instance.new("ParticleEmitter"); dustEmit.Rate = 0; dustEmit.TimeScale = SPEED; dustEmit.Acceleration = V(0, -14, 0)
dustEmit.Color = ColorSequence.new(ORANGE, RUST_DARK); dustEmit.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.25), NumberSequenceKeypoint.new(1, 0.05)})
dustEmit.Speed = NumberRange.new(1, 3); dustEmit.SpreadAngle = Vector2.new(40, 40); dustEmit.Lifetime = NumberRange.new(0.8, 1.5); dustEmit.Parent = dustAnchor

local fired = {}
local function once(key, fn) if not fired[key] then fired[key] = true; fn() end end

----------------------------------------------------------------- overhead data crowns
local CROWN = {}
local function makeCrown(n, gemCol)
	local head = C[n]:WaitForChild("Head")
	local bb = Instance.new("BillboardGui"); bb.Name = "DataCrown"; bb.Adornee = head; bb.Size = UDim2.fromOffset(146, 78)
	bb.StudsOffset = V(0, 2.9, 0); bb.AlwaysOnTop = true; bb.Parent = head

	local wrap = Instance.new("Frame"); wrap.Size = UDim2.fromScale(1, 1); wrap.BackgroundTransparency = 1; wrap.Parent = bb
	local band = Instance.new("Frame"); band.Size = UDim2.fromScale(0.76, 0.34); band.Position = UDim2.fromScale(0.12, 0.48)
	band.BackgroundColor3 = GOLD; band.BorderSizePixel = 0; band.Parent = wrap
	Instance.new("UICorner", band).CornerRadius = UDim.new(0.22, 0)
	local st = Instance.new("UIStroke"); st.Thickness = 4; st.Color = Color3.fromRGB(255, 245, 175); st.Parent = band

	local spikes = {}
	for i, xp in ipairs({0.2, 0.5, 0.8}) do
		local sp = Instance.new("Frame"); sp.AnchorPoint = Vector2.new(0.5, 1); sp.Position = UDim2.fromScale(xp, 0.52)
		sp.Size = UDim2.fromScale(0.18, i == 2 and 0.42 or 0.32); sp.Rotation = (i == 1 and -14) or (i == 3 and 14) or 0
		sp.BackgroundColor3 = GOLD; sp.BorderSizePixel = 0; sp.Parent = wrap
		Instance.new("UICorner", sp).CornerRadius = UDim.new(0.25, 0)
		local gem = Instance.new("Frame"); gem.AnchorPoint = Vector2.new(0.5, 0.5); gem.Position = UDim2.fromScale(0.5, 0.32)
		gem.Size = UDim2.fromOffset(10, 10); gem.BackgroundColor3 = gemCol; gem.BorderSizePixel = 0; gem.Parent = sp
		Instance.new("UICorner", gem).CornerRadius = UDim.new(0.5, 0)
		spikes[i] = sp
	end

	local flakes = {}
	for i = 1, 8 do
		local fl = Instance.new("Frame"); fl.Size = UDim2.fromOffset(10, 8); fl.AnchorPoint = Vector2.new(0.5, 0.5)
		fl.Position = UDim2.fromScale(0.5, 0.5); fl.BackgroundColor3 = (i % 2 == 0) and ORANGE or RUST_COL
		fl.BorderSizePixel = 0; fl.Visible = false; fl.Parent = bb
		flakes[i] = fl
	end

	CROWN[n] = {gui = bb, wrap = wrap, band = band, stroke = st, spikes = spikes, flakes = flakes}
end
makeCrown("Sam", Color3.fromRGB(255, 248, 200))
makeCrown("Leo", Color3.fromRGB(110, 220, 255))
makeCrown("Mia", TEAL)
makeCrown("Ravi", Color3.fromRGB(255, 160, 60))

----------------------------------------------------------------- office props & wall
local SAM_CUBE = workspace:FindFirstChild("Cubicle_Sam", true) or workspace:FindFirstChild("Cubicle_Leo", true)
local SCREEN = SAM_CUBE and SAM_CUBE:FindFirstChild("MonScreen", true)
local SAM_GUIS = {}
if SCREEN then
	for _, face in ipairs({Enum.NormalId.Front, Enum.NormalId.Back}) do
		local sg = Instance.new("SurfaceGui"); sg.Face = face; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 60; sg.Enabled = false; sg.Parent = SCREEN
		local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundColor3 = Color3.fromRGB(22, 24, 34); t.Font = Enum.Font.GothamBlack
		t.TextScaled = true; t.TextColor3 = GOLD; t.Text = "John Doe\ntest@test.com"; t.Parent = sg
		table.insert(SAM_GUIS, {sg = sg, lbl = t})
	end
end

local STATUS, STATUS_COL, WALL_GUIS = {}, {}, {}
for i = 1, 4 do
	local s = workspace:FindFirstChild("StatusScreen" .. i, true)
	if s and s:IsA("BasePart") then
		table.insert(STATUS, s); STATUS_COL[s] = s.Color
		local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Front; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 50; sg.Enabled = false; sg.Parent = s
		local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundColor3 = Color3.fromRGB(48, 18, 8); t.Font = Enum.Font.GothamBlack
		t.TextScaled = true; t.TextColor3 = ORANGE; t.Text = "50% SIGNUP FAIL\nUTF-8 / 500"; t.Parent = sg
		table.insert(WALL_GUIS, sg)
	end
end

local wallFallback = Instance.new("Part"); wallFallback.Name = "SignupFailWallProp"; wallFallback.Anchored = true; wallFallback.CanCollide = false
wallFallback.Size = V(10, 5, 0.4); wallFallback.Position = V(-12, 8, -16); wallFallback.Color = RUST_DARK; wallFallback.Material = Enum.Material.Neon
wallFallback.Transparency = 1; wallFallback.Parent = fx
local wallSG = Instance.new("SurfaceGui"); wallSG.Face = Enum.NormalId.Front; wallSG.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; wallSG.PixelsPerStud = 45; wallSG.Enabled = false; wallSG.Parent = wallFallback
local wallLbl = Instance.new("TextLabel"); wallLbl.Size = UDim2.fromScale(1, 1); wallLbl.BackgroundColor3 = Color3.fromRGB(46, 16, 10); wallLbl.Font = Enum.Font.GothamBlack
wallLbl.TextScaled = true; wallLbl.TextColor3 = ORANGE; wallLbl.Text = "SIGNUPS FAILING: 50%  |  ROCKET EMOJI CRASH"; wallLbl.Parent = wallSG

----------------------------------------------------------------- GUI (9:16 stage, centred)
local gui = Instance.new("ScreenGui"); gui.IgnoreGuiInset = true; gui.ResetOnSpawn = false; gui.DisplayOrder = 10
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; gui.Parent = player.PlayerGui

local flash = Instance.new("Frame"); flash.Size = UDim2.fromScale(1, 1); flash.BackgroundColor3 = ORANGE; flash.BackgroundTransparency = 1
flash.BorderSizePixel = 0; flash.ZIndex = 1; flash.Parent = gui

local card = Instance.new("Frame"); card.Size = UDim2.fromScale(1, 1); card.BackgroundColor3 = Color3.new(0, 0, 0); card.BackgroundTransparency = 1
card.BorderSizePixel = 0; card.ZIndex = 2; card.Parent = gui

local stage = Instance.new("Frame"); stage.AnchorPoint = Vector2.new(0.5, 0.5); stage.Position = UDim2.fromScale(0.5, 0.5)
stage.Size = UDim2.fromScale(1, 1); stage.BackgroundTransparency = 1; stage.ZIndex = 3; stage.Parent = gui
local ar = Instance.new("UIAspectRatioConstraint"); ar.AspectRatio = 9 / 16; ar.Parent = stage

local endLabel = Instance.new("TextLabel"); endLabel.Size = UDim2.fromScale(0.9, 0.2); endLabel.Position = UDim2.fromScale(0.05, 0.2); endLabel.BackgroundTransparency = 1
endLabel.Font = Enum.Font.GothamBlack; endLabel.TextScaled = true; endLabel.TextColor3 = Color3.new(1, 1, 1); endLabel.Text = "REAL USERS BREAK CLEAN INPUTS."; endLabel.Visible = false; endLabel.Parent = stage

local banner = Instance.new("TextLabel"); banner.AnchorPoint = Vector2.new(0.5, 0); banner.Position = UDim2.fromScale(0.5, 0.08); banner.Size = UDim2.fromScale(0.84, 0.07)
banner.BackgroundColor3 = RED; banner.Font = Enum.Font.GothamBlack; banner.TextScaled = true; banner.TextColor3 = Color3.new(1, 1, 1); banner.Text = "API CRASH: 50% SIGNUPS FAIL"; banner.Visible = false; banner.Parent = stage
Instance.new("UICorner", banner).CornerRadius = UDim.new(0.2, 0)

local inputTag = Instance.new("TextLabel"); inputTag.AnchorPoint = Vector2.new(0.5, 0.5); inputTag.Position = UDim2.fromScale(0.5, 0.215); inputTag.Size = UDim2.fromScale(0.82, 0.075)
inputTag.BackgroundColor3 = Color3.fromRGB(32, 22, 16); inputTag.Font = Enum.Font.GothamBlack; inputTag.TextScaled = true; inputTag.TextColor3 = ORANGE
inputTag.Text = "INPUT: 🚀 + -- + 60-CHAR EMAIL"; inputTag.Visible = false; inputTag.Parent = stage
Instance.new("UICorner", inputTag).CornerRadius = UDim.new(0.2, 0)

local black = Instance.new("Frame"); black.Size = UDim2.fromScale(1, 1); black.BackgroundColor3 = Color3.new(0, 0, 0); black.BorderSizePixel = 0; black.ZIndex = 10; black.Visible = false; black.Parent = gui
local cd = Instance.new("TextLabel"); cd.Size = UDim2.fromScale(1, 0.25); cd.Position = UDim2.fromScale(0, 0.375); cd.BackgroundTransparency = 1; cd.Font = Enum.Font.GothamBlack
cd.TextScaled = true; cd.TextColor3 = Color3.new(1, 1, 1); cd.Text = ""; cd.Parent = black

----------------------------------------------------------------- state (pure functions of t)
local function crownState(t)
	local rusted = t >= RUST and t < SHINES
	for _, n in ipairs(ALL) do
		local c = CROWN[n]
		local isRusted = (n == "Sam" and rusted)
		local col = isRusted and RUST_COL or GOLD
		local rim = isRusted and RUST_DARK or Color3.fromRGB(255, 245, 175)
		c.band.BackgroundColor3 = col
		c.stroke.Color = rim
		c.wrap.Rotation = isRusted and (math.sin(t * 9) * 8 - 10) or 0
		for _, sp in ipairs(c.spikes) do sp.BackgroundColor3 = col end
		local u = t - RUST
		for i, fl in ipairs(c.flakes) do
			fl.Visible = isRusted
			if isRusted then
				local cyc = (u * 1.4 + i * 0.21) % 1
				fl.Position = UDim2.new(0.16 + 0.1 * i, math.sin(u * 5 + i) * 8, 0.55 + cyc * 0.55, 0)
				fl.Rotation = u * 180 + i * 40
				fl.BackgroundTransparency = cyc * 0.85
			end
		end
	end
end

local function events(t)
	crownState(t)
	local samStrut = smooth((t - L[6]) / (L[7] - L[6]))
	local samBack = smooth((t - L[13]) / (PATCH - L[13]))
	local samX = (t < L[6]) and -24 or ((t < L[13]) and lerp(-24, 18, samStrut) or lerp(18, -24, samBack))
	local samZ = (t < L[6]) and -2 or ((t < L[13]) and lerp(-2, -16, samStrut) or lerp(-16, -2, samBack))
	local samYaw = (t >= L[6] and t < L[7] and samStrut < 1) and 115 or 180

	put("Sam", samX, samZ, samYaw)
	put("Leo", -8, -10, 180)
	put("Mia", -26, 14, 180)
	put("Ravi", 32, -20, 180)

	local rusted = t >= RUST and t < SHINES
	dustAnchor.Position = headPos("Sam") + V(0, 2.8, 0)
	dustEmit.Rate = rusted and 38 or 0

	for _, item in ipairs(SAM_GUIS) do
		item.sg.Enabled = t >= L[5] and t < END_CARD
		if rusted then
			item.lbl.Text = "500 CRASH\n🚀--60char"
			item.lbl.TextColor3 = ORANGE
		elseif t >= SHINES then
			item.lbl.Text = "50 EDGE CASES\nALL PASS"
			item.lbl.TextColor3 = Color3.fromRGB(92, 255, 140)
		else
			item.lbl.Text = "John Doe\ntest@test.com"
			item.lbl.TextColor3 = GOLD
		end
	end

	local wallOn = t >= WALL_FAIL and t < SHINES
	for _, s in ipairs(STATUS) do s.Color = wallOn and ORANGE or STATUS_COL[s] end
	for _, sg in ipairs(WALL_GUIS) do sg.Enabled = wallOn end
	wallFallback.Transparency = (#STATUS == 0 and wallOn) and 0.15 or 1
	wallSG.Enabled = (#STATUS == 0 and wallOn)

	flash.BackgroundTransparency = (rusted and t < END_CARD) and (0.74 + 0.18 * math.sin((t - RUST) * 8) ^ 2) or 1
	inputTag.Visible = t >= SHOPPER and t < RUST
	banner.Visible = wallOn and t < END_CARD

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
	local hp = headPos("Mia")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(-3, 1.4, 8), hp + V(-1.5, 1.6, 5.5), hp + V(0, 1.6, 0), hp + V(0, 1.9, 0), smooth(lt / d))
end)
shot(L[3], function() play("Mia", "point") end, function(t, lt, d)
	local hp = headPos("Mia")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(3.5, 1.2, 8.5), hp + V(2, 1.4, 6), hp + V(0, 1.1, 0), hp + V(0, 1.3, 0), smooth(lt / d))
end)
shot(L[4], function() play("Sam", "idle") end, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 50
	cam.CFrame = camPath(hp + V(4.5, 1.2, 9), hp + V(2.5, 1.4, 6), hp + V(0, 1.1, 0), hp + V(0, 1.4, 0), smooth(lt / d))
end)
shot(L[5], function() play("Sam", "idle") end, function(t, lt, d)
	local mp = SCREEN and SCREEN.Position or headPos("Sam") + V(0, 0, -4)
	cam.FieldOfView = 46
	cam.CFrame = camPath(mp + V(6, 2, 11), mp + V(4, 1.5, 8.5), mp, mp, smooth(lt / d))
end)
shot(L[6], function() play("Sam", "walk") end, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 54
	cam.CFrame = look(hp + V(-4, 1.8, 10), hp + V(0, 1.2, 0))
end)
shot(L[7], idleAll, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 50
	cam.CFrame = camPath(hp + V(6, 1.4, 8), hp + V(4.2, 1.5, 6), hp + V(0, 1.2, 0), hp + V(0, 1.4, 0), smooth(lt / d))
end)
shot(L[8], idleAll, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 46
	cam.CFrame = camPath(hp + V(4.2, 1.5, 6), hp + V(2.8, 1.6, 4.5), hp + V(0, 1.4, 0), hp + V(0, 1.6, 0), smooth(lt / d))
end)
shot(L[9], idleAll, function(t, lt, d)
	local hp = headPos("Sam")
	local amp = 0.16 * (1 - smooth(lt / 0.6))
	cam.FieldOfView = 48
	cam.CFrame = shake(camPath(hp + V(4.5, 1.8, 6), hp + V(3.0, 2.0, 4.5), hp + V(0, 1.9, 0), hp + V(0, 2.1, 0), smooth(lt / d)), amp, t)
	if t >= RUST then once("crown_rust", function() burst(hp + V(0, 2.9, 0), 40, RUST_COL, "CrownRustBurst") end) end
end)
shot(L[10], idleAll, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 52
	cam.CFrame = camPath(hp + V(-5, 1.6, 8), hp + V(-3.5, 1.8, 5.5), hp + V(0, 1.2, 0), hp + V(0, 1.5, 0), smooth(lt / d))
end)
shot(L[11], idleAll, function(t, lt, d)
	local a = lerp(-0.45, 0.45, smooth(lt / d))
	cam.FieldOfView = 62
	cam.CFrame = look(V(-12, 4, -6) + V(math.sin(a) * 44, 14, math.cos(a) * 44), V(-12, 6, -14))
end)
shot(L[12], function() play("Ravi", "point") end, function(t, lt, d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 50
	cam.CFrame = camPath(rp + V(-6, 1.8, 8), rp + V(-4, 1.6, 5.5), rp + V(0, 1.1, 0), rp + V(0, 1.3, 0), smooth(lt / d))
end)
shot(L[13], function() play("Sam", "walk") end, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 50
	cam.CFrame = look(hp + V(5.5, 1.4, 7.5), hp + V(0, 1.2, 0))
end)
shot(L[14], function() idleAll(); play("Mia", "point") end, function(t, lt, d)
	local hp = headPos("Mia")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(4.2, 1.2, 8), hp + V(2.4, 1.4, 5.8), hp + V(0, 1.1, 0), hp + V(0, 1.3, 0), smooth(lt / d))
end)
shot(L[15], idleAll, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 50
	cam.CFrame = camPath(hp + V(4.8, 1.6, 8.5), hp + V(3.0, 2.0, 6.0), hp + V(0, 2.0, 0), hp + V(0, 2.3, 0), smooth(lt / d))
	if t >= SHINES then once("crown_shine", function() burst(hp + V(0, 2.9, 0), 50, GOLD, "CrownShineBurst") end) end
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
