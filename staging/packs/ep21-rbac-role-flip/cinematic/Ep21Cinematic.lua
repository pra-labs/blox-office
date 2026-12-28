-- Ep21 "Everyone Is Admin" cinematic (v2 — OfficeV2 enclosed zones + V2DepthOfField)
-- Primary zone: dev_floor | Secondary zone: conference_room | Lighting preset: normal
-- Pure function of t = voiceover seconds. Workspace attributes: CineStartAt, Countdown, CineSpeed.
-- Timings: line starts & END_T from staging-packs/ep21-rbac-role-flip/preview/vo_timing.json.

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
local END_T = 53.05

-- Line starts (VO seconds, 16 locked lines)
local L = {0.00, 3.22, 6.64, 9.58, 13.02, 16.72, 20.02, 23.32, 26.76, 30.58, 34.20, 37.98, 41.02, 44.70, 47.54, 50.82}
local SIGNUP_EDIT = L[6]    -- "Before release, Leo updates the new signup handler."
local DEFAULT_ADMIN = L[7]  -- "Missing roles default to admin instead of guest."
local GOLD_FLIP = L[9]      -- "Instantly, ten thousand gray tags turn blinding gold."
local ROYAL_CROWNS = L[10]  -- "Giant royal admin crowns float across the monitor wall."
local DELETE_DB = L[11]     -- "Brand-new trial signups discover the Delete Database button."
local RAVI_FORK = L[12]     -- "Ravi drops his fork inside the office pantry."
local CAT_ADMIN = L[13]     -- "Why is an intern's cat a superadmin? Sam yells."
local FREEZE_SIGNUP = L[15] -- "Mia freezes signups before anyone clicks nuke."
local END_CARD = L[16]      -- "Default fallbacks should never grant crowns."

local GRAY = Color3.fromRGB(130, 136, 148)
local GOLD = Color3.fromRGB(255, 215, 50)
local TEAL = Color3.fromRGB(40, 200, 200)
local CYAN = Color3.fromRGB(85, 230, 255)
local RED = Color3.fromRGB(235, 45, 58)
local DARK = Color3.fromRGB(28, 30, 38)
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

----------------------------------------------------------------- v2 lighting preset ("normal") + V2DepthOfField
pcall(function() Lighting.Technology = Enum.Technology.Future end)Lighting.ClockTime = 14.5
Lighting.Brightness = 2.4
Lighting.ExposureCompensation = 0.1
Lighting.Ambient = Color3.fromRGB(90, 96, 110)
Lighting.OutdoorAmbient = Color3.fromRGB(110, 120, 140)

local bloom = Lighting:FindFirstChild("V2Bloom") or Instance.new("BloomEffect", Lighting)
bloom.Name = "V2Bloom"; bloom.Intensity = 0.25; bloom.Size = 24; bloom.Threshold = 1.6

local cc = Lighting:FindFirstChild("V2ColorCorrection") or Instance.new("ColorCorrectionEffect", Lighting)
cc.Name = "V2ColorCorrection"; cc.TintColor = Color3.fromRGB(255, 252, 246)

local dof = Lighting:FindFirstChild("V2DepthOfField")
if not dof then
	dof = Instance.new("DepthOfFieldEffect")
	dof.Name = "V2DepthOfField"
	dof.Parent = Lighting
end
dof.Enabled = true
dof.FocusDistance = 14
dof.InFocusRadius = 12
dof.FarIntensity = 0.22
dof.NearIntensity = 0.0

local function setDof(targetPos, radius, farInt, nearInt)
	local dist = math.clamp((cam.CFrame.Position - targetPos).Magnitude, 3, 90)
	dof.FocusDistance = lerp(dof.FocusDistance, dist, 0.28)
	dof.InFocusRadius = lerp(dof.InFocusRadius, radius or 10, 0.25)
	dof.FarIntensity = lerp(dof.FarIntensity, farInt or 0.22, 0.25)
	dof.NearIntensity = lerp(dof.NearIntensity, nearInt or 0.0, 0.25)
end

----------------------------------------------------------------- world + cast (OfficeV2 zones)
local castF = workspace:WaitForChild("Cast")
local officeV2 = workspace:FindFirstChild("OfficeV2")
local officeBase = workspace:FindFirstChild("OfficeBase")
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
for _, root in ipairs({officeV2, officeBase}) do
	if root then
		pcall(function()
			for _, d in ipairs(root:GetDescendants()) do
				if d.Name == "BugCounter" then d:Destroy() end
			end
		end)
	end
end

local rpG = RaycastParams.new(); rpG.FilterType = Enum.RaycastFilterType.Include
local walk = {}
for _, root in ipairs({officeV2, officeBase}) do
	if root then
		for _, d in ipairs(root:GetDescendants()) do
			if d:IsA("BasePart") and d.Name == "Floor" then
				table.insert(walk, d)
			end
		end
	end
end
rpG.FilterDescendantsInstances = walk
local function groundAt(x, z)
	local r = workspace:Raycast(V(x, 12, z), V(0, -40, 0), rpG)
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

----------------------------------------------------------------- animation (v2 pose_helpers)
local ANIM = {
	idle = "rbxassetid://507766388",
	walk = "rbxassetid://913402848",
	pointing = "rbxassetid://507770453",
	typing = "rbxassetid://2506281703",
	sipping_coffee = "rbxassetid://507770239",
	facepalm = "rbxassetid://507770677",
	shocked_recoil = "rbxassetid://507770818",
}
local cache, tracks = {}, {}
local function track(n, key)
	cache[n] = cache[n] or {}
	if not cache[n][key] then
		local ok, tr = pcall(function()
			local a = Instance.new("Animation"); a.AnimationId = ANIM[key] or ANIM.idle
			local h = C[n]:FindFirstChildOfClass("Humanoid")
			local animator = h:FindFirstChildOfClass("Animator") or Instance.new("Animator", h)
			local t = animator:LoadAnimation(a); t.Looped = true
			return t
		end)
		if ok then cache[n][key] = tr end
	end
	return cache[n][key]
end
local function play(n, key, speed)
	key = ANIM[key] and key or "idle"
	local cur = tracks[n]
	if cur and cur.key == key then return end
	if cur and cur.tr then pcall(function() cur.tr:Stop(0.15) end) end
	local tr = track(n, key)
	if tr then
		pcall(function() tr:Play(0.15); tr:AdjustSpeed((speed or 1) * SPEED) end)
		tracks[n] = {key = key, tr = tr}
	end
end
do
	for n in pairs(C) do for k in pairs(ANIM) do track(n, k) end end
end

----------------------------------------------------------------- fx (runtime Workspace.CineFX)
local oldFx = workspace:FindFirstChild("CineFX")
if oldFx then oldFx:Destroy() end
local fx = Instance.new("Folder"); fx.Name = "CineFX"; fx.Parent = workspace

local function burst(pos, n, color, name)
	local p = Instance.new("Part"); p.Name = name or "RoleBurst"; p.Anchored = true; p.CanCollide = false; p.CanQuery = false
	p.Transparency = 1; p.Size = V(1, 1, 1); p.Position = pos; p.Parent = fx
	local e = Instance.new("ParticleEmitter"); e.Rate = 0; e.TimeScale = SPEED; e.LightEmission = 0.85
	e.Texture = "rbxasset://textures/particles/sparkles_main.dds"; e.Color = ColorSequence.new(color or GOLD)
	e.Size = NumberSequence.new({NumberSequenceKeypoint.new(0, 0.4), NumberSequenceKeypoint.new(1, 0)})
	e.Speed = NumberRange.new(5, 12); e.SpreadAngle = Vector2.new(180, 180); e.Lifetime = NumberRange.new(0.45, 0.95); e.Drag = 4
	e.Parent = p; e:Emit(n or 45); Debris:AddItem(p, 4 / SPEED)
end
local fired = {}
local function once(key, fn) if not fired[key] then fired[key] = true; fn() end end

----------------------------------------------------------------- overhead role badge BillboardGuis
local BADGE = {}
local function makeRoleBadge(n, col, text)
	local head = C[n]:WaitForChild("Head")
	local old = head:FindFirstChild("RoleBadge"); if old then old:Destroy() end
	local bb = Instance.new("BillboardGui"); bb.Name = "RoleBadge"; bb.Adornee = head; bb.Size = UDim2.fromOffset(156, 68)
	bb.StudsOffset = V(0, 2.9, 0); bb.AlwaysOnTop = true; bb.Parent = head

	local tag = Instance.new("Frame"); tag.AnchorPoint = Vector2.new(0.5, 0.5); tag.Position = UDim2.fromScale(0.5, 0.55)
	tag.Size = UDim2.fromScale(0.92, 0.72); tag.BackgroundColor3 = DARK; tag.BackgroundTransparency = 0.15; tag.BorderSizePixel = 0; tag.Parent = bb
	Instance.new("UICorner", tag).CornerRadius = UDim.new(0.28, 0)
	local st = Instance.new("UIStroke"); st.Thickness = 5; st.Color = col; st.Parent = tag

	local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.fromScale(0.92, 0.78); lbl.Position = UDim2.fromScale(0.04, 0.11)
	lbl.BackgroundTransparency = 1; lbl.Font = Enum.Font.GothamBlack; lbl.TextScaled = true; lbl.TextColor3 = col
	lbl.Text = text; lbl.Parent = tag

	BADGE[n] = {gui = bb, tag = tag, stroke = st, lbl = lbl, baseCol = col, baseText = text}
end
makeRoleBadge("Sam", GOLD, "LOCKED: ADMIN")
makeRoleBadge("Leo", GRAY, "GUEST")
makeRoleBadge("Mia", TEAL, "TESTER")
makeRoleBadge("Ravi", GRAY, "GUEST")

----------------------------------------------------------------- runtime CineFX 3D props (OfficeV2 coords)
local CROWNS = {}
for i = 1, 6 do
	local m = Instance.new("Model"); m.Name = "FloatingCrown_" .. i; m.Parent = fx
	local base = Instance.new("Part"); base.Name = "CrownBand"; base.Anchored = true; base.CanCollide = false; base.CanQuery = false
	base.Size = V(2.8, 1.0, 2.8); base.Material = Enum.Material.Neon; base.Color = GOLD; base.Transparency = 1; base.Parent = m
	local spire = Instance.new("Part"); spire.Name = "CrownSpire"; spire.Anchored = true; spire.CanCollide = false; spire.CanQuery = false
	spire.Size = V(1.6, 1.2, 1.6); spire.Material = Enum.Material.Neon; spire.Color = Color3.fromRGB(255, 240, 140)
	spire.Transparency = 1; spire.Parent = m
	local cbb = Instance.new("BillboardGui"); cbb.Adornee = base; cbb.Size = UDim2.fromOffset(140, 48)
	cbb.StudsOffset = V(0, 1.8, 0); cbb.AlwaysOnTop = true; cbb.Enabled = false; cbb.Parent = base
	local ctxt = Instance.new("TextLabel"); ctxt.Size = UDim2.fromScale(1, 1); ctxt.BackgroundColor3 = Color3.fromRGB(48, 36, 8)
	ctxt.Font = Enum.Font.GothamBlack; ctxt.TextScaled = true; ctxt.TextColor3 = GOLD; ctxt.Text = "SUPERUSER"; ctxt.Parent = cbb
	Instance.new("UICorner", ctxt).CornerRadius = UDim.new(0.25, 0)
	-- Spread across dev_floor monitor wall (-14..14, Z=-12..-9)
	CROWNS[i] = {model = m, base = base, spire = spire, bb = cbb, x = lerp(-14, 14, (i - 1) / 5), z = -12 + (i % 2) * 3}
end

local forkProp = Instance.new("Part"); forkProp.Name = "PantryForkProp"; forkProp.Anchored = true; forkProp.CanCollide = false
forkProp.Size = V(0.25, 1.1, 0.25); forkProp.Material = Enum.Material.Metal; forkProp.Color = Color3.fromRGB(210, 215, 225)
forkProp.Position = V(6.6, 3.8, 35.5); forkProp.Transparency = 1; forkProp.Parent = fx

local catProp = Instance.new("Part"); catProp.Name = "CatAdminBadgeProp"; catProp.Anchored = true; catProp.CanCollide = false
catProp.Size = V(1.6, 1.2, 1.4); catProp.Material = Enum.Material.Neon; catProp.Color = GOLD
catProp.Position = V(-45, 3.6, -5); catProp.Transparency = 1; catProp.Parent = fx
local catBB = Instance.new("BillboardGui"); catBB.Adornee = catProp; catBB.Size = UDim2.fromOffset(170, 54)
catBB.StudsOffset = V(0, 1.6, 0); catBB.AlwaysOnTop = true; catBB.Enabled = false; catBB.Parent = catProp
local catTxt = Instance.new("TextLabel"); catTxt.Size = UDim2.fromScale(1, 1); catTxt.BackgroundColor3 = Color3.fromRGB(48, 32, 8)
catTxt.Font = Enum.Font.GothamBlack; catTxt.TextScaled = true; catTxt.TextColor3 = GOLD; catTxt.Text = "INTERN CAT: SUPERADMIN"
catTxt.Parent = catBB; Instance.new("UICorner", catTxt).CornerRadius = UDim.new(0.2, 0)

----------------------------------------------------------------- office props & monitor wall
local LEO_CUBE = workspace:FindFirstChild("Cubicle_Leo", true)
local SCREEN = LEO_CUBE and LEO_CUBE:FindFirstChild("MonScreen", true)
local LEO_GUIS = {}
if SCREEN then
	for _, face in ipairs({Enum.NormalId.Front, Enum.NormalId.Back}) do
		local sg = Instance.new("SurfaceGui"); sg.Face = face; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 60; sg.Enabled = false; sg.Parent = SCREEN
		local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundColor3 = Color3.fromRGB(24, 24, 34); t.Font = Enum.Font.GothamBlack
		t.TextScaled = true; t.TextColor3 = GRAY; t.Text = "role = role ? role : 'guest'"; t.Parent = sg
		table.insert(LEO_GUIS, {sg = sg, lbl = t})
	end
end

local STATUS, STATUS_COL, WALL_GUIS = {}, {}, {}
for i = 1, 4 do
	local s = workspace:FindFirstChild("StatusScreen" .. i, true)
	if s and s:IsA("BasePart") then
		table.insert(STATUS, s); STATUS_COL[s] = s.Color
		local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Front; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 50; sg.Enabled = false; sg.Parent = s
		local t = Instance.new("TextLabel"); t.Size = UDim2.fromScale(1, 1); t.BackgroundColor3 = Color3.fromRGB(48, 34, 8); t.Font = Enum.Font.GothamBlack
		t.TextScaled = true; t.TextColor3 = GOLD; t.Text = "10,000 SUPERADMINS"; t.Parent = sg
		table.insert(WALL_GUIS, {sg = sg, lbl = t})
	end
end

local wallFallback = Instance.new("Part"); wallFallback.Name = "DeleteDbWallProp"; wallFallback.Anchored = true; wallFallback.CanCollide = false
wallFallback.Size = V(14, 5.5, 0.4); wallFallback.Position = V(0, 7.2, -16); wallFallback.Color = GOLD; wallFallback.Material = Enum.Material.Neon
wallFallback.Transparency = 1; wallFallback.Parent = fx
local wallSG = Instance.new("SurfaceGui"); wallSG.Face = Enum.NormalId.Front; wallSG.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; wallSG.PixelsPerStud = 45; wallSG.Enabled = false; wallSG.Parent = wallFallback
local wallLbl = Instance.new("TextLabel"); wallLbl.Size = UDim2.fromScale(1, 1); wallLbl.BackgroundColor3 = Color3.fromRGB(46, 30, 8); wallLbl.Font = Enum.Font.GothamBlack
wallLbl.TextScaled = true; wallLbl.TextColor3 = GOLD; wallLbl.Text = "10,000 SUPERADMINS  |  DELETE DB"; wallLbl.Parent = wallSG

----------------------------------------------------------------- GUI (9:16 stage, upper-middle end-card safe band)
local gui = Instance.new("ScreenGui"); gui.IgnoreGuiInset = true; gui.ResetOnSpawn = false; gui.DisplayOrder = 10
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; gui.Parent = player.PlayerGui

local flash = Instance.new("Frame"); flash.Size = UDim2.fromScale(1, 1); flash.BackgroundColor3 = GOLD; flash.BackgroundTransparency = 1
flash.BorderSizePixel = 0; flash.ZIndex = 1; flash.Parent = gui

local card = Instance.new("Frame"); card.Size = UDim2.fromScale(1, 1); card.BackgroundColor3 = Color3.new(0, 0, 0); card.BackgroundTransparency = 1
card.BorderSizePixel = 0; card.ZIndex = 2; card.Parent = gui

local stage = Instance.new("Frame"); stage.AnchorPoint = Vector2.new(0.5, 0.5); stage.Position = UDim2.fromScale(0.5, 0.5)
stage.Size = UDim2.fromScale(1, 1); stage.BackgroundTransparency = 1; stage.ZIndex = 3; stage.Parent = gui
local ar = Instance.new("UIAspectRatioConstraint"); ar.AspectRatio = 9 / 16; ar.Parent = stage

local endLabel = Instance.new("TextLabel"); endLabel.Size = UDim2.fromScale(0.90, 0.20); endLabel.Position = UDim2.fromScale(0.05, 0.20); endLabel.BackgroundTransparency = 1
endLabel.Font = Enum.Font.GothamBlack; endLabel.TextScaled = true; endLabel.TextWrapped = true; endLabel.TextColor3 = Color3.new(1, 1, 1)
endLabel.Text = "DEFAULT FALLBACKS SHOULD NEVER GRANT CROWNS."; endLabel.Visible = false; endLabel.Parent = stage

local banner = Instance.new("TextLabel"); banner.AnchorPoint = Vector2.new(0.5, 0); banner.Position = UDim2.fromScale(0.5, 0.08); banner.Size = UDim2.fromScale(0.84, 0.07)
banner.BackgroundColor3 = GOLD; banner.Font = Enum.Font.GothamBlack; banner.TextScaled = true; banner.TextColor3 = Color3.fromRGB(25, 20, 10)
banner.Text = "10,000 SUPERADMINS"; banner.Visible = false; banner.Parent = stage
Instance.new("UICorner", banner).CornerRadius = UDim.new(0.2, 0)

local badge = Instance.new("TextLabel"); badge.AnchorPoint = Vector2.new(0.5, 0.5); badge.Position = UDim2.fromScale(0.5, 0.22); badge.Size = UDim2.fromScale(0.76, 0.075)
badge.BackgroundColor3 = RED; badge.Font = Enum.Font.GothamBlack; badge.TextScaled = true; badge.TextColor3 = Color3.new(1, 1, 1)
badge.Text = "[ DELETE DATABASE ] UNLOCKED"; badge.Visible = false; badge.Parent = stage
Instance.new("UICorner", badge).CornerRadius = UDim.new(0.2, 0)

local black = Instance.new("Frame"); black.Size = UDim2.fromScale(1, 1); black.BackgroundColor3 = Color3.new(0, 0, 0); black.BorderSizePixel = 0; black.ZIndex = 10; black.Visible = false; black.Parent = gui
local cd = Instance.new("TextLabel"); cd.Size = UDim2.fromScale(1, 0.25); cd.Position = UDim2.fromScale(0, 0.375); cd.BackgroundTransparency = 1; cd.Font = Enum.Font.GothamBlack
cd.TextScaled = true; cd.TextColor3 = Color3.new(1, 1, 1); cd.Text = ""; cd.Parent = black

----------------------------------------------------------------- state (pure functions of t)
local function badgeState(t)
	local flipped = t >= GOLD_FLIP and t < FREEZE_SIGNUP
	local frozen = t >= FREEZE_SIGNUP
	for _, n in ipairs(ALL) do
		local b = BADGE[n]
		b.gui.Enabled = t < END_CARD
		if frozen then
			b.stroke.Color = CYAN
			b.lbl.TextColor3 = CYAN
			b.lbl.Text = (n == "Sam") and "ADMIN" or "SIGNUPS FROZEN"
			b.gui.StudsOffset = V(0, 2.9, 0)
		elseif flipped then
			b.stroke.Color = GOLD
			b.lbl.TextColor3 = GOLD
			b.lbl.Text = "CROWN: SUPERUSER"
			b.gui.StudsOffset = V(0, 3.1 + math.sin(t * 7) * 0.14, 0)
		else
			b.stroke.Color = b.baseCol
			b.lbl.TextColor3 = b.baseCol
			b.lbl.Text = b.baseText
			b.gui.StudsOffset = V(0, 2.9, 0)
		end
	end

	local crownsOn = t >= ROYAL_CROWNS and t < FREEZE_SIGNUP
	for i, cr in ipairs(CROWNS) do
		local y = 7.6 + math.sin(t * 2.5 + i) * 0.45
		local cf = CFrame.new(cr.x, y, cr.z) * CFrame.Angles(0, t * (i % 2 == 0 and 1.1 or -1.1), 0)
		cr.base.CFrame = cf
		cr.spire.CFrame = cf * CFrame.new(0, 1.0, 0)
		cr.base.Transparency = crownsOn and 0.15 or 1
		cr.spire.Transparency = crownsOn and 0.15 or 1
		cr.bb.Enabled = crownsOn
	end
end

local function events(t)
	badgeState(t)
	-- Exact office_v2_zones.json cast_slots: Sam in conference_room; Leo, Mia, Ravi in dev_floor (Ravi moves to pantry slot on L12)
	put("Sam", -42, -2, 0)
	put("Leo", 10, -4, 0)
	put("Mia", -10, 6, 180)
	if t >= RAVI_FORK and t < CAT_ADMIN then
		put("Ravi", 6, 36, 180)
	else
		put("Ravi", 10, 6, 180)
	end

	-- Poses synced to narration
	if t >= FREEZE_SIGNUP then
		play("Mia", "pointing")
		play("Leo", "facepalm")
		play("Sam", "idle")
		play("Ravi", "idle")
	elseif t >= CAT_ADMIN then
		play("Sam", "pointing")
		play("Leo", "facepalm")
		play("Mia", "typing")
		play("Ravi", "shocked_recoil")
	elseif t >= GOLD_FLIP then
		play("Leo", "shocked_recoil")
		play("Sam", "shocked_recoil")
		play("Mia", "typing")
		play("Ravi", "shocked_recoil")
	elseif t >= L[8] then
		play("Leo", "pointing")
		play("Sam", "idle")
		play("Mia", "typing")
		play("Ravi", "idle")
	else
		play("Leo", "typing")
		play("Mia", "typing")
		play("Sam", "idle")
		play("Ravi", "idle")
	end

	if t >= GOLD_FLIP then once("crown_explode", function() burst(headPos("Leo") + V(0, 3, 0), 60, GOLD, "CrownExplosionBurst") end) end
	if t >= FREEZE_SIGNUP then once("freeze_signup", function() burst(headPos("Mia") + V(0, 2.8, 0), 50, CYAN, "SignupFreezeBurst") end) end

	for _, item in ipairs(LEO_GUIS) do
		item.sg.Enabled = t >= SIGNUP_EDIT and t < END_CARD
		if t >= FREEZE_SIGNUP then
			item.lbl.Text = "SIGNUPS FROZEN\nFALLBACK: GUEST"
			item.lbl.TextColor3 = CYAN
		elseif t >= DEFAULT_ADMIN then
			item.lbl.Text = "role = role ?? 'admin'"
			item.lbl.TextColor3 = GOLD
		else
			item.lbl.Text = "signupHandler.lua"
			item.lbl.TextColor3 = TEAL
		end
	end

	-- Pantry fork drops at L12 in pantry zone
	local dropU = t >= RAVI_FORK and clamp01((t - RAVI_FORK) / 0.45) or 0
	local floorY = groundAt(6.6, 35.5) + 0.15
	local forkOn = t >= RAVI_FORK and t < END_CARD
	forkProp.Transparency = forkOn and 0 or 1
	forkProp.CFrame = CFrame.new(6.6, lerp(4.0, floorY, dropU * dropU), 35.5) * CFrame.Angles(math.rad(lerp(0, 82, dropU)), 0, math.rad(lerp(0, 45, dropU)))

	-- Intern's cat superadmin badge near Sam in conference_room
	local catOn = t >= CAT_ADMIN and t < END_CARD
	catProp.Transparency = catOn and 0.15 or 1
	catBB.Enabled = catOn

	local wallAlert = t >= ROYAL_CROWNS and t < FREEZE_SIGNUP
	for _, s in ipairs(STATUS) do s.Color = wallAlert and GOLD or (t >= FREEZE_SIGNUP and TEAL or STATUS_COL[s]) end
	for _, w in ipairs(WALL_GUIS) do
		w.sg.Enabled = t >= ROYAL_CROWNS and t < END_CARD
		if t >= FREEZE_SIGNUP then
			w.lbl.Text = "SIGNUPS FROZEN"
			w.lbl.TextColor3 = CYAN
		elseif t >= DELETE_DB then
			w.lbl.Text = "TRIAL SIGNUP:\n[DELETE DATABASE]"
			w.lbl.TextColor3 = RED
		else
			w.lbl.Text = "10,000 SUPERADMINS"
			w.lbl.TextColor3 = GOLD
		end
	end
	wallFallback.Transparency = (#STATUS == 0 and t >= ROYAL_CROWNS and t < END_CARD) and 0.18 or 1
	wallSG.Enabled = (#STATUS == 0 and t >= ROYAL_CROWNS and t < END_CARD)
	wallLbl.Text = t >= FREEZE_SIGNUP and "SIGNUPS FROZEN" or "10,000 SUPERADMINS  |  DELETE DB"

	flash.BackgroundTransparency = (t >= GOLD_FLIP and t < GOLD_FLIP + 1.4) and (0.45 + 0.45 * smooth((t - GOLD_FLIP) / 1.4)) or 1
	banner.Visible = t >= GOLD_FLIP and t < END_CARD
	banner.Text = t >= FREEZE_SIGNUP and "SIGNUPS FROZEN" or "10,000 SUPERADMINS"
	banner.BackgroundColor3 = t >= FREEZE_SIGNUP and TEAL or GOLD
	banner.TextColor3 = t >= FREEZE_SIGNUP and Color3.new(1, 1, 1) or Color3.fromRGB(25, 20, 10)

	badge.Visible = t >= DELETE_DB and t < END_CARD
	badge.Text = t >= FREEZE_SIGNUP and "NUKE PREVENTED" or "[ DELETE DATABASE ] UNLOCKED"
	badge.BackgroundColor3 = t >= FREEZE_SIGNUP and Color3.fromRGB(16, 48, 52) or RED
	badge.TextColor3 = t >= FREEZE_SIGNUP and CYAN or Color3.new(1, 1, 1)

	card.BackgroundTransparency = t >= END_CARD and (1 - 0.88 * easeOut((t - END_CARD) / 0.5)) or 1
	endLabel.Visible = t >= END_CARD
end

----------------------------------------------------------------- 8 TIGHT 9:16 SHOTS (office_v2_zones.json anchors + V2DepthOfField)
local shots = {}
local function shot(t0, enter, update) table.insert(shots, {t0 = t0, enter = enter, update = update}) end
local function noop() end

-- 01_HOOK: dev_floor.wide -> push-in
shot(L[1], noop, function(t, lt, d)
	cam.FieldOfView = 54
	cam.CFrame = camPath(V(0, 6.2, 14), V(0, 6.2, 13), V(0, 4.2, -4), V(0, 4.2, -4), smooth(lt / d))
	setDof(V(0, 4.2, -4), 16, 0.18, 0)
end)

-- 02_RULE (9.55): conference_room.wide -> medium_presenter (Sam guarding locked admin crown behind glass)
shot(9.55, noop, function(t, lt, d)
	cam.FieldOfView = 46
	cam.CFrame = camPath(V(-32, 6.2, 10), V(-35, 5.2, 4), V(-44, 4.2, -2), V(-42, 4.5, -2), smooth(lt / d))
	setDof(headPos("Sam"), 8, 0.28, 0)
end)

-- 03_INCITING (19.10): dev_floor.medium_leo tight push-in
shot(19.10, noop, function(t, lt, d)
	cam.FieldOfView = 44
	cam.CFrame = camPath(V(10, 5.2, 6), V(12.5, 4.8, 2), V(10, 4.2, -6), V(10, 4.4, -4), smooth(lt / d))
	setDof(headPos("Leo"), 6, 0.34, 0)
end)

-- 04_CROWN_FLIP (26.76): whip pull-back + trauma shake as 10,000 crowns explode
shot(GOLD_FLIP, noop, function(t, lt, d)
	local amp = 0.24 * (1 - smooth(lt / 0.9))
	cam.FieldOfView = 56
	cam.CFrame = shake(camPath(V(10, 5.2, 6), V(0, 6.2, 14), headPos("Leo") + V(0, 1.5, 0), V(0, 6.0, -8), smooth(lt / d)), amp, t)
	setDof(V(0, 6.0, -8), 10, 0.25, 0)
end)

-- 05_ESCALATE (30.77): dev_floor.closeup_monitor -> DeleteDbWallProp + floating crowns
shot(30.77, noop, function(t, lt, d)
	cam.FieldOfView = 52
	cam.CFrame = camPath(V(0, 4.8, -1), V(0, 5.6, 5), V(0, 4.6, -12), V(0, 7.2, -16), smooth(lt / d))
	setDof(wallFallback.Position, 12, 0.24, 0)
end)

-- 06_CLIMAX (41.38): conference_room.over_shoulder framing Sam + CatAdminBadgeProp
shot(41.38, noop, function(t, lt, d)
	cam.FieldOfView = 46
	cam.CFrame = camPath(V(-33, 5.0, -4), V(-35, 5.2, 4), V(-48, 4.4, -8), headPos("Sam") + V(-1.5, 0.4, -1.5), smooth(lt / d))
	setDof(headPos("Sam"), 6, 0.36, 0)
end)

-- 07_RESOLVE (47.54): dev_floor.medium_sam framing Mia freezing signups
shot(FREEZE_SIGNUP, noop, function(t, lt, d)
	cam.FieldOfView = 46
	cam.CFrame = camPath(V(-10, 5.2, 14), V(-10, 5.0, 11), headPos("Mia"), headPos("Mia") + V(0, 0.4, 0), smooth(lt / d))
	setDof(headPos("Mia"), 7, 0.32, 0)
end)

-- 08_ENDCARD (50.45): dev_floor.wide lockoff with upper-middle end card
shot(50.45, noop, function(t, lt, d)
	cam.FieldOfView = 54
	cam.CFrame = camPath(V(0, 6.2, 14), V(0, 7.8, 22), V(0, 4.2, -4), V(0, 4.2, -4), smooth(lt / d))
	setDof(V(0, 4.2, -4), 12, 0.38, 0)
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
	local d = (shots[i + 1] and shots[i + 1].t0 or END_T) - s.t0
	s.update(t, t - s.t0, d)
end)
