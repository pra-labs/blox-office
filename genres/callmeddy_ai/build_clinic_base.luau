-- build_clinic_base.luau
-- Headless Lune builder for base-map/clinic_base_v1.rbxl (CallMeddy AI genre).
-- Usage: lune run genres/callmeddy_ai/build_clinic_base.luau
-- Does NOT modify office_base*.rbxl, sdet_reels, episodes, CLAUDE.md, or .agents/.

local fs = require("@lune/fs")
local roblox = require("@lune/roblox")

local Instance = roblox.Instance
local Color3 = roblox.Color3
local Vector3 = roblox.Vector3
local CFrame = roblox.CFrame
local Enum = roblox.Enum

local function hex(h)
	h = h:gsub("#", "")
	local r = tonumber(h:sub(1, 2), 16) / 255
	local g = tonumber(h:sub(3, 4), 16) / 255
	local b = tonumber(h:sub(5, 6), 16) / 255
	return Color3.new(r, g, b)
end

-- Exact CallMeddy tokens extracted from genres/callmeddy_ai/branding.json
local C_TEAL      = hex("#0e7490")
local C_TEAL_DARK = hex("#0a5a70")
local C_NAVY      = hex("#08304a")
local C_CREAM     = hex("#f6f0e4")
local C_BUTTER    = hex("#fbeec4")
local C_PAPER     = hex("#fffdf8")
local C_GREEN     = hex("#22c55e")
local C_YELLOW    = hex("#FFE14D")
local C_CORAL     = hex("#e0714f")
local C_DARK      = hex("#0f172a")
local C_KHAKI     = hex("#c2b280")
local C_LIGHTBLUE = hex("#93c5fd")
local C_MUSTARD   = hex("#eab308")
local C_CHARCOAL  = hex("#334155")
local C_SKIN      = hex("#d8a47f")

local game = Instance.new("DataModel")
local workspace = game:GetService("Workspace")
local lighting = game:GetService("Lighting")

-- 1. Lighting & Post-FX (required by validate_rbxl.luau)
local atm = Instance.new("Atmosphere")
atm.Density = 0.25
atm.Parent = lighting

local bloom = Instance.new("BloomEffect")
bloom.Intensity = 0.35
bloom.Threshold = 1.2
bloom.Parent = lighting

local cc = Instance.new("ColorCorrectionEffect")
cc.Saturation = 0.08
cc.Contrast = 0.06
cc.Parent = lighting

local dof = Instance.new("DepthOfFieldEffect")
dof.Enabled = false
dof.Parent = lighting

-- 2. Hidden SpawnLocation
local spawn = Instance.new("SpawnLocation")
spawn.Name = "SpawnLocation"
spawn.Size = Vector3.new(4, 1, 4)
spawn.Position = Vector3.new(0, 0.5, 16)
spawn.Anchored = true
spawn.CanCollide = false
spawn.Transparency = 1
spawn.Parent = workspace

-- Helper: anchored Part
local function makePart(name, size, pos, color, parent, transparency)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.CFrame = CFrame.new(pos)
	p.Anchored = true
	p.Color = color
	p.Material = Enum.Material.SmoothPlastic
	p.Transparency = transparency or 0
	p.Parent = parent
	return p
end

-- Helper: SurfaceGui plaque
local function addSurfaceGui(part, name, face, text, bgColor, textColor, textSize)
	local sg = Instance.new("SurfaceGui")
	sg.Name = name
	sg.Face = face
	sg.Parent = part

	local frame = Instance.new("Frame")
	frame.Size = roblox.UDim2.fromScale(1, 1)
	frame.BackgroundColor3 = bgColor
	frame.BorderSizePixel = 0
	frame.Parent = sg

	local lbl = Instance.new("TextLabel")
	lbl.Size = roblox.UDim2.fromScale(0.9, 0.8)
	lbl.Position = roblox.UDim2.fromScale(0.05, 0.1)
	lbl.BackgroundTransparency = 1
	lbl.Text = text
	lbl.TextColor3 = textColor
	lbl.TextScaled = true
	lbl.Parent = frame
	return sg
end

-- 3. Clinic Room Shell
local clinic = Instance.new("Folder")
clinic.Name = "ClinicSet"
clinic.Parent = workspace

makePart("Floor", Vector3.new(44, 1, 34), Vector3.new(0, -0.5, 0), C_PAPER, clinic)
makePart("BackWall", Vector3.new(44, 14, 1), Vector3.new(0, 7, -16), C_CREAM, clinic)
makePart("LeftWall", Vector3.new(1, 14, 34), Vector3.new(-22, 7, 0), C_CREAM, clinic)
makePart("RightWall", Vector3.new(1, 14, 34), Vector3.new(22, 7, 0), C_CREAM, clinic)
makePart("Ceiling", Vector3.new(44, 1, 34), Vector3.new(0, 14.5, 0), C_PAPER, clinic)

-- Zone 1: reception_counter (below chest height for clear Head BillboardGuis)
local reception = Instance.new("Folder")
reception.Name = "reception_counter"
reception.Parent = clinic

local counter = makePart("ReceptionDesk", Vector3.new(12, 3.2, 3.2), Vector3.new(-4, 1.6, -6), C_TEAL, reception)
makePart("ReceptionTop", Vector3.new(12.4, 0.25, 3.6), Vector3.new(-4, 3.3, -6), C_PAPER, reception)
local plaque = makePart("reception_brand_plaque", Vector3.new(4.2, 1.2, 0.2), Vector3.new(-4, 1.7, -4.3), C_NAVY, reception)
addSurfaceGui(plaque, "BrandPlaqueGui", Enum.NormalId.Back, "CallMeddy · @callmeddy.ai", C_NAVY, C_PAPER)
makePart("desk_phone", Vector3.new(1.0, 0.5, 0.8), Vector3.new(-1.0, 3.65, -5.6), C_DARK, reception)
makePart("reception_monitor", Vector3.new(2.2, 1.5, 0.2), Vector3.new(-5.8, 4.15, -6.4), C_NAVY, reception)
makePart("walk_in_notebook", Vector3.new(1.2, 0.12, 1.6), Vector3.new(-3.0, 3.48, -5.5), C_BUTTER, reception)
makePart("sanitizer_bottle", Vector3.new(0.4, 0.9, 0.4), Vector3.new(-8.6, 3.85, -5.5), C_GREEN, reception)

-- Zone 2: token_queue_board (directly behind reception for FOV 54 framing)
local boardFolder = Instance.new("Folder")
boardFolder.Name = "token_queue_board"
boardFolder.Parent = clinic

local board = makePart("led_token_display", Vector3.new(10, 4.8, 0.4), Vector3.new(-4, 8.6, -15.3), C_NAVY, boardFolder)
addSurfaceGui(board, "TokenBoardGui", Enum.NormalId.Back, "TOKEN 14 · SITTING", C_NAVY, C_YELLOW)
local badge = makePart("token_board_brand_badge", Vector3.new(3.8, 0.9, 0.2), Vector3.new(-4, 11.4, -15.2), C_TEAL_DARK, boardFolder)
addSurfaceGui(badge, "TokenBadgeGui", Enum.NormalId.Back, "CallMeddy AI", C_TEAL_DARK, C_PAPER)
local statusStrip = makePart("status_banner_strip", Vector3.new(10, 0.9, 0.25), Vector3.new(-4, 5.7, -15.2), C_GREEN, boardFolder)
addSurfaceGui(statusStrip, "StatusBannerGui", Enum.NormalId.Back, "LIVE QUEUE · NO CLASH", C_GREEN, C_DARK)

-- Zone 3: waiting_bench (6+ stud camera aisle from reception counter)
local waiting = Instance.new("Folder")
waiting.Name = "waiting_bench"
waiting.Parent = clinic

makePart("waiting_bench_row", Vector3.new(11, 1.6, 2.2), Vector3.new(-4, 0.8, 6.5), C_TEAL_DARK, waiting)
makePart("BenchBack", Vector3.new(11, 1.8, 0.4), Vector3.new(-4, 2.2, 7.5), C_TEAL, waiting)
makePart("water_dispenser", Vector3.new(1.8, 4.6, 1.8), Vector3.new(-16, 2.3, 4.0), C_PAPER, waiting)
local poster = makePart("wall_poster_timings", Vector3.new(4.0, 5.0, 0.15), Vector3.new(-21.3, 7.0, 2.0), C_BUTTER, waiting)
addSurfaceGui(poster, "TimingsPosterGui", Enum.NormalId.Right, "OPD TIMINGS\n9 AM – 8 PM", C_BUTTER, C_NAVY)

-- Zone 4: doctor_cabin_door
local cabin = Instance.new("Folder")
cabin.Name = "doctor_cabin_door"
cabin.Parent = clinic

makePart("cabin_door", Vector3.new(4.6, 8.6, 0.5), Vector3.new(10, 4.3, -15.3), C_TEAL_DARK, cabin)
local nameplate = makePart("doctor_nameplate_sgui", Vector3.new(3.8, 1.1, 0.2), Vector3.new(10, 6.8, -15.0), C_NAVY, cabin)
addSurfaceGui(nameplate, "DoctorNameplateGui", Enum.NormalId.Back, "DR. SHARMA · CABIN 1", C_NAVY, C_PAPER)
makePart("red_green_occupancy_light", Vector3.new(1.0, 0.6, 0.4), Vector3.new(10, 9.4, -15.1), C_GREEN, cabin)
local endCard = makePart("end_card_slot", Vector3.new(4.0, 1.4, 0.15), Vector3.new(10, 11.0, -15.2), C_CORAL, cabin)
addSurfaceGui(endCard, "EndCardSlotGui", Enum.NormalId.Back, "COMMENT DEMO", C_CORAL, C_PAPER)

-- Zone 5: pharmacy_lab_window
local pharmacy = Instance.new("Folder")
pharmacy.Name = "pharmacy_lab_window"
pharmacy.Parent = clinic

makePart("PharmacyCounter", Vector3.new(8, 3.2, 2.4), Vector3.new(16, 1.6, 2), C_TEAL, pharmacy)
makePart("sliding_glass_window", Vector3.new(6.8, 3.4, 0.2), Vector3.new(16, 5.2, 1.8), C_LIGHTBLUE, pharmacy, 0.55)
makePart("medicine_shelf", Vector3.new(7.4, 5.0, 0.8), Vector3.new(21.1, 5.6, 2), C_PAPER, pharmacy)
makePart("lab_slip_tray", Vector3.new(1.4, 0.25, 1.0), Vector3.new(14.5, 3.35, 2.0), C_BUTTER, pharmacy)

-- 4. Cast Rigs (no legacy Motor6D; WeldConstraint + Attachments only)
local castFolder = Instance.new("Folder")
castFolder.Name = "Cast"
castFolder.Parent = workspace

local function makeRig(name, pos, shirtColor, pantsColor, accessoryName)
	local model = Instance.new("Model")
	model.Name = name
	model.Parent = castFolder

	local hrp = Instance.new("Part")
	hrp.Name = "HumanoidRootPart"
	hrp.Size = Vector3.new(2, 2, 1)
	hrp.CFrame = CFrame.new(pos)
	hrp.Anchored = true
	hrp.Transparency = 1
	hrp.CanCollide = false
	hrp.Parent = model

	local torso = makePart("UpperTorso", Vector3.new(2, 2.0, 1), pos + Vector3.new(0, 0.5, 0), shirtColor, model)
	local head = makePart("Head", Vector3.new(1.3, 1.3, 1.3), pos + Vector3.new(0, 2.25, 0), C_SKIN, model)
	local face = Instance.new("Decal")
	face.Name = "face"
	face.Face = Enum.NormalId.Back
	face.Parent = head

	local legs = makePart("LowerTorso", Vector3.new(1.8, 2.0, 0.9), pos + Vector3.new(0, -1.5, 0), pantsColor, model)

	local att = Instance.new("Attachment")
	att.Name = accessoryName .. "_Attachment"
	att.Parent = head

	return model
end

makeRig("Priya",       Vector3.new(-4, 3.0, -8.8),  C_TEAL,      C_DARK,     "headset")
makeRig("DoctorSahab", Vector3.new(10, 3.0, -12.0), C_PAPER,     C_CHARCOAL, "glasses")
makeRig("Ramesh",      Vector3.new(3.5, 3.0, -4.5), C_LIGHTBLUE, C_KHAKI,    "clipboard")
makeRig("Sunita",      Vector3.new(-4, 3.0, 4.2),   C_MUSTARD,   C_NAVY,     "smartphone")

-- 5. Serialize place
local outPath = "base-map/clinic_base_v1.rbxl"
local bytes = roblox.serializePlace(game)
fs.writeFile(outPath, bytes)
print(string.format("Built %s (%d bytes)", outPath, #bytes))
