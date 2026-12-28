-- Ep15 "The Brittle XPath Chain" cinematic (LocalScript in StarterPlayer.StarterPlayerScripts)
-- Overhead device: glowing UI tether chain linking each engineer's head to the app;
-- solid steel for stable test IDs, fragile rattling glass for deep XPath that shatters on UI wrap.
-- Pure function of t = voiceover seconds. Workspace attributes: CineStartAt, Countdown, CineSpeed.
-- Timings: line starts from staging-packs/ep15-brittle-xpath-selector/preview/vo_timing.json (word starts).

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer
local cam = workspace.CurrentCamera
local SPEED = workspace:GetAttribute("CineSpeed") or 1
local START_AT = workspace:GetAttribute("CineStartAt") or 0
local COUNTDOWN = workspace:GetAttribute("Countdown") or 3
local END_T = 52.303

-- Line starts (VO seconds)
local L = {0.00, 3.46, 7.00, 10.80, 13.80, 17.18, 20.22, 23.18, 27.32, 30.26, 34.06, 37.04, 40.44, 43.70, 46.66, 50.12}
local XPATH_12 = L[7]     -- Sam writes a 12-level XPath for checkout
local GLASS_CHAIN = L[8]  -- Instantly, Sam's chain turns into thin rattling glass
local WRAP_DIV = L[9]     -- Leo wraps the button in one container
local SHATTER = L[10]     -- Across the office, Sam's glass chain shatters completely
local TESTS_RED = L[11]   -- 90 green tests turn red on the monitor wall
local SAM_ROOM = L[12]    -- Sam throws his hands up inside glass meeting room
local WALK_IDS = L[14]    -- Mia walks over holding two clean test IDs
local STEEL_LOCK = L[15]  -- Minutes later, a steel chain locks everything down
local ENDCARD = L[16]     -- "Use stable test IDs always."

local STEEL = Color3.fromRGB(165, 205, 235)
local TEAL = Color3.fromRGB(50, 225, 210)
local GLASS_COL = Color3.fromRGB(190, 240, 255)
local GREEN = Color3.fromRGB(85, 245, 135)
local RED = Color3.fromRGB(235, 42, 48)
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
end

-- Safely strip any existing BugCounter GUIs
pcall(function()
	for _, n in ipairs(ALL) do
		for _, d in ipairs(C[n]:GetDescendants()) do
			if d.Name == "BugCounter" then d:Destroy() end
		end
	end
	for _, d in ipairs(workspace:GetDescendants()) do
		if d.Name == "BugCounter" and (d:IsA("BillboardGui") or d:IsA("SurfaceGui") or d:IsA("GuiObject")) then
			d:Destroy()
		end
	end
	local pg = player:FindFirstChild("PlayerGui")
	if pg then
		for _, d in ipairs(pg:GetDescendants()) do
			if d.Name == "BugCounter" then d:Destroy() end
		end
	end
end)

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

----------------------------------------------------------------- fx + runtime props
local fx = Instance.new("Folder"); fx.Name = "CineFX"; fx.Parent = workspace
local function part(name, size, color, mat)
	local p = Instance.new("Part"); p.Name = name; p.Anchored = true; p.CanCollide = false; p.CanQuery = false
	p.Size = size; p.Color = color; p.Material = mat or Enum.Material.SmoothPlastic; p.Parent = fx
	return p
end
local function burst(pos, n, color)
	local p = Instance.new("Part"); p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.Transparency = 1; p.Size = V(1, 1, 1); p.Position = pos; p.Parent = fx
	local e = Instance.new("ParticleEmitter"); e.Rate = 0; e.TimeScale = SPEED; e.LightEmission = 0.65
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(color or GLASS_COL)
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.38), NumberSequenceKeypoint.new(1, 0)})
	e.Speed = NumberRange.new(5, 13); e.SpreadAngle = Vector2.new(180, 180); e.Lifetime = NumberRange.new(0.45, 1.1); e.Drag = 3
	e.Parent = p; e:Emit(n or 50); Debris:AddItem(p, 4 / SPEED)
end
local fired = {}
local function once(key, fn) if not fired[key] then fired[key] = true; fn() end end

-- App target node floating above the monitor wall + two clean test ID tags carried by Mia (L14)
local APP_NODE = part("AppTargetNode", V(2.4, 1.6, 0.6), TEAL, Enum.Material.Neon)
APP_NODE.Position = V(-12, 9.5, -13.5)
local appSg = Instance.new("SurfaceGui"); appSg.Face = Enum.NormalId.Front; appSg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; appSg.PixelsPerStud = 60; appSg.Parent = APP_NODE
local appLbl = Instance.new("TextLabel"); appLbl.Size = UDim2.fromScale(1, 1); appLbl.BackgroundTransparency = 1; appLbl.Font = Enum.Font.GothamBlack
appLbl.TextScaled = true; appLbl.TextColor3 = Color3.new(1, 1, 1); appLbl.Text = "APP DOM"; appLbl.Parent = appSg

local TEST_IDS = {}
for i = 1, 2 do
	local tid = part("TestIdTag" .. i, V(1.3, 0.55, 0.2), TEAL, Enum.Material.Neon)
	tid.Transparency = 1
	local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Front; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 60; sg.Parent = tid
	local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.fromScale(1, 1); lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.GothamBlack
	lbl.TextScaled = true; lbl.TextColor3 = Color3.new(1, 1, 1); lbl.Text = i == 1 and "data-testid='pay'" or "data-testid='ok'"; lbl.Parent = sg
	TEST_IDS[i] = tid
end

----------------------------------------------------------------- overhead tether chains
local CHAINS = {}
local function makeChain(n, baseCol)
	local head = C[n]:WaitForChild("Head")
	-- 3D chain links in CineFX stretching from head toward AppTargetNode
	local links3d = {}
	for i = 1, 5 do
		local lk = part("TetherChain_" .. n .. "_L" .. i, V(0.55, 0.26, 0.26), baseCol, Enum.Material.Metal)
		links3d[i] = lk
	end

	-- High-legibility BillboardGui tether chain
	local bb = Instance.new("BillboardGui"); bb.Name = "TetherChain"; bb.Adornee = head; bb.Size = UDim2.fromOffset(172, 66)
	bb.StudsOffset = V(0, 3.0, 0); bb.AlwaysOnTop = true; bb.Parent = head

	local linkFrames, linkStrokes = {}, {}
	for i = 1, 5 do
		local f = Instance.new("Frame"); f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.fromScale(0.14 + (i - 1) * 0.18, 0.38)
		f.Size = UDim2.fromOffset(32, 18); f.BackgroundTransparency = 1; f.Parent = bb
		Instance.new("UICorner", f).CornerRadius = UDim.new(1, 0)
		local st = Instance.new("UIStroke"); st.Thickness = 5; st.Color = baseCol; st.Parent = f
		linkFrames[i] = f; linkStrokes[i] = st
	end

	local tag = Instance.new("TextLabel"); tag.Size = UDim2.fromScale(1, 0.34); tag.Position = UDim2.fromScale(0, 0.66)
	tag.BackgroundTransparency = 1; tag.Font = Enum.Font.GothamBlack; tag.TextScaled = true; tag.TextColor3 = baseCol
	tag.Text = "STEEL ID"; tag.Parent = bb
	Instance.new("UIStroke", tag).Thickness = 2

	CHAINS[n] = {links3d = links3d, bb = bb, frames = linkFrames, strokes = linkStrokes, tag = tag, baseCol = baseCol}
end
makeChain("Sam", STEEL)
makeChain("Leo", STEEL)
makeChain("Mia", TEAL)
makeChain("Ravi", STEEL)

----------------------------------------------------------------- office props
local LEO_CUBE = workspace:FindFirstChild("Cubicle_Leo", true)
local SCREEN = LEO_CUBE and LEO_CUBE:FindFirstChild("MonScreen", true)
local SCREEN_GUIS = {}
if SCREEN then
	for _, face in ipairs({Enum.NormalId.Front, Enum.NormalId.Back}) do
		local sg = Instance.new("SurfaceGui"); sg.Face = face; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 60; sg.Enabled = false; sg.Parent = SCREEN
		local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundColor3 = Color3.fromRGB(22, 26, 36); t.Font = Enum.Font.GothamBlack
		t.TextScaled = true; t.TextColor3 = Color3.fromRGB(255, 220, 80); t.Text = "<div><button/></div>"; t.Parent = sg
		table.insert(SCREEN_GUIS, {sg = sg, lbl = t})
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

local flash = Instance.new("Frame"); flash.Size = UDim2.fromScale(1, 1); flash.BackgroundColor3 = RED; flash.BackgroundTransparency = 1
flash.BorderSizePixel = 0; flash.ZIndex = 2; flash.Parent = gui

local card = Instance.new("Frame"); card.Size = UDim2.fromScale(1, 1); card.BackgroundColor3 = Color3.new(0, 0, 0); card.BackgroundTransparency = 1
card.BorderSizePixel = 0; card.ZIndex = 3; card.Parent = gui

local stage = Instance.new("Frame"); stage.AnchorPoint = Vector2.new(0.5, 0.5); stage.Position = UDim2.fromScale(0.5, 0.5)
stage.Size = UDim2.fromScale(1, 1); stage.BackgroundTransparency = 1; stage.ZIndex = 5; stage.Parent = gui
local ar = Instance.new("UIAspectRatioConstraint"); ar.AspectRatio = 9 / 16; ar.Parent = stage

local banner = Instance.new("TextLabel"); banner.AnchorPoint = Vector2.new(0.5, 0); banner.Position = UDim2.fromScale(0.5, 0.08); banner.Size = UDim2.fromScale(0.84, 0.075)
banner.BackgroundColor3 = RED; banner.Font = Enum.Font.GothamBlack; banner.TextScaled = true; banner.TextColor3 = Color3.new(1, 1, 1)
banner.Text = "90 TESTS FAILED"; banner.Visible = false; banner.Parent = stage
Instance.new("UICorner", banner).CornerRadius = UDim.new(0.15, 0)

local xpathBadge = Instance.new("TextLabel"); xpathBadge.AnchorPoint = Vector2.new(0.5, 0.5); xpathBadge.Position = UDim2.fromScale(0.5, 0.21); xpathBadge.Size = UDim2.fromScale(0.86, 0.072)
xpathBadge.BackgroundColor3 = Color3.fromRGB(28, 32, 44); xpathBadge.Font = Enum.Font.Code; xpathBadge.TextScaled = true; xpathBadge.TextColor3 = GLASS_COL
xpathBadge.Text = "//div[3]/section/div[4]/button[2]"; xpathBadge.Visible = false; xpathBadge.Parent = stage
Instance.new("UICorner", xpathBadge).CornerRadius = UDim.new(0.18, 0)

local endLabel = Instance.new("TextLabel"); endLabel.Size = UDim2.fromScale(0.9, 0.2); endLabel.Position = UDim2.fromScale(0.05, 0.2); endLabel.BackgroundTransparency = 1
endLabel.Font = Enum.Font.GothamBlack; endLabel.TextScaled = true; endLabel.TextWrapped = true; endLabel.TextColor3 = Color3.new(1, 1, 1)
endLabel.Text = "USE STABLE TEST IDS ALWAYS."; endLabel.Visible = false; endLabel.Parent = stage

local black = Instance.new("Frame"); black.Size = UDim2.fromScale(1, 1); black.BackgroundColor3 = Color3.new(0, 0, 0); black.BorderSizePixel = 0
black.Visible = false; black.ZIndex = 10; black.Parent = gui
local cd = Instance.new("TextLabel"); cd.Size = UDim2.fromScale(1, 0.25); cd.Position = UDim2.fromScale(0, 0.375); cd.BackgroundTransparency = 1; cd.Font = Enum.Font.GothamBlack
cd.TextScaled = true; cd.TextColor3 = Color3.new(1, 1, 1); cd.Text = ""; cd.Parent = black

----------------------------------------------------------------- state (pure functions of t)
local function chainState(t)
	local appPos = APP_NODE.Position
	for _, n in ipairs(ALL) do
		local ch = CHAINS[n]
		local p0 = headPos(n) + V(0, 2.6, 0)
		local p1 = p0:Lerp(appPos, 0.45)

		local isGlass = (n == "Sam" and t >= GLASS_CHAIN and t < STEEL_LOCK)
		local shattered = (n == "Sam" and t >= SHATTER and t < STEEL_LOCK)
		local rattle = isGlass and not shattered
		local col = isGlass and GLASS_COL or (n == "Sam" and t >= STEEL_LOCK and TEAL or ch.baseCol)

		for i, lk in ipairs(ch.links3d) do
			local u = (i - 0.5) / 5
			local pos = p0:Lerp(p1, u)
			if rattle then
				pos = pos + V(math.sin(t * 36 + i) * 0.08, math.cos(t * 30 + i) * 0.08, 0)
			end
			lk.Material = isGlass and Enum.Material.Glass or Enum.Material.Metal
			lk.Color = col
			lk.Transparency = shattered and 1 or (isGlass and 0.55 or 0)
			lk.CFrame = look(pos, appPos) * CFrame.Angles(0, math.rad(i % 2 == 0 and 90 or 0), rattle and math.sin(t * 28 + i) * 0.25 or 0)
		end

		for i, f in ipairs(ch.frames) do
			ch.strokes[i].Color = col
			ch.strokes[i].Thickness = isGlass and 3 or 5
			ch.strokes[i].Transparency = (shattered and t - SHATTER > 1.8) and 1 or (isGlass and 0.35 or 0)
			if shattered then
				local su = t - SHATTER
				local a = math.rad(i * 65)
				f.Position = UDim2.fromScale(0.14 + (i - 1) * 0.18 + math.cos(a) * su * 0.2, 0.38 + su * su * 0.35)
				f.Rotation = su * 240 * (i % 2 == 0 and 1 or -1)
			elseif rattle then
				f.Position = UDim2.fromScale(0.14 + (i - 1) * 0.18, 0.38 + math.sin(t * 34 + i) * 0.04)
				f.Rotation = math.sin(t * 28 + i) * 14
			else
				f.Position = UDim2.fromScale(0.14 + (i - 1) * 0.18, 0.38)
				f.Rotation = (i % 2 == 0) and 12 or -12
			end
		end

		ch.tag.TextColor3 = shattered and RED or col
		if n == "Sam" then
			if t >= STEEL_LOCK then ch.tag.Text = "STEEL: data-testid"
			elseif shattered then ch.tag.Text = "XPATH BROKEN!"
			elseif isGlass then ch.tag.Text = "12-LVL XPATH (GLASS)"
			else ch.tag.Text = "STEEL ID" end
		elseif n == "Mia" then
			ch.tag.Text = "STEEL: UI SAFE"
		elseif n == "Ravi" then
			ch.tag.Text = "LOGIN: CLEAN TAGS"
		else
			ch.tag.Text = ""
		end
	end
end

local function events(t)
	-- Cast placement: Sam moves into glass meeting room by L12; Mia walks to Sam at L14
	put("Sam", -22, -2, 180)
	put("Leo", -8, -10, 180)
	put("Ravi", 32, -20, 180)
	local mia_u = t >= WALK_IDS and smooth((t - WALK_IDS) / 1.8) or 0
	put("Mia", lerp(-26, -18, mia_u), lerp(14, 1, mia_u), mia_u > 0 and 160 or 180)

	chainState(t)

	-- Mia's two clean test ID props in CineFX
	local showIds = t >= WALK_IDS and t < ENDCARD
	for i, tid in ipairs(TEST_IDS) do
		tid.Transparency = showIds and 0.1 or 1
		local mp = headPos("Mia")
		tid.CFrame = CFrame.new(mp + V(-1.4 + (i - 1) * 2.8, -0.5 + math.sin(t * 3 + i) * 0.15, 2.2))
	end

	-- Leo's monitor
	for _, item in ipairs(SCREEN_GUIS) do
		item.sg.Enabled = t >= WRAP_DIV and t < ENDCARD
		if t >= STEEL_LOCK then
			item.lbl.Text = "data-testid LOCKED"; item.lbl.TextColor3 = TEAL
		else
			item.lbl.Text = "<div><button/></div>"; item.lbl.TextColor3 = Color3.fromRGB(255, 220, 80)
		end
	end

	-- Monitor wall & alarm
	local alarmOn = t >= TESTS_RED and t < STEEL_LOCK
	for _, s in ipairs(STATUS) do
		s.Color = alarmOn and RED or (t >= STEEL_LOCK and GREEN or STATUS_COL[s])
	end
	flash.BackgroundTransparency = (alarmOn and t < ENDCARD) and (0.68 + 0.22 * math.sin((t - TESTS_RED) * 10) ^ 2) or 1

	xpathBadge.Visible = t >= XPATH_12 and t < SHATTER
	banner.Visible = alarmOn and t < ENDCARD

	card.BackgroundTransparency = t >= ENDCARD and (1 - 0.88 * easeOut((t - ENDCARD) / 0.5)) or 1
	endLabel.Visible = t >= ENDCARD
end

----------------------------------------------------------------- SHOTS
local shots = {}
local function shot(t0, enter, update) table.insert(shots, {t0 = t0, enter = enter, update = update}) end
local function idleAll() for _, n in ipairs(ALL) do play(n, "idle") end end

-- L1 wide aerial, glowing chains visible
shot(L[1], idleAll, function(t, lt, d)
	cam.FieldOfView = 56
	cam.CFrame = camPath(V(-42.1, 53.6, 71.3), V(-40.6, 51.1, 68.1), V(-9.8, 0.4, 3.8), V(-9.8, 0.4, 3.8), smooth(lt / d))
end)
-- L2 Stable test IDs forge steel links that hold
shot(L[2], idleAll, function(t, lt, d)
	local mp = headPos("Mia")
	cam.FieldOfView = 50
	cam.CFrame = camPath(mp + V(-2, 2.0, 9.5), mp + V(-0.5, 2.2, 6.2), mp + V(0, 2.0, 0), mp + V(0, 2.2, 0), smooth(lt / d))
end)
-- L3 Mia's steel chain survives every UI redesign
shot(L[3], function() play("Mia", "idle") end, function(t, lt, d)
	local mp = headPos("Mia")
	cam.FieldOfView = 48
	cam.CFrame = camPath(mp + V(4, 1.5, 8.5), mp + V(2.2, 1.8, 5.8), mp + V(0, 1.6, 0), mp + V(0, 1.9, 0), smooth(lt / d))
end)
-- L4 Ravi uses clean tags on his login suite
shot(L[4], function() play("Ravi", "idle") end, function(t, lt, d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 52
	cam.CFrame = camPath(V(18, 9, -5), V(24, 7, -12), rp + V(0, 1.2, 0), rp + V(0, 1.6, 0), smooth(lt / d))
end)
-- L5 Leo hates adding test IDs for QA engineers
shot(L[5], function() play("Leo", "idle") end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 50
	cam.CFrame = camPath(hp + V(6, 1.2, 8.5), hp + V(4, 1.4, 6.0), hp + V(0, 0.8, 0), hp + V(0, 1.0, 0), smooth(lt / d))
end)
-- L6 Leo tells Sam to target raw page structure
shot(L[6], function() play("Leo", "point", 0.8) end, function(t, lt, d)
	local lp = headPos("Leo")
	local sp = headPos("Sam")
	cam.FieldOfView = 54
	cam.CFrame = camPath(lp + V(5, 2.0, 10), lp + V(2, 2.0, 8), lp:Lerp(sp, 0.3), lp:Lerp(sp, 0.5), smooth(lt / d))
end)
-- L7 Sam writes a 12-level XPath for checkout
shot(L[7], function() play("Sam", "idle") end, function(t, lt, d)
	local sp = headPos("Sam")
	cam.FieldOfView = 48
	cam.CFrame = camPath(sp + V(3.5, 1.4, 8.5), sp + V(2.0, 1.6, 5.8), sp + V(0, 1.4, 0), sp + V(0, 1.7, 0), smooth(lt / d))
end)
-- L8 Instantly, Sam's chain turns into thin rattling glass
shot(L[8], function() play("Sam", "idle") end, function(t, lt, d)
	local sp = headPos("Sam")
	cam.FieldOfView = 46
	cam.CFrame = camPath(sp + V(-3.5, 1.8, 6.5), sp + V(-2.2, 2.0, 4.8), sp + V(0, 2.0, 0), sp + V(0, 2.2, 0), smooth(lt / d))
end)
-- L9 Leo wraps the button in one container
shot(L[9], function() play("Leo", "idle") end, function(t, lt, d)
	local mp = SCREEN and SCREEN.Position or V(-8, 5, -15)
	cam.FieldOfView = 48
	cam.CFrame = camPath(mp + V(6, 2.2, 10), mp + V(3, 1.5, 7.5), mp, mp, smooth(lt / d))
end)
-- L10 Across the office, Sam's glass chain shatters completely
shot(L[10], function() play("Sam", "idle") end, function(t, lt, d)
	local sp = headPos("Sam")
	local amp = 0.24 * (1 - smooth(lt / 0.7))
	cam.FieldOfView = 50
	cam.CFrame = shake(camPath(sp + V(4.8, 2.0, 6.5), sp + V(3.2, 2.2, 4.8), sp + V(0, 2.2, 0), sp + V(0, 2.3, 0), smooth(lt / d)), amp, t)
	once("glass_shatter", function() burst(sp + V(0, 2.8, 0), 70, GLASS_COL) end)
end)
-- L11 90 green tests turn red on the monitor wall
shot(L[11], idleAll, function(t, lt, d)
	local a = lerp(-0.45, 0.45, smooth(lt / d))
	cam.FieldOfView = 62
	cam.CFrame = look(V(-12, 4, -6) + V(math.sin(a) * 44, 14, math.cos(a) * 44), V(-12, 6, -14))
end)
-- L12 Sam throws his hands up inside glass meeting room
shot(L[12], function() play("Sam", "point", 1.1) end, function(t, lt, d)
	local sp = headPos("Sam")
	cam.FieldOfView = 48
	cam.CFrame = camPath(sp + V(4.5, 1.2, 8.5), sp + V(2.8, 1.4, 6.2), sp + V(0, 1.0, 0), sp + V(0, 1.2, 0), smooth(lt / d))
end)
-- L13 Leo asks innocently, "I didn't touch the logic?"
shot(L[13], function() play("Leo", "idle") end, function(t, lt, d)
	local lp = headPos("Leo")
	cam.FieldOfView = 46
	cam.CFrame = camPath(lp + V(-6.5, 1.4, 4.5), lp + V(-4.8, 1.5, 3.4), lp + V(0, 1.1, 0), lp + V(0, 1.2, 0), smooth(lt / d))
end)
-- L14 Mia walks over holding two clean test IDs
shot(L[14], function() play("Mia", "walk") end, function(t, lt, d)
	local mp = headPos("Mia")
	play("Mia", lt < 1.8 and "walk" or "point", 0.9)
	cam.FieldOfView = 52
	cam.CFrame = camPath(mp + V(5, 1.5, 8.5), mp + V(3.5, 1.5, 6.5), mp + V(0, 0.8, 0), mp + V(0, 1.0, 0), smooth(lt / d))
end)
-- L15 Minutes later, a steel chain locks everything down
shot(L[15], function() play("Sam", "idle"); play("Mia", "idle") end, function(t, lt, d)
	local sp = headPos("Sam")
	cam.FieldOfView = 52
	cam.CFrame = camPath(sp + V(4, 2.0, 8), sp + V(2.5, 2.2, 6.0), sp + V(0, 2.0, 0), sp + V(0, 2.2, 0), smooth(lt / d))
	once("steel_reform", function() burst(sp + V(0, 2.8, 0), 45, TEAL) end)
end)
-- L16 Pull-back lockoff + end card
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
