-- Ep18 "The Race Condition Twins" cinematic (LocalScript in StarterPlayer.StarterPlayerScripts)
-- Overhead device: two orbiting plasma spheres above the head; glide peacefully apart when thread-safe, collide violently on double-click bugs.
-- Pure function of t = voiceover seconds. Workspace attributes: CineStartAt, Countdown, CineSpeed.
-- Timings: line starts from staging-packs/ep18-race-condition-twins/preview/vo_timing.json (word starts).

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer
local cam = workspace.CurrentCamera
local SPEED = workspace:GetAttribute("CineSpeed") or 1
local START_AT = workspace:GetAttribute("CineStartAt") or 0
local COUNTDOWN = workspace:GetAttribute("Countdown") or 3
local END_T = 52.751

-- Line starts (VO seconds, 16 locked lines)
local L = {0.00, 3.60, 6.96, 10.06, 13.34, 16.58, 19.88, 23.54, 26.40, 30.28, 33.76, 37.04, 40.36, 43.84, 47.36, 50.58}
local DOUBLE_TAP = L[8]   -- "I lean over and double-tap in fifty milliseconds"
local COLLIDE = L[9]      -- "Instantly, Leo's spheres smash together with loud thunder"
local SPARKS = L[10]      -- "Sparks shower his desk as duplicate requests race"
local MUGS = L[11]        -- "On the monitor wall, Ravi buys forty-eight mugs"
local RAVI_RUN = L[13]    -- "Ravi runs from the pantry yelling, Forty-eight mugs?!"
local LOCKED = L[15]      -- "I add idempotency keys and lock double clicks"
local END_CARD = L[16]    -- "Double-clicks expose missing locks."

local CYAN = Color3.fromRGB(70, 225, 255)
local GOLD = Color3.fromRGB(255, 210, 75)
local TEAL = Color3.fromRGB(40, 200, 200)
local RED = Color3.fromRGB(235, 45, 55)
local WHITE = Color3.new(1, 1, 1)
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
	local p = Instance.new("Part"); p.Name = name or "PlasmaBurst"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false
	p.Transparency = 1; p.Size = V(1, 1, 1); p.Position = pos; p.Parent = fx
	local e = Instance.new("ParticleEmitter"); e.Rate = 0; e.TimeScale = SPEED; e.LightEmission = 0.85
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(color or GOLD)
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 0)})
	e.Speed = NumberRange.new(6, 14); e.SpreadAngle = Vector2.new(180, 180); e.Lifetime = NumberRange.new(0.4, 0.9); e.Drag = 4
	e.Parent = p; e:Emit(n or 50); Debris:AddItem(p, 4 / SPEED)
end
local fired = {}
local function once(key, fn) if not fired[key] then fired[key] = true; fn() end end

----------------------------------------------------------------- overhead twin plasma spheres
local TWINS = {}
local function makeTwins(n, colA, colB)
	local head = C[n]:WaitForChild("Head")
	local bb = Instance.new("BillboardGui"); bb.Name = "TwinSpheres"; bb.Adornee = head; bb.Size = UDim2.fromOffset(170, 72)
	bb.StudsOffset = V(0, 2.9, 0); bb.AlwaysOnTop = true; bb.Parent = head

	local ring = Instance.new("Frame"); ring.Size = UDim2.fromScale(0.76, 0.66); ring.AnchorPoint = Vector2.new(0.5, 0.5)
	ring.Position = UDim2.fromScale(0.5, 0.5); ring.BackgroundTransparency = 1; ring.Parent = bb
	Instance.new("UICorner", ring).CornerRadius = UDim.new(0.5, 0)
	local rst = Instance.new("UIStroke"); rst.Thickness = 2; rst.Color = colA; rst.Transparency = 0.55; rst.Parent = ring

	local function makeOrb(col)
		local o = Instance.new("Frame"); o.Size = UDim2.fromOffset(26, 26); o.AnchorPoint = Vector2.new(0.5, 0.5)
		o.Position = UDim2.fromScale(0.5, 0.5); o.BackgroundColor3 = col; o.BorderSizePixel = 0; o.Parent = bb
		Instance.new("UICorner", o).CornerRadius = UDim.new(0.5, 0)
		local ost = Instance.new("UIStroke"); ost.Thickness = 4; ost.Color = WHITE; ost.Transparency = 0.25; ost.Parent = o
		return o
	end

	local lockBadge = Instance.new("TextLabel"); lockBadge.Size = UDim2.fromOffset(48, 22); lockBadge.AnchorPoint = Vector2.new(0.5, 0.5)
	lockBadge.Position = UDim2.fromScale(0.5, 0.5); lockBadge.BackgroundColor3 = Color3.fromRGB(20, 40, 44); lockBadge.Font = Enum.Font.GothamBlack
	lockBadge.TextScaled = true; lockBadge.TextColor3 = TEAL; lockBadge.Text = "LOCK"; lockBadge.Visible = false; lockBadge.Parent = bb
	Instance.new("UICorner", lockBadge).CornerRadius = UDim.new(0.3, 0)

	TWINS[n] = {gui = bb, ring = ring, rstroke = rst, a = makeOrb(colA), b = makeOrb(colB), colA = colA, colB = colB, lockBadge = lockBadge}
end
makeTwins("Sam", CYAN, Color3.fromRGB(120, 255, 190))
makeTwins("Leo", CYAN, GOLD)
makeTwins("Mia", TEAL, Color3.fromRGB(130, 255, 235))
makeTwins("Ravi", GOLD, Color3.fromRGB(255, 165, 70))

----------------------------------------------------------------- office props & wall
local LEO_CUBE = workspace:FindFirstChild("Cubicle_Leo", true)
local SCREEN = LEO_CUBE and LEO_CUBE:FindFirstChild("MonScreen", true)
local LEO_GUIS = {}
if SCREEN then
	for _, face in ipairs({Enum.NormalId.Front, Enum.NormalId.Back}) do
		local sg = Instance.new("SurfaceGui"); sg.Face = face; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 60; sg.Enabled = false; sg.Parent = SCREEN
		local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundColor3 = Color3.fromRGB(22, 24, 34); t.Font = Enum.Font.GothamBlack
		t.TextScaled = true; t.TextColor3 = GOLD; t.Text = "FLASH SALE\n[ BUY NOW ]"; t.Parent = sg
		table.insert(LEO_GUIS, {sg = sg, lbl = t})
	end
end

local STATUS, STATUS_COL, WALL_GUIS = {}, {}, {}
for i = 1, 4 do
	local s = workspace:FindFirstChild("StatusScreen" .. i, true)
	if s and s:IsA("BasePart") then
		table.insert(STATUS, s); STATUS_COL[s] = s.Color
		local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Front; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 50; sg.Enabled = false; sg.Parent = s
		local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundColor3 = Color3.fromRGB(48, 12, 18); t.Font = Enum.Font.GothamBlack
		t.TextScaled = true; t.TextColor3 = Color3.fromRGB(255, 125, 125); t.Text = "RAVI: 48 MUGS\nWALLET: -$4,800"; t.Parent = sg
		table.insert(WALL_GUIS, sg)
	end
end

local wallFallback = Instance.new("Part"); wallFallback.Name = "DuplicateMugsWallProp"; wallFallback.Anchored = true; wallFallback.CanCollide = false
wallFallback.Size = V(10, 5, 0.4); wallFallback.Position = V(-12, 8, -16); wallFallback.Color = Color3.fromRGB(42, 12, 18); wallFallback.Material = Enum.Material.Neon
wallFallback.Transparency = 1; wallFallback.Parent = fx
local wallSG = Instance.new("SurfaceGui"); wallSG.Face = Enum.NormalId.Front; wallSG.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; wallSG.PixelsPerStud = 45; wallSG.Enabled = false; wallSG.Parent = wallFallback
local wallLbl = Instance.new("TextLabel"); wallLbl.Size = UDim2.fromScale(1, 1); wallLbl.BackgroundColor3 = Color3.fromRGB(42, 12, 18); wallLbl.Font = Enum.Font.GothamBlack
wallLbl.TextScaled = true; wallLbl.TextColor3 = Color3.fromRGB(255, 120, 120); wallLbl.Text = "48 MUGS CHARGED  |  WALLET -$4,800"; wallLbl.Parent = wallSG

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
endLabel.Font = Enum.Font.GothamBlack; endLabel.TextScaled = true; endLabel.TextColor3 = Color3.new(1, 1, 1); endLabel.Text = "DOUBLE-CLICKS EXPOSE MISSING LOCKS."; endLabel.Visible = false; endLabel.Parent = stage

local banner = Instance.new("TextLabel"); banner.AnchorPoint = Vector2.new(0.5, 0); banner.Position = UDim2.fromScale(0.5, 0.08); banner.Size = UDim2.fromScale(0.84, 0.07)
banner.BackgroundColor3 = RED; banner.Font = Enum.Font.GothamBlack; banner.TextScaled = true; banner.TextColor3 = Color3.new(1, 1, 1); banner.Text = "48x DUPLICATE ORDERS"; banner.Visible = false; banner.Parent = stage
Instance.new("UICorner", banner).CornerRadius = UDim.new(0.2, 0)

local clickTag = Instance.new("TextLabel"); clickTag.AnchorPoint = Vector2.new(0.5, 0.5); clickTag.Position = UDim2.fromScale(0.5, 0.22); clickTag.Size = UDim2.fromScale(0.76, 0.075)
clickTag.BackgroundColor3 = GOLD; clickTag.Font = Enum.Font.GothamBlack; clickTag.TextScaled = true; clickTag.TextColor3 = Color3.fromRGB(20, 20, 24)
clickTag.Text = "2x TAP (50ms)"; clickTag.Visible = false; clickTag.Parent = stage
Instance.new("UICorner", clickTag).CornerRadius = UDim.new(0.2, 0)

local black = Instance.new("Frame"); black.Size = UDim2.fromScale(1, 1); black.BackgroundColor3 = Color3.new(0, 0, 0); black.BorderSizePixel = 0; black.ZIndex = 10; black.Visible = false; black.Parent = gui
local cd = Instance.new("TextLabel"); cd.Size = UDim2.fromScale(1, 0.25); cd.Position = UDim2.fromScale(0, 0.375); cd.BackgroundTransparency = 1; cd.Font = Enum.Font.GothamBlack
cd.TextScaled = true; cd.TextColor3 = Color3.new(1, 1, 1); cd.Text = ""; cd.Parent = black

----------------------------------------------------------------- state (pure functions of t)
local function twinsState(t)
	local leoCollided = t >= COLLIDE and t < LOCKED
	local leoUnsafe = t >= L[5] and t < COLLIDE
	for _, n in ipairs(ALL) do
		local tw = TWINS[n]
		local ang = t * 2.6 + ((n == "Leo") and 0.8 or 0)
		local rx, ry = 54, 18
		if n == "Leo" and leoCollided then
			local jx = math.sin(t * 48) * 6
			local jy = math.cos(t * 41) * 4
			tw.a.Position = UDim2.new(0.5, jx, 0.5, jy)
			tw.b.Position = UDim2.new(0.5, -jx, 0.5, -jy)
			tw.a.BackgroundColor3 = RED
			tw.b.BackgroundColor3 = WHITE
			tw.rstroke.Color = RED
			tw.lockBadge.Visible = false
		else
			if n == "Leo" and leoUnsafe then
				rx = 32 + 10 * math.sin(t * 7)
				tw.rstroke.Color = GOLD
			else
				tw.rstroke.Color = tw.colA
			end
			tw.a.Position = UDim2.new(0.5, math.cos(ang) * rx, 0.5, math.sin(ang) * ry)
			tw.b.Position = UDim2.new(0.5, -math.cos(ang) * rx, 0.5, -math.sin(ang) * ry)
			tw.a.BackgroundColor3 = tw.colA
			tw.b.BackgroundColor3 = tw.colB
			tw.lockBadge.Visible = (n == "Mia" and t >= L[3] and t < END_CARD) or (n == "Leo" and t >= LOCKED and t < END_CARD)
		end
	end
end

local function events(t)
	twinsState(t)
	local miaLean = smooth((t - DOUBLE_TAP) / 1.4)
	local miaBack = smooth((t - MUGS) / 1.4)
	local miaX = (t < DOUBLE_TAP) and -26 or ((t < MUGS) and lerp(-26, -12, miaLean) or lerp(-12, -26, miaBack))
	local miaZ = (t < DOUBLE_TAP) and 14 or ((t < MUGS) and lerp(14, -8, miaLean) or lerp(-8, 14, miaBack))

	local raviRun = smooth((t - RAVI_RUN) / 1.8)
	local raviX = (t < RAVI_RUN) and 32 or lerp(32, -2, raviRun)
	local raviZ = (t < RAVI_RUN) and -20 or lerp(-20, -10, raviRun)

	put("Sam", -22, -2, 180)
	put("Leo", -8, -10, 180)
	put("Mia", miaX, miaZ, (t >= DOUBLE_TAP and t < MUGS) and 150 or 180)
	put("Ravi", raviX, raviZ, (t >= RAVI_RUN and raviRun < 1) and -90 or 180)

	local raceOn = t >= COLLIDE and t < LOCKED
	local mugsOn = t >= MUGS and t < LOCKED
	for _, item in ipairs(LEO_GUIS) do
		item.sg.Enabled = t >= L[4] and t < END_CARD
		if raceOn then
			item.lbl.Text = "RACE x48!\nNO LOCK"
			item.lbl.TextColor3 = RED
		elseif t >= LOCKED then
			item.lbl.Text = "IDEMPOTENCY\nLOCKED"
			item.lbl.TextColor3 = TEAL
		else
			item.lbl.Text = "FLASH SALE\n[ BUY NOW ]"
			item.lbl.TextColor3 = GOLD
		end
	end

	for _, s in ipairs(STATUS) do s.Color = mugsOn and RED or STATUS_COL[s] end
	for _, sg in ipairs(WALL_GUIS) do sg.Enabled = mugsOn end
	wallFallback.Transparency = (#STATUS == 0 and mugsOn) and 0.15 or 1
	wallSG.Enabled = (#STATUS == 0 and mugsOn)

	flash.BackgroundTransparency = (raceOn and t < END_CARD) and (0.66 + 0.24 * math.sin((t - COLLIDE) * 11) ^ 2) or 1
	clickTag.Visible = t >= DOUBLE_TAP and t < COLLIDE + 0.8
	banner.Visible = mugsOn and t < END_CARD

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
	cam.CFrame = camPath(hp + V(3.5, 1.4, 8.5), hp + V(1.5, 1.6, 5.5), hp + V(0, 1.8, 0), hp + V(0, 2.0, 0), smooth(lt / d))
end)
shot(L[3], function() play("Mia", "idle") end, function(t, lt, d)
	local hp = headPos("Mia")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(-3.8, 1.2, 8.5), hp + V(-2, 1.4, 6), hp + V(0, 1.3, 0), hp + V(0, 1.5, 0), smooth(lt / d))
end)
shot(L[4], function() play("Leo", "idle") end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 52
	cam.CFrame = camPath(hp + V(5, 1.2, 8.5), hp + V(3.2, 1.4, 6), hp + V(0, 0.8, 0), hp + V(0, 1.0, 0), smooth(lt / d))
end)
shot(L[5], function() play("Leo", "idle") end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(3.2, 1.5, 6), hp + V(2.0, 1.8, 4.8), hp + V(0, 1.8, 0), hp + V(0, 2.0, 0), smooth(lt / d))
end)
shot(L[6], function() play("Sam", "point") end, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 50
	cam.CFrame = camPath(hp + V(4.2, 1.2, 8.5), hp + V(2.4, 1.4, 6), hp + V(0, 1.0, 0), hp + V(0, 1.2, 0), smooth(lt / d))
end)
shot(L[7], function() idleAll(); play("Leo", "idle") end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(-6, 1.4, 4.8), hp + V(-4.4, 1.5, 3.4), hp + V(0, 1.1, 0), hp + V(0, 1.2, 0), smooth(lt / d))
end)
shot(L[8], function() play("Mia", "walk") end, function(t, lt, d)
	local lp = headPos("Leo")
	play("Mia", lt < 1.4 and "walk" or "point")
	cam.FieldOfView = 50
	cam.CFrame = camPath(lp + V(5.5, 1.4, 8), lp + V(3.6, 1.5, 5.5), lp + V(0, 0.8, 0), lp + V(0, 1.0, 0), smooth(lt / d))
end)
shot(L[9], idleAll, function(t, lt, d)
	local hp = headPos("Leo")
	local amp = 0.28 * (1 - smooth(lt / 0.8))
	cam.FieldOfView = 48
	cam.CFrame = shake(camPath(hp + V(4.6, 1.8, 6.2), hp + V(3.2, 2.0, 4.6), hp + V(0, 2.0, 0), hp + V(0, 2.2, 0), smooth(lt / d)), amp, t)
	if t >= COLLIDE then once("thunder_collide", function() burst(hp + V(0, 2.9, 0), 55, WHITE, "ThunderCollisionBurst") end) end
end)
shot(L[10], idleAll, function(t, lt, d)
	local hp = headPos("Leo")
	local amp = 0.16 * (1 - smooth(lt / 0.6))
	cam.FieldOfView = 50
	cam.CFrame = shake(camPath(hp + V(-5, 1.8, 6), hp + V(-3.5, 1.5, 4.8), hp + V(0, 1.0, 0), hp + V(0, 1.2, 0), smooth(lt / d)), amp, t)
	if t >= SPARKS then once("race_sparks", function() burst(hp + V(0, 2.2, -1.5), 60, GOLD, "DuplicateRaceSparks") end) end
end)
shot(L[11], idleAll, function(t, lt, d)
	local a = lerp(-0.45, 0.45, smooth(lt / d))
	cam.FieldOfView = 62
	cam.CFrame = look(V(-12, 4, -6) + V(math.sin(a) * 44, 14, math.cos(a) * 44), V(-12, 6, -14))
end)
shot(L[12], idleAll, function(t, lt, d)
	local target = (#STATUS > 0 and STATUS[1].Position) or wallFallback.Position
	cam.FieldOfView = 50
	cam.CFrame = camPath(target + V(8, 2, 16), target + V(-4, 1, 13), target, target, smooth(lt / d))
end)
shot(L[13], function() play("Ravi", "walk") end, function(t, lt, d)
	local rp = headPos("Ravi")
	play("Ravi", lt < 1.8 and "walk" or "point")
	cam.FieldOfView = 54
	cam.CFrame = look(rp + V(-5, 1.8, 9), rp + V(0, 1.1, 0))
end)
shot(L[14], function() idleAll() end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 46
	cam.CFrame = camPath(hp + V(5.5, 1.1, 5.0), hp + V(4.0, 1.3, 3.6), hp + V(0, 1.0, 0), hp + V(0, 1.1, 0), smooth(lt / d))
end)
shot(L[15], function() play("Mia", "point") end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 52
	cam.CFrame = camPath(hp + V(4.5, 1.8, 9.5), hp + V(2.5, 2.0, 6.8), hp + V(0, 2.0, 0), hp + V(0, 2.2, 0), smooth(lt / d))
	if t >= LOCKED then once("idempotency_lock", function() burst(hp + V(0, 2.9, 0), 45, TEAL, "IdempotencyLockBurst") end) end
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
