-- Ep34 "Alert Fatigue Disco" cinematic (LocalScript in StarterPlayer.StarterPlayerScripts)
-- Base map: base-map/office_base_v2.rbxl | Zones: dev_floor (primary), server_room (secondary) | Preset: alert_red
-- Overhead device: Floating warning triangle (WarningTriangleBeacon) that dims when tuned or explodes into DiscoStrobeBall when muted.
-- Pure function of t = voiceover seconds. Workspace attributes: CineStartAt, Countdown, CineSpeed.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local Lighting = game:GetService("Lighting")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer
local cam = workspace.CurrentCamera
local SPEED = workspace:GetAttribute("CineSpeed") or 1
local START_AT = workspace:GetAttribute("CineStartAt") or 0
local COUNTDOWN = workspace:GetAttribute("Countdown") or 3
local END_T = 51.13

-- Line starts (VO seconds, 16 locked lines from preview/vo_timing.json)
local L = {0.00, 3.62, 7.32, 10.16, 13.52, 16.14, 19.80, 23.16, 26.22, 29.98, 33.68, 37.30, 40.06, 42.86, 46.26, 49.26}
local MUTE_CH = L[5]     -- "Instead of fixing noise, he mutes the channel."
local FAKE_STACK = L[6]  -- "Fake warnings stack invisibly behind his glowing triangle."
local DISK_99 = L[8]     -- "Meanwhile, our payment disk hits ninety-nine percent."
local FATAL_MUTED = L[9] -- "Monday morning, the real fatal alert fires muted."
local DISCO_BOOM = L[10] -- "Sam's triangle explodes into a blinding disco ball."
local LEO_SPRINT = L[12] -- "Leo sprints from the pantry waving his phone."
local RAVI_POINT = L[14] -- "Ravi points straight at Sam's muted channel badge."
local RESTORE_AL = L[15] -- "I restore critical alerts and delete the junk."
local END_CARD = L[16]   -- "Fix noisy alerts, don't mute."

local RED = Color3.fromRGB(245, 42, 56)
local AMBER = Color3.fromRGB(255, 192, 56)
local CYAN = Color3.fromRGB(56, 212, 245)
local GREEN = Color3.fromRGB(78, 235, 145)
local DARK = Color3.fromRGB(26, 18, 22)
local ALL = {"Sam", "Leo", "Mia", "Ravi"}

pcall(function() StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false) end)
local char = player.Character or player.CharacterAdded:Wait()
char:WaitForChild("HumanoidRootPart").Anchored = true
char:PivotTo(CFrame.new(0, -400, 400))

----------------------------------------------------------------- v2 lighting + V2DepthOfField (alert_red)
local function ensureEffect(cls, name)
	local ex = Lighting:FindFirstChild(name)
	if not ex then
		ex = Instance.new(cls)
		ex.Name = name
		ex.Parent = Lighting
	end
	return ex
end

Lighting.ClockTime = 21.0
Lighting.Brightness = 1.6
Lighting.ExposureCompensation = -0.05
Lighting.Ambient = Color3.fromRGB(120, 42, 42)
Lighting.OutdoorAmbient = Color3.fromRGB(60, 20, 25)

local v2Bloom = ensureEffect("BloomEffect", "V2Bloom")
v2Bloom.Intensity = 0.55
local v2CC = ensureEffect("ColorCorrectionEffect", "V2ColorCorrection")
v2CC.TintColor = Color3.fromRGB(255, 196, 196)
local v2Dof = ensureEffect("DepthOfFieldEffect", "V2DepthOfField")
v2Dof.Enabled = true
v2Dof.NearIntensity = 0.0

local function setDof(focusDist, inFocusRadius, farIntensity)
	v2Dof.FocusDistance = focusDist
	v2Dof.InFocusRadius = inFocusRadius
	v2Dof.FarIntensity = farIntensity or 0.30
end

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

----------------------------------------------------------------- world + cast (office_v2_zones.json)
local castF = workspace:WaitForChild("Cast")
local officeBase = workspace:FindFirstChild("OfficeBase")
local officeV2 = workspace:FindFirstChild("OfficeV2")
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
if officeBase and officeBase:FindFirstChild("Floor") then table.insert(walk, officeBase.Floor) end
if officeV2 then
	for _, d in ipairs(officeV2:GetDescendants()) do
		if d:IsA("BasePart") and d.Name == "Floor" then table.insert(walk, d) end
	end
end
rpG.FilterDescendantsInstances = walk
local function groundAt(x, z)
	if #walk == 0 then return 0 end
	local r = workspace:Raycast(V(x, 80, z), V(0, -200, 0), rpG)
	return r and r.Position.Y or 0
end

local HIP = {}
for n, m in pairs(C) do
	local h = m:FindFirstChildOfClass("Humanoid")
	HIP[n] = h.HipHeight + m.HumanoidRootPart.Size.Y / 2
end
local function put(n, x, z, yaw)
	C[n]:PivotTo(CFrame.new(x, groundAt(x, z) + HIP[n], z) * CFrame.Angles(0, math.rad(yaw or 0), 0))
end
local function headPos(n) return C[n].Head.Position end

----------------------------------------------------------------- pose_helpers
local ANIM = {
	idle = "rbxassetid://507766388",
	walk = "rbxassetid://913402848",
	point = "rbxassetid://507770453",
	typing = "rbxassetid://507766388",
	sipping_coffee = "rbxassetid://507766388",
	facepalm = "rbxassetid://507766388",
	shocked_recoil = "rbxassetid://507766388",
	pointing = "rbxassetid://507770453",
}
local cache, tracks = {}, {}
local function track(n, key)
	cache[n] = cache[n] or {}
	local id = ANIM[key] or ANIM.idle
	if not cache[n][id] then
		local a = Instance.new("Animation"); a.AnimationId = id
		local h = C[n]:FindFirstChildOfClass("Humanoid")
		local animator = h:FindFirstChildOfClass("Animator")
		if not animator then animator = Instance.new("Animator"); animator.Parent = h end
		local tr = animator:LoadAnimation(a); tr.Looped = true; cache[n][id] = tr
	end
	return cache[n][id]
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
	for n in pairs(C) do track(n, "idle"); track(n, "walk"); track(n, "pointing") end
end

----------------------------------------------------------------- runtime CineFX props
local fx = Instance.new("Folder"); fx.Name = "CineFX"; fx.Parent = workspace
local function burst(pos, n, color, name)
	local p = Instance.new("Part"); p.Name = name; p.Anchored = true; p.CanCollide = false; p.CanQuery = false
	p.Transparency = 1; p.Size = V(1, 1, 1); p.Position = pos; p.Parent = fx
	local e = Instance.new("ParticleEmitter"); e.Rate = 0; e.TimeScale = SPEED; e.LightEmission = 0.9
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(color or RED)
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 0)})
	e.Speed = NumberRange.new(6, 15); e.SpreadAngle = Vector2.new(180, 180); e.Lifetime = NumberRange.new(0.45, 0.95); e.Drag = 4
	e.Parent = p; e:Emit(n or 60); Debris:AddItem(p, 4 / SPEED)
end
local fired = {}
local function once(key, fn) if not fired[key] then fired[key] = true; fn() end end

-- WarningTriangleBeacon BillboardGui
local TRI = {}
local function makeTriangle(n, col)
	local head = C[n]:WaitForChild("Head")
	local bb = Instance.new("BillboardGui"); bb.Name = "WarningTriangleBeacon"; bb.Adornee = head
	bb.Size = UDim2.fromOffset(132, 92); bb.StudsOffset = V(0, 3.0, 0); bb.AlwaysOnTop = true; bb.Parent = head

	local cardF = Instance.new("Frame"); cardF.AnchorPoint = Vector2.new(0.5, 0.5); cardF.Position = UDim2.fromScale(0.5, 0.5)
	cardF.Size = UDim2.fromOffset(96, 70); cardF.BackgroundColor3 = DARK; cardF.BorderSizePixel = 0; cardF.Parent = bb
	Instance.new("UICorner", cardF).CornerRadius = UDim.new(0.25, 0)
	local st = Instance.new("UIStroke"); st.Thickness = 4; st.Color = col; st.Parent = cardF

	local glyph = Instance.new("TextLabel"); glyph.Size = UDim2.fromScale(0.92, 0.48); glyph.Position = UDim2.fromScale(0.04, 0.04)
	glyph.BackgroundTransparency = 1; glyph.Font = Enum.Font.GothamBlack; glyph.TextScaled = true; TextWrapped = true; glyph.TextColor3 = col; glyph.Text = "▲"; glyph.Parent = cardF

	local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.fromScale(0.92, 0.42); lbl.Position = UDim2.fromScale(0.04, 0.52)
	lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.GothamBlack; lbl.TextScaled = true; TextWrapped = true; lbl.TextColor3 = col; lbl.Text = "TUNED"; lbl.Parent = cardF

	TRI[n] = {gui = bb, frame = cardF, stroke = st, glyph = glyph, lbl = lbl, col = col}
end
makeTriangle("Sam", AMBER)
makeTriangle("Leo", AMBER)
makeTriangle("Mia", GREEN)
makeTriangle("Ravi", AMBER)

-- DiscoStrobeBall spinning neon sphere above Sam
local discoBall = Instance.new("Part"); discoBall.Name = "DiscoStrobeBall"; discoBall.Shape = Enum.PartType.Ball
discoBall.Anchored = true; discoBall.CanCollide = false; discoBall.Material = Enum.Material.Neon
discoBall.Size = V(3.4, 3.4, 3.4); discoBall.Color = RED; discoBall.Transparency = 1; discoBall.Parent = fx

-- MutedChannelBadgeProp next to Sam
local mutedBadge = Instance.new("Part"); mutedBadge.Name = "MutedChannelBadgeProp"; mutedBadge.Anchored = true; mutedBadge.CanCollide = false
mutedBadge.Size = V(3.2, 1.5, 0.25); mutedBadge.Position = V(-10, 4.8, -6.5); mutedBadge.Color = DARK
mutedBadge.Material = Enum.Material.Neon; mutedBadge.Transparency = 1; mutedBadge.Parent = fx
local mutedSG = Instance.new("SurfaceGui"); mutedSG.Face = Enum.NormalId.Front; mutedSG.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
mutedSG.PixelsPerStud = 55; mutedSG.Enabled = false; mutedSG.Parent = mutedBadge
local mutedLbl = Instance.new("TextLabel"); mutedLbl.Size = UDim2.fromScale(1, 1); mutedLbl.BackgroundColor3 = Color3.fromRGB(48, 12, 16)
mutedLbl.Font = Enum.Font.GothamBlack; mutedLbl.TextScaled = true; TextWrapped = true; mutedLbl.TextColor3 = RED; mutedLbl.Text = "#ALERTS\nMUTED"; mutedLbl.Parent = mutedSG

-- PaymentDiskGaugeProp in server_room [48, 5.4, -6]
local diskProp = Instance.new("Part"); diskProp.Name = "PaymentDiskGaugeProp"; diskProp.Anchored = true; diskProp.CanCollide = false
diskProp.Size = V(6.0, 4.0, 0.35); diskProp.Position = V(46, 5.4, -6); diskProp.Color = DARK
diskProp.Material = Enum.Material.SmoothPlastic; diskProp.Transparency = 0.08; diskProp.Parent = fx
local diskSG = Instance.new("SurfaceGui"); diskSG.Face = Enum.NormalId.Left; diskSG.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
diskSG.PixelsPerStud = 48; diskSG.Enabled = true; diskSG.Parent = diskProp
local diskLbl = Instance.new("TextLabel"); diskLbl.Size = UDim2.fromScale(1, 1); diskLbl.BackgroundColor3 = Color3.fromRGB(36, 10, 14)
diskLbl.Font = Enum.Font.GothamBlack; diskLbl.TextScaled = true; TextWrapped = true; diskLbl.TextColor3 = AMBER; diskLbl.Text = "PAY_DISK:\n72%"; diskLbl.Parent = diskSG

----------------------------------------------------------------- GUI (9:16 stage + upper-middle end-card safe band)
local gui = Instance.new("ScreenGui"); gui.IgnoreGuiInset = true; gui.ResetOnSpawn = false; gui.DisplayOrder = 10
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; gui.Parent = player.PlayerGui

local flash = Instance.new("Frame"); flash.Size = UDim2.fromScale(1, 1); flash.BackgroundColor3 = RED; flash.BackgroundTransparency = 1
flash.BorderSizePixel = 0; flash.ZIndex = 1; flash.Parent = gui

local card = Instance.new("Frame"); card.Size = UDim2.fromScale(1, 1); card.BackgroundColor3 = Color3.new(0, 0, 0); card.BackgroundTransparency = 1
card.BorderSizePixel = 0; card.ZIndex = 2; card.Parent = gui

local stage = Instance.new("Frame"); stage.AnchorPoint = Vector2.new(0.5, 0.5); stage.Position = UDim2.fromScale(0.5, 0.5)
stage.Size = UDim2.fromScale(1, 1); stage.BackgroundTransparency = 1; stage.ZIndex = 3; stage.Parent = gui
local ar = Instance.new("UIAspectRatioConstraint"); ar.AspectRatio = 9 / 16; ar.Parent = stage

local endLabel = Instance.new("TextLabel")
endLabel.AnchorPoint = Vector2.new(0.5, 0.5); endLabel.Position = UDim2.fromScale(0.5, 0.24); endLabel.Size = UDim2.fromScale(0.88, 0.16)
endLabel.BackgroundTransparency = 1; endLabel.Font = Enum.Font.GothamBlack; endLabel.TextScaled = true; TextWrapped = true
endLabel.TextColor3 = Color3.new(1, 1, 1); endLabel.Text = "FIX NOISY ALERTS, DON'T MUTE."; endLabel.Visible = false; endLabel.Parent = stage

local banner = Instance.new("TextLabel"); banner.AnchorPoint = Vector2.new(0.5, 0); banner.Position = UDim2.fromScale(0.5, 0.08); banner.Size = UDim2.fromScale(0.84, 0.07)
banner.BackgroundColor3 = RED; banner.Font = Enum.Font.GothamBlack; banner.TextScaled = true; TextWrapped = true; banner.TextColor3 = Color3.new(1, 1, 1)
banner.Text = "FATAL ALERT MUTED — DISCO"; banner.Visible = false; banner.Parent = stage
Instance.new("UICorner", banner).CornerRadius = UDim.new(0.2, 0)

local black = Instance.new("Frame"); black.Size = UDim2.fromScale(1, 1); black.BackgroundColor3 = Color3.new(0, 0, 0); black.BorderSizePixel = 0; black.ZIndex = 10; black.Visible = false; black.Parent = gui
local cd = Instance.new("TextLabel"); cd.Size = UDim2.fromScale(1, 0.25); cd.Position = UDim2.fromScale(0, 0.375); cd.BackgroundTransparency = 1; cd.Font = Enum.Font.GothamBlack
cd.TextScaled = true; TextWrapped = true; cd.TextColor3 = Color3.new(1, 1, 1); cd.Text = ""; cd.Parent = black

----------------------------------------------------------------- state (pure function of t)
local function updateTriangles(t)
	local strobe = (math.sin(t * 22) > 0)
	local discoOn = t >= DISCO_BOOM and t < RESTORE_AL
	for _, n in ipairs(ALL) do
		local tr = TRI[n]
		if n == "Sam" then
			if t >= RESTORE_AL then
				tr.stroke.Color = GREEN; tr.glyph.TextColor3 = GREEN; tr.lbl.TextColor3 = GREEN
				tr.glyph.Text = "▲"; tr.lbl.Text = "RESTORED"; tr.frame.Rotation = 0
			elseif discoOn then
				local c = strobe and RED or CYAN
				tr.stroke.Color = c; tr.glyph.TextColor3 = c; tr.lbl.TextColor3 = c
				tr.glyph.Text = "◈"; tr.lbl.Text = "FATAL!"; tr.frame.Rotation = math.sin(t * 15) * 16
			elseif t >= MUTE_CH then
				tr.stroke.Color = AMBER; tr.glyph.TextColor3 = AMBER; tr.lbl.TextColor3 = RED
				tr.glyph.Text = "▲"; tr.lbl.Text = (t >= FAKE_STACK) and "300+ STACK" or "MUTED"
				tr.frame.Rotation = 0
			else
				tr.stroke.Color = AMBER; tr.glyph.TextColor3 = AMBER; tr.lbl.TextColor3 = AMBER
				tr.glyph.Text = "▲"; tr.lbl.Text = "300 NOISY"; tr.frame.Rotation = 0
			end
		elseif n == "Mia" then
			tr.stroke.Color = GREEN; tr.glyph.TextColor3 = GREEN; tr.lbl.TextColor3 = GREEN
			tr.lbl.Text = (t >= RESTORE_AL) and "CLEAN!" or "TUNED"
		else
			tr.stroke.Color = discoOn and RED or tr.col
			tr.glyph.TextColor3 = tr.stroke.Color; tr.lbl.TextColor3 = tr.stroke.Color
			tr.lbl.Text = discoOn and "OUTAGE" or "OK"
		end
	end

	discoBall.Transparency = discoOn and 0.05 or 1
	if discoOn then
		discoBall.Position = headPos("Sam") + V(0, 3.6, 0)
		discoBall.CFrame = CFrame.new(discoBall.Position) * CFrame.Angles(t * 3, t * 6, 0)
		discoBall.Color = strobe and RED or Color3.fromRGB(255, 80, 180)
	end
end

local function events(t)
	updateTriangles(t)

	-- Exact office_v2_zones.json dev_floor cast_slots + Leo sprinting in from pantry [4,0,30]
	put("Sam", -10, -4, 0)
	put("Mia", -10, 6, 180)
	put("Ravi", 10, 6, 180)

	local leoX, leoZ, leoYaw = 10, -4, 0
	if t >= LEO_SPRINT and t < RAVI_POINT then
		local u = smooth((t - LEO_SPRINT) / 2.4)
		leoX = lerp(4, 10, u)
		leoZ = lerp(30, 8, u)
		leoYaw = 0
	elseif t >= RAVI_POINT then
		leoX = 10; leoZ = 8; leoYaw = 180
	end
	put("Leo", leoX, leoZ, leoYaw)

	local mutedOn = t >= MUTE_CH and t < RESTORE_AL
	mutedBadge.Transparency = mutedOn and 0.1 or 1
	mutedSG.Enabled = mutedOn
	mutedLbl.Text = (t >= FAKE_STACK) and "#ALERTS\nMUTED (300+)" or "#ALERTS\nMUTED"

	if t >= RESTORE_AL then
		diskLbl.Text = "PAY_DISK:\nRECOVERED"; diskLbl.TextColor3 = GREEN
	elseif t >= FATAL_MUTED then
		diskLbl.Text = "PAY_DISK 100%\nFATAL MUTED!"; diskLbl.TextColor3 = RED
	elseif t >= DISK_99 then
		diskLbl.Text = "PAY_DISK:\n99% FULL!"; diskLbl.TextColor3 = RED
	else
		diskLbl.Text = "PAY_DISK:\n72% OK"; diskLbl.TextColor3 = AMBER
	end

	local discoFlash = t >= DISCO_BOOM and t < RESTORE_AL
	flash.BackgroundTransparency = discoFlash and (0.68 + 0.24 * math.sin(t * 20) ^ 2) or 1
	banner.Visible = discoFlash
	card.BackgroundTransparency = t >= END_CARD and (1 - 0.88 * easeOut((t - END_CARD) / 0.5)) or 1
	endLabel.Visible = t >= END_CARD
end

----------------------------------------------------------------- 7 SHOTS (exact office_v2_zones.json coordinates + V2DepthOfField)
local shots = {}
local function shot(t0, enter, update) table.insert(shots, {t0 = t0, enter = enter, update = update}) end

-- Shot 1: 01_HOOK (dev_floor.wide [0,7.5,20] -> [0,6.2,14], look_at [0,4.2,-4])
shot(L[1], function()
	play("Sam", "typing"); play("Leo", "idle"); play("Mia", "typing"); play("Ravi", "typing")
end, function(t, lt, d)
	local u = smooth(lt / d)
	cam.FieldOfView = lerp(54, 50, u)
	cam.CFrame = camPath(V(-10, 5.8, 17), V(-10, 5.8, 17), V(-10, 5.3, 6), V(-10, 5.3, 6), u)
	setDof(lerp(22, 17, u), 14, 0.28)
end)

-- Shot 2: 02_RULE (dev_floor.medium_sam [-10,5.2,6] -> [-14,5.0,4], look_at Sam [-10,4.4,-4])
shot(L[4], function()
	play("Sam", "typing")
end, function(t, lt, d)
	local u = smooth(lt / d)
	cam.FieldOfView = lerp(48, 44, u)
	cam.CFrame = camPath(V(-10, 5.2, 6), V(-14, 5.0, 4), V(-10, 4.4, -4), V(-10, 4.6, -4), u)
	setDof(10, 6, 0.36)
end)

-- Shot 3: 03_INCITING (server_room.aisle_push [42,4.8,6] -> rack_closeup [36,4.8,-2], look_at [48,4.6,-6])
shot(L[8], function()
	play("Sam", "idle")
end, function(t, lt, d)
	local u = smooth(lt / d)
	cam.FieldOfView = 46
	cam.CFrame = camPath(V(42, 4.8, 6), V(36, 4.8, -2), V(46, 5.0, -6), V(48, 4.6, -6), u)
	setDof(lerp(12, 8, u), 5, 0.42)
end)

-- Shot 4: 04_ESCALATE_A (Sam triangle explodes -> wide red strobe dev_floor)
shot(L[10], function()
	play("Sam", "shocked_recoil"); play("Mia", "facepalm"); play("Ravi", "facepalm")
end, function(t, lt, d)
	local u = smooth(lt / d)
	local sp = headPos("Sam")
	local amp = 0.3 * (1 - smooth(lt / 0.7))
	cam.FieldOfView = 52
	cam.CFrame = shake(camPath(V(-10, 5.2, 6), V(-10, 5.8, 17), sp + V(0, 1.4, 0), V(-10, 5.3, 6), u), amp, t)
	setDof(lerp(11, 20, u), 8, 0.32)
	if t >= DISCO_BOOM then once("disco_boom", function() burst(sp + V(0, 3.2, 0), 75, RED, "DiscoExplodeBurst") end) end
end)

-- Shot 5: 04_ESCALATE_B (Leo sprinting from pantry waving phone)
shot(L[12], function()
	play("Leo", "walk")
end, function(t, lt, d)
	local u = smooth(lt / d)
	local lp = headPos("Leo")
	cam.FieldOfView = 50
	cam.CFrame = camPath(V(10, 4.8, 18), V(6, 5.0, 12), lp + V(0, 0.5, 0), lp + V(0, 0.6, 0), u)
	setDof(12, 7, 0.34)
end)

-- Shot 6: 05_CLIMAX (Sam yelling -> Ravi pointing at MutedChannelBadgeProp -> Mia restoring alerts)
shot(L[13], function()
	play("Sam", "shocked_recoil"); play("Ravi", "pointing"); play("Mia", "typing")
end, function(t, lt, d)
	local u = smooth(lt / d)
	cam.FieldOfView = 46
	cam.CFrame = camPath(V(-10, 5.2, 6), V(-4, 5.0, 4), V(-10, 4.4, -4), headPos("Mia") + V(0, 0.8, 0), u * 0.45)
	setDof(9, 6, 0.40)
	if t >= RESTORE_AL then once("restore_al", function() burst(headPos("Sam") + V(0, 3.0, 0), 55, GREEN, "AlertRestoreBurst") end) end
end)

-- Shot 7: 06_ENDCARD (dev_floor.wide centered lockoff, upper-middle safe band)
shot(L[16], function()
	for _, n in ipairs(ALL) do play(n, "idle") end
end, function(t, lt, d)
	local u = smooth(lt / d)
	cam.FieldOfView = 54
	cam.CFrame = camPath(V(-10, 5.8, 17), V(0, 8.2, 22), V(-10, 5.3, 6), V(-10, 5.3, 6), u)
	setDof(24, 16, 0.30)
end)

----------------------------------------------------------------- main loop
table.sort(shots, function(a, b) return a.t0 < b.t0 end)
cam.CameraType = Enum.CameraType.Scriptable
cam.FieldOfView = 54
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
	local d = math.max(0.05, (shots[i + 1] and shots[i + 1].t0 or END_T) - s.t0)
	s.update(t, t - s.t0, d)
end)
