-- Ep04 "Per My Last Email" cinematic (LocalScript in StarterPlayer.StarterPlayerScripts)
-- Overhead device: a passive-aggression thermometer above each head. Cool blue, then blazing crimson.
-- Substitution: the script's "office breaker" is not in office_base.rbxl, so a fallback breaker panel is built at runtime
-- beside the fridge (Workspace.CineFX.BreakerFallback). The fridge is the base-map Fridge.
-- Pure function of t = voiceover seconds. Workspace attributes: CineStartAt, Countdown, CineSpeed.
-- Timings: line starts from staging-packs/ep04-per-my-last-email/preview/vo_timing.json (word starts).

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer
local cam = workspace.CurrentCamera
local SPEED = workspace:GetAttribute("CineSpeed") or 1
local START_AT = workspace:GetAttribute("CineStartAt") or 0
local COUNTDOWN = workspace:GetAttribute("Countdown") or 3
local END_T = 51.05

-- Line starts (VO seconds)
local L = {0.00, 3.54, 7.34, 10.60, 13.58, 16.76, 19.54, 22.88, 26.34, 30.04, 33.18, 37.06, 40.18, 42.58, 46.30, 49.56}
local SAM_CRIMSON = L[9]  -- "Sam's thermometer spiked into blazing crimson" (line 9)
local LEO_CRIMSON = L[10] -- "Leo fired back" (line 10)
local SPARKS = L[11]      -- "both thermometers shot sparks" (line 11)
local WALL = L[12]        -- "monitor wall flickered" (line 12)
local BLOW = L[14]        -- "blew the office breaker" (line 14)
local NEVER = L[16]       -- end card (line 16)

local COOL = Color3.fromRGB(80, 160, 255)
local CRIMSON = Color3.fromRGB(230, 40, 40)
local ORANGE = Color3.fromRGB(255, 150, 40)
local DARK = Color3.fromRGB(28, 28, 34)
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
local ANIM = {idle = "rbxassetid://507766388", walk = "rbxassetid://913402848"}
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

----------------------------------------------------------------- fx + fallback breaker
local fx = Instance.new("Folder"); fx.Name = "CineFX"; fx.Parent = workspace
local function burst(pos, n, color)
	local p = Instance.new("Part"); p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.Transparency = 1; p.Size = V(1, 1, 1); p.Position = pos; p.Parent = fx
	local e = Instance.new("ParticleEmitter"); e.Rate = 0; e.TimeScale = SPEED; e.LightEmission = 0.5
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(color or Color3.fromRGB(255, 200, 80))
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 0)})
	e.Speed = NumberRange.new(4, 9); e.SpreadAngle = Vector2.new(180, 180); e.Lifetime = NumberRange.new(0.4, 0.9); e.Drag = 4
	e.Parent = p; e:Emit(n or 40); Debris:AddItem(p, 4 / SPEED)
end
local fired = {}
local function once(key, fn) if not fired[key] then fired[key] = true; fn() end end

-- SUBSTITUTE: breaker panel (no base-map prop). Grey panel with a status light beside the fridge.
local BREAKER_PANEL, BREAKER_LIGHT
do
	local fridge = workspace:FindFirstChild("Fridge", true)
	local base = fridge and (fridge:IsA("Model") and fridge:GetPivot().Position or fridge.Position) or V(34, 5, -35.2)
	BREAKER_PANEL = Instance.new("Part"); BREAKER_PANEL.Name = "BreakerFallback"; BREAKER_PANEL.Anchored = true; BREAKER_PANEL.CanCollide = false
	BREAKER_PANEL.Size = V(1.2, 2, 0.3); BREAKER_PANEL.Color = Color3.fromRGB(120, 120, 126); BREAKER_PANEL.Material = Enum.Material.Metal
	BREAKER_PANEL.CFrame = CFrame.new(base + V(-3.2, 2.2, 0)); BREAKER_PANEL.Parent = fx
	BREAKER_LIGHT = Instance.new("Part"); BREAKER_LIGHT.Name = "BreakerLight"; BREAKER_LIGHT.Anchored = true; BREAKER_LIGHT.CanCollide = false
	BREAKER_LIGHT.Size = V(0.25, 0.25, 0.1); BREAKER_LIGHT.Shape = Enum.PartType.Ball; BREAKER_LIGHT.Material = Enum.Material.Neon; BREAKER_LIGHT.Color = Color3.fromRGB(80, 255, 120)
	BREAKER_LIGHT.CFrame = BREAKER_PANEL.CFrame * CFrame.new(0, 0.5, -0.2); BREAKER_LIGHT.Parent = fx
end

----------------------------------------------------------------- overhead thermometers
local THERM = {}
local function makeTherm(n)
	local head = C[n]:WaitForChild("Head")
	local bb = Instance.new("BillboardGui"); bb.Name = "Thermometer"; bb.Adornee = head; bb.Size = UDim2.fromOffset(170, 58)
	bb.StudsOffset = V(0, 2.8, 0); bb.AlwaysOnTop = true; bb.Parent = head
	local bg = Instance.new("Frame"); bg.Size = UDim2.fromScale(1, 1); bg.BackgroundColor3 = DARK; bg.Parent = bb
	Instance.new("UICorner", bg).CornerRadius = UDim.new(0.3, 0)
	local st = Instance.new("UIStroke"); st.Thickness = 5; st.Color = COOL; st.Parent = bg
	local fill = Instance.new("Frame"); fill.Position = UDim2.fromScale(0.04, 0.72); fill.Size = UDim2.fromScale(0.92, 0.18)
	fill.BackgroundColor3 = COOL; fill.BorderSizePixel = 0; fill.Parent = bg
	local txt = Instance.new("TextLabel"); txt.Size = UDim2.fromScale(0.92, 0.62); txt.Position = UDim2.fromScale(0.04, 0.06); txt.BackgroundTransparency = 1
	txt.Font = Enum.Font.GothamBlack; txt.TextScaled = true; txt.TextColor3 = COOL; txt.Text = "COOL"; txt.Parent = bg
	THERM[n] = {gui = bb, stroke = st, fill = fill, txt = txt}
end
for _, n in ipairs(ALL) do makeTherm(n) end

-- heat 0..1 for a character at time t
local function heatFor(n, t)
	if n == "Sam" then return t >= SAM_CRIMSON and 1 or 0 end
	if n == "Leo" then return t >= LEO_CRIMSON and 1 or 0 end
	return 0
end

----------------------------------------------------------------- props + GUI
local STATUS, STATUS_COL = {}, {}
for i = 1, 4 do
	local s = workspace:FindFirstChild("StatusScreen" .. i, true)
	if s and s:IsA("BasePart") then table.insert(STATUS, s); STATUS_COL[s] = s.Color end
end

local stage = Instance.new("ScreenGui"); stage.IgnoreGuiInset = true; stage.ResetOnSpawn = false; stage.DisplayOrder = 10
stage.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; stage.Parent = player.PlayerGui
local frame = Instance.new("Frame"); frame.AnchorPoint = Vector2.new(0.5, 0.5); frame.Position = UDim2.fromScale(0.5, 0.5)
frame.Size = UDim2.fromScale(1, 1); frame.BackgroundTransparency = 1; frame.Parent = stage
local ar = Instance.new("UIAspectRatioConstraint"); ar.AspectRatio = 9 / 16; ar.Parent = frame

local card = Instance.new("Frame"); card.Size = UDim2.fromScale(1, 1); card.BackgroundColor3 = Color3.new(0, 0, 0); card.BackgroundTransparency = 1; card.BorderSizePixel = 0; card.Parent = stage
local endLabel = Instance.new("TextLabel"); endLabel.Size = UDim2.fromScale(0.9, 0.2); endLabel.Position = UDim2.fromScale(0.05, 0.2); endLabel.BackgroundTransparency = 1
endLabel.Font = Enum.Font.GothamBlack; endLabel.TextScaled = true; endLabel.TextColor3 = Color3.new(1, 1, 1); endLabel.Text = "Never start an email war."; endLabel.Visible = false; endLabel.Parent = frame

local flash = Instance.new("Frame"); flash.Size = UDim2.fromScale(1, 1); flash.BackgroundColor3 = CRIMSON; flash.BackgroundTransparency = 1; flash.BorderSizePixel = 0; flash.Parent = stage
local dark = Instance.new("Frame"); dark.Size = UDim2.fromScale(1, 1); dark.BackgroundColor3 = Color3.new(0, 0, 0); dark.BackgroundTransparency = 1; dark.BorderSizePixel = 0; dark.Parent = stage
local banner = Instance.new("TextLabel"); banner.AnchorPoint = Vector2.new(0.5, 0); banner.Position = UDim2.fromScale(0.5, 0.08); banner.Size = UDim2.fromScale(0.8, 0.07)
banner.BackgroundColor3 = CRIMSON; banner.Font = Enum.Font.GothamBlack; banner.TextScaled = true; banner.TextColor3 = Color3.new(1, 1, 1); banner.Text = "EMAIL WAR"; banner.Visible = false; banner.Parent = frame

local black = Instance.new("Frame"); black.Size = UDim2.fromScale(1, 1); black.BackgroundColor3 = Color3.new(0, 0, 0); black.BorderSizePixel = 0; black.Visible = false; black.Parent = stage
local cd = Instance.new("TextLabel"); cd.Size = UDim2.fromScale(1, 0.25); cd.Position = UDim2.fromScale(0, 0.375); cd.BackgroundTransparency = 1; cd.Font = Enum.Font.GothamBlack
cd.TextScaled = true; cd.TextColor3 = Color3.new(1, 1, 1); cd.Text = ""; cd.Parent = black

----------------------------------------------------------------- state (pure functions of t)
local function events(t)
	-- thermometers: blue until the spike, then crimson; Leo's and Sam's throw orange sparks at line 11
	for _, n in ipairs(ALL) do
		local h = THERM[n]
		local heat = heatFor(n, t)
		local col = heat > 0 and CRIMSON or COOL
		h.stroke.Color = col; h.fill.BackgroundColor3 = col; h.txt.TextColor3 = col
		h.txt.Text = heat > 0 and "CRIMSON" or "COOL"
		h.fill.Size = UDim2.fromScale(0.92 * lerp(0.3, 1, heat), 0.18)
	end
	-- monitor wall flickers from line 12
	local flick = t >= WALL and (math.sin(t * 19) > 0)
	for _, s in ipairs(STATUS) do
		if t >= WALL and t < NEVER then s.Color = flick and CRIMSON or STATUS_COL[s] else s.Color = STATUS_COL[s] end
	end
	-- SUBSTITUTE breaker: green light, goes dark at line 14 with a short blackout
	local blown = t >= BLOW and t < BLOW + 0.5
	BREAKER_LIGHT.Color = blown and Color3.fromRGB(40, 40, 40) or Color3.fromRGB(80, 255, 120)
	dark.BackgroundTransparency = blown and 0.25 or 1
	banner.Visible = t >= SAM_CRIMSON and t < NEVER
	flash.BackgroundTransparency = (t >= SAM_CRIMSON and t < NEVER) and (0.82 + 0.12 * math.sin((t - SAM_CRIMSON) * 8) ^ 2) or 1
	-- Sam and Leo at their desks; Ravi in the pantry; Mia walks to the fridge at line 13
	local sam_u = smooth((t - L[3]) / (L[4] - L[3]))
	put("Sam", -20, -2, t < L[4] and 90 or 180)
	put("Leo", -8, -10, 180)
	put("Ravi", 32, -20, 180)
	local mia_u = smooth((t - L[13]) / (L[15] - L[13]))
	if t < L[13] then put("Mia", -26, 14, 180) else put("Mia", lerp(-26, 30, mia_u), lerp(14, -33, mia_u), 180) end
	card.BackgroundTransparency = t >= NEVER and (1 - 0.88 * easeOut((t - NEVER) / 0.5)) or 1
	endLabel.Visible = t >= NEVER
end

----------------------------------------------------------------- SHOTS
local shots = {}
local function shot(t0, enter, update) table.insert(shots, {t0 = t0, enter = enter, update = update}) end
local function idleAll() for _, n in ipairs(ALL) do play(n, "idle") end end

-- L1 wide establishing, thermometers spawn cool blue
shot(L[1], idleAll, function(t, lt, d)
	cam.FieldOfView = 56
	cam.CFrame = camPath(V(-42.1, 53.6, 71.3), V(-40.6, 51.1, 68.1), V(-9.8, 0.4, 3.8), V(-9.8, 0.4, 3.8), smooth(lt / d))
end)
-- L2 close on Sam's thermometer
shot(L[2], function() play("Sam", "idle") end, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 50
	cam.CFrame = camPath(hp + V(0.8, 0.6, 9), hp + V(0.3, 1.2, 5.2), hp, hp + V(0, 1, 0), smooth(lt / d))
end)
-- L3 Sam's cool blue mercury, medium
shot(L[3], function() play("Sam", "walk") end, function(t, lt, d)
	local hp = headPos("Sam")
	play("Sam", t < L[4] and "walk" or "idle")
	cam.FieldOfView = 55
	cam.CFrame = look(hp + V(6, 0.8, 9), hp + V(0, -0.5, 0))
end)
-- L4 Mia clears tickets near the monitor wall
shot(L[4], function() play("Mia", "idle") end, function(t, lt, d)
	local hp = headPos("Mia")
	cam.FieldOfView = 52
	cam.CFrame = camPath(hp + V(-3.5, 1.4, 9), hp + V(-2, 1.4, 6.5), hp + V(0, 1.1, 0), hp + V(0, 1.2, 0), smooth(lt / d))
end)
-- L5 Ravi in the pantry, ice-cold
shot(L[5], function() play("Ravi", "idle") end, function(t, lt, d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 60
	cam.CFrame = camPath(V(16, 9, -4), V(22, 7, -12), rp, rp, smooth(lt / d))
end)
-- L6 Leo skips the checklist
shot(L[6], function() play("Leo", "idle") end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 55
	cam.CFrame = camPath(hp + V(6, 1.2, 9), hp + V(4, 1.2, 6), hp + V(0, 0.6, 0), hp + V(0, 0.8, 0), smooth(lt / d))
end)
-- L7 Sam cracks his knuckles
shot(L[7], function() play("Sam", "idle") end, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 50
	cam.CFrame = camPath(hp + V(3, 1.2, 8), hp + V(2, 1.4, 5.5), hp + V(0, 1.2, 0), hp + V(0, 1.3, 0), smooth(lt / d))
end)
-- L8 "Per my last email" typed
shot(L[8], function() play("Sam", "idle") end, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 46
	cam.CFrame = camPath(hp + V(-4, 1.4, 4.4), hp + V(-3, 1.5, 3.2), hp + V(0, 1.1, 0), hp + V(0, 1.2, 0), smooth(lt / d))
end)
-- L9 Sam spikes to crimson
shot(L[9], function() play("Sam", "idle") end, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 50
	cam.CFrame = shake(camPath(hp + V(3, 1.2, 8), hp + V(2, 1.4, 5.5), hp + V(0, 1.2, 0), hp + V(0, 1.4, 0), smooth(lt / d)), t >= SAM_CRIMSON and 0.12 * (1 - smooth((t - SAM_CRIMSON) / 0.4)) or 0, t)
end)
-- L10 Leo fires back
shot(L[10], function() play("Leo", "idle") end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 50
	cam.CFrame = camPath(hp + V(7.5, 1.5, 2.8), hp + V(5.8, 1.8, 2), hp + V(0, 1.1, 0), hp + V(0, 1.4, 0), smooth(lt / d))
end)
-- L11 both thermometers throw sparks
shot(L[11], idleAll, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 56
	cam.CFrame = camPath(V(-14, 8, 6), V(-40, 42, 56), V(-14, 4, -12), V(-4, 3, -4), smooth(lt / d))
	if t >= SPARKS then
		once("sparksSam", function() burst(headPos("Sam") + V(0, 3, 0), 40) end)
		once("sparksLeo", function() burst(hp + V(0, 3, 0), 40) end)
	end
end)
-- L12 monitor wall flickers, wide orbit
shot(L[12], idleAll, function(t, lt, d)
	local a = lerp(-0.5, 0.5, smooth(lt / d))
	cam.FieldOfView = 62
	cam.CFrame = look(V(-12, 4, -6) + V(math.sin(a) * 46, 14, math.cos(a) * 46), V(-12, 6, -14))
end)
-- L13 Mia ducks toward the pantry fridge
shot(L[13], function() play("Mia", "walk") end, function(t, lt, d)
	local hp = headPos("Mia")
	play("Mia", "walk")
	cam.FieldOfView = 56
	cam.CFrame = look(hp + V(6, 2, 8), hp + V(0, 0.4, 0))
end)
-- L14 breaker blows: blackout flicker, fallback panel in frame
shot(L[14], idleAll, function(t, lt, d)
	local p = BREAKER_PANEL.Position
	cam.FieldOfView = 50
	cam.CFrame = camPath(p + V(-6, 1.5, 8), p + V(-2, 1, 1), p, p, smooth(lt / d))
	if t >= BLOW then once("blow", function() burst(p, 40, Color3.fromRGB(255, 220, 120)) end) end
end)
-- L15 Sam clicks send in the dark
shot(L[15], function() play("Sam", "idle") end, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 50
	cam.CFrame = camPath(hp + V(4, 1, 8), hp + V(2.5, 1.2, 6), hp + V(0, 0.8, 0), hp + V(0, 0.9, 0), smooth(lt / d))
end)
-- L16 centred lockoff, end card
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
