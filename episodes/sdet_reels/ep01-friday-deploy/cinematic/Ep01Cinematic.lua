-- Ep01 "The Friday Deploy" cinematic (LocalScript in StarterPlayer.StarterPlayerScripts)
-- Built on the roblox-story-shorts Cinematic engine. Everything is a pure function of t = voiceover seconds.
-- Workspace attributes:
--   CineStartAt  (number, default 0)   VO second of the first non-black frame
--   Countdown    (number, default 3)   black-slate countdown before CineStartAt
--   ShowCaptions (bool, default true)  narration captions (text inlined from vo_timing.json)
--   CineSpeed    (number, default 1)   optional timeline speed
-- Length: END_T = 47.0 s (VO ends at 46.11, hold to 47.0).
-- Writes only the "Bugs" attribute on Workspace.Cast.{Sam,Leo,Mia,Ravi}; the BugCounter GUI is client-driven.
-- Named fallbacks, created under Workspace.CineFX when the world lacks them:
--   FallbackMonitor, FallbackCheckoutButton, FallbackLoginPage

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local ContentProvider = game:GetService("ContentProvider")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer
local cam = workspace.CurrentCamera
local SPEED = workspace:GetAttribute("CineSpeed") or 1
local START_AT = workspace:GetAttribute("CineStartAt") or 0
local SHOW_CAPS = workspace:GetAttribute("ShowCaptions"); if SHOW_CAPS == nil then SHOW_CAPS = true end
local COUNTDOWN = workspace:GetAttribute("Countdown") or 3
local END_T = 47.0

-- Event times = word starts in preview/vo_timing.json (do not hand-tune; re-time from the JSON)
local LEO_ONE, LEO_TEN, LEO_400 = 26.96, 28.62, 28.97 -- "one." (L9), "ten." (L10), "four" (L10)
local VANISH, UPSIDE = 30.64, 32.66                   -- "vanished" (L11), "upside" (L11)
local ALARM, EVERYONE = 34.06, 36.52                  -- "Alarms" (L12), "Everyone" (L13)
local WALK0, WALK1 = 18.84, 24.9                      -- Leo walks to desk during L7 to L9
local P0_AT, NEVER = 43.38, 44.48                     -- "P0." (L15), "Never" (L16)
local RED = Color3.fromRGB(230, 40, 40)
local ALL = {"Sam", "Leo", "Mia", "Ravi"}

-- Narration captions: {line start from vo_timing, text}
local CAPS = {
	{0.00, "In this world, every engineer has a floating number above their head."},
	{4.17, "It counts how many bugs they shipped to production."},
	{7.02, "Senior devs flex their glowing zeros all day."},
	{10.10, "Interns hide in the pantry, glowing red."},
	{12.89, "I'm the SDET, so my number stays zero."},
	{15.78, "Until Friday at 4:59 PM."},
	{18.84, "Our lead dev pushed a \"tiny CSS tweak.\""},
	{21.56, "He smiled and said, \"Skip regression, it's just padding.\""},
	{24.91, "Instantly, his zero turned into a one."},
	{27.69, "Then ten. Then four hundred."},
	{29.94, "The checkout button vanished and the login page flipped upside down."},
	{34.05, "Alarms blared across the office floor."},
	{36.48, "Everyone froze and stared at his cubicle."},
	{39.29, "He whispered, \"Can we just call it a feature?\""},
	{41.71, "I sipped my coffee and filed a P0."},
	{44.50, "Never deploy on a Friday."},
}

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
local function shake(cf, amp, t, f) f = f or 22 return cf * CFrame.new(nz(t * f) * amp, nz(t * f + 40) * amp, 0) * CFrame.Angles(0, 0, nz(t * f + 80) * amp * 0.06) end
local function camPath(p0, p1, a0, a1, u) return look(p0:Lerp(p1, u), a0:Lerp(a1, u)) end

----------------------------------------------------------------- world + cast
local castF = workspace:WaitForChild("Cast")
local office = workspace:WaitForChild("OfficeBase")
local C = {}
for _, n in ipairs(ALL) do C[n] = castF:WaitForChild(n); C[n]:WaitForChild("Humanoid"); C[n]:WaitForChild("HumanoidRootPart"); C[n]:WaitForChild("Head") end
local function find(name) return workspace:FindFirstChild(name, true) end

-- ground = Floor part and anything tagged Walkable=true under OfficeBase; otherwise y = 0
local rpG = RaycastParams.new(); rpG.FilterType = Enum.RaycastFilterType.Include
local walk = {}
if office:FindFirstChild("Floor") then table.insert(walk, office.Floor) end
for _, d in ipairs(office:GetDescendants()) do if d:GetAttribute("Walkable") then table.insert(walk, d) end end
rpG.FilterDescendantsInstances = walk
local function groundAt(x, z) local r = workspace:Raycast(V(x, 80, z), V(0, -200, 0), rpG) return r and r.Position.Y or 0 end

local HIP = {}
for n, m in pairs(C) do local h = m:FindFirstChildOfClass("Humanoid"); HIP[n] = h.HipHeight + m.HumanoidRootPart.Size.Y / 2 end
-- yaw 0 faces -Z, yaw 180 faces +Z (toward the camera); same convention as the engine
local function yawTo(x, z, tx, tz) return math.deg(math.atan2(-(tx - x), -(tz - z))) end
local function put(n, x, z, yaw)
	C[n]:PivotTo(CFrame.new(x, groundAt(x, z) + HIP[n], z) * CFrame.Angles(0, math.rad(yaw or 0), 0))
end
local function headPos(n) return C[n].Head.Position end

----------------------------------------------------------------- animation
local ANIM = {
	idle = "rbxassetid://507766388", walk = "rbxassetid://913402848", point = "rbxassetid://507770453",
}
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
local function play(n, key, speed, fade)
	local cur = tracks[n]
	if cur and cur.key == key then return end
	if cur then cur.tr:Stop(fade or 0.15) end
	local tr = track(n, key)
	tr:Play(fade or 0.15); tr:AdjustSpeed((speed or 1) * SPEED)
	tracks[n] = {key = key, tr = tr}
end
do
	local list = {}
	for _, id in pairs(ANIM) do local a = Instance.new("Animation"); a.AnimationId = id; table.insert(list, a) end
	pcall(function() ContentProvider:PreloadAsync(list) end)
	for n in pairs(C) do for k in pairs(ANIM) do track(n, k) end end
end

----------------------------------------------------------------- fx
local fx = Instance.new("Folder"); fx.Name = "CineFX"; fx.Parent = workspace
local function part(name, cf, size, color)
	local p = Instance.new("Part"); p.Name = name; p.Anchored = true; p.CanCollide = false; p.CanQuery = false
	p.Size = size; p.CFrame = cf; p.Color = color; p.Parent = fx
	return p
end
local function burst(pos, n)
	local p = Instance.new("Part"); p.Anchored = true; p.CanCollide = false; p.CanQuery = false; p.Transparency = 1; p.Size = V(1, 1, 1); p.Position = pos; p.Parent = fx
	local e = Instance.new("ParticleEmitter"); e.Rate = 0; e.TimeScale = SPEED; e.LightEmission = 0.5
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(Color3.fromRGB(255, 225, 120))
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(1, 0)})
	e.Speed = NumberRange.new(4, 9); e.SpreadAngle = Vector2.new(180, 180); e.Lifetime = NumberRange.new(0.4, 0.9); e.Drag = 4
	e.Parent = p; e:Emit(n or 40); Debris:AddItem(p, 4 / SPEED)
end
local fired = {}
local function once(key, fn) if not fired[key] then fired[key] = true; fn() end end

----------------------------------------------------------------- office props
-- Leo's monitor: MonScreen, else Monitor, else a fallback. Its screen faces +Z (the open side of the cubicle).
local LEO_CUBE = find("Cubicle_Leo")
local SCREEN = LEO_CUBE and (LEO_CUBE:FindFirstChild("MonScreen", true) or LEO_CUBE:FindFirstChild("Monitor", true))
if not SCREEN then SCREEN = part("FallbackMonitor", CFrame.new(-8, 5, -15), V(6, 3.5, 0.3), Color3.fromRGB(25, 28, 36)) end
local FRONT = SCREEN.CFrame * CFrame.new(0, 0, SCREEN.Size.Z / 2 + 0.1)
-- Checkout page and login page are not in the built world: fallback parts on the monitor face
local CHECKOUT = part("FallbackCheckoutButton", FRONT * CFrame.new(0, -1.1, 0), V(2.4, 0.7, 0.15), Color3.fromRGB(40, 170, 90))
local LOGIN = part("FallbackLoginPage", FRONT, V(3.2, 2.2, 0.15), Color3.fromRGB(236, 239, 246))
local NOBTN = part("FallbackNoButton", FRONT * CFrame.new(0, -1.1, 0), V(2.4, 0.7, 0.15), Color3.fromRGB(60, 60, 70))
NOBTN.Transparency = 1
-- screen text on the fallback faces (TextScaled, so it always fits the face)
local function faceText(p, text, col)
	local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Back; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 60; sg.Parent = p
	local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundTransparency = 1; t.Font = Enum.Font.GothamBlack
	t.TextScaled = true; t.TextColor3 = col; t.Text = text; t.Parent = sg
	return sg
end
local CHECKOUT_SG = faceText(CHECKOUT, "BUY", Color3.new(1, 1, 1))
local NOBTN_SG = faceText(NOBTN, "NO BUTTON", Color3.fromRGB(255, 120, 120))
faceText(LOGIN, "LOGIN", Color3.fromRGB(30, 30, 40))

local STATUS, STATUS_COL = {}, {}
for i = 1, 4 do
	local s = find("StatusScreen" .. i)
	if s and s:IsA("BasePart") then table.insert(STATUS, s); STATUS_COL[s] = s.Color end
end

----------------------------------------------------------------- GUI
local gui = Instance.new("ScreenGui"); gui.IgnoreGuiInset = true; gui.ResetOnSpawn = false; gui.DisplayOrder = 10; gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; gui.Parent = player.PlayerGui
-- centred 9:16 safe area: text GUI survives the portrait crop of a landscape viewport
local stage = Instance.new("Frame"); stage.AnchorPoint = Vector2.new(0.5, 0.5); stage.Position = UDim2.fromScale(0.5, 0.5); stage.Size = UDim2.fromScale(1, 1); stage.BackgroundTransparency = 1; stage.ZIndex = 2; stage.Parent = gui
local ar = Instance.new("UIAspectRatioConstraint"); ar.AspectRatio = 9 / 16; ar.Parent = stage
local flash = Instance.new("Frame"); flash.Size = UDim2.fromScale(1, 1); flash.BackgroundColor3 = RED; flash.BackgroundTransparency = 1; flash.BorderSizePixel = 0; flash.Parent = gui
local banner = Instance.new("TextLabel"); banner.AnchorPoint = Vector2.new(0.5, 0); banner.Position = UDim2.fromScale(0.5, 0.08); banner.Size = UDim2.fromScale(0.8, 0.07)
banner.BackgroundColor3 = RED; banner.Font = Enum.Font.GothamBlack; banner.TextScaled = true; banner.TextColor3 = Color3.new(1, 1, 1); banner.Text = "PROD DOWN"; banner.Visible = false; banner.Parent = stage
local card = Instance.new("Frame"); card.Size = UDim2.fromScale(1, 1); card.BackgroundColor3 = Color3.new(0, 0, 0); card.BackgroundTransparency = 1; card.BorderSizePixel = 0; card.Parent = gui
local cardLabel = Instance.new("TextLabel"); cardLabel.Size = UDim2.fromScale(0.9, 0.2); cardLabel.Position = UDim2.fromScale(0.05, 0.2); cardLabel.BackgroundTransparency = 1
cardLabel.Font = Enum.Font.GothamBlack; cardLabel.TextScaled = true; cardLabel.TextColor3 = Color3.new(1, 1, 1); cardLabel.Text = "NEVER DEPLOY ON A FRIDAY"; cardLabel.Visible = false; cardLabel.Parent = stage
local cap = Instance.new("TextLabel"); cap.AnchorPoint = Vector2.new(0.5, 0.5); cap.Position = UDim2.fromScale(0.5, 0.64); cap.Size = UDim2.fromScale(0.3, 0.075)
cap.BackgroundTransparency = 1; cap.Font = Enum.Font.GothamBlack; cap.TextScaled = true; cap.RichText = true; cap.TextColor3 = Color3.new(1, 1, 1); cap.Text = ""; cap.Parent = gui
local cst = Instance.new("UIStroke"); cst.Thickness = 3.5; cst.Parent = cap
local black = Instance.new("Frame"); black.Size = UDim2.fromScale(1, 1); black.BackgroundColor3 = Color3.new(0, 0, 0); black.BorderSizePixel = 0; black.Visible = false; black.Parent = gui
local cd = Instance.new("TextLabel"); cd.Size = UDim2.fromScale(1, 0.25); cd.Position = UDim2.fromScale(0, 0.375); cd.BackgroundTransparency = 1; cd.Font = Enum.Font.GothamBlack
cd.TextScaled = true; cd.TextColor3 = Color3.new(1, 1, 1); cd.Text = ""; cd.Parent = black

-- world-space billboards: "!" reactions on coworkers and the P0 ticket above Mia
local function billboard(name, adornee, offset, size)
	local bb = Instance.new("BillboardGui"); bb.Name = name; bb.Adornee = adornee; bb.Size = size; bb.StudsOffset = offset
	bb.AlwaysOnTop = true; bb.Enabled = false; bb.Parent = adornee
	return bb
end
local BANG = {}
for _, n in ipairs({"Sam", "Mia", "Ravi"}) do
	local bb = billboard("ReactBang", C[n].Head, V(0, 3.6, 0), UDim2.fromOffset(60, 60))
	local l = Instance.new("TextLabel"); l.Size = UDim2.fromScale(1, 1); l.BackgroundTransparency = 1; l.Font = Enum.Font.GothamBlack
	l.TextScaled = true; l.Text = "!"; l.TextColor3 = Color3.fromRGB(255, 70, 70); l.Parent = bb
	BANG[n] = bb
end
-- P0 ticket is screen-space (in the 9:16 stage) so the alarm flash can't tint it
local P0GUI = Instance.new("Frame"); P0GUI.Name = "P0Ticket"; P0GUI.AnchorPoint = Vector2.new(0.5, 0.5); P0GUI.Position = UDim2.fromScale(0.5, 0.225); P0GUI.Size = UDim2.fromScale(0.74, 0.085)
P0GUI.BackgroundColor3 = Color3.fromRGB(255, 215, 0); P0GUI.BorderSizePixel = 0; P0GUI.Visible = false; P0GUI.Parent = stage
Instance.new("UICorner", P0GUI).CornerRadius = UDim.new(0.2, 0)
local p0st = Instance.new("UIStroke"); p0st.Thickness = 3; p0st.Color = Color3.fromRGB(20, 20, 20); p0st.Parent = P0GUI
local p0scale = Instance.new("UIScale"); p0scale.Parent = P0GUI
local p0l = Instance.new("TextLabel"); p0l.AnchorPoint = Vector2.new(0.5, 0.5); p0l.Position = UDim2.fromScale(0.5, 0.5); p0l.Size = UDim2.fromScale(0.9, 0.72); p0l.BackgroundTransparency = 1
p0l.Font = Enum.Font.GothamBlack; p0l.TextScaled = true; p0l.TextColor3 = Color3.fromRGB(20, 20, 20); p0l.Text = "P0 FILED"; p0l.Parent = P0GUI

----------------------------------------------------------------- state (pure functions of t)
local function bugsOf(n, t)
	if n == "Leo" then return t < LEO_ONE and 0 or t < LEO_TEN and 1 or t < LEO_400 and 10 or 400 end
	if n == "Ravi" then return 22 end
	return 0
end
local function setBugs(n, v) if C[n]:GetAttribute("Bugs") ~= v then C[n]:SetAttribute("Bugs", v) end end
local function leoPos(t)
	local u = smooth((t - WALK0) / (WALK1 - WALK0))
	put("Leo", lerp(-18, -8, u), lerp(-2, -10, u), u < 1 and yawTo(-18, -2, -8, -10) or 0)
end
-- Every event-driven state, recomputed from t each frame (so scrubbing and shot entry are stateless)
local function events(t)
	put("Sam", -26, -10, t >= EVERYONE and yawTo(-26, -10, -8, -10) or 180)
	put("Mia", -26, 14, t >= EVERYONE and yawTo(-26, 14, -8, -10) or 180)
	put("Ravi", 32, -20, t >= EVERYONE and yawTo(32, -20, -8, -10) or 180)
	leoPos(t)
	for _, n in ipairs(ALL) do setBugs(n, bugsOf(n, t)) end
	CHECKOUT.Transparency = t >= VANISH and 1 or 0
	CHECKOUT_SG.Enabled = t < VANISH
	NOBTN.Transparency = t >= VANISH and 0 or 1
	NOBTN_SG.Enabled = t >= VANISH
	LOGIN.CFrame = FRONT * CFrame.Angles(0, 0, math.pi * (t < UPSIDE and 0 or easeOut((t - UPSIDE) / 0.5)))
	local alarmOn = t >= ALARM
	flash.BackgroundTransparency = alarmOn and (0.6 + 0.25 * math.sin((t - ALARM) * 10) ^ 2) or 1
	banner.Visible = alarmOn and t < NEVER
	for _, s in ipairs(STATUS) do s.Color = alarmOn and RED or STATUS_COL[s] end
	for _, bb in pairs(BANG) do bb.Enabled = t >= EVERYONE and t < END_T end
	P0GUI.Visible = t >= P0_AT and t < NEVER
	p0scale.Scale = 0.6 + 0.4 * backOut((t - P0_AT) / 0.2)
	card.BackgroundTransparency = t >= NEVER and (1 - 0.88 * easeOut((t - NEVER) / 0.5)) or 1
	cardLabel.Visible = t >= NEVER
end

----------------------------------------------------------------- captions + slate
local function capAt(t)
	if not SHOW_CAPS or t < 0 or t > END_T - 0.6 then return "", 0 end
	local idx = 0
	for i, c in ipairs(CAPS) do if c[1] <= t then idx = i else break end end
	if idx == 0 then return "", 0 end
	return (CAPS[idx][2]:gsub("(%u%u+)", '<font color="#FFE14D">%1</font>')), t - CAPS[idx][1]
end

----------------------------------------------------------------- SHOTS (edit here)
-- shot(t0, enter(t), update(t, lt, d)). enter sets the shot's own poses, animations and camera setup.
-- events(t) runs every frame after enter, so all counters and props follow t.
local shots = {}
local function shot(t0, enter, update) table.insert(shots, {t0 = t0, enter = enter, update = update}) end
local function idleAll() for _, n in ipairs(ALL) do play(n, "idle") end end

-- 1 (L1) aerial establishing, all four devices visible
shot(0.00, idleAll, function(t, lt, d)
	cam.FieldOfView = 56
	cam.CFrame = camPath(V(-42.1, 53.6, 71.3), V(-40.6, 51.1, 68.1), V(-9.8, 0.4, 3.8), V(-9.8, 0.4, 3.8), smooth(lt / d))
end)

-- 2 (L2) close-up on Sam's zero
shot(4.17, function() play("Sam", "idle") end, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 50
	cam.CFrame = camPath(hp + V(0.8, 0.6, 9), hp + V(0.3, 1.2, 5.2), hp, hp + V(0, 1, 0), smooth(lt / d))
end)

-- 3 (L3) Sam flexing, orbit
shot(7.02, function() play("Sam", "point", 0.8) end, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 55
	local a = lerp(-0.7, 0.7, smooth(lt / d))
	cam.CFrame = look(hp + V(math.sin(a) * 8, 1.6, math.cos(a) * 8), hp + V(0, 0.6, 0))
end)

-- 4 (L4) pantry reveal, dolly to Ravi's red 22
shot(10.10, function() play("Ravi", "idle") end, function(t, lt, d)
	local rp = headPos("Ravi")
	cam.FieldOfView = 60
	cam.CFrame = camPath(V(16, 9, -4), V(22, 7, -12), rp, rp, smooth(lt / d))
end)

-- 5 (L5) close-up on Mia, calm
shot(12.89, function() play("Mia", "idle") end, function(t, lt, d)
	local hp = headPos("Mia")
	cam.FieldOfView = 48
	cam.CFrame = camPath(hp + V(-3.5, 1.4, 9), hp + V(-2, 1.4, 6.5), hp + V(0, 0.9, 0), hp + V(0, 1.1, 0), smooth(lt / d))
end)

-- 6 (L6) snap to the monitor wall, slow push
shot(15.78, idleAll, function(t, lt, d)
	cam.FieldOfView = lerp(70, 52, smooth(lt / d))
	cam.CFrame = look(V(0, 9, 8), V(0, 10, -37))
end)

-- 7 (L7) Leo walks to his desk, tracked from the side
shot(18.84, function() play("Leo", "walk") end, function(t, lt, d)
	local hp = headPos("Leo")
	play("Leo", t < WALK1 and "walk" or "idle")
	cam.FieldOfView = 55
	cam.CFrame = look(hp + V(6, 0.8, 9), hp + V(0, -0.5, 0))
end)

-- 8 (L8) Leo at the desk, side profile
shot(21.56, function() play("Leo", "idle") end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 50
	cam.CFrame = camPath(hp + V(7, 1.2, 2.5), hp + V(6.2, 1.3, 2), hp + V(0, 1.1, 0), hp + V(0, 1.1, 0), smooth(lt / d))
end)

-- 9 (L9) push-in on Leo's device, 0 to 1 at "one."
shot(24.91, function() play("Leo", "idle") end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 50
	cam.CFrame = camPath(hp + V(7.5, 1.5, 2.8), hp + V(5.8, 1.8, 2), hp + V(0, 1.1, 0), hp + V(0, 1.4, 0), smooth(lt / d))
	if t >= LEO_ONE then once("one", function() burst(hp + V(0, 3, 0), 30) end) end
end)

-- 10 (L10) tighter push, 1 then 10 then 400 with a shake on 400
shot(27.69, function() play("Leo", "idle") end, function(t, lt, d)
	local hp = headPos("Leo")
	local amp = t >= LEO_400 and 0.25 * (1 - smooth((t - LEO_400) / 0.5)) or 0
	cam.FieldOfView = 48
	cam.CFrame = shake(camPath(hp + V(5.6, 1.6, 4), hp + V(4.6, 1.8, 2.6), hp + V(0, 1.3, 0), hp + V(0, 1.4, 0), smooth(lt / d)), amp, t)
	if t >= LEO_TEN then once("ten", function() burst(hp + V(0, 3, 0), 15) end) end
	if t >= LEO_400 then once("four", function() burst(hp + V(0, 3, 0), 60) end) end
end)

-- 11 (L11) checkout button vanishes, login page flips; camera rolls with the flip
shot(29.94, idleAll, function(t, lt, d)
	local mp = SCREEN.Position
	local roll = t >= UPSIDE and math.rad(10) * easeOut((t - UPSIDE) / 0.8) or 0
	cam.FieldOfView = 46
	cam.CFrame = camPath(mp + V(7, 3, 13), mp + V(4, 1.5, 10), mp, mp, smooth(lt / d)) * CFrame.Angles(0, 0, roll)
end)

-- 12 (L12) alarm: red flash, PROD DOWN banner, wide orbit
shot(34.05, idleAll, function(t, lt, d)
	local a = lerp(-0.5, 0.5, smooth(lt / d))
	cam.FieldOfView = 62
	cam.CFrame = look(V(-12, 4, -6) + V(math.sin(a) * 46, 14, math.cos(a) * 46), V(-12, 6, -14))
end)

-- 13 (L13) everyone freezes and turns to Leo's cubicle; "!" reactions at "Everyone"
shot(36.48, idleAll, function(t, lt, d)
	cam.FieldOfView = 58
	cam.CFrame = look(V(lerp(-40, -22, smooth(lt / d)), 6, 26), V(-8, 4, -12))
end)

-- 14 (L14) Leo whispers, close-up from his side
shot(39.29, function() play("Leo", "idle") end, function(t, lt, d)
	local hp = headPos("Leo")
	cam.FieldOfView = 46
	cam.CFrame = camPath(hp + V(-7, 1.4, 4.4), hp + V(-5, 1.5, 3.2), hp + V(0, 1.1, 0), hp + V(0, 1.2, 0), smooth(lt / d))
end)

-- 14b (L14 tail) snappy deadpan cut onto Sam, 0.3 s window before line 15 (timings untouched)
shot(41.41, function() play("Sam", "idle") end, function(t, lt, d)
	local hp = headPos("Sam")
	cam.FieldOfView = 44
	cam.CFrame = look(hp + V(0, 0.6, 5.5), hp + V(0, 0.8, 0))
end)

-- 15 (L15) Mia sips coffee, medium; P0 ticket appears at "P0."
shot(41.71, function() play("Mia", "idle") end, function(t, lt, d)
	local hp = headPos("Mia")
	cam.FieldOfView = 55
	cam.CFrame = camPath(hp + V(4, 0.8, 11), hp + V(2.5, 1.2, 9), hp + V(0, 1, 0), hp + V(0, 1.2, 0), smooth(lt / d))
end)

-- 16 (L16) pull-back wide, all numbers glow; end card fades in at "Never" (overlay in card/cardLabel)
shot(44.50, idleAll, function(t, lt, d)
	cam.FieldOfView = 58
	cam.CFrame = camPath(V(-14, 8, 6), V(-40, 42, 56), V(-14, 4, -12), V(-4, 3, -4), smooth(lt / d))
end)

----------------------------------------------------------------- main loop (no edits needed)
table.sort(shots, function(a, b) return a.t0 < b.t0 end)
cam.CameraType = Enum.CameraType.Scriptable
local cur = nil
local t0 = os.clock()
local startT = START_AT - (COUNTDOWN + 0.35)
local doneFlag = false

RunService.RenderStepped:Connect(function()
	local t = startT + (os.clock() - t0) * SPEED
	if t < START_AT then -- black slate: the first non-black frame is t = START_AT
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
	local txt, age = capAt(t)
	cap.Text = txt
	local p = backOut(age / 0.16)
	cap.Size = UDim2.fromScale(0.3 * (1.15 - 0.15 * p), 0.075 * (1.15 - 0.15 * p))
end)
