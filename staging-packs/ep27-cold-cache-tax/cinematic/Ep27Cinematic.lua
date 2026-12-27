-- Ep27 "The Cold Cache Tax" cinematic (LocalScript in StarterPlayer.StarterPlayerScripts)
-- Overhead device: Floating Build Hourglass above each head (trickling cyan sand on cache hits; giant blinking red ice block on cache misses).
-- Pure function of t = voiceover seconds. Workspace attributes: CineStartAt, Countdown, CineSpeed.
-- Timings: line starts from staging-packs/ep27-cold-cache-tax/preview/vo_timing.json (word starts).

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

-- Line starts (VO seconds, 16 locked lines)
local L = {0.00, 3.66, 7.40, 10.58, 13.54, 16.44, 19.48, 21.78, 24.68, 27.68, 31.98, 35.24, 38.20, 41.74, 44.74, 47.36}
local EDIT_KEY = L[7]       -- "He renames the global cache key."
local HIT_MERGE = L[8]      -- "Everyone hits merge at the exact same second."
local FREEZE_GLASS = L[9]   -- "Instantly, Leo's hourglass freezes into a red iceberg."
local WALL_45M = L[10]      -- "A forty-five-minute timer blinks across the monitor wall."
local FROST_SAM = L[11]     -- "Frost locks up Sam's cubicle keyboard solid."
local FROZEN_MUG = L[12]    -- "Ravi wakes up clutching a frozen coffee mug."
local RUNNERS_16 = L[14]    -- "Sixteen runners scream while zero tests start."
local TAPE_KEY = L[15]      -- "I tape the old key to his forehead."
local END_CARD = L[16]      -- "Respect the cache key, keep lunch."

local CYAN = Color3.fromRGB(64, 235, 255)
local TEAL = Color3.fromRGB(40, 205, 200)
local ICE = Color3.fromRGB(165, 225, 255)
local RED = Color3.fromRGB(245, 42, 60)
local CRIMSON = Color3.fromRGB(172, 20, 38)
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
	local p = Instance.new("Part"); p.Name = name or "CacheBurst"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false
	p.Transparency = 1; p.Size = V(1, 1, 1); p.Position = pos; p.Parent = fx
	local e = Instance.new("ParticleEmitter"); e.Rate = 0; e.TimeScale = SPEED; e.LightEmission = 0.85
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(color or RED)
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 0)})
	e.Speed = NumberRange.new(5, 12); e.SpreadAngle = Vector2.new(180, 180); e.Lifetime = NumberRange.new(0.45, 0.95); e.Drag = 4
	e.Parent = p; e:Emit(n or 45); Debris:AddItem(p, 4 / SPEED)
end
local fired = {}
local function once(key, fn) if not fired[key] then fired[key] = true; fn() end end

----------------------------------------------------------------- overhead Build Hourglass BillboardGuis
local HOURGLASS = {}
local function makeHourglass(n, col)
	local head = C[n]:WaitForChild("Head")
	local bb = Instance.new("BillboardGui"); bb.Name = "BuildHourglass"; bb.Adornee = head; bb.Size = UDim2.fromOffset(104, 118)
	bb.StudsOffset = V(0, 3.05, 0); bb.AlwaysOnTop = true; bb.Parent = head

	local frame = Instance.new("Frame"); frame.AnchorPoint = Vector2.new(0.5, 0.5); frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.Size = UDim2.fromScale(0.76, 0.88); frame.BackgroundColor3 = Color3.fromRGB(16, 26, 36); frame.BackgroundTransparency = 0.2
	frame.BorderSizePixel = 0; frame.Parent = bb
	Instance.new("UICorner", frame).CornerRadius = UDim.new(0.22, 0)
	local st = Instance.new("UIStroke"); st.Thickness = 4; st.Color = col; st.Parent = frame

	local sandTop = Instance.new("Frame"); sandTop.AnchorPoint = Vector2.new(0.5, 1); sandTop.Position = UDim2.fromScale(0.5, 0.48)
	sandTop.Size = UDim2.fromScale(0.55, 0.28); sandTop.BackgroundColor3 = col; sandTop.BorderSizePixel = 0; sandTop.Parent = frame
	Instance.new("UICorner", sandTop).CornerRadius = UDim.new(0.25, 0)

	local sandBot = Instance.new("Frame"); sandBot.AnchorPoint = Vector2.new(0.5, 1); sandBot.Position = UDim2.fromScale(0.5, 0.88)
	sandBot.Size = UDim2.fromScale(0.55, 0.24); sandBot.BackgroundColor3 = col; sandBot.BorderSizePixel = 0; sandBot.Parent = frame
	Instance.new("UICorner", sandBot).CornerRadius = UDim.new(0.25, 0)

	local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.fromScale(0.92, 0.34); lbl.Position = UDim2.fromScale(0.04, 0.33)
	lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.GothamBlack; lbl.TextScaled = true; lbl.TextColor3 = Color3.new(1, 1, 1)
	lbl.Text = "90s"; lbl.Parent = frame

	HOURGLASS[n] = {gui = bb, frame = frame, stroke = st, sandTop = sandTop, sandBot = sandBot, lbl = lbl, col = col}
end
makeHourglass("Sam", CYAN)
makeHourglass("Leo", CYAN)
makeHourglass("Mia", TEAL)
makeHourglass("Ravi", CYAN)

-- Forehead cache-key sticky note taped onto Leo at L[15]
local leoKeyTape = Instance.new("BillboardGui"); leoKeyTape.Name = "LeoKeyTape"; leoKeyTape.Adornee = C.Leo.Head
leoKeyTape.Size = UDim2.fromOffset(124, 46); leoKeyTape.StudsOffset = V(0, 0.45, 0); leoKeyTape.AlwaysOnTop = true
leoKeyTape.Enabled = false; leoKeyTape.Parent = C.Leo.Head
local tapeLbl = Instance.new("TextLabel"); tapeLbl.Size = UDim2.fromScale(1, 1); tapeLbl.BackgroundColor3 = Color3.fromRGB(255, 224, 92)
tapeLbl.Font = Enum.Font.GothamBlack; tapeLbl.TextScaled = true; tapeLbl.TextColor3 = Color3.fromRGB(20, 20, 24)
tapeLbl.Text = "CACHE_V1"; tapeLbl.Parent = leoKeyTape
Instance.new("UICorner", tapeLbl).CornerRadius = UDim.new(0.18, 0)

----------------------------------------------------------------- runtime 3D Iceberg + Frost Keyboard + Frozen Mug in CineFX
local iceberg = Instance.new("Part"); iceberg.Name = "RedIcebergProp"; iceberg.Anchored = true; iceberg.CanCollide = false; iceberg.CanQuery = false
iceberg.Size = V(3.8, 4.4, 3.8); iceberg.Material = Enum.Material.Ice; iceberg.Color = RED; iceberg.Transparency = 1; iceberg.Parent = fx

local frostKeyboard = Instance.new("Part"); frostKeyboard.Name = "FrostKeyboardProp"; frostKeyboard.Anchored = true; frostKeyboard.CanCollide = false; frostKeyboard.CanQuery = false
frostKeyboard.Size = V(3.4, 1.4, 2.2); frostKeyboard.Position = V(-26, groundAt(-26, -2) + 3.2, -4.2)
frostKeyboard.Material = Enum.Material.Ice; frostKeyboard.Color = ICE; frostKeyboard.Transparency = 1; frostKeyboard.Parent = fx

local frozenMug = Instance.new("Part"); frozenMug.Name = "FrozenCoffeeMug"; frozenMug.Shape = Enum.PartType.Cylinder
frozenMug.Anchored = true; frozenMug.CanCollide = false; frozenMug.CanQuery = false
frozenMug.Size = V(1.0, 0.75, 0.75); frozenMug.Material = Enum.Material.Ice; frozenMug.Color = ICE; frozenMug.Transparency = 1; frozenMug.Parent = fx

----------------------------------------------------------------- office props & monitor wall
local LEO_CUBE = workspace:FindFirstChild("Cubicle_Leo", true)
local SCREEN = LEO_CUBE and LEO_CUBE:FindFirstChild("MonScreen", true)
local LEO_GUIS = {}
if SCREEN then
	for _, face in ipairs({Enum.NormalId.Front, Enum.NormalId.Back}) do
		local sg = Instance.new("SurfaceGui"); sg.Face = face; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 60; sg.Enabled = false; sg.Parent = SCREEN
		local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundColor3 = Color3.fromRGB(18, 26, 36); t.Font = Enum.Font.GothamBlack
		t.TextScaled = true; t.TextColor3 = CYAN; t.Text = "CACHE_KEY: v1"; t.Parent = sg
		table.insert(LEO_GUIS, {sg = sg, lbl = t})
	end
end

local STATUS, STATUS_COL, WALL_GUIS = {}, {}, {}
for i = 1, 4 do
	local s = workspace:FindFirstChild("StatusScreen" .. i, true)
	if s and s:IsA("BasePart") then
		table.insert(STATUS, s); STATUS_COL[s] = s.Color
		local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Front; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 48; sg.Enabled = false; sg.Parent = s
		local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundColor3 = Color3.fromRGB(40, 6, 14); t.Font = Enum.Font.GothamBlack
		t.TextScaled = true; t.TextColor3 = Color3.fromRGB(255, 100, 115); t.Text = "45:00 BUILD\nCACHE MISS STORM"; t.Parent = sg
		table.insert(WALL_GUIS, sg)
	end
end

local cacheWall = Instance.new("Part"); cacheWall.Name = "ColdCacheWallProp"; cacheWall.Anchored = true; cacheWall.CanCollide = false; cacheWall.CanQuery = false
cacheWall.Size = V(11, 5.5, 0.4); cacheWall.Position = V(-12, 8.5, -16); cacheWall.Color = CRIMSON; cacheWall.Material = Enum.Material.Neon
cacheWall.Transparency = 1; cacheWall.Parent = fx
local wallSG = Instance.new("SurfaceGui"); wallSG.Face = Enum.NormalId.Front; wallSG.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; wallSG.PixelsPerStud = 45; wallSG.Enabled = false; wallSG.Parent = cacheWall
local wallLbl = Instance.new("TextLabel"); wallLbl.Size = UDim2.fromScale(1, 1); wallLbl.BackgroundColor3 = Color3.fromRGB(40, 6, 14); wallLbl.Font = Enum.Font.GothamBlack
wallLbl.TextScaled = true; wallLbl.TextColor3 = Color3.fromRGB(255, 100, 115); wallLbl.Text = "45:00 TIMER  |  16 RUNNERS\n0 TESTS STARTED"; wallLbl.Parent = wallSG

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
endLabel.Font = Enum.Font.GothamBlack; endLabel.TextScaled = true; endLabel.TextColor3 = Color3.new(1, 1, 1)
endLabel.Text = "RESPECT THE CACHE KEY, KEEP LUNCH."; endLabel.Visible = false; endLabel.Parent = stage

local banner = Instance.new("TextLabel"); banner.AnchorPoint = Vector2.new(0.5, 0); banner.Position = UDim2.fromScale(0.5, 0.08); banner.Size = UDim2.fromScale(0.84, 0.07)
banner.BackgroundColor3 = RED; banner.Font = Enum.Font.GothamBlack; banner.TextScaled = true; banner.TextColor3 = Color3.new(1, 1, 1)
banner.Text = "45:00 BUILD — 16 RUNNERS, 0 TESTS"; banner.Visible = false; banner.Parent = stage
Instance.new("UICorner", banner).CornerRadius = UDim.new(0.2, 0)

local badge = Instance.new("TextLabel"); badge.AnchorPoint = Vector2.new(0.5, 0.5); badge.Position = UDim2.fromScale(0.5, 0.22); badge.Size = UDim2.fromScale(0.76, 0.075)
badge.BackgroundColor3 = Color3.fromRGB(18, 42, 46); badge.Font = Enum.Font.GothamBlack; badge.TextScaled = true; badge.TextColor3 = CYAN
badge.Text = "OLD CACHE KEY RESTORED"; badge.Visible = false; badge.Parent = stage
Instance.new("UICorner", badge).CornerRadius = UDim.new(0.2, 0)

local black = Instance.new("Frame"); black.Size = UDim2.fromScale(1, 1); black.BackgroundColor3 = Color3.new(0, 0, 0); black.BorderSizePixel = 0; black.ZIndex = 10; black.Visible = false; black.Parent = gui
local cd = Instance.new("TextLabel"); cd.Size = UDim2.fromScale(1, 0.25); cd.Position = UDim2.fromScale(0, 0.375); cd.BackgroundTransparency = 1; cd.Font = Enum.Font.GothamBlack
cd.TextScaled = true; cd.TextColor3 = Color3.new(1, 1, 1); cd.Text = ""; cd.Parent = black

----------------------------------------------------------------- state (pure functions of t)
local function hourglassState(t)
	local frozen = t >= FREEZE_GLASS and t < TAPE_KEY
	local restored = t >= TAPE_KEY
	local cycle = (t * 0.45) % 1
	local blink = math.sin(t * 10) > 0

	for _, n in ipairs(ALL) do
		local h = HOURGLASS[n]
		if restored then
			h.stroke.Color = h.col
			h.sandTop.BackgroundColor3 = h.col
			h.sandBot.BackgroundColor3 = h.col
			h.frame.BackgroundColor3 = Color3.fromRGB(16, 26, 36)
			h.lbl.Text = "90s"
		elseif frozen then
			local iceCol = (n == "Leo" and blink) and RED or Color3.fromRGB(220, 60, 75)
			h.stroke.Color = iceCol
			h.sandTop.BackgroundColor3 = ICE
			h.sandBot.BackgroundColor3 = ICE
			h.frame.BackgroundColor3 = Color3.fromRGB(58, 14, 22)
			h.lbl.Text = "45m!"
		else
			h.stroke.Color = h.col
			h.sandTop.BackgroundColor3 = h.col
			h.sandBot.BackgroundColor3 = h.col
			h.frame.BackgroundColor3 = Color3.fromRGB(16, 26, 36)
			h.lbl.Text = "90s"
			h.sandTop.Size = UDim2.fromScale(0.55, lerp(0.32, 0.08, cycle))
			h.sandBot.Size = UDim2.fromScale(0.55, lerp(0.08, 0.32, cycle))
		end
		h.gui.StudsOffset = V(0, 3.05 + math.sin(t * 3.2) * 0.1, 0)
	end

	-- 3D red iceberg crystal hovering above Leo during the freeze
	local lp = headPos("Leo")
	iceberg.CFrame = CFrame.new(lp + V(0, 4.8, 0)) * CFrame.Angles(math.rad(18), t * 1.4, math.rad(12))
	iceberg.Transparency = (frozen and t < END_CARD) and 0.28 or 1
end

local function events(t)
	put("Sam", -26, -2, 180)
	put("Leo", -8, -10, 180)
	put("Mia", -26, 14, 180)
	put("Ravi", 32, -20, 180)

	hourglassState(t)

	frostKeyboard.Transparency = (t >= FROST_SAM and t < TAPE_KEY) and 0.32 or 1
	frozenMug.CFrame = CFrame.new(C.Ravi.HumanoidRootPart.Position + V(1.1, 0.4, -0.8)) * CFrame.Angles(0, 0, math.rad(90))
	frozenMug.Transparency = (t >= FROZEN_MUG and t < TAPE_KEY) and 0.15 or 1
	leoKeyTape.Enabled = t >= TAPE_KEY and t < END_CARD

	for _, item in ipairs(LEO_GUIS) do
		item.sg.Enabled = t >= EDIT_KEY and t < END_CARD
		if t >= TAPE_KEY then
			item.lbl.Text = "CACHE_KEY: v1\nRESTORED"
			item.lbl.TextColor3 = CYAN
		elseif t >= FREEZE_GLASS then
			item.lbl.Text = "CACHE MISS!\n45:00 ETA"
			item.lbl.TextColor3 = RED
		else
			item.lbl.Text = "CACHE_KEY: v2\n(RENAMED)"
			item.lbl.TextColor3 = Color3.fromRGB(255, 200, 90)
		end
	end

	local wallAlert = t >= WALL_45M and t < TAPE_KEY
	for _, s in ipairs(STATUS) do s.Color = wallAlert and RED or STATUS_COL[s] end
	for _, sg in ipairs(WALL_GUIS) do sg.Enabled = wallAlert end
	cacheWall.Transparency = (#STATUS == 0 and wallAlert) and 0.15 or 1
	wallSG.Enabled = (#STATUS == 0 and wallAlert)

	flash.BackgroundTransparency = (t >= FREEZE_GLASS and t < TAPE_KEY) and (0.74 + 0.18 * math.sin((t - FREEZE_GLASS) * 10) ^ 2) or 1
	banner.Visible = (t >= RUNNERS_16 and t < TAPE_KEY) and t < END_CARD
	badge.Visible = t >= TAPE_KEY and t < END_CARD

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
	cam.CFrame = camPath(hp + V(4, 1.4, 8.5), hp + V(2, 1.6, 5.5), hp + V(0, 1.8, 0), hp + V(0, 2.0, 0), smooth(lt / d))
end)
shot(L[3], idleAll, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(-3.8, 1.2, 8.5), hp + V(-2, 1.4, 6), hp + V(0, 1.2, 0), hp + V(0, 1.4, 0), smooth(lt / d))
end)
shot(L[4], idleAll, function(t, lt, d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 54
	cam.CFrame = camPath(V(18, 9, -6), V(23, 7, -12), rp, rp + V(0, 0.8, 0), smooth(lt / d))
end)
shot(L[5], function() play("Mia", "point") end, function(t, lt, d)
	local hp = headPos("Mia")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(-3.8, 1.2, 8.5), hp + V(-2, 1.4, 6), hp + V(0, 1.2, 0), hp + V(0, 1.4, 0), smooth(lt / d))
end)
shot(L[6], idleAll, function(t, lt, d)
	local lp = headPos("Leo")
	cam.FieldOfView = 50
	cam.CFrame = camPath(lp + V(5, 1.4, 8), lp + V(3.2, 1.5, 5.8), lp + V(0, 0.9, 0), lp + V(0, 1.1, 0), smooth(lt / d))
end)
shot(L[7], idleAll, function(t, lt, d)
	local mp = SCREEN and SCREEN.Position or headPos("Leo") + V(0, 0, -3)
	cam.FieldOfView = 46
	cam.CFrame = camPath(mp + V(6, 2, 10), mp + V(4, 1.5, 8), mp, mp, smooth(lt / d))
end)
shot(L[8], idleAll, function(t, lt, d)
	cam.FieldOfView = 58
	cam.CFrame = camPath(V(-34, 16, 22), V(-10, 12, 14), V(-16, 2, 2), V(-8, 2, -2), smooth(lt / d))
end)
shot(L[9], idleAll, function(t, lt, d)
	local lp = headPos("Leo")
	local amp = 0.2 * (1 - smooth(lt / 0.8))
	cam.FieldOfView = 54
	cam.CFrame = shake(camPath(lp + V(4, 2.4, 10), lp + V(2.8, 2.6, 7.6), lp + V(0, 2.6, 0), lp + V(0, 2.8, 0), smooth(lt / d)), amp, t)
	if t >= FREEZE_GLASS then once("ice_freeze", function() burst(lp + V(0, 3.5, 0), 50, RED, "IcebergFreezeBurst") end) end
end)
shot(L[10], idleAll, function(t, lt, d)
	local a = lerp(-0.45, 0.45, smooth(lt / d))
	cam.FieldOfView = 62
	cam.CFrame = look(V(-12, 4, -6) + V(math.sin(a) * 44, 14, math.cos(a) * 44), V(-12, 6, -14))
end)
shot(L[11], idleAll, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(4, 1.2, 8), hp + V(2.5, 1.0, 5.5), hp + V(0, -0.8, -1.5), hp + V(0, -1.0, -1.5), smooth(lt / d))
	if t >= FROST_SAM then once("frost_sam", function() burst(hp + V(0, -0.5, -2), 30, ICE, "FrostKeyboardBurst") end) end
end)
shot(L[12], idleAll, function(t, lt, d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 48
	cam.CFrame = camPath(rp + V(-5, 1.4, 7.5), rp + V(-3.5, 1.5, 5.5), rp + V(0, 0.7, 0), rp + V(0, 0.9, 0), smooth(lt / d))
end)
shot(L[13], function() play("Leo", "point") end, function(t, lt, d)
	local lp = headPos("Leo")
	cam.FieldOfView = 48
	cam.CFrame = camPath(lp + V(4.8, 1.4, 7.5), lp + V(3.2, 1.5, 5.4), lp + V(0, 1.1, 0), lp + V(0, 1.2, 0), smooth(lt / d))
end)
shot(L[14], idleAll, function(t, lt, d)
	cam.FieldOfView = 62
	cam.CFrame = camPath(V(8, 12, 14), V(-34, 16, 22), V(-8, 2, -2), V(-16, 2, 2), smooth(lt / d))
end)
shot(L[15], function() play("Mia", "point") end, function(t, lt, d)
	local lp = headPos("Leo")
	cam.FieldOfView = 46
	cam.CFrame = camPath(lp + V(-4.5, 1.4, 7.2), lp + V(-2.8, 1.4, 5.0), lp + V(0, 0.4, 0), lp + V(0, 0.4, 0), smooth(lt / d))
	if t >= TAPE_KEY then once("tape_key", function() burst(lp + V(0, 1.2, 0), 35, CYAN, "CacheRestoreBurst") end) end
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
