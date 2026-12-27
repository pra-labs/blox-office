-- upgrade_office_v2.lua
-- Run ONCE in Roblox Studio (Edit mode) via Studio MCP or Command Bar on a clone of office_base.rbxl.
-- Save result as base-map/office_base_v2.rbxl. Does NOT modify office_base.rbxl.

local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

-- 1. Lighting & Post-FX (Future tech + enclosed atmosphere)
Lighting.Technology = Enum.Technology.Future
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
atm.Offset = 0.1
atm.Color = Color3.fromRGB(205, 220, 240)
atm.Decay = Color3.fromRGB(140, 155, 180)

local bloom = ensureEffect("BloomEffect", "V2Bloom")
bloom.Intensity = 0.25
bloom.Size = 24
bloom.Threshold = 1.6

local cc = ensureEffect("ColorCorrectionEffect", "V2ColorCorrection")
cc.Brightness = 0.02
cc.Contrast = 0.08
cc.Saturation = 0.08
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
local v2 = Instance.new("Folder")
v2.Name = "OfficeV2"
v2.Parent = Workspace

local function makePart(parent, name, size, pos, color, material, transparency)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	p.Size = size
	p.Position = pos
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.Transparency = transparency or 0
	p.Parent = parent
	return p
end

local function makeCeilingLight(parent, name, pos, color)
	local fixture = makePart(parent, name, Vector3.new(8, 0.35, 2), pos, Color3.fromRGB(245, 248, 255), Enum.Material.Neon, 0)
	local pl = Instance.new("SurfaceLight")
	pl.Face = Enum.NormalId.Bottom
	pl.Brightness = 1.4
	pl.Range = 28
	pl.Color = color or Color3.fromRGB(255, 250, 240)
	pl.Parent = fixture
	return fixture
end

-- 3. Enclosed Shell (prevents empty sky in 9:16 vertical shots)
local shell = Instance.new("Folder"); shell.Name = "Shell"; shell.Parent = v2
makePart(shell, "Ceiling_Main", Vector3.new(124, 1, 78), Vector3.new(0, 14.5, 11), Color3.fromRGB(228, 232, 238), Enum.Material.Concrete)
makePart(shell, "BackWall_SkylineWindow", Vector3.new(124, 14, 1), Vector3.new(0, 7, -25), Color3.fromRGB(165, 200, 235), Enum.Material.Glass, 0.55)
makePart(shell, "Skyline_Backdrop", Vector3.new(160, 48, 1), Vector3.new(0, 16, -42), Color3.fromRGB(24, 34, 58), Enum.Material.SmoothPlastic)
makePart(shell, "WestWall", Vector3.new(1, 14, 78), Vector3.new(-60, 7, 11), Color3.fromRGB(215, 220, 228), Enum.Material.Concrete)
makePart(shell, "EastWall", Vector3.new(1, 14, 78), Vector3.new(60, 7, 11), Color3.fromRGB(215, 220, 228), Enum.Material.Concrete)
makePart(shell, "SouthWall", Vector3.new(124, 14, 1), Vector3.new(0, 7, 48), Color3.fromRGB(215, 220, 228), Enum.Material.Concrete)

-- 4. Four Distinct Camera Zones
-- Zone A: dev_floor (origin 0,0,0)
local dev = Instance.new("Folder"); dev.Name = "Zone_DevFloor"; dev.Parent = v2
makePart(dev, "Floor", Vector3.new(56, 0.5, 42), Vector3.new(0, -0.25, -3), Color3.fromRGB(58, 66, 78), Enum.Material.Fabric)
makeCeilingLight(dev, "LED_Dev_1", Vector3.new(-10, 13.8, -4))
makeCeilingLight(dev, "LED_Dev_2", Vector3.new(10, 13.8, -4))
makeCeilingLight(dev, "LED_Dev_3", Vector3.new(0, 13.8, 6))

-- Zone B: conference_room (origin -42,0,0)
local conf = Instance.new("Folder"); conf.Name = "Zone_ConferenceRoom"; conf.Parent = v2
makePart(conf, "Floor", Vector3.new(32, 0.5, 32), Vector3.new(-42, -0.25, 0), Color3.fromRGB(128, 96, 68), Enum.Material.WoodPlanks)
makePart(conf, "GlassPartition_East", Vector3.new(0.4, 13.5, 30), Vector3.new(-26, 7, 0), Color3.fromRGB(190, 225, 240), Enum.Material.Glass, 0.6)
makePart(conf, "ConferenceTable", Vector3.new(14, 0.5, 6), Vector3.new(-42, 3.1, 0), Color3.fromRGB(96, 72, 54), Enum.Material.WoodPlanks)
makePart(conf, "Whiteboard", Vector3.new(12, 5, 0.3), Vector3.new(-42, 6.2, -14.8), Color3.fromRGB(246, 248, 252), Enum.Material.SmoothPlastic)
makeCeilingLight(conf, "LED_Conf_1", Vector3.new(-42, 13.8, 0), Color3.fromRGB(255, 248, 232))

-- Zone C: server_room (origin 42,0,0)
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

-- Zone D: pantry (origin 0,0,34)
local pan = Instance.new("Folder"); pan.Name = "Zone_Pantry"; pan.Parent = v2
makePart(pan, "Floor", Vector3.new(40, 0.5, 24), Vector3.new(0, -0.25, 34), Color3.fromRGB(142, 108, 76), Enum.Material.WoodPlanks)
makePart(pan, "EspressoCounter", Vector3.new(16, 3.5, 3.2), Vector3.new(0, 1.75, 24.5), Color3.fromRGB(52, 56, 64), Enum.Material.SmoothPlastic)
makePart(pan, "Fridge", Vector3.new(4, 7.5, 3.5), Vector3.new(14, 3.75, 24.5), Color3.fromRGB(205, 212, 220), Enum.Material.Metal)
makePart(pan, "SnackShelf", Vector3.new(8, 6.5, 1.8), Vector3.new(-12, 3.25, 24.5), Color3.fromRGB(165, 132, 98), Enum.Material.WoodPlanks)
makeCeilingLight(pan, "Pendant_Pantry_1", Vector3.new(-6, 12.2, 34), Color3.fromRGB(255, 222, 170))
makeCeilingLight(pan, "Pendant_Pantry_2", Vector3.new(6, 12.2, 34), Color3.fromRGB(255, 222, 170))

-- 5. Cast Upgrade Color Accents (non-destructive if Cast exists)
local castColors = {
	Sam = Color3.fromRGB(34, 64, 128),
	Leo = Color3.fromRGB(214, 158, 46),
	Mia = Color3.fromRGB(28, 156, 152),
	Ravi = Color3.fromRGB(156, 46, 68),
}
local cast = Workspace:FindFirstChild("Cast")
if cast then
	for name, col in pairs(castColors) do
		local rig = cast:FindFirstChild(name)
		if rig then
			local torso = rig:FindFirstChild("UpperTorso") or rig:FindFirstChild("Torso")
			if torso and torso:IsA("BasePart") then
				torso.Color = col
			end
		end
	end
end

print("[OfficeV2] Upgraded lighting, enclosed shell, 4 zones, and cast accents ready.")
