-- Ep13 "The Silent Catch Block" cinematic (LocalScript in StarterPlayer.StarterPlayerScripts)
-- Overhead device: glass jar above the head that traps swallowed exceptions as glowing red sparks
-- until it swells crimson and explodes above the coffee machine.
-- Pure function of t = voiceover seconds. Workspace attributes: CineStartAt, Countdown, CineSpeed.
-- Timings: line starts from staging-packs/ep13-silent-catch-block/preview/vo_timing.json (word starts).

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer
local cam = workspace.CurrentCamera
local SPEED = workspace:GetAttribute("CineSpeed") or 1
local START_AT = workspace:GetAttribute("CineStartAt") or 0
local COUNTDOWN = workspace:GetAttribute("Countdown") or 3
local END_T = 54.223

-- Line starts (VO seconds)
local L = {0.00, 4.04, 7.30, 10.80, 13.92, 16.96, 20.32, 23.58, 26.16, 30.40, 33.62, 37.46, 41.54, 45.22, 48.50, 51.88}
local SILENT_CATCH = L[7]    -- Ravi wraps payments inside one silent catch
local WALK_PANTRY = L[8]     -- Screen looks peaceful, so he visits the pantry
local SPARKS_MULT = L[9]     -- Inside his glass jar, red sparks multiply rapidly
local JAR_SWELL = L[10]      -- The jar swells huge and glows blinding crimson
local FREE_ORDERS = L[11]    -- Buyers pay nothing, yet receive instant order confirmations
local SHATTER = L[12]        -- Giant jar shatters above coffee machines
local SPARK_RAIN = L[13]     -- Red sparks rain across every office cubicle row
local HIGHLIGHT_CODE = L[15] -- Mia highlights Ravi's empty catch block on screen
local ENDCARD = L[16]        -- "Swallowed errors explode much louder."

local GLASS_BLUE = Color3.fromRGB(185, 235, 255)
local TEAL = Color3.fromRGB(45, 210, 200)
local GREEN = Color3.fromRGB(92, 255, 140)
local CRIMSON = Color3.fromRGB(255, 36, 48)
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
	local e = Instance.new("ParticleEmitter"); e.Rate = 0; e.TimeScale = SPEED; e.LightEmission = 0.8
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(color or CRIMSON)
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 0)})
	e.Speed = NumberRange.new(6, 16); e.SpreadAngle = Vector2.new(180, 180); e.Lifetime = NumberRange.new(0.5, 1.3); e.Drag = 3
	e.Parent = p; e:Emit(n or 50); Debris:AddItem(p, 4 / SPEED)
end
local fired = {}
local function once(key, fn) if not fired[key] then fired[key] = true; fn() end end

-- CoffeeMachine check + simple primitive fallback if missing (per studio_notes.json)
local COFFEE = workspace:FindFirstChild("CoffeeMachine", true)
if not COFFEE then
	local cy = groundAt(26, -33)
	COFFEE = part("CoffeeMachineFallback", V(2.4, 3.0, 2.0), Color3.fromRGB(48, 50, 58), Enum.Material.Metal)
	COFFEE.CFrame = CFrame.new(26, cy + 3.5, -33)
end

-- Cubicle spark rain emitters across office rows (L13)
local RAIN_PARTS, RAIN_EMIT = {}, {}
for i = 1, 3 do
	local rp = part("CubicleSparkRain" .. i, V(1, 1, 1), CRIMSON)
	rp.Transparency = 1
	rp.Position = V(-24 + (i - 1) * 14, 14, -6)
	local e = Instance.new("ParticleEmitter")
	e.Rate = 0; e.TimeScale = SPEED; e.LightEmission = 0.9
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(CRIMSON)
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.45), NumberSequenceKeypoint.new(1, 0.05)})
	e.Speed = NumberRange.new(8, 15); e.EmissionDirection = Enum.NormalId.Bottom; e.SpreadAngle = Vector2.new(35, 35)
	e.Lifetime = NumberRange.new(0.8, 1.4); e.Parent = rp
	table.insert(RAIN_PARTS, rp); table.insert(RAIN_EMIT, e)
end

----------------------------------------------------------------- overhead glass error jars
local JARS = {}
local function makeJar(n)
	local head = C[n]:WaitForChild("Head")
	-- 3D glass jar cylinder in CineFX
	local jar3d = part("ErrorJar_" .. n, V(1.7, 1.4, 1.4), GLASS_BLUE, Enum.Material.Glass)
	jar3d.Shape = Enum.PartType.Cylinder; jar3d.Transparency = 0.6
	local lid3d = part("ErrorJarLid_" .. n, V(0.25, 1.5, 1.5), Color3.fromRGB(70, 75, 86), Enum.Material.Metal)
	lid3d.Shape = Enum.PartType.Cylinder

	-- BillboardGui jar with red sparks & glass shards
	local bb = Instance.new("BillboardGui"); bb.Name = "ErrorJar"; bb.Adornee = head; bb.Size = UDim2.fromOffset(108, 124)
	bb.StudsOffset = V(0, 3.3, 0); bb.AlwaysOnTop = true; bb.Parent = head

	local body = Instance.new("Frame"); body.AnchorPoint = Vector2.new(0.5, 0.5); body.Position = UDim2.fromScale(0.5, 0.54)
	body.Size = UDim2.fromScale(0.68, 0.72); body.BackgroundColor3 = GLASS_BLUE; body.BackgroundTransparency = 0.68; body.Parent = bb
	Instance.new("UICorner", body).CornerRadius = UDim.new(0.18, 0)
	local st = Instance.new("UIStroke"); st.Thickness = 4; st.Color = Color3.fromRGB(225, 245, 255); st.Parent = body
	local sc = Instance.new("UIScale"); sc.Parent = body

	local rim = Instance.new("Frame"); rim.Size = UDim2.fromScale(0.76, 0.14); rim.Position = UDim2.fromScale(0.12, -0.08)
	rim.BackgroundColor3 = Color3.fromRGB(75, 80, 92); rim.BorderSizePixel = 0; rim.Parent = body
	Instance.new("UICorner", rim).CornerRadius = UDim.new(0.3, 0)

	local sparks = {}
	for i = 1, 10 do
		local sp = Instance.new("Frame"); sp.Size = UDim2.fromOffset(10, 10); sp.AnchorPoint = Vector2.new(0.5, 0.5)
		sp.Position = UDim2.fromScale(0.2 + ((i * 19) % 60) / 100, 0.25 + ((i * 29) % 60) / 100)
		sp.BackgroundColor3 = CRIMSON; sp.BorderSizePixel = 0; sp.Visible = false; sp.Parent = body
		Instance.new("UICorner", sp).CornerRadius = UDim.new(1, 0)
		sparks[i] = sp
	end

	local shards = {}
	for i = 1, 6 do
		local sh = Instance.new("Frame"); sh.Size = UDim2.fromOffset(20, 10); sh.AnchorPoint = Vector2.new(0.5, 0.5)
		sh.Position = UDim2.fromScale(0.5, 0.5); sh.BackgroundColor3 = GLASS_BLUE; sh.BorderSizePixel = 0; sh.Visible = false; sh.Parent = bb
		shards[i] = sh
	end

	JARS[n] = {jar3d = jar3d, lid3d = lid3d, bb = bb, body = body, stroke = st, scale = sc, sparks = sparks, shards = shards}
end
for _, n in ipairs(ALL) do makeJar(n) end

----------------------------------------------------------------- office props
local LEO_CUBE = workspace:FindFirstChild("Cubicle_Leo", true)
local SCREEN = LEO_CUBE and LEO_CUBE:FindFirstChild("MonScreen", true)
local SCREEN_GUIS = {}
if SCREEN then
	for _, face in ipairs({Enum.NormalId.Front, Enum.NormalId.Back}) do
		local sg = Instance.new("SurfaceGui"); sg.Face = face; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 60; sg.Enabled = false; sg.Parent = SCREEN
		local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundColor3 = Color3.fromRGB(22, 26, 36); t.Font = Enum.Font.GothamBlack
		t.TextScaled = true; t.TextColor3 = GREEN; t.Text = "200 OK (SILENT CATCH)"; t.Parent = sg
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

local flash = Instance.new("Frame"); flash.Size = UDim2.fromScale(1, 1); flash.BackgroundColor3 = CRIMSON; flash.BackgroundTransparency = 1
flash.BorderSizePixel = 0; flash.ZIndex = 2; flash.Parent = gui

local card = Instance.new("Frame"); card.Size = UDim2.fromScale(1, 1); card.BackgroundColor3 = Color3.new(0, 0, 0); card.BackgroundTransparency = 1
card.BorderSizePixel = 0; card.ZIndex = 3; card.Parent = gui

local stage = Instance.new("Frame"); stage.AnchorPoint = Vector2.new(0.5, 0.5); stage.Position = UDim2.fromScale(0.5, 0.5)
stage.Size = UDim2.fromScale(1, 1); stage.BackgroundTransparency = 1; stage.ZIndex = 5; stage.Parent = gui
local ar = Instance.new("UIAspectRatioConstraint"); ar.AspectRatio = 9 / 16; ar.Parent = stage

local banner = Instance.new("TextLabel"); banner.AnchorPoint = Vector2.new(0.5, 0); banner.Position = UDim2.fromScale(0.5, 0.08); banner.Size = UDim2.fromScale(0.86, 0.075)
banner.BackgroundColor3 = CRIMSON; banner.Font = Enum.Font.GothamBlack; banner.TextScaled = true; banner.TextColor3 = Color3.new(1, 1, 1)
banner.Text = "$0 PAID -> ORDER CONFIRMED"; banner.Visible = false; banner.Parent = stage
Instance.new("UICorner", banner).CornerRadius = UDim.new(0.15, 0)

local codeBadge = Instance.new("TextLabel"); codeBadge.AnchorPoint = Vector2.new(0.5, 0.5); codeBadge.Position = UDim2.fromScale(0.5, 0.21); codeBadge.Size = UDim2.fromScale(0.8, 0.08)
codeBadge.BackgroundColor3 = Color3.fromRGB(28, 30, 40); codeBadge.Font = Enum.Font.Code; codeBadge.TextScaled = true; codeBadge.TextColor3 = Color3.fromRGB(255, 215, 80)
codeBadge.Text = "catch (err) { /* silent */ }"; codeBadge.Visible = false; codeBadge.Parent = stage
Instance.new("UICorner", codeBadge).CornerRadius = UDim.new(0.18, 0)
local cst = Instance.new("UIStroke"); cst.Thickness = 3; cst.Color = CRIMSON; cst.Parent = codeBadge

local endLabel = Instance.new("TextLabel"); endLabel.Size = UDim2.fromScale(0.9, 0.2); endLabel.Position = UDim2.fromScale(0.05, 0.2); endLabel.BackgroundTransparency = 1
endLabel.Font = Enum.Font.GothamBlack; endLabel.TextScaled = true; endLabel.TextWrapped = true; endLabel.TextColor3 = Color3.new(1, 1, 1)
endLabel.Text = "SWALLOWED ERRORS EXPLODE MUCH LOUDER."; endLabel.Visible = false; endLabel.Parent = stage

local black = Instance.new("Frame"); black.Size = UDim2.fromScale(1, 1); black.BackgroundColor3 = Color3.new(0, 0, 0); black.BorderSizePixel = 0
black.Visible = false; black.ZIndex = 10; black.Parent = gui
local cd = Instance.new("TextLabel"); cd.Size = UDim2.fromScale(1, 0.25); cd.Position = UDim2.fromScale(0, 0.375); cd.BackgroundTransparency = 1; cd.Font = Enum.Font.GothamBlack
cd.TextScaled = true; cd.TextColor3 = Color3.new(1, 1, 1); cd.Text = ""; cd.Parent = black

----------------------------------------------------------------- state (pure functions of t)
local function jarState(t)
	for _, n in ipairs(ALL) do
		local j = JARS[n]
		local hp = headPos(n)
		local sc = 1
		if n == "Ravi" then
			if t >= JAR_SWELL and t < SHATTER then
				sc = lerp(1.0, 2.25, easeOut((t - JAR_SWELL) / (SHATTER - JAR_SWELL)))
			elseif t >= SHATTER then
				sc = 0.01
			end
		end
		local shattered = (n == "Ravi" and t >= SHATTER)
		j.jar3d.Size = V(1.7 * sc, 1.4 * sc, 1.4 * sc)
		j.lid3d.Size = V(0.25 * sc, 1.5 * sc, 1.5 * sc)
		j.jar3d.Transparency = shattered and 1 or (n == "Ravi" and t >= JAR_SWELL and 0.2 or 0.6)
		j.lid3d.Transparency = shattered and 1 or 0
		j.jar3d.CFrame = CFrame.new(hp + V(0, 3.3 + (sc - 1) * 0.7, 0)) * CFrame.Angles(0, 0, math.rad(90))
		j.lid3d.CFrame = CFrame.new(hp + V(0, 3.3 + (sc - 1) * 0.7 + 0.9 * sc, 0)) * CFrame.Angles(0, 0, math.rad(90))

		if n == "Ravi" then
			local glow = t >= JAR_SWELL and not shattered
			local fillCol = glow and CRIMSON or GLASS_BLUE
			j.jar3d.Color = fillCol
			j.body.Visible = not shattered
			j.body.BackgroundColor3 = fillCol
			j.body.BackgroundTransparency = glow and 0.15 or (t >= SILENT_CATCH and 0.45 or 0.68)
			j.stroke.Color = glow and Color3.fromRGB(255, 160, 160) or Color3.fromRGB(225, 245, 255)
			j.scale.Scale = glow and lerp(1.0, 1.75, easeOut((t - JAR_SWELL) / 2.8)) or 1
			local activeSparks = t >= JAR_SWELL and 10 or (t >= SPARKS_MULT and 7 or (t >= SILENT_CATCH and 3 or 0))
			for idx, sp in ipairs(j.sparks) do
				sp.Visible = not shattered and idx <= activeSparks
				if sp.Visible then
					local a = t * (3 + idx * 0.4) + idx
					sp.Position = UDim2.fromScale(0.5 + math.cos(a) * 0.3, 0.52 + math.sin(a * 1.3) * 0.3)
				end
			end
			local u = t - SHATTER
			for idx, sh in ipairs(j.shards) do
				sh.Visible = shattered and u < 2.2
				if shattered then
					local a = math.rad((idx - 1) * 60)
					local d = lerp(0, 56, easeOut(u / 0.8))
					sh.Position = UDim2.new(0.5, math.cos(a) * d, 0.5, math.sin(a) * d + u * u * 35)
					sh.Rotation = idx * 55 + 260 * u
					sh.BackgroundTransparency = clamp01(u / 2.0)
				end
			end
		else
			j.body.Visible = true
			j.scale.Scale = 1
			for _, sp in ipairs(j.sparks) do sp.Visible = false end
			for _, sh in ipairs(j.shards) do sh.Visible = false end
		end
	end
end

local function events(t)
	-- Character placements
	put("Sam", -18, -4, 90)
	put("Mia", -26, 14, 180)
	put("Leo", -8, -10, 180)
	local ravi_u = t >= WALK_PANTRY and smooth((t - WALK_PANTRY) / 2.2) or 0
	put("Ravi", lerp(10, 24, ravi_u), lerp(-10, -33, ravi_u), ravi_u < 1 and 140 or 90)

	jarState(t)

	-- Spark rain across cubicles after shatter
	local raining = t >= SPARK_RAIN and t < ENDCARD
	for _, e in ipairs(RAIN_EMIT) do e.Rate = raining and 24 or 0 end

	-- Screen / monitor wall
	for _, item in ipairs(SCREEN_GUIS) do
		item.sg.Enabled = t >= SILENT_CATCH and t < ENDCARD
		if t >= HIGHLIGHT_CODE then
			item.lbl.Text = "catch(e) {}  <-- BUG"; item.lbl.TextColor3 = CRIMSON
		elseif t >= FREE_ORDERS then
			item.lbl.Text = "$0 CHARGED / CONFIRMED"; item.lbl.TextColor3 = CRIMSON
		else
			item.lbl.Text = "PEACEFUL LOGS (0 ERR)"; item.lbl.TextColor3 = GREEN
		end
	end

	local alarmOn = t >= SHATTER and t < ENDCARD
	for _, s in ipairs(STATUS) do
		s.Color = alarmOn and CRIMSON or STATUS_COL[s]
	end
	flash.BackgroundTransparency = alarmOn and (0.65 + 0.25 * math.sin((t - SHATTER) * 11) ^ 2) or 1

	banner.Visible = t >= FREE_ORDERS and t < HIGHLIGHT_CODE and t < ENDCARD
	banner.Text = t >= SHATTER and "SILENT CATCH SHATTERED" or "$0 PAID -> ORDER CONFIRMED"
	codeBadge.Visible = t >= HIGHLIGHT_CODE and t < ENDCARD

	card.BackgroundTransparency = t >= ENDCARD and (1 - 0.88 * easeOut((t - ENDCARD) / 0.5)) or 1
	endLabel.Visible = t >= ENDCARD
end

----------------------------------------------------------------- SHOTS
local shots = {}
local function shot(t0, enter, update) table.insert(shots, {t0 = t0, enter = enter, update = update}) end
local function idleAll() for _, n in ipairs(ALL) do play(n, "idle") end end

-- L1 wide aerial, all four glass error jars visible
shot(L[1], idleAll, function(t, lt, d)
	cam.FieldOfView = 56
	cam.CFrame = camPath(V(-42.1, 53.6, 71.3), V(-40.6, 51.1, 68.1), V(-9.8, 0.4, 3.8), V(-9.8, 0.4, 3.8), smooth(lt / d))
end)
-- L2 uncaught crashes appear cleanly on the monitor wall
shot(L[2], idleAll, function(t, lt, d)
	cam.FieldOfView = 52
	cam.CFrame = camPath(V(-24, 10, 8), V(-18, 8, 2), V(-12, 6, -14), V(-12, 6, -14), smooth(lt / d))
end)
-- L3 rule highlight: glass jar mechanics
shot(L[3], idleAll, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(2, 1.5, 8.5), hp + V(0.5, 1.8, 5.5), hp + V(0, 1.8, 0), hp + V(0, 2.0, 0), smooth(lt / d))
end)
-- L4 Mia's jar sits completely empty on her desk
shot(L[4], function() play("Mia", "idle") end, function(t, lt, d)
	local hp = headPos("Mia")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(-3.5, 1.4, 9), hp + V(-2, 1.6, 6.2), hp + V(0, 1.2, 0), hp + V(0, 1.5, 0), smooth(lt / d))
end)
-- L5 Sam warns Ravi never to write empty catches
shot(L[5], function() play("Sam", "point", 0.8); play("Ravi", "idle") end, function(t, lt, d)
	local sp = headPos("Sam")
	local rp = headPos("Ravi")
	cam.FieldOfView = 54
	cam.CFrame = camPath(sp + V(-4, 2.5, 11), sp + V(2, 2.0, 9), sp:Lerp(rp, 0.35), sp:Lerp(rp, 0.5), smooth(lt / d))
end)
-- L6 Ravi hates seeing red logs during checkout tests
shot(L[6], function() play("Ravi", "idle") end, function(t, lt, d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 50
	cam.CFrame = camPath(rp + V(5, 1.4, 8), rp + V(3.5, 1.5, 5.8), rp + V(0, 0.8, 0), rp + V(0, 1.0, 0), smooth(lt / d))
end)
-- L7 Ravi wraps payments inside one silent catch
shot(L[7], function() play("Ravi", "idle") end, function(t, lt, d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 48
	cam.CFrame = camPath(rp + V(-4, 1.6, 7), rp + V(-2.5, 1.8, 5.2), rp + V(0, 1.6, 0), rp + V(0, 2.0, 0), smooth(lt / d))
end)
-- L8 Peaceful screen, Ravi walks to the pantry
shot(L[8], function() play("Ravi", "walk") end, function(t, lt, d)
	local rp = headPos("Ravi")
	play("Ravi", lt < 2.2 and "walk" or "idle")
	cam.FieldOfView = 54
	cam.CFrame = look(rp + V(7, 2.2, 10), rp + V(0, 1.0, 0))
end)
-- L9 Inside his glass jar, red sparks multiply rapidly
shot(L[9], function() play("Ravi", "idle") end, function(t, lt, d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 48
	cam.CFrame = camPath(rp + V(4.5, 2.2, 6.5), rp + V(3.2, 2.5, 4.8), rp + V(0, 2.3, 0), rp + V(0, 2.5, 0), smooth(lt / d))
end)
-- L10 The jar swells huge and glows blinding crimson
shot(L[10], function() play("Ravi", "idle") end, function(t, lt, d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 48
	cam.CFrame = camPath(rp + V(3.2, 2.5, 5.2), rp + V(2.6, 2.8, 4.4), rp + V(0, 2.6, 0), rp + V(0, 2.8, 0), smooth(lt / d))
end)
-- L11 Buyers pay nothing, yet receive instant order confirmations
shot(L[11], idleAll, function(t, lt, d)
	local mp = SCREEN and SCREEN.Position or V(-8, 5, -15)
	cam.FieldOfView = 50
	cam.CFrame = camPath(mp + V(7, 3, 12), mp + V(4, 1.8, 9), mp, mp, smooth(lt / d))
end)
-- L12 Ravi's giant jar shatters above coffee machines
shot(L[12], function() play("Ravi", "point", 1.1) end, function(t, lt, d)
	local rp = headPos("Ravi")
	local amp = 0.28 * (1 - smooth(lt / 0.7))
	cam.FieldOfView = 52
	cam.CFrame = shake(camPath(rp + V(6, 2.5, 8), rp + V(4, 2.8, 6), rp + V(0, 2.2, 0), rp + V(0, 2.4, 0), smooth(lt / d)), amp, t)
	once("jar_shatter", function() burst(rp + V(0, 3.6, 0), 80, CRIMSON) end)
end)
-- L13 Red sparks rain across every office cubicle row
shot(L[13], idleAll, function(t, lt, d)
	local a = lerp(-0.5, 0.5, smooth(lt / d))
	cam.FieldOfView = 62
	cam.CFrame = look(V(-12, 4, -6) + V(math.sin(a) * 44, 14, math.cos(a) * 44), V(-12, 6, -12))
end)
-- L14 Leo yells, "Why didn't one alert fire earlier?!"
shot(L[14], function() play("Leo", "point", 1.0) end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 46
	cam.CFrame = camPath(hp + V(6.5, 1.3, 4.5), hp + V(4.8, 1.5, 3.4), hp + V(0, 1.1, 0), hp + V(0, 1.2, 0), smooth(lt / d))
end)
-- L15 Mia highlights Ravi's empty catch block on screen
shot(L[15], function() play("Mia", "point", 0.8) end, function(t, lt, d)
	local hp = headPos("Mia")
	cam.FieldOfView = 50
	cam.CFrame = camPath(hp + V(-3.5, 1.4, 9), hp + V(-1.5, 1.6, 6.2), hp + V(0, 0.9, 0), hp + V(0, 1.1, 0), smooth(lt / d))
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
