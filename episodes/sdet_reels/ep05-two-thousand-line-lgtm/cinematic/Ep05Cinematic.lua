-- Ep05 "The 2,000-Line LGTM" cinematic (LocalScript in StarterPlayer.StarterPlayerScripts)
-- Overhead device: a reading-speed gauge above each head. Sam, Mia and Ravi read at 1.8s/LINE in green.
-- Leo reads 4.0s/LINE in green, then flips to blinking crimson "0.2s/LINE" at line 9.
-- Pure function of t = voiceover seconds. Workspace attributes: CineStartAt, Countdown, CineSpeed.
-- Timings: line starts from staging-packs/ep05-two-thousand-line-lgtm/preview/vo_timing.json (word starts).

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer
local cam = workspace.CurrentCamera
local SPEED = workspace:GetAttribute("CineSpeed") or 1
local START_AT = workspace:GetAttribute("CineStartAt") or 0
local COUNTDOWN = workspace:GetAttribute("Countdown") or 3
local END_T = 52.6

-- Line starts (VO seconds)
local L = {0.00, 3.64, 7.00, 9.86, 12.90, 15.71, 20.38, 22.92, 26.64, 30.20, 33.68, 36.64, 40.40, 43.60, 46.84, 50.02}
local LEO_CRIMSON = L[9]  -- "Leo's speedometer snaps into blinking crimson" (line 9)
local RED_WALL = L[11]    -- "monitor wall turns red" (line 11)
local SPARKS = L[12]      -- "Sparks pop above Leo's cubicle" (line 12)
local NEVER = L[16]       -- end card (line 16)

local GREEN = Color3.fromRGB(92, 255, 140)
local CRIMSON = Color3.fromRGB(220, 20, 60)
local RED = Color3.fromRGB(230, 40, 40)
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

----------------------------------------------------------------- fx
local fx = Instance.new("Folder"); fx.Name = "CineFX"; fx.Parent = workspace
local function burst(pos, n, color)
	local p = Instance.new("Part"); p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.Transparency = 1; p.Size = V(1, 1, 1); p.Position = pos; p.Parent = fx
	local e = Instance.new("ParticleEmitter"); e.Rate = 0; e.TimeScale = SPEED; e.LightEmission = 0.5
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(color or Color3.fromRGB(255, 225, 120))
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 0)})
	e.Speed = NumberRange.new(4, 9); e.SpreadAngle = Vector2.new(180, 180); e.Lifetime = NumberRange.new(0.4, 0.9); e.Drag = 4
	e.Parent = p; e:Emit(n or 40); Debris:AddItem(p, 4 / SPEED)
end
local fired = {}
local function once(key, fn) if not fired[key] then fired[key] = true; fn() end end

----------------------------------------------------------------- overhead gauges
local GAUGE = {}
local function makeGauge(n)
	local head = C[n]:WaitForChild("Head")
	local bb = Instance.new("BillboardGui"); bb.Name = "Gauge"; bb.Adornee = head; bb.Size = UDim2.fromOffset(190, 56)
	bb.StudsOffset = V(0, 2.8, 0); bb.AlwaysOnTop = true; bb.Parent = head
	local bg = Instance.new("Frame"); bg.Size = UDim2.fromScale(1, 1); bg.BackgroundColor3 = DARK; bg.Parent = bb
	Instance.new("UICorner", bg).CornerRadius = UDim.new(0.5, 0)
	local st = Instance.new("UIStroke"); st.Thickness = 6; st.Color = GREEN; st.Parent = bg
	local txt = Instance.new("TextLabel"); txt.Size = UDim2.fromScale(0.9, 0.8); txt.Position = UDim2.fromScale(0.05, 0.1); txt.BackgroundTransparency = 1
	txt.Font = Enum.Font.GothamBlack; txt.TextScaled = true; txt.TextColor3 = GREEN; txt.Text = "1.8s/LINE"; txt.Parent = bg
	GAUGE[n] = {gui = bb, stroke = st, txt = txt}
end
for _, n in ipairs(ALL) do makeGauge(n) end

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
endLabel.Font = Enum.Font.GothamBlack; endLabel.TextScaled = true; endLabel.TextColor3 = Color3.new(1, 1, 1); endLabel.Text = "Never trust a four-second LGTM."; endLabel.Visible = false; endLabel.Parent = frame

local flash = Instance.new("Frame"); flash.Size = UDim2.fromScale(1, 1); flash.BackgroundColor3 = RED; flash.BackgroundTransparency = 1; flash.BorderSizePixel = 0; flash.Parent = stage
local banner = Instance.new("TextLabel"); banner.AnchorPoint = Vector2.new(0.5, 0); banner.Position = UDim2.fromScale(0.5, 0.08); banner.Size = UDim2.fromScale(0.8, 0.07)
banner.BackgroundColor3 = RED; banner.Font = Enum.Font.GothamBlack; banner.TextScaled = true; banner.TextColor3 = Color3.new(1, 1, 1); banner.Text = "PAYMENTS DUPLICATED"; banner.Visible = false; banner.Parent = frame

local black = Instance.new("Frame"); black.Size = UDim2.fromScale(1, 1); black.BackgroundColor3 = Color3.new(0, 0, 0); black.BorderSizePixel = 0; black.Visible = false; black.Parent = stage
local cd = Instance.new("TextLabel"); cd.Size = UDim2.fromScale(1, 0.25); cd.Position = UDim2.fromScale(0, 0.375); cd.BackgroundTransparency = 1; cd.Font = Enum.Font.GothamBlack
cd.TextScaled = true; cd.TextColor3 = Color3.new(1, 1, 1); cd.Text = ""; cd.Parent = black

----------------------------------------------------------------- state (pure functions of t)
local function gaugeState(t)
	for _, n in ipairs(ALL) do
		local g = GAUGE[n]
		if n == "Leo" and t >= LEO_CRIMSON then
			local blink = math.sin(t * 14) > 0
			g.txt.Text = "0.2s/LINE"
			g.txt.TextColor3 = blink and Color3.new(1, 1, 1) or CRIMSON
			g.stroke.Color = CRIMSON
			g.gui.Enabled = true
			g.stroke.Transparency = blink and 0 or 0.3
		elseif n == "Leo" then
			g.txt.Text = "4.0s/LINE"
			g.txt.TextColor3 = GREEN
			g.stroke.Color = GREEN
		else
			g.txt.Text = "1.8s/LINE"
			g.txt.TextColor3 = GREEN
			g.stroke.Color = GREEN
		end
	end
end

local function events(t)
	gaugeState(t)
	-- monitor wall goes red at line 11
	local wallOn = t >= RED_WALL
	for _, s in ipairs(STATUS) do s.Color = wallOn and RED or STATUS_COL[s] end
	flash.BackgroundTransparency = (t >= RED_WALL and t < NEVER) and (0.8 + 0.15 * math.sin((t - RED_WALL) * 8) ^ 2) or 1
	banner.Visible = t >= RED_WALL and t < NEVER
	-- Sam wheels over to Leo's desk at line 13
	local sam_u = smooth((t - L[13]) / (L[14] - L[13]))
	if t < L[13] then
		local aisle_u = smooth((t - L[3]) / (L[4] - L[3]))
		put("Sam", lerp(-26, -14, aisle_u), -2, aisle_u < 1 and 90 or 180)
	else
		put("Sam", lerp(-14, -6, sam_u), lerp(-2, -8, sam_u), 180)
	end
	put("Leo", -8, -10, 180)
	put("Mia", -26, 14, 180)
	put("Ravi", 32, -20, 180)
	card.BackgroundTransparency = t >= NEVER and (1 - 0.88 * easeOut((t - NEVER) / 0.5)) or 1
	endLabel.Visible = t >= NEVER
end

----------------------------------------------------------------- SHOTS
local shots = {}
local function shot(t0, enter, update) table.insert(shots, {t0 = t0, enter = enter, update = update}) end
local function idleAll() for _, n in ipairs(ALL) do play(n, "idle") end end

-- L1 wide establishing, gauges spawn
shot(L[1], idleAll, function(t, lt, d)
	cam.FieldOfView = 56
	cam.CFrame = camPath(V(-42.1, 53.6, 71.3), V(-40.6, 51.1, 68.1), V(-9.8, 0.4, 3.8), V(-9.8, 0.4, 3.8), smooth(lt / d))
end)
-- L2 close on Sam's gauge
shot(L[2], function() play("Sam", "idle") end, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 50
	cam.CFrame = camPath(hp + V(0.8, 0.6, 9), hp + V(0.3, 1.2, 5.2), hp, hp + V(0, 1, 0), smooth(lt / d))
end)
-- L3 Sam's needle ticks across the cubicles
shot(L[3], function() play("Sam", "walk") end, function(t, lt, d)
	local hp = headPos("Sam")
	play("Sam", t < L[4] and "walk" or "idle")
	cam.FieldOfView = 55
	cam.CFrame = look(hp + V(6, 0.8, 9), hp + V(0, -0.5, 0))
end)
-- L4 Ravi in the pantry
shot(L[4], function() play("Ravi", "idle") end, function(t, lt, d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 60
	cam.CFrame = camPath(V(16, 9, -4), V(22, 7, -12), rp, rp, smooth(lt / d))
end)
-- L5 close on Mia's steady gauge
shot(L[5], function() play("Mia", "idle") end, function(t, lt, d)
	local hp = headPos("Mia")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(-3.5, 1.4, 9), hp + V(-2, 1.4, 6.5), hp + V(0, 0.9, 0), hp + V(0, 1.1, 0), smooth(lt / d))
end)
-- L6 Ravi's two-thousand-line PR, Leo's cubicle
shot(L[6], function() play("Leo", "idle") end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 55
	cam.CFrame = camPath(hp + V(6, 1.2, 9), hp + V(4, 1.2, 6), hp + V(0, 0.6, 0), hp + V(0, 0.8, 0), smooth(lt / d))
end)
-- L7 Leo glances at the diff, 4.0s/LINE
shot(L[7], function() play("Leo", "idle") end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 50
	cam.CFrame = camPath(hp + V(7, 1.2, 2.5), hp + V(6.2, 1.3, 2), hp + V(0, 1.1, 0), hp + V(0, 1.1, 0), smooth(lt / d))
end)
-- L8 Leo types LGTM
shot(L[8], function() play("Leo", "idle") end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 46
	cam.CFrame = camPath(hp + V(-7, 1.4, 4.4), hp + V(-5, 1.5, 3.2), hp + V(0, 1.1, 0), hp + V(0, 1.2, 0), smooth(lt / d))
end)
-- L9 Leo's gauge snaps to blinking crimson
shot(L[9], function() play("Leo", "idle") end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 50
	cam.CFrame = camPath(hp + V(7.5, 1.5, 2.8), hp + V(5.8, 1.8, 2), hp + V(0, 1.1, 0), hp + V(0, 1.4, 0), smooth(lt / d))
end)
-- L10 whip-pan to the monitor wall
shot(L[10], idleAll, function(t, lt, d)
	local a = lerp(-0.5, 0.5, smooth(lt / d))
	cam.FieldOfView = 62
	cam.CFrame = look(V(-12, 4, -6) + V(math.sin(a) * 46, 14, math.cos(a) * 46), V(-12, 6, -14))
end)
-- L11 monitor wall red, wide
shot(L[11], idleAll, function(t, lt, d)
	cam.FieldOfView = 58
	cam.CFrame = camPath(V(-14, 8, 6), V(-40, 42, 56), V(-14, 4, -12), V(-4, 3, -4), smooth(lt / d))
end)
-- L12 sparks above Leo's cubicle
shot(L[12], function() play("Leo", "idle") end, function(t, lt, d)
	local hp = headPos("Leo")
	local amp = t >= SPARKS and 0.2 * (1 - smooth((t - SPARKS) / 0.5)) or 0
	cam.FieldOfView = 48
	cam.CFrame = shake(camPath(hp + V(5.6, 1.6, 4), hp + V(4.6, 1.8, 2.6), hp + V(0, 1.3, 0), hp + V(0, 1.4, 0), smooth(lt / d)), amp, t)
	if t >= SPARKS then once("sparks", function() burst(hp + V(0, 3, 0), 60, Color3.fromRGB(255, 200, 80)) end) end
end)
-- L13 Sam wheels over
shot(L[13], function() play("Sam", "walk") end, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 55
	cam.CFrame = look(hp + V(5, 1, 7), hp + V(0, 0.2, 0))
end)
-- L14 Leo shrugs
shot(L[14], function() play("Leo", "idle") end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 46
	cam.CFrame = camPath(hp + V(-7, 1.4, 4.4), hp + V(-5, 1.5, 3.2), hp + V(0, 1.1, 0), hp + V(0, 1.2, 0), smooth(lt / d))
end)
-- L15 Mia prints the two thousand lines onto Leo's desk
shot(L[15], function() play("Mia", "idle") end, function(t, lt, d)
	local hp = headPos("Mia")
	cam.FieldOfView = 55
	cam.CFrame = camPath(hp + V(4, 0.8, 11), hp + V(2.5, 1.2, 9), hp + V(0, 1, 0), hp + V(0, 1.2, 0), smooth(lt / d))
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
