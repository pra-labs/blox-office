-- Ep06 "The Espresso Jam" cinematic (LocalScript in StarterPlayer.StarterPlayerScripts)
-- Overhead device: a caffeine battery bar above each head. Green when charged, blinking red when low, grey at zero.
-- Substitution: the script's "espresso machine" is not in office_base.rbxl; the base-map CoffeeMachine stands in for it.
-- Pure function of t = voiceover seconds. Workspace attributes: CineStartAt, Countdown, CineSpeed.
-- Timings: line starts from staging-packs/ep06-the-espresso-jam/preview/vo_timing.json (word starts).

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer
local cam = workspace.CurrentCamera
local SPEED = workspace:GetAttribute("CineSpeed") or 1
local START_AT = workspace:GetAttribute("CineStartAt") or 0
local COUNTDOWN = workspace:GetAttribute("Countdown") or 3
local END_T = 51.83

-- Line starts (VO seconds)
local L = {0.00, 3.80, 6.64, 10.12, 12.94, 16.12, 20.42, 23.82, 27.12, 30.66, 33.38, 36.22, 39.06, 42.74, 45.80, 49.84}
local BLAST = L[9]        -- "nozzle hisses and blasts foam" (line 9)
local ZERO = L[10]        -- "battery drops straight to zero grey" (line 10)
local SURGE = L[11]       -- "surge trips the kettle and office lights" (line 11)
local RED_BARS = L[12]    -- "bars turn red" (line 12)
local NEVER = L[16]       -- end card (line 16)

local GREEN = Color3.fromRGB(92, 255, 140)
local RED = Color3.fromRGB(230, 40, 40)
local GREY = Color3.fromRGB(120, 120, 126)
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

-- SUBSTITUTE: the espresso machine is the base-map CoffeeMachine
local machine = workspace:FindFirstChild("CoffeeMachine", true)
local MACHINE_POS = machine and (machine:IsA("Model") and machine:GetPivot().Position or machine.Position) or V(20, 5.3, -35.2)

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

----------------------------------------------------------------- fx
local fx = Instance.new("Folder"); fx.Name = "CineFX"; fx.Parent = workspace
local function burst(pos, n, color)
	local p = Instance.new("Part"); p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.Transparency = 1; p.Size = V(1, 1, 1); p.Position = pos; p.Parent = fx
	local e = Instance.new("ParticleEmitter"); e.Rate = 0; e.TimeScale = SPEED; e.LightEmission = 0.4
	e.Texture = "rbxasset://textures/particles/smoke_main.dds"; e.Color = ColorSequence.new(color or Color3.fromRGB(245, 240, 230))
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 2.0)})
	e.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.1), NumberSequenceKeypoint.new(1, 1)})
	e.Speed = NumberRange.new(3, 7); e.SpreadAngle = Vector2.new(70, 70); e.Lifetime = NumberRange.new(0.8, 1.4); e.Drag = 3
	e.Parent = p; e:Emit(n or 40); Debris:AddItem(p, 4 / SPEED)
end
local fired = {}
local function once(key, fn) if not fired[key] then fired[key] = true; fn() end end

----------------------------------------------------------------- overhead battery bars
local BAT = {}
local function makeBat(n)
	local head = C[n]:WaitForChild("Head")
	local bb = Instance.new("BillboardGui"); bb.Name = "CaffeineBattery"; bb.Adornee = head; bb.Size = UDim2.fromOffset(170, 58)
	bb.StudsOffset = V(0, 2.8, 0); bb.AlwaysOnTop = true; bb.Parent = head
	local bg = Instance.new("Frame"); bg.Size = UDim2.fromScale(1, 1); bg.BackgroundColor3 = DARK; bg.Parent = bb
	Instance.new("UICorner", bg).CornerRadius = UDim.new(0.3, 0)
	local st = Instance.new("UIStroke"); st.Thickness = 5; st.Color = GREEN; st.Parent = bg
	local fill = Instance.new("Frame"); fill.Position = UDim2.fromScale(0.04, 0.62); fill.Size = UDim2.fromScale(0.92, 0.28)
	fill.BackgroundColor3 = GREEN; fill.BorderSizePixel = 0; fill.Parent = bg
	local txt = Instance.new("TextLabel"); txt.Size = UDim2.fromScale(0.92, 0.5); txt.Position = UDim2.fromScale(0.04, 0.06); txt.BackgroundTransparency = 1
	txt.Font = Enum.Font.GothamBlack; txt.TextScaled = true; txt.TextColor3 = GREEN; txt.Text = "100%"; txt.Parent = bg
	BAT[n] = {gui = bb, stroke = st, fill = fill, txt = txt}
end
for _, n in ipairs(ALL) do makeBat(n) end

-- charge 0..100 and state for a character at time t
local function chargeFor(n, t)
	if n == "Sam" then return t >= RED_BARS and 35 or 90, t >= RED_BARS, false end
	if n == "Mia" then return t >= RED_BARS and 40 or 85, t >= RED_BARS, false end
	if n == "Leo" then return 70, false, false end
	-- Ravi
	if t >= ZERO then return 0, false, true end
	if t >= L[5] then return 30, true, false end
	return 100, false, false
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
endLabel.Font = Enum.Font.GothamBlack; endLabel.TextScaled = true; endLabel.TextColor3 = Color3.new(1, 1, 1); endLabel.Text = "Never test a broken coffee machine."; endLabel.Visible = false; endLabel.Parent = frame

local flash = Instance.new("Frame"); flash.Size = UDim2.fromScale(1, 1); flash.BackgroundColor3 = RED; flash.BackgroundTransparency = 1; flash.BorderSizePixel = 0; flash.Parent = stage
local dark = Instance.new("Frame"); dark.Size = UDim2.fromScale(1, 1); dark.BackgroundColor3 = Color3.new(0, 0, 0); dark.BackgroundTransparency = 1; dark.BorderSizePixel = 0; dark.Parent = stage
local banner = Instance.new("TextLabel"); banner.AnchorPoint = Vector2.new(0.5, 0); banner.Position = UDim2.fromScale(0.5, 0.08); banner.Size = UDim2.fromScale(0.8, 0.07)
banner.BackgroundColor3 = RED; banner.Font = Enum.Font.GothamBlack; banner.TextScaled = true; banner.TextColor3 = Color3.new(1, 1, 1); banner.Text = "CAFFEINE CRASH"; banner.Visible = false; banner.Parent = frame

local black = Instance.new("Frame"); black.Size = UDim2.fromScale(1, 1); black.BackgroundColor3 = Color3.new(0, 0, 0); black.BorderSizePixel = 0; black.Visible = false; black.Parent = stage
local cd = Instance.new("TextLabel"); cd.Size = UDim2.fromScale(1, 0.25); cd.Position = UDim2.fromScale(0, 0.375); cd.BackgroundTransparency = 1; cd.Font = Enum.Font.GothamBlack
cd.TextScaled = true; cd.TextColor3 = Color3.new(1, 1, 1); cd.Text = ""; cd.Parent = black

----------------------------------------------------------------- state (pure functions of t)
local function events(t)
	for _, n in ipairs(ALL) do
		local h = BAT[n]
		local pct, low, isZero = chargeFor(n, t)
		local blink = low and (math.sin(t * 12) > 0)
		local col = isZero and GREY or ((low and blink) and RED or (pct < 50 and RED or GREEN))
		if low and not blink then col = GREEN end
		h.stroke.Color = col; h.fill.BackgroundColor3 = col; h.txt.TextColor3 = col
		h.txt.Text = string.format("%d%%", pct)
		h.fill.Size = UDim2.fromScale(0.92 * pct / 100, 0.28)
	end
	-- monitor wall reads red once the bars turn red
	for _, s in ipairs(STATUS) do s.Color = (t >= RED_BARS and t < NEVER) and RED or STATUS_COL[s] end
	banner.Visible = t >= RED_BARS and t < NEVER
	-- SURGE: short blackout at line 11
	local out = t >= SURGE and t < SURGE + 0.6
	dark.BackgroundTransparency = out and 0.2 or 1
	flash.BackgroundTransparency = (t >= BLAST and t < SURGE) and (0.86 + 0.08 * math.sin((t - BLAST) * 10) ^ 2) or 1
	-- positions: Sam cruises the aisle, Mia guards her desk, Ravi at the coffee machine from line 5, Leo at his desk
	local sam_u = smooth((t - L[3]) / (L[4] - L[3]))
	put("Sam", lerp(-26, -14, sam_u), -2, sam_u < 1 and 90 or 180)
	put("Mia", -26, 14, 180)
	put("Leo", -8, -10, 180)
	put("Ravi", 24, -33, 90)
	card.BackgroundTransparency = t >= NEVER and (1 - 0.88 * easeOut((t - NEVER) / 0.5)) or 1
	endLabel.Visible = t >= NEVER
end

----------------------------------------------------------------- SHOTS
local shots = {}
local function shot(t0, enter, update) table.insert(shots, {t0 = t0, enter = enter, update = update}) end
local function idleAll() for _, n in ipairs(ALL) do play(n, "idle") end end

-- L1 wide establishing, battery bars spawn
shot(L[1], idleAll, function(t, lt, d)
	cam.FieldOfView = 56
	cam.CFrame = camPath(V(-42.1, 53.6, 71.3), V(-40.6, 51.1, 68.1), V(-9.8, 0.4, 3.8), V(-9.8, 0.4, 3.8), smooth(lt / d))
end)
-- L2 every morning, close on Sam's bar
shot(L[2], function() play("Sam", "idle") end, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 50
	cam.CFrame = camPath(hp + V(0.8, 0.6, 9), hp + V(0.3, 1.2, 5.2), hp, hp + V(0, 1, 0), smooth(lt / d))
end)
-- L3 Sam cruises past cubicles at 90%
shot(L[3], function() play("Sam", "walk") end, function(t, lt, d)
	local hp = headPos("Sam")
	play("Sam", t < L[4] and "walk" or "idle")
	cam.FieldOfView = 55
	cam.CFrame = look(hp + V(6, 0.8, 9), hp + V(0, -0.5, 0))
end)
-- L4 Mia guards her desk mug at 85
shot(L[4], function() play("Mia", "idle") end, function(t, lt, d)
	local hp = headPos("Mia")
	cam.FieldOfView = 52
	cam.CFrame = camPath(hp + V(-3.5, 1.4, 9), hp + V(-2, 1.4, 6.5), hp + V(0, 1.1, 0), hp + V(0, 1.2, 0), smooth(lt / d))
end)
-- L5 Ravi wanders into the pantry, blinking red
shot(L[5], function() play("Ravi", "idle") end, function(t, lt, d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 56
	cam.CFrame = camPath(rp + V(-7, 3, 10), rp + V(-5, 2.5, 8), rp, rp + V(0, 0.4, 0), smooth(lt / d))
end)
-- L6 Monday at nine: the machine rattles
shot(L[6], function() play("Ravi", "idle") end, function(t, lt, d)
	local m = MACHINE_POS
	cam.FieldOfView = 52
	cam.CFrame = camPath(m + V(-6, 5, 10), m + V(-4, 4, 7), m, m + V(0, 1, 0), smooth(lt / d))
end)
-- L7 Ravi ignores the broken sign
shot(L[7], function() play("Ravi", "idle") end, function(t, lt, d)
	local m = MACHINE_POS
	cam.FieldOfView = 50
	cam.CFrame = camPath(m + V(4, 3, 8), m + V(2, 2.5, 6), m + V(0, 2, 0), m + V(0, 2, 0), smooth(lt / d))
end)
-- L8 Ravi mashes the double-shot button
shot(L[8], function() play("Ravi", "idle") end, function(t, lt, d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 46
	cam.CFrame = camPath(rp + V(-4, 1.4, 4.4), rp + V(-3, 1.5, 3.2), rp + V(0, 0.8, 0), rp + V(0, 1, 0), smooth(lt / d))
end)
-- L9 nozzle blasts foam
shot(L[9], idleAll, function(t, lt, d)
	local m = MACHINE_POS
	cam.FieldOfView = 52
	cam.CFrame = shake(camPath(m + V(-5, 3, 6), m + V(-3, 3, 4), m + V(0, 2, 0), m + V(0, 2, 0), smooth(lt / d)), t >= BLAST and 0.12 * (1 - smooth((t - BLAST) / 0.4)) or 0, t)
	if t >= BLAST then once("blast", function() burst(m + V(0, 2.5, 0), 70) end) end
end)
-- L10 Ravi's battery drops to zero, grey
shot(L[10], function() play("Ravi", "idle") end, function(t, lt, d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 50
	cam.CFrame = camPath(rp + V(-6, 2, 8), rp + V(-4, 1.5, 6), rp, rp + V(0, 0.2, 0), smooth(lt / d))
end)
-- L11 surge trips the lights, wide
shot(L[11], idleAll, function(t, lt, d)
	local a = lerp(-0.5, 0.5, smooth(lt / d))
	cam.FieldOfView = 62
	cam.CFrame = look(V(-12, 4, -6) + V(math.sin(a) * 46, 14, math.cos(a) * 46), V(-12, 6, -14))
end)
-- L12 Sam and Mia rush in, bars red
shot(L[12], function() play("Sam", "walk") end, function(t, lt, d)
	local hp = headPos("Sam")
	play("Sam", "walk")
	cam.FieldOfView = 56
	cam.CFrame = look(hp + V(6, 1, 9), hp + V(0, 0.4, 0))
end)
-- L13 everyone slumps against cubicles
shot(L[13], idleAll, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 56
	cam.CFrame = camPath(hp + V(-8, 2, 9), hp + V(-6, 1.6, 7), hp + V(0, 0.6, 0), hp + V(0, 0.8, 0), smooth(lt / d))
end)
-- L14 Ravi wipes foam off his glasses and grins
shot(L[14], function() play("Ravi", "idle") end, function(t, lt, d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 46
	cam.CFrame = camPath(rp + V(4, 1.4, 4.4), rp + V(2.5, 1.5, 3.2), rp + V(0, 1.1, 0), rp + V(0, 1.2, 0), smooth(lt / d))
end)
-- L15 "Anyone want lukewarm tap water?"
shot(L[15], function() play("Ravi", "idle") end, function(t, lt, d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 50
	cam.CFrame = camPath(rp + V(-4, 1.2, 8), rp + V(-3, 1.4, 6), rp, rp + V(0, 0.2, 0), smooth(lt / d))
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
