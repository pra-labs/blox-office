-- Ep03 "The Quick Five-Minute Sync" cinematic (LocalScript in StarterPlayer.StarterPlayerScripts)
-- Overhead device: a countdown clock above each head. Starts at 5:00 green; after the flip at line 10 it counts up red.
-- Mia keeps hers at 0:00. Pure function of t = voiceover seconds. Workspace attributes: CineStartAt, Countdown, CineSpeed.
-- Timings: line starts from staging-packs/ep03-quick-five-minute-sync/preview/vo_timing.json (word starts).

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer
local cam = workspace.CurrentCamera
local SPEED = workspace:GetAttribute("CineSpeed") or 1
local START_AT = workspace:GetAttribute("CineStartAt") or 0
local COUNTDOWN = workspace:GetAttribute("Countdown") or 3
local END_T = 47.8

-- Line starts (VO seconds)
local L = {0.00, 3.90, 6.96, 10.08, 13.04, 15.74, 18.78, 21.80, 25.00, 27.48, 30.84, 33.60, 36.52, 40.20, 43.56, 45.84}
local SNAP = L[8]         -- "timers snapped to five minutes" (line 8)
local MINSIX = L[9]       -- "At minute six" (line 9)
local FLIP = L[10]        -- "every clock flipped red" (line 10)
local SMOKE = L[12]       -- "smoke puffed out of Sam's clock" (line 12)
local WALKOUT = L[15]     -- "I muted my mic and walked out" (line 15)
local NEVER = L[16]       -- end card (line 16)

local GREEN = Color3.fromRGB(92, 255, 140)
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
	local e = Instance.new("ParticleEmitter"); e.Rate = 0; e.TimeScale = SPEED; e.LightEmission = 0.3
	e.Texture = "rbxasset://textures/particles/smoke_main.dds"; e.Color = ColorSequence.new(color or Color3.fromRGB(180, 180, 185))
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.6), NumberSequenceKeypoint.new(1, 2.2)})
	e.Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.2), NumberSequenceKeypoint.new(1, 1)})
	e.Speed = NumberRange.new(2, 5); e.SpreadAngle = Vector2.new(60, 60); e.Lifetime = NumberRange.new(1.0, 1.8); e.Drag = 2
	e.Parent = p; e:Emit(n or 40); Debris:AddItem(p, 4 / SPEED)
end
local fired = {}
local function once(key, fn) if not fired[key] then fired[key] = true; fn() end end

----------------------------------------------------------------- overhead clocks
local CLK = {}
local function makeClock(n)
	local head = C[n]:WaitForChild("Head")
	local bb = Instance.new("BillboardGui"); bb.Name = "Clock"; bb.Adornee = head; bb.Size = UDim2.fromOffset(170, 56)
	bb.StudsOffset = V(0, 2.8, 0); bb.AlwaysOnTop = true; bb.Parent = head
	local bg = Instance.new("Frame"); bg.Size = UDim2.fromScale(1, 1); bg.BackgroundColor3 = DARK; bg.Parent = bb
	Instance.new("UICorner", bg).CornerRadius = UDim.new(0.25, 0)
	local st = Instance.new("UIStroke"); st.Thickness = 6; st.Color = GREEN; st.Parent = bg
	local txt = Instance.new("TextLabel"); txt.Size = UDim2.fromScale(1, 1); txt.BackgroundTransparency = 1
	txt.Font = Enum.Font.GothamBlack; txt.TextScaled = true; txt.TextColor3 = GREEN; txt.Text = "5:00"; txt.Parent = bg
	CLK[n] = {gui = bb, stroke = st, txt = txt}
end
for _, n in ipairs(ALL) do makeClock(n) end

-- minutes shown on a clock at time t
local KF = {{FLIP, 5}, {L[11], 30}, {32.0, 60}, {L[12], 90}}
local function minsFor(n, t)
	if n == "Mia" then return 0 end
	if t < MINSIX then return 5 end
	if n == "Leo" and t < FLIP then return 6 end
	if t < FLIP then return 5 end
	for i = 1, #KF - 1 do
		local a, b = KF[i], KF[i + 1]
		if t <= b[1] then return math.floor(lerp(a[2], b[2], (t - a[1]) / (b[1] - a[1])) + 0.5) end
	end
	return 90
end

----------------------------------------------------------------- props + GUI
local stage = Instance.new("ScreenGui"); stage.IgnoreGuiInset = true; stage.ResetOnSpawn = false; stage.DisplayOrder = 10
stage.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; stage.Parent = player.PlayerGui
local frame = Instance.new("Frame"); frame.AnchorPoint = Vector2.new(0.5, 0.5); frame.Position = UDim2.fromScale(0.5, 0.5)
frame.Size = UDim2.fromScale(1, 1); frame.BackgroundTransparency = 1; frame.Parent = stage
local ar = Instance.new("UIAspectRatioConstraint"); ar.AspectRatio = 9 / 16; ar.Parent = frame

local card = Instance.new("Frame"); card.Size = UDim2.fromScale(1, 1); card.BackgroundColor3 = Color3.new(0, 0, 0); card.BackgroundTransparency = 1; card.BorderSizePixel = 0; card.Parent = stage
local endLabel = Instance.new("TextLabel"); endLabel.Size = UDim2.fromScale(0.9, 0.2); endLabel.Position = UDim2.fromScale(0.05, 0.2); endLabel.BackgroundTransparency = 1
endLabel.Font = Enum.Font.GothamBlack; endLabel.TextScaled = true; endLabel.TextColor3 = Color3.new(1, 1, 1); endLabel.Text = "No sync ever takes five minutes."; endLabel.Visible = false; endLabel.Parent = frame

local inviteCard = Instance.new("TextLabel"); inviteCard.AnchorPoint = Vector2.new(0.5, 0.5); inviteCard.Position = UDim2.fromScale(0.5, 0.2); inviteCard.Size = UDim2.fromScale(0.82, 0.09)
inviteCard.BackgroundColor3 = Color3.fromRGB(245, 245, 245); inviteCard.Font = Enum.Font.GothamBlack; inviteCard.TextScaled = true; inviteCard.TextColor3 = Color3.fromRGB(20, 20, 20)
inviteCard.Text = "INVITE: Quick five-minute sync"; inviteCard.Visible = false; inviteCard.Parent = frame
Instance.new("UICorner", inviteCard).CornerRadius = UDim.new(0.2, 0)

local flash = Instance.new("Frame"); flash.Size = UDim2.fromScale(1, 1); flash.BackgroundColor3 = RED; flash.BackgroundTransparency = 1; flash.BorderSizePixel = 0; flash.Parent = stage
local banner = Instance.new("TextLabel"); banner.AnchorPoint = Vector2.new(0.5, 0); banner.Position = UDim2.fromScale(0.5, 0.08); banner.Size = UDim2.fromScale(0.8, 0.07)
banner.BackgroundColor3 = RED; banner.Font = Enum.Font.GothamBlack; banner.TextScaled = true; banner.TextColor3 = Color3.new(1, 1, 1); banner.Text = "OVER LIMIT"; banner.Visible = false; banner.Parent = frame

local black = Instance.new("Frame"); black.Size = UDim2.fromScale(1, 1); black.BackgroundColor3 = Color3.new(0, 0, 0); black.BorderSizePixel = 0; black.Visible = false; black.Parent = stage
local cd = Instance.new("TextLabel"); cd.Size = UDim2.fromScale(1, 0.25); cd.Position = UDim2.fromScale(0, 0.375); cd.BackgroundTransparency = 1; cd.Font = Enum.Font.GothamBlack
cd.TextScaled = true; cd.TextColor3 = Color3.new(1, 1, 1); cd.Text = ""; cd.Parent = black

----------------------------------------------------------------- state (pure functions of t)
local function clockState(t)
	for _, n in ipairs(ALL) do
		local c = CLK[n]
		local m = minsFor(n, t)
		local red = t >= FLIP and n ~= "Mia"
		local col = red and RED or GREEN
		c.txt.Text = string.format("%d:00", m)
		c.txt.TextColor3 = col
		c.stroke.Color = col
	end
end

local function events(t)
	clockState(t)
	-- invite card reads the invite, then clears
	inviteCard.Visible = t >= L[7] and t < L[8]
	-- red flash and banner on the flip
	local since = t - FLIP
	flash.BackgroundTransparency = (t >= FLIP and t < NEVER) and (0.75 + 0.25 * easeOut(since / 0.6)) or 1
	banner.Visible = t >= FLIP and t < NEVER
	-- Mia walks out at line 15
	local mia_u = smooth((t - WALKOUT) / 2.0)
	if t >= WALKOUT then put("Mia", lerp(-26, -46, mia_u), 14, 180) else put("Mia", -26, 14, 180) end
	-- Sam walks the aisle to line 4
	local sam_u = smooth((t - L[3]) / (L[4] - L[3]))
	put("Sam", lerp(-26, -14, sam_u), -2, sam_u < 1 and 90 or 180)
	put("Leo", -8, -10, 180)
	put("Ravi", 32, -20, 180)
	card.BackgroundTransparency = t >= NEVER and (1 - 0.88 * easeOut((t - NEVER) / 0.5)) or 1
	endLabel.Visible = t >= NEVER
end

----------------------------------------------------------------- SHOTS
local shots = {}
local function shot(t0, enter, update) table.insert(shots, {t0 = t0, enter = enter, update = update}) end
local function idleAll() for _, n in ipairs(ALL) do play(n, "idle") end end

-- L1 wide establishing, clocks spawn at 5:00
shot(L[1], idleAll, function(t, lt, d)
	cam.FieldOfView = 56
	cam.CFrame = camPath(V(-42.1, 53.6, 71.3), V(-40.6, 51.1, 68.1), V(-9.8, 0.4, 3.8), V(-9.8, 0.4, 3.8), smooth(lt / d))
end)
-- L2 close on Sam's clock
shot(L[2], function() play("Sam", "idle") end, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 50
	cam.CFrame = camPath(hp + V(0.8, 0.6, 9), hp + V(0.3, 1.2, 5.2), hp, hp + V(0, 1, 0), smooth(lt / d))
end)
-- L3 medium Sam/Leo cubicles
shot(L[3], function() play("Sam", "walk") end, function(t, lt, d)
	local hp = headPos("Sam")
	play("Sam", t < L[4] and "walk" or "idle")
	cam.FieldOfView = 55
	cam.CFrame = look(hp + V(6, 0.8, 9), hp + V(0, -0.5, 0))
end)
-- L4 pantry, Ravi
shot(L[4], function() play("Ravi", "idle") end, function(t, lt, d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 60
	cam.CFrame = camPath(V(16, 9, -4), V(22, 7, -12), rp, rp, smooth(lt / d))
end)
-- L5 close on Mia's 0:00
shot(L[5], function() play("Mia", "idle") end, function(t, lt, d)
	local hp = headPos("Mia")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(-3.5, 1.4, 9), hp + V(-2, 1.4, 6.5), hp + V(0, 0.9, 0), hp + V(0, 1.1, 0), smooth(lt / d))
end)
-- L6 Leo
shot(L[6], function() play("Leo", "idle") end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 55
	cam.CFrame = camPath(hp + V(6, 1.2, 9), hp + V(4, 1.2, 6), hp + V(0, 0.6, 0), hp + V(0, 0.8, 0), smooth(lt / d))
end)
-- L7 invite card over the office
shot(L[7], idleAll, function(t, lt, d)
	cam.FieldOfView = 52
	cam.CFrame = camPath(V(-14, 8, 6), V(-40, 42, 56), V(-14, 4, -12), V(-4, 3, -4), smooth(lt / d))
end)
-- L8 snap to 5:00
shot(L[8], idleAll, function(t, lt, d)
	cam.FieldOfView = 56
	cam.CFrame = camPath(V(-42.1, 53.6, 71.3), V(-40.6, 51.1, 68.1), V(-9.8, 0.4, 3.8), V(-9.8, 0.4, 3.8), smooth(lt / d))
end)
-- L9 Leo at slides, 6:00
shot(L[9], function() play("Leo", "idle") end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 50
	cam.CFrame = camPath(hp + V(7.5, 1.5, 2.8), hp + V(5.8, 1.8, 2), hp + V(0, 1.1, 0), hp + V(0, 1.4, 0), smooth(lt / d))
end)
-- L10 whip-pan to the monitor wall, all clocks flip red
shot(L[10], idleAll, function(t, lt, d)
	local a = lerp(-0.5, 0.5, smooth(lt / d))
	cam.FieldOfView = 62
	cam.CFrame = look(V(-12, 4, -6) + V(math.sin(a) * 46, 14, math.cos(a) * 46), V(-12, 6, -14))
end)
-- L11 punchline: close on Sam's clock counting up
shot(L[11], function() play("Sam", "idle") end, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(3, 1.2, 8), hp + V(2, 1.4, 5.5), hp + V(0, 1.2, 0), hp + V(0, 1.3, 0), smooth(lt / d))
end)
-- L12 smoke from Sam's clock
shot(L[12], function() play("Sam", "idle") end, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 50
	cam.CFrame = camPath(hp + V(4, 1, 8), hp + V(2.5, 1.2, 6), hp + V(0, 0.8, 0), hp + V(0, 0.9, 0), smooth(lt / d))
	if t >= SMOKE then once("smoke", function() burst(hp + V(0, 3.2, 0), 50, Color3.fromRGB(150, 150, 155)) end) end
end)
-- L13 Ravi under the pantry counter
shot(L[13], function() play("Ravi", "idle") end, function(t, lt, d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 50
	cam.CFrame = camPath(rp + V(-6, 2, 8), rp + V(-4, 1.5, 6), rp, rp + V(0, 0.2, 0), smooth(lt / d))
end)
-- L14 Leo smiles
shot(L[14], function() play("Leo", "idle") end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 46
	cam.CFrame = camPath(hp + V(-7, 1.4, 4.4), hp + V(-5, 1.5, 3.2), hp + V(0, 1.1, 0), hp + V(0, 1.2, 0), smooth(lt / d))
end)
-- L15 Mia walks out
shot(L[15], function() play("Mia", "walk") end, function(t, lt, d)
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
