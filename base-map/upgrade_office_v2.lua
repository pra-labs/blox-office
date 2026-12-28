-- upgrade_office_v2.lua
-- Run ONCE in Roblox Studio (Edit mode) on a clone of office_base.rbxl.
-- Save result as base-map/office_base_v2.rbxl. Does NOT modify office_base.rbxl.

local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

-- Refuse to run on a hand-dressed place: the rebuild below would delete its props.
local existing = Workspace:FindFirstChild("OfficeV2")
assert(not (existing and existing:FindFirstChild("Props")), "[OfficeV2] Workspace.OfficeV2.Props exists; this script would wipe it.")

-- 0. Remove legacy v1 OfficeBase and hide SpawnLocation
local oldV1 = Workspace:FindFirstChild("OfficeBase")
if oldV1 then oldV1:Destroy() end
local spawn = Workspace:FindFirstChildWhichIsA("SpawnLocation", true)
if spawn then
	spawn.Transparency = 1
	spawn.CanCollide = false
	local dec = spawn:FindFirstChildWhichIsA("Decal")
	if dec then dec:Destroy() end
end

-- 1. Lighting & Post-FX ("normal" preset from office_v2_zones.json; cinematics set their own moods)
if not pcall(function() Lighting.Technology = Enum.Technology.Future end) then
	warn("[OfficeV2] Lighting.Technology is not scriptable here; set it to Future in Properties.")
end
Lighting.ClockTime = 14.5
Lighting.Brightness = 2.4
Lighting.ExposureCompensation = 0.1
Lighting.Ambient = Color3.fromRGB(90, 96, 110)
Lighting.OutdoorAmbient = Color3.fromRGB(110, 120, 140)
Lighting.EnvironmentDiffuseScale = 0.65
Lighting.EnvironmentSpecularScale = 0.5

local function ensureEffect(className, name)
	local ex = Lighting:FindFirstChild(name)
	if not ex then
		ex = Instance.new(className)
		ex.Name = name
		ex.Parent = Lighting
	end
	return ex
end

local atm = ensureEffect("Atmosphere", "V2Atmosphere")
atm.Density = 0.18
atm.Color = Color3.fromRGB(205, 220, 240)

local bloom = ensureEffect("BloomEffect", "V2Bloom")
bloom.Intensity = 0.25
bloom.Size = 24
bloom.Threshold = 1.6

local cc = ensureEffect("ColorCorrectionEffect", "V2ColorCorrection")
cc.Brightness = 0
cc.Contrast = 0.08
cc.Saturation = 0
cc.TintColor = Color3.fromRGB(255, 252, 246)

local dof = ensureEffect("DepthOfFieldEffect", "V2DepthOfField")
dof.Enabled = true
dof.FocusDistance = 14
dof.InFocusRadius = 10
dof.FarIntensity = 0.22
dof.NearIntensity = 0.0

-- 2. Root container for v2 enclosed architecture
local oldV2 = Workspace:FindFirstChild("OfficeV2")
if oldV2 then oldV2:Destroy() end
local v2 = Instance.new("Folder"); v2.Name = "OfficeV2"; v2.Parent = Workspace

local function makePart(parent, name, size, pos, color, material, transparency)
	local p = Instance.new("Part")
	p.Name = name; p.Anchored = true; p.Size = size; p.Position = pos
	p.Color = color; p.Material = material or Enum.Material.SmoothPlastic
	p.Transparency = transparency or 0; p.Parent = parent
	return p
end

local function makeCeilingLight(parent, name, pos, color)
	local fixture = makePart(parent, name, Vector3.new(8, 0.35, 2), pos, Color3.fromRGB(245, 248, 255), Enum.Material.Neon, 0)
	local pl = Instance.new("SurfaceLight")
	pl.Face = Enum.NormalId.Bottom; pl.Brightness = 1.4; pl.Range = 28
	pl.Color = color or Color3.fromRGB(255, 250, 240); pl.Parent = fixture
	return fixture
end

-- 3. Enclosed Shell + matte baseboards + dark slate feature wall at z=-24.4
local shell = Instance.new("Folder"); shell.Name = "Shell"; shell.Parent = v2
makePart(shell, "Ceiling_Main", Vector3.new(124, 1, 78), Vector3.new(0, 14.5, 11), Color3.fromRGB(228, 232, 238), Enum.Material.Concrete)
makePart(shell, "DarkSlateFeatureWall", Vector3.new(56, 14, 0.6), Vector3.new(0, 7, -24.4), Color3.fromRGB(40, 46, 56), Enum.Material.Slate)
makePart(shell, "NorthWall_West", Vector3.new(32, 14, 0.6), Vector3.new(-44, 7, -24.4), Color3.fromRGB(215, 220, 228), Enum.Material.Concrete)
makePart(shell, "NorthWall_East", Vector3.new(32, 14, 0.6), Vector3.new(44, 7, -24.4), Color3.fromRGB(215, 220, 228), Enum.Material.Concrete)
-- Catch-all floor just below the zone floors (no z-fighting); named "Floor" so cinematic ground raycasts see it
makePart(shell, "Floor", Vector3.new(120, 0.5, 73), Vector3.new(0, -0.27, 11.5), Color3.fromRGB(58, 66, 78), Enum.Material.Fabric)
makePart(shell, "WestWall", Vector3.new(1, 14, 78), Vector3.new(-60, 7, 11), Color3.fromRGB(215, 220, 228), Enum.Material.Concrete)
makePart(shell, "EastWall", Vector3.new(1, 14, 78), Vector3.new(60, 7, 11), Color3.fromRGB(215, 220, 228), Enum.Material.Concrete)
makePart(shell, "SouthWall", Vector3.new(124, 14, 1), Vector3.new(0, 7, 48), Color3.fromRGB(215, 220, 228), Enum.Material.Concrete)
makePart(shell, "Baseboard_North", Vector3.new(120, 0.6, 0.25), Vector3.new(0, 0.3, -24.0), Color3.fromRGB(48, 52, 60), Enum.Material.SmoothPlastic)
makePart(shell, "Baseboard_South", Vector3.new(120, 0.6, 0.25), Vector3.new(0, 0.3, 47.4), Color3.fromRGB(48, 52, 60), Enum.Material.SmoothPlastic)
makePart(shell, "Baseboard_West", Vector3.new(0.25, 0.6, 72), Vector3.new(-59.4, 0.3, 11), Color3.fromRGB(48, 52, 60), Enum.Material.SmoothPlastic)
makePart(shell, "Baseboard_East", Vector3.new(0.25, 0.6, 72), Vector3.new(59.4, 0.3, 11), Color3.fromRGB(48, 52, 60), Enum.Material.SmoothPlastic)

-- 4. Zones
-- Zone A: dev_floor (Fabric) + 4 desk units (NO chair back at Leo's desk 10, -4)
local dev = Instance.new("Folder"); dev.Name = "Zone_DevFloor"; dev.Parent = v2
makePart(dev, "Floor", Vector3.new(56, 0.5, 42), Vector3.new(0, -0.25, -3), Color3.fromRGB(58, 66, 78), Enum.Material.Fabric)
local desks = {
	{name="Sam", x=-10, z=-4, chairBack=true},
	{name="Leo", x=10, z=-4, chairBack=false}, -- keep camera sightline open
	{name="Mia", x=-10, z=6, chairBack=true},
	{name="Ravi", x=10, z=6, chairBack=true},
}
for _, d in ipairs(desks) do
	makePart(dev, "Desk_" .. d.name, Vector3.new(6, 0.35, 3), Vector3.new(d.x, 2.6, d.z - 1.8), Color3.fromRGB(168, 134, 98), Enum.Material.WoodPlanks)
	for _, mon in ipairs({ { "MonL_", -1.0 }, { "MonR_", 1.0 } }) do
		local x = d.x + mon[2]
		local screen = makePart(dev, mon[1] .. d.name, Vector3.new(1.8, 1.1, 0.15), Vector3.new(x, 3.6, d.z - 2.6), Color3.fromRGB(28, 34, 46))
		-- Back = +Z, the side facing the desk's owner and the camera
		local sg = Instance.new("SurfaceGui"); sg.Face = Enum.NormalId.Back; sg.Parent = screen
		local tl = Instance.new("TextLabel"); tl.Size = UDim2.fromScale(1,1); tl.BackgroundTransparency = 1; tl.TextColor3 = Color3.fromRGB(92,255,140); tl.Font = Enum.Font.Code; tl.TextScaled = true
		tl.Text = mon[1] == "MonL_" and "local ok = true\nreturn ok" or "PASS  login\nPASS  checkout\nFAIL  deploy"; tl.Parent = sg
		makePart(dev, "Stand_" .. mon[1] .. d.name, Vector3.new(0.2, 0.3, 0.12), Vector3.new(x, 2.91, d.z - 2.62), Color3.fromRGB(70, 74, 82), Enum.Material.Metal)
		makePart(dev, "StandBase_" .. mon[1] .. d.name, Vector3.new(0.8, 0.06, 0.5), Vector3.new(x, 2.8, d.z - 2.6), Color3.fromRGB(70, 74, 82), Enum.Material.Metal)
	end
	for i, o in ipairs({ { -2.75, -3.05 }, { 2.75, -3.05 }, { -2.75, -0.55 }, { 2.75, -0.55 } }) do
		makePart(dev, "DeskLeg_" .. d.name .. "_" .. i, Vector3.new(0.25, 2.43, 0.25), Vector3.new(d.x + o[1], 1.215, d.z + o[2]), Color3.fromRGB(48, 52, 60), Enum.Material.Metal)
	end
	makePart(dev, "Keyboard_" .. d.name, Vector3.new(2, 0.12, 0.7), Vector3.new(d.x, 2.835, d.z - 1.2), Color3.fromRGB(36, 40, 48))
	makePart(dev, "Keys_" .. d.name, Vector3.new(1.8, 0.04, 0.5), Vector3.new(d.x, 2.915, d.z - 1.2), Color3.fromRGB(190, 196, 206))
	makePart(dev, "Mouse_" .. d.name, Vector3.new(0.3, 0.14, 0.45), Vector3.new(d.x + 1.4, 2.845, d.z - 1.2), Color3.fromRGB(36, 40, 48))
	makePart(dev, "Mug_" .. d.name, Vector3.new(0.4, 0.5, 0.4), Vector3.new(d.x + 2.2, 3.0, d.z - 1.5), Color3.fromRGB(240, 240, 245))
	makePart(dev, "Plant_" .. d.name, Vector3.new(0.7, 1.0, 0.7), Vector3.new(d.x - 2.4, 3.25, d.z - 1.5), Color3.fromRGB(64, 152, 82))
	-- Chair behind the standing character; Leo gets no back (camera sightline)
	local dark = Color3.fromRGB(40, 44, 52)
	makePart(dev, "ChairSeat_" .. d.name, Vector3.new(1.8, 0.3, 1.6), Vector3.new(d.x, 1.6, d.z + 1.9), dark, Enum.Material.Fabric)
	makePart(dev, "ChairPost_" .. d.name, Vector3.new(0.3, 1.25, 0.3), Vector3.new(d.x, 0.825, d.z + 1.9), dark, Enum.Material.Metal)
	makePart(dev, "ChairBaseX_" .. d.name, Vector3.new(1.6, 0.2, 0.25), Vector3.new(d.x, 0.1, d.z + 1.9), dark, Enum.Material.Metal)
	makePart(dev, "ChairBaseZ_" .. d.name, Vector3.new(0.25, 0.2, 1.6), Vector3.new(d.x, 0.1, d.z + 1.9), dark, Enum.Material.Metal)
	if d.chairBack then
		makePart(dev, "ChairBack_" .. d.name, Vector3.new(1.8, 2.0, 0.25), Vector3.new(d.x, 2.75, d.z + 2.6), dark, Enum.Material.Fabric)
	end
end
makeCeilingLight(dev, "LED_Dev_1", Vector3.new(-10, 13.8, -4))
makeCeilingLight(dev, "LED_Dev_2", Vector3.new(10, 13.8, -4))

-- Zone B: conference_room (Fabric floor, walnut table, presentation screen, incident status display)
local conf = Instance.new("Folder"); conf.Name = "Zone_ConferenceRoom"; conf.Parent = v2
makePart(conf, "Floor", Vector3.new(30, 0.5, 32), Vector3.new(-43, -0.25, 0), Color3.fromRGB(64, 72, 84), Enum.Material.Fabric)
makePart(conf, "GlassPartition_East", Vector3.new(0.4, 13.5, 30), Vector3.new(-26, 7, 0), Color3.fromRGB(190, 225, 240), Enum.Material.Glass, 0.6)
makePart(conf, "WalnutConferenceTable", Vector3.new(14, 0.5, 6), Vector3.new(-42, 3.1, 0), Color3.fromRGB(92, 62, 42), Enum.Material.WoodPlanks)
makePart(conf, "PresentationScreen", Vector3.new(12, 5.5, 0.3), Vector3.new(-42, 6.2, -14.8), Color3.fromRGB(22, 26, 34), Enum.Material.SmoothPlastic)
makePart(conf, "IncidentStatusDisplay", Vector3.new(6, 2.5, 0.3), Vector3.new(-42, 10.2, -14.8), Color3.fromRGB(180, 48, 48), Enum.Material.Neon)
makeCeilingLight(conf, "LED_Conf_1", Vector3.new(-42, 13.8, 0), Color3.fromRGB(255, 248, 232))

-- Zone C: server_room (Metal floor)
local srv = Instance.new("Folder"); srv.Name = "Zone_ServerRoom"; srv.Parent = v2
makePart(srv, "Floor", Vector3.new(28, 0.5, 36), Vector3.new(42, -0.25, 0), Color3.fromRGB(40, 44, 52), Enum.Material.Metal)
for i = -1, 1 do
	local z = i * 8
	makePart(srv, "Rack_L_" .. i, Vector3.new(3, 9, 4), Vector3.new(34, 4.5, z), Color3.fromRGB(24, 28, 34), Enum.Material.Metal)
	makePart(srv, "Rack_R_" .. i, Vector3.new(3, 9, 4), Vector3.new(50, 4.5, z), Color3.fromRGB(24, 28, 34), Enum.Material.Metal)
	makePart(srv, "LED_G_" .. i, Vector3.new(0.25, 0.25, 0.25), Vector3.new(35.6, 6.5, z), Color3.fromRGB(60, 255, 130), Enum.Material.Neon)
	makePart(srv, "LED_R_" .. i, Vector3.new(0.25, 0.25, 0.25), Vector3.new(48.4, 6.5, z), Color3.fromRGB(255, 60, 60), Enum.Material.Neon)
end
makeCeilingLight(srv, "LED_Srv_1", Vector3.new(42, 13.8, 0), Color3.fromRGB(160, 200, 255))

-- Zone D: pantry (WoodPlanks floor + high-top table at (16, 28) out of cast sightlines)
local pan = Instance.new("Folder"); pan.Name = "Zone_Pantry"; pan.Parent = v2
makePart(pan, "Floor", Vector3.new(40, 0.5, 24), Vector3.new(0, -0.25, 34), Color3.fromRGB(142, 108, 76), Enum.Material.WoodPlanks)
makePart(pan, "EspressoCounter", Vector3.new(16, 3.5, 3.2), Vector3.new(0, 1.75, 24.5), Color3.fromRGB(52, 56, 64), Enum.Material.SmoothPlastic)
makePart(pan, "Fridge", Vector3.new(4, 7.5, 3.5), Vector3.new(14, 3.75, 24.5), Color3.fromRGB(205, 212, 220), Enum.Material.Metal)
makePart(pan, "SnackShelf", Vector3.new(8, 6.5, 1.8), Vector3.new(-12, 3.25, 24.5), Color3.fromRGB(165, 132, 98), Enum.Material.WoodPlanks)
makePart(pan, "HighTopTable", Vector3.new(4.5, 3.6, 2.5), Vector3.new(16, 1.8, 28), Color3.fromRGB(118, 86, 58), Enum.Material.WoodPlanks)
makeCeilingLight(pan, "Pendant_Pantry_1", Vector3.new(-6, 12.2, 34), Color3.fromRGB(255, 222, 170))
makeCeilingLight(pan, "Pendant_Pantry_2", Vector3.new(6, 12.2, 34), Color3.fromRGB(255, 222, 170))

-- Free Roblox-made catalog accessories (price 0, checked 2026-12-28). Headphones and
-- round frames have no free Roblox-made asset, so they are built from parts below.
local castAccessories = {
	Sam = { FaceAccessory = "376526673" }, -- Stylish Aviators
	Leo = { HairAccessory = "63690008" }, -- Pal Hair
}

local function headPart(head, name, size, offset, color, shape)
	local p = Instance.new("Part")
	p.Name = name; p.Size = size; p.Color = color; p.Material = Enum.Material.SmoothPlastic
	if shape then p.Shape = shape end
	p.CanCollide = false; p.Massless = true; p.Anchored = false
	p.CFrame = head.CFrame * offset
	local w = Instance.new("WeldConstraint"); w.Part0 = head; w.Part1 = p; w.Parent = p
	p.Parent = head
	return p
end

local function addHeadphones(head)
	local c, hx, top = Color3.fromRGB(30, 32, 38), head.Size.X / 2, head.Size.Y / 2
	for _, side in ipairs({ -1, 1 }) do
		headPart(head, "HeadphoneCup", Vector3.new(0.25, 0.55, 0.55), CFrame.new(side * (hx + 0.08), 0, 0), c, Enum.PartType.Cylinder)
		headPart(head, "HeadphoneArm", Vector3.new(0.1, top + 0.15, 0.18), CFrame.new(side * (hx + 0.1), (top + 0.15) / 2, 0), c)
	end
	headPart(head, "HeadphoneBand", Vector3.new(head.Size.X + 0.3, 0.12, 0.18), CFrame.new(0, top + 0.18, 0), c)
end

local function addRoundFrames(head)
	local c, z, r = Color3.fromRGB(24, 24, 28), -head.Size.Z / 2 - 0.05, 0.19
	for _, side in ipairs({ -1, 1 }) do
		for i = 0, 11 do
			local a = i / 12 * math.pi * 2
			headPart(head, "FrameRim", Vector3.new(0.11, 0.035, 0.035),
				CFrame.new(side * 0.24 + math.cos(a) * r, 0.14 + math.sin(a) * r, z) * CFrame.Angles(0, 0, a + math.pi / 2), c)
		end
	end
	headPart(head, "FrameBridge", Vector3.new(0.12, 0.035, 0.035), CFrame.new(0, 0.16, z), c)
end

-- 5. Rebuild cast rigs as R15 using CreateHumanoidModelFromDescription
local castColors = {
	Sam = Color3.fromRGB(34, 64, 128),
	Leo = Color3.fromRGB(214, 158, 46),
	Mia = Color3.fromRGB(28, 156, 152),
	Ravi = Color3.fromRGB(156, 46, 68),
}
local cast = Workspace:FindFirstChild("Cast") or Instance.new("Folder", Workspace)
cast.Name = "Cast"
for _, d in ipairs(desks) do
	local oldRig = cast:FindFirstChild(d.name)
	if oldRig then oldRig:Destroy() end
	local desc = Instance.new("HumanoidDescription")
	desc.TorsoColor = castColors[d.name]
	desc.HeadColor = Color3.fromRGB(245, 205, 160)
	desc.LeftArmColor = castColors[d.name]
	desc.RightArmColor = castColors[d.name]
	desc.LeftLegColor = Color3.fromRGB(40, 44, 54)
	desc.RightLegColor = Color3.fromRGB(40, 44, 54)
	for prop, id in pairs(castAccessories[d.name] or {}) do
		desc[prop] = id
	end
	local ok, rig = pcall(Players.CreateHumanoidModelFromDescription, Players, desc, Enum.HumanoidRigType.R15)
	if not ok then
		warn("[OfficeV2] Accessories failed for " .. d.name .. ": " .. tostring(rig))
		for prop in pairs(castAccessories[d.name] or {}) do
			desc[prop] = ""
		end
		rig = Players:CreateHumanoidModelFromDescription(desc, Enum.HumanoidRigType.R15)
	end
	rig.Name = d.name
	local head = rig:FindFirstChild("Head")
	if head and not head:FindFirstChild("face") then
		local f = Instance.new("Decal")
		f.Name = "face"; f.Face = Enum.NormalId.Front
		f.Texture = "rbxasset://textures/face.png"; f.Parent = head
	end
	local hrp = rig:FindFirstChild("HumanoidRootPart")
	if hrp then hrp.Anchored = true end
	rig:PivotTo(CFrame.new(d.x, 3, d.z))
	rig.Parent = cast
	if head then
		for _, att in ipairs({ "HairAttachment", "HatAttachment", "FaceFrontAttachment" }) do
			if not head:FindFirstChild(att) then
				warn("[OfficeV2] " .. d.name .. " head is missing " .. att)
			end
		end
		if d.name == "Mia" then addHeadphones(head) end
		if d.name == "Ravi" then addRoundFrames(head) end
	end
end

-- 6. Optional PBR material pass (uses shared/materials/OfficeMaterials.luau when loaded into Studio)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local omModule = ReplicatedStorage:FindFirstChild("OfficeMaterials") or ServerStorage:FindFirstChild("OfficeMaterials")
if omModule and omModule:IsA("ModuleScript") then
	local okOM, OfficeMaterials = pcall(require, omModule)
	if okOM and type(OfficeMaterials) == "table" and type(OfficeMaterials.applyToPart) == "function" then
		local prefixRules = {
			{ "MonL_", "MonitorFrame" },
			{ "MonR_", "MonitorFrame" },
			{ "ChairSeat_", "ChairBase" },
			{ "ChairPost_", "ChairBase" },
			{ "ChairBaseX_", "ChairBase" },
			{ "ChairBaseZ_", "ChairBase" },
			{ "ChairBack_", "ChairBase" },
			{ "Desk_", "DeskSurface" },
			{ "NorthWall_", "FloorConcrete" },
		}
		local exactRules = {
			Ceiling_Main = "FloorConcrete",
			WestWall = "FloorConcrete",
			EastWall = "FloorConcrete",
			SouthWall = "FloorConcrete",
			WalnutConferenceTable = "DeskSurface",
			HighTopTable = "DeskSurface",
			GlassPartition_East = "GlassPartition",
			IncidentStatusDisplay = "Chalkboard",
			PresentationScreen = "Chalkboard",
			DarkSlateFeatureWall = "Chalkboard",
			SnackShelf = "ShippingBox",
		}
		for _, inst in ipairs(Workspace:GetDescendants()) do
			if inst:IsA("BasePart") then
				local specKey = exactRules[inst.Name]
				if not specKey then
					for _, rule in ipairs(prefixRules) do
						if string.sub(inst.Name, 1, #rule[1]) == rule[1] then
							specKey = rule[2]
							break
						end
					end
				end
				if not specKey and inst.Name == "Floor" and inst.Parent then
					if inst.Parent.Name == "Zone_DevFloor" or inst.Parent.Name == "Zone_ConferenceRoom" then
						specKey = "CubicleFabric"
					end
				end
				if specKey then
					OfficeMaterials.applyToPart(inst, specKey)
				end
			end
		end
		print("[OfficeV2] Applied OfficeMaterials PBR pass.")
	end
end

print("[OfficeV2] Upgraded v2 shell, R15 cast, toned alert_red, props, and baseboards ready.")
