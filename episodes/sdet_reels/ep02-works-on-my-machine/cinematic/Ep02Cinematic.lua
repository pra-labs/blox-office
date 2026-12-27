-- Ep02 "Works On My Machine" cinematic (LocalScript in StarterPlayer.StarterPlayerScripts)
-- Overhead device: a compatibility halo above each head. Green = portable, yellow flicker = Ravi, teal = SDET.
-- Leo's halo cracks at 26.44 s ("cracks down the middle") and shards spin off.
-- Pure function of t = voiceover seconds. Workspace attributes: CineStartAt, Countdown, CineSpeed.
-- Timings: line starts from staging-packs/ep02-works-on-my-machine/preview/vo_timing.json (word starts).

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer
local cam = workspace.CurrentCamera
local SPEED = workspace:GetAttribute("CineSpeed") or 1
local START_AT = workspace:GetAttribute("CineStartAt") or 0
local COUNTDOWN = workspace:GetAttribute("Countdown") or 3
local END_T = 50.7

-- Line starts (VO seconds)
local L = {0.00, 3.74, 7.16, 10.34, 13.32, 16.52, 19.50, 23.42, 26.44, 29.22, 32.92, 36.48, 39.28, 42.84, 45.88, 48.96}
local CRACK = L[9]        -- "his green halo cracks" (line 9)
local SHARDS = L[10]      -- "black sparks rain down" (line 10)
local FROZEN = L[7]       -- "checkout freezes" (line 7)
local ALARM = L[11]       -- "staging boxes flash red" (line 11)
local BLOCKED = L[15]     -- "block his merge" (line 15)
local NEVER = L[16]       -- end card (line 16)

local GREEN = Color3.fromRGB(92, 255, 140)
local YELLOW = Color3.fromRGB(255, 220, 60)
local TEAL = Color3.fromRGB(40, 200, 200)
local DARK = Color3.fromRGB(50, 50, 56)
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
local function backOut(x) x = clamp01(x) local c = 1.70158 return 1 + (c + 1) * (x - 1) ^ 3 + c * (x - 1) ^ 2 end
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
	local e = Instance.new("ParticleEmitter"); e.Rate = 0; e.TimeScale = SPEED; e.LightEmission = 0.5
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(color or Color3.fromRGB(255, 225, 120))
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 0)})
	e.Speed = NumberRange.new(4, 9); e.SpreadAngle = Vector2.new(180, 180); e.Lifetime = NumberRange.new(0.4, 0.9); e.Drag = 4
	e.Parent = p; e:Emit(n or 40); Debris:AddItem(p, 4 / SPEED)
end
local fired = {}
local function once(key, fn) if not fired[key] then fired[key] = true; fn() end end

----------------------------------------------------------------- overhead halos
local HALO = {}
local function makeHalo(n, color)
	local head = C[n]:WaitForChild("Head")
	local bb = Instance.new("BillboardGui"); bb.Name = "Halo"; bb.Adornee = head; bb.Size = UDim2.fromOffset(150, 44)
	bb.StudsOffset = V(0, 2.8, 0); bb.AlwaysOnTop = true; bb.Parent = head
	local ring = Instance.new("Frame"); ring.Size = UDim2.fromScale(1, 1); ring.BackgroundTransparency = 1; ring.Parent = bb
	Instance.new("UICorner", ring).CornerRadius = UDim.new(0.5, 0)
	local st = Instance.new("UIStroke"); st.Thickness = 9; st.Color = color; st.Parent = ring
	local shards = {}
	for i = 1, 6 do
		local s = Instance.new("Frame"); s.Size = UDim2.fromOffset(26, 9); s.AnchorPoint = Vector2.new(0.5, 0.5)
		s.Position = UDim2.fromScale(0.5, 0.5); s.BackgroundColor3 = DARK; s.BorderSizePixel = 0; s.Visible = false; s.Parent = bb
		shards[i] = s
	end
	HALO[n] = {gui = bb, ring = ring, stroke = st, shards = shards, color = color}
end
makeHalo("Sam", GREEN)
makeHalo("Leo", GREEN)
makeHalo("Mia", TEAL)
makeHalo("Ravi", YELLOW)

----------------------------------------------------------------- office props
local LEO_CUBE = workspace:FindFirstChild("Cubicle_Leo", true)
local SCREEN = LEO_CUBE and LEO_CUBE:FindFirstChild("MonScreen", true)
local FROZEN_GUIS = {}
if SCREEN then
	for _, face in ipairs({Enum.NormalId.Front, Enum.NormalId.Back}) do
		local sg = Instance.new("SurfaceGui"); sg.Face = face; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 60; sg.Enabled = false; sg.Parent = SCREEN
		local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundColor3 = Color3.fromRGB(30, 30, 40); t.Font = Enum.Font.GothamBlack
		t.TextScaled = true; t.TextColor3 = Color3.fromRGB(255, 120, 120); t.Text = "CHECKOUT FROZEN"; t.Parent = sg
		table.insert(FROZEN_GUIS, sg)
	end
end

local STATUS, STATUS_COL = {}, {}
for i = 1, 4 do
	local s = workspace:FindFirstChild("StatusScreen" .. i, true)
	if s and s:IsA("BasePart") then table.insert(STATUS, s); STATUS_COL[s] = s.Color end
end

----------------------------------------------------------------- GUI (9:16 stage, centred)
local gui = Instance.new("ScreenGui"); gui.IgnoreGuiInset = true; gui.ResetOnSpawn = false; gui.DisplayOrder = 10
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; gui.Parent = player.PlayerGui
local stage = Instance.new("Frame"); stage.AnchorPoint = Vector2.new(0.5, 0.5); stage.Position = UDim2.fromScale(0.5, 0.5)
stage.Size = UDim2.fromScale(1, 1); stage.BackgroundTransparency = 1; stage.Parent = gui
local ar = Instance.new("UIAspectRatioConstraint"); ar.AspectRatio = 9 / 16; ar.Parent = stage

local card = Instance.new("Frame"); card.Size = UDim2.fromScale(1, 1); card.BackgroundColor3 = Color3.new(0, 0, 0); card.BackgroundTransparency = 1; card.BorderSizePixel = 0; card.Parent = gui
local endLabel = Instance.new("TextLabel"); endLabel.Size = UDim2.fromScale(0.9, 0.2); endLabel.Position = UDim2.fromScale(0.05, 0.2); endLabel.BackgroundTransparency = 1
endLabel.Font = Enum.Font.GothamBlack; endLabel.TextScaled = true; endLabel.TextColor3 = Color3.new(1, 1, 1); endLabel.Text = "YOUR LAPTOP IS NOT PRODUCTION."; endLabel.Visible = false; endLabel.Parent = stage

local flash = Instance.new("Frame"); flash.Size = UDim2.fromScale(1, 1); flash.BackgroundColor3 = RED; flash.BackgroundTransparency = 1; flash.BorderSizePixel = 0; flash.Parent = gui
local banner = Instance.new("TextLabel"); banner.AnchorPoint = Vector2.new(0.5, 0); banner.Position = UDim2.fromScale(0.5, 0.08); banner.Size = UDim2.fromScale(0.8, 0.07)
banner.BackgroundColor3 = RED; banner.Font = Enum.Font.GothamBlack; banner.TextScaled = true; banner.TextColor3 = Color3.new(1, 1, 1); banner.Text = "STAGING DOWN"; banner.Visible = false; banner.Parent = stage

local blocked = Instance.new("TextLabel"); blocked.AnchorPoint = Vector2.new(0.5, 0.5); blocked.Position = UDim2.fromScale(0.5, 0.225); blocked.Size = UDim2.fromScale(0.74, 0.085)
blocked.BackgroundColor3 = Color3.fromRGB(255, 215, 0); blocked.Font = Enum.Font.GothamBlack; blocked.TextScaled = true; blocked.TextColor3 = Color3.fromRGB(20, 20, 20)
blocked.Text = "MERGE BLOCKED"; blocked.Visible = false; blocked.Parent = stage
Instance.new("UICorner", blocked).CornerRadius = UDim.new(0.2, 0)

local black = Instance.new("Frame"); black.Size = UDim2.fromScale(1, 1); black.BackgroundColor3 = Color3.new(0, 0, 0); black.BorderSizePixel = 0; black.Visible = false; black.Parent = gui
local cd = Instance.new("TextLabel"); cd.Size = UDim2.fromScale(1, 0.25); cd.Position = UDim2.fromScale(0, 0.375); cd.BackgroundTransparency = 1; cd.Font = Enum.Font.GothamBlack
cd.TextScaled = true; cd.TextColor3 = Color3.new(1, 1, 1); cd.Text = ""; cd.Parent = black

----------------------------------------------------------------- state (pure functions of t)
local function haloState(t)
	-- Sam: steady green. Mia: steady teal. Ravi: yellow with a flicker from line 4. Leo: green, then cracks.
	local function setRing(n, col, transp) local h = HALO[n]; h.stroke.Color = col; h.stroke.Transparency = transp end
	setRing("Sam", GREEN, 0)
	setRing("Mia", TEAL, 0)
	local flick = (math.sin(t * 23) + math.sin(t * 37)) > 0.2
	setRing("Ravi", YELLOW, (t >= L[4] and not flick) and 0.75 or 0)
	local cracked = t >= CRACK
	setRing("Leo", cracked and DARK or GREEN, 0)
	for n, h in pairs(HALO) do h.ring.Visible = true end
	-- shards spin off from Leo's halo after the crack
	local h = HALO.Leo
	for i, s in ipairs(h.shards) do
		local u = t - CRACK
		s.Visible = cracked
		if cracked then
			local a = math.rad((i - 1) * 60)
			local d = lerp(0, 46, easeOut(u / 0.9))
			s.Position = UDim2.new(0.5, math.cos(a) * d, 0.5, math.sin(a) * d)
			s.Rotation = (i * 60) + 220 * u
			s.BackgroundTransparency = clamp01(1 - u / 2.5)
		end
	end
	h.ring.Visible = not (cracked and t > CRACK + 0.3)
end

local function events(t)
	haloState(t)
	-- Checkout monitor: normal until line 7, then frozen
	for _, g in ipairs(FROZEN_GUIS) do g.Enabled = t >= FROZEN and t < ALARM end
	-- Status screens flash red from the alarm line
	local alarmOn = t >= ALARM
	for _, s in ipairs(STATUS) do s.Color = alarmOn and RED or STATUS_COL[s] end
	flash.BackgroundTransparency = alarmOn and t < NEVER and (0.6 + 0.25 * math.sin((t - ALARM) * 10) ^ 2) or 1
	banner.Visible = alarmOn and t < NEVER
	blocked.Visible = t >= BLOCKED and t < NEVER
	-- Scripted positions: Sam strolls the back aisle, Ravi stays in the pantry
	local sam_u = smooth((t - L[3]) / (L[4] - L[3]))
	put("Sam", lerp(-26, -14, sam_u), -2, sam_u < 1 and 90 or 180)
	put("Mia", -26, 14, 180)
	put("Ravi", 32, -20, 180)
	put("Leo", -8, -10, 180)
	-- end card
	card.BackgroundTransparency = t >= NEVER and (1 - 0.88 * easeOut((t - NEVER) / 0.5)) or 1
	endLabel.Visible = t >= NEVER
end

----------------------------------------------------------------- SHOTS
local shots = {}
local function shot(t0, enter, update) table.insert(shots, {t0 = t0, enter = enter, update = update}) end
local function idleAll() for _, n in ipairs(ALL) do play(n, "idle") end end

-- L1 wide aerial, all four halos visible
shot(L[1], idleAll, function(t, lt, d)
	cam.FieldOfView = 56
	cam.CFrame = camPath(V(-42.1, 53.6, 71.3), V(-40.6, 51.1, 68.1), V(-9.8, 0.4, 3.8), V(-9.8, 0.4, 3.8), smooth(lt / d))
end)
-- L2 close-up on Sam's halo
shot(L[2], function() play("Sam", "idle") end, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 50
	cam.CFrame = camPath(hp + V(0.8, 0.6, 9), hp + V(0.3, 1.2, 5.2), hp, hp + V(0, 1, 0), smooth(lt / d))
end)
-- L3 Sam strolls past the cubicles
shot(L[3], function() play("Sam", "walk") end, function(t, lt, d)
	local hp = headPos("Sam")
	play("Sam", t < L[4] and "walk" or "idle")
	cam.FieldOfView = 55
	cam.CFrame = look(hp + V(6, 0.8, 9), hp + V(0, -0.5, 0))
end)
-- L4 pantry reveal, Ravi's flickering yellow halo
shot(L[4], function() play("Ravi", "idle") end, function(t, lt, d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 60
	cam.CFrame = camPath(V(16, 9, -4), V(22, 7, -12), rp, rp, smooth(lt / d))
end)
-- L5 close-up on Mia's teal halo
shot(L[5], function() play("Mia", "idle") end, function(t, lt, d)
	local hp = headPos("Mia")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(-3.5, 1.4, 9), hp + V(-2, 1.4, 6.5), hp + V(0, 0.9, 0), hp + V(0, 1.1, 0), smooth(lt / d))
end)
-- L6 Leo pushes the patch
shot(L[6], function() play("Leo", "idle") end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 55
	cam.CFrame = camPath(hp + V(6, 1.2, 9), hp + V(4, 1.2, 6), hp + V(0, 0.6, 0), hp + V(0, 0.8, 0), smooth(lt / d))
end)
-- L7 checkout monitor freezes
shot(L[7], idleAll, function(t, lt, d)
	local mp = SCREEN and SCREEN.Position or V(-8, 5, -15)
	cam.FieldOfView = 46
	cam.CFrame = camPath(mp + V(7, 3, 13), mp + V(4, 1.5, 10), mp, mp, smooth(lt / d))
end)
-- L8 Leo shrugs
shot(L[8], function() play("Leo", "idle") end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 50
	cam.CFrame = camPath(hp + V(7, 1.2, 2.5), hp + V(6.2, 1.3, 2), hp + V(0, 1.1, 0), hp + V(0, 1.1, 0), smooth(lt / d))
end)
-- L9 push-in on Leo's halo; it cracks at CRACK
shot(L[9], function() play("Leo", "idle") end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 50
	cam.CFrame = camPath(hp + V(7.5, 1.5, 2.8), hp + V(5.8, 1.8, 2), hp + V(0, 1.1, 0), hp + V(0, 1.4, 0), smooth(lt / d))
	if t >= CRACK then once("crack", function() burst(hp + V(0, 3, 0), 30, GREEN) end) end
end)
-- L10 black sparks and shards
shot(L[10], function() play("Leo", "idle") end, function(t, lt, d)
	local hp = headPos("Leo")
	local amp = t >= SHARDS and 0.2 * (1 - smooth((t - SHARDS) / 0.5)) or 0
	cam.FieldOfView = 48
	cam.CFrame = shake(camPath(hp + V(5.6, 1.6, 4), hp + V(4.6, 1.8, 2.6), hp + V(0, 1.3, 0), hp + V(0, 1.4, 0), smooth(lt / d)), amp, t)
	if t >= SHARDS then once("sparks", function() burst(hp + V(0, 3, 0), 60, Color3.fromRGB(30, 30, 30)) end) end
end)
-- L11 wide orbit, status screens go red
shot(L[11], idleAll, function(t, lt, d)
	local a = lerp(-0.5, 0.5, smooth(lt / d))
	cam.FieldOfView = 62
	cam.CFrame = look(V(-12, 4, -6) + V(math.sin(a) * 46, 14, math.cos(a) * 46), V(-12, 6, -14))
end)
-- L12 Sam, in the glass room
shot(L[12], function() play("Sam", "idle") end, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 46
	cam.CFrame = camPath(hp + V(4, 1, 8), hp + V(2.5, 1.2, 6), hp + V(0, 0.8, 0), hp + V(0, 0.9, 0), smooth(lt / d))
end)
-- L13 Ravi locks the pantry door
shot(L[13], function() play("Ravi", "idle") end, function(t, lt, d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 50
	cam.CFrame = camPath(rp + V(-6, 2, 8), rp + V(-4, 1.5, 6), rp, rp + V(0, 0.2, 0), smooth(lt / d))
end)
-- L14 Leo whispers
shot(L[14], function() play("Leo", "idle") end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 46
	cam.CFrame = camPath(hp + V(-7, 1.4, 4.4), hp + V(-5, 1.5, 3.2), hp + V(0, 1.1, 0), hp + V(0, 1.2, 0), smooth(lt / d))
end)
-- L15 Mia blocks the merge
shot(L[15], function() play("Mia", "idle") end, function(t, lt, d)
	local hp = headPos("Mia")
	cam.FieldOfView = 55
	cam.CFrame = camPath(hp + V(4, 0.8, 11), hp + V(2.5, 1.2, 9), hp + V(0, 1, 0), hp + V(0, 1.2, 0), smooth(lt / d))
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
