-- Ep07 "Scope Creep Tower" cinematic (LocalScript in StarterPlayer.StarterPlayerScripts)
-- Overhead device: a stack of ticket blocks above each head. Mia 2 blocks, Ravi 9, Sam 4 growing to a 20-block glowing tower.
-- Leo carries a mug and adds the orange tweak blocks. Pure function of t = voiceover seconds.
-- Workspace attributes: CineStartAt, Countdown, CineSpeed.
-- Timings: line starts from staging-packs/ep07-scope-creep-tower/preview/vo_timing.json (word starts).

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer
local cam = workspace.CurrentCamera
local SPEED = workspace:GetAttribute("CineSpeed") or 1
local START_AT = workspace:GetAttribute("CineStartAt") or 0
local COUNTDOWN = workspace:GetAttribute("Countdown") or 3
local END_T = 47.48

-- Line starts (VO seconds)
local L = {0.00, 4.06, 7.38, 10.18, 13.40, 17.14, 20.08, 22.90, 25.86, 28.58, 32.14, 35.14, 38.02, 40.78, 43.36, 45.68}
local CLANG = L[9]        -- "Clang! An orange block slammed onto Sam's stack" (line 9)
local TOWER = L[12]       -- "tower punched through the ceiling" (line 12)
local CHAIR = L[13]       -- "chair snapped under twenty glowing blocks" (line 13)
local NEVER = L[16]       -- end card (line 16)

local GRAY = Color3.fromRGB(150, 150, 158)
local ORANGE = Color3.fromRGB(255, 140, 40)
local GLOW = Color3.fromRGB(120, 220, 255)
local GREEN = Color3.fromRGB(92, 255, 140)
local DARK = Color3.fromRGB(28, 28, 34)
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

----------------------------------------------------------------- overhead ticket stacks
local STACK = {}
local function makeStack(n)
	local head = C[n]:WaitForChild("Head")
	local bb = Instance.new("BillboardGui"); bb.Name = "TicketStack"; bb.Adornee = head; bb.Size = UDim2.fromOffset(90, 260)
	bb.StudsOffset = V(0, 2.8, 0); bb.AlwaysOnTop = true; bb.Parent = head
	local box = Instance.new("Frame"); box.Size = UDim2.fromScale(1, 1); box.BackgroundTransparency = 1; box.Parent = bb
	local lay = Instance.new("UIListLayout"); lay.VerticalAlignment = Enum.VerticalAlignment.Bottom
	lay.HorizontalAlignment = Enum.HorizontalAlignment.Center; lay.SortOrder = Enum.SortOrder.LayoutOrder; lay.Padding = UDim.new(0, 2); lay.Parent = box
	STACK[n] = {box = box, blocks = {}, count = 0}
end
for _, n in ipairs(ALL) do makeStack(n) end

-- block list at time t for a character; each entry = colour
local function blocksFor(n, t)
	local list = {}
	local function add(count, col) for _ = 1, count do table.insert(list, col) end end
	if n == "Mia" then add(2, GRAY)
	elseif n == "Ravi" then add(9, GRAY)
	elseif n == "Sam" then
		add(4, GRAY)
		if t >= CLANG then add(1, ORANGE) end
		if t >= L[10] then add(1, ORANGE) end
		if t >= L[11] then add(3, ORANGE) end
		if t >= TOWER then
			list = {}
			add(20, GLOW)
		end
	end
	return list
end

local function setStack(n, t)
	local s = STACK[n]
	local list = blocksFor(n, t)
	if #list == s.count then return end
	for _, b in ipairs(s.blocks) do b:Destroy() end
	s.blocks = {}
	for i, col in ipairs(list) do
		local b = Instance.new("Frame"); b.Size = UDim2.fromOffset(60, 10); b.BackgroundColor3 = col
		b.BorderSizePixel = 0; b.LayoutOrder = i; b.Parent = s.box
		table.insert(s.blocks, b)
	end
	s.count = #list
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
endLabel.Font = Enum.Font.GothamBlack; endLabel.TextScaled = true; endLabel.TextColor3 = Color3.new(1, 1, 1); endLabel.Text = "Small tweaks build tall graves."; endLabel.Visible = false; endLabel.Parent = frame

local flash = Instance.new("Frame"); flash.Size = UDim2.fromScale(1, 1); flash.BackgroundColor3 = RED; flash.BackgroundTransparency = 1; flash.BorderSizePixel = 0; flash.Parent = stage
local banner = Instance.new("TextLabel"); banner.AnchorPoint = Vector2.new(0.5, 0); banner.Position = UDim2.fromScale(0.5, 0.08); banner.Size = UDim2.fromScale(0.8, 0.07)
banner.BackgroundColor3 = ORANGE; banner.Font = Enum.Font.GothamBlack; banner.TextScaled = true; banner.TextColor3 = Color3.fromRGB(20, 20, 20); banner.Text = "SCOPE CREEP"; banner.Visible = false; banner.Parent = frame

local tower = Instance.new("TextLabel"); tower.AnchorPoint = Vector2.new(0.5, 0); tower.Position = UDim2.fromScale(0.5, 0.17); tower.Size = UDim2.fromScale(0.8, 0.07)
tower.BackgroundColor3 = GLOW; tower.Font = Enum.Font.GothamBlack; tower.TextScaled = true; tower.TextColor3 = Color3.fromRGB(20, 20, 20); tower.Text = "TOWER: 20 BLOCKS"; tower.Visible = false; tower.Parent = frame

local black = Instance.new("Frame"); black.Size = UDim2.fromScale(1, 1); black.BackgroundColor3 = Color3.new(0, 0, 0); black.BorderSizePixel = 0; black.Visible = false; black.Parent = stage
local cd = Instance.new("TextLabel"); cd.Size = UDim2.fromScale(1, 0.25); cd.Position = UDim2.fromScale(0, 0.375); cd.BackgroundTransparency = 1; cd.Font = Enum.Font.GothamBlack
cd.TextScaled = true; cd.TextColor3 = Color3.new(1, 1, 1); cd.Text = ""; cd.Parent = black

----------------------------------------------------------------- state (pure functions of t)
local function events(t)
	for _, n in ipairs(ALL) do setStack(n, t) end
	-- monitor wall flashes orange on the tweaks, then red at the tower
	local col = t >= TOWER and RED or ORANGE
	for _, s in ipairs(STATUS) do s.Color = (t >= CLANG) and col or STATUS_COL[s] end
	banner.Visible = t >= CLANG and t < NEVER
	tower.Visible = t >= TOWER and t < NEVER
	flash.BackgroundTransparency = (t >= TOWER and t < NEVER) and (0.8 + 0.15 * math.sin((t - TOWER) * 8) ^ 2) or 1
	-- Leo walks over with his mug (line 6) and stays by Sam's cubicle
	local leo_u = smooth((t - L[6]) / (L[7] - L[6]))
	if t < L[6] then put("Leo", -8, -10, 180) else put("Leo", lerp(-8, -16, leo_u), lerp(-10, -4, leo_u), 90) end
	-- Sam stands fixed, Mia and Ravi hold position
	put("Sam", -20, -2, 90)
	put("Mia", -26, 14, 180)
	put("Ravi", 32, -20, 180)
	card.BackgroundTransparency = t >= NEVER and (1 - 0.88 * easeOut((t - NEVER) / 0.5)) or 1
	endLabel.Visible = t >= NEVER
end

----------------------------------------------------------------- SHOTS
local shots = {}
local function shot(t0, enter, update) table.insert(shots, {t0 = t0, enter = enter, update = update}) end
local function idleAll() for _, n in ipairs(ALL) do play(n, "idle") end end

-- L1 wide establishing, stacks spawn
shot(L[1], idleAll, function(t, lt, d)
	cam.FieldOfView = 56
	cam.CFrame = camPath(V(-42.1, 53.6, 71.3), V(-40.6, 51.1, 68.1), V(-9.8, 0.4, 3.8), V(-9.8, 0.4, 3.8), smooth(lt / d))
end)
-- L2 each gray block is one feature: close on Sam's stack
shot(L[2], function() play("Sam", "idle") end, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 50
	cam.CFrame = camPath(hp + V(0.8, 0.6, 9), hp + V(0.3, 1.2, 5.2), hp + V(0, 1.4, 0), hp + V(0, 1.6, 0), smooth(lt / d))
end)
-- L3 Mia's tidy two blocks
shot(L[3], function() play("Mia", "idle") end, function(t, lt, d)
	local hp = headPos("Mia")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(-3.5, 1.4, 9), hp + V(-2, 1.4, 6.5), hp + V(0, 1.2, 0), hp + V(0, 1.4, 0), smooth(lt / d))
end)
-- L4 Sam's four blocks beside the monitor wall
shot(L[4], function() play("Sam", "idle") end, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 55
	cam.CFrame = look(hp + V(6, 0.8, 9), hp + V(0, 0.4, 0))
end)
-- L5 Ravi in the pantry under nine bricks
shot(L[5], function() play("Ravi", "idle") end, function(t, lt, d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 60
	cam.CFrame = camPath(V(16, 9, -4), V(22, 7, -12), rp, rp, smooth(lt / d))
end)
-- L6 Leo strolls over with his mug
shot(L[6], function() play("Leo", "walk") end, function(t, lt, d)
	local hp = headPos("Leo")
	play("Leo", t < L[7] and "walk" or "idle")
	cam.FieldOfView = 55
	cam.CFrame = look(hp + V(6, 1.2, 9), hp + V(0, 0.6, 0))
end)
-- L7 Leo taps Sam's screen
shot(L[7], function() play("Leo", "idle") end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 50
	cam.CFrame = camPath(hp + V(7, 1.2, 2.5), hp + V(6.2, 1.3, 2), hp + V(0, 1.1, 0), hp + V(0, 1.1, 0), smooth(lt / d))
end)
-- L8 "Just one tiny tweak"
shot(L[8], function() play("Leo", "idle") end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 46
	cam.CFrame = camPath(hp + V(-7, 1.4, 4.4), hp + V(-5, 1.5, 3.2), hp + V(0, 1.1, 0), hp + V(0, 1.2, 0), smooth(lt / d))
end)
-- L9 clang: orange block onto Sam's stack
shot(L[9], function() play("Sam", "idle") end, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 48
	cam.CFrame = shake(camPath(hp + V(3, 1.2, 8), hp + V(2, 1.4, 5.5), hp + V(0, 1.4, 0), hp + V(0, 1.6, 0), smooth(lt / d)), t >= CLANG and 0.15 * (1 - smooth((t - CLANG) / 0.4)) or 0, t)
end)
-- L10 another brick
shot(L[10], idleAll, function(t, lt, d)
	local a = lerp(-0.5, 0.5, smooth(lt / d))
	cam.FieldOfView = 62
	cam.CFrame = look(V(-12, 4, -6) + V(math.sin(a) * 46, 14, math.cos(a) * 46), V(-12, 6, -14))
end)
-- L11 three more on top
shot(L[11], function() play("Leo", "idle") end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 50
	cam.CFrame = camPath(hp + V(7.5, 1.5, 2.8), hp + V(5.8, 1.8, 2), hp + V(0, 1.1, 0), hp + V(0, 1.4, 0), smooth(lt / d))
end)
-- L12 tower punches through the ceiling
shot(L[12], idleAll, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 58
	cam.CFrame = camPath(hp + V(4, 1, 14), hp + V(3, 6, 12), hp + V(0, 6, 0), hp + V(0, 12, 0), smooth(lt / d))
	if t >= TOWER then once("tower", function() burst(hp + V(0, 6, 0), 60, Color3.fromRGB(200, 200, 205)) end) end
end)
-- L13 chair snaps under the glowing blocks
shot(L[13], function() play("Sam", "idle") end, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 50
	cam.CFrame = shake(camPath(hp + V(4, 2, 8), hp + V(3, 2.4, 6), hp + V(0, 3, 0), hp + V(0, 3, 0), smooth(lt / d)), t >= CHAIR and 0.2 * (1 - smooth((t - CHAIR) / 0.5)) or 0, t)
	if t >= CHAIR then once("chair", function() burst(hp + V(0, 1, 0), 40, Color3.fromRGB(255, 255, 255)) end) end
end)
-- L14 Leo leans in
shot(L[14], function() play("Leo", "idle") end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 46
	cam.CFrame = camPath(hp + V(-7, 1.4, 4.4), hp + V(-5, 1.5, 3.2), hp + V(0, 1.1, 0), hp + V(0, 1.2, 0), smooth(lt / d))
end)
-- L15 Sam blinks under the rubble
shot(L[15], function() play("Sam", "idle") end, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(3, 1.2, 8), hp + V(2, 1.4, 5.5), hp + V(0, 1.2, 0), hp + V(0, 1.3, 0), smooth(lt / d))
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
