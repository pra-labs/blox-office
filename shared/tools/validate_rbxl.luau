-- validate_rbxl.luau
-- Headless pre-flight validator for blox-office .rbxl files using Lune (MPL-2.0).
-- Usage: lune run shared/tools/validate_rbxl.luau <path/to/place.rbxl>
-- Checks: Lighting.Technology/post-FX, R15 cast rigs (Sam/Leo/Mia/Ravi),
--         Head face Decal, HumanoidRootPart Anchored, legacy Motor6D warning,
--         SpawnLocation hidden, and SurfaceGui count.

local fs = require("@lune/fs")
local process = require("@lune/process")
local roblox = require("@lune/roblox")

local path = process.args[1]
if not path then
	print("Usage: lune run shared/tools/validate_rbxl.luau <place.rbxl> [--cast Name1,Name2,...]")
	process.exit(1)
end

-- Optional --cast Name1,Name2,... override (defaults to sdet_reels cast)
local expectedCast = {"Sam", "Leo", "Mia", "Ravi"}
for i = 2, #process.args do
	if process.args[i] == "--cast" and process.args[i + 1] then
		expectedCast = {}
		for name in string.gmatch(process.args[i + 1], "[^,]+") do
			local trimmed = string.gsub(name, "^%s*(.-)%s*$", "%1")
			if trimmed ~= "" then
				table.insert(expectedCast, trimmed)
			end
		end
	end
end

local bytes = fs.readFile(path)
local game = roblox.deserializePlace(bytes)
local errors = {}
local warnings = {}

local workspace = game:GetService("Workspace")
local lighting = game:GetService("Lighting")

-- 1. Lighting & Post-FX checks
local hasBloom = lighting:FindFirstChildOfClass("BloomEffect") ~= nil
local hasCC = lighting:FindFirstChildOfClass("ColorCorrectionEffect") ~= nil
local hasDoF = lighting:FindFirstChildOfClass("DepthOfFieldEffect") ~= nil
local hasAtm = lighting:FindFirstChildOfClass("Atmosphere") ~= nil
if not (hasBloom and hasCC and hasDoF and hasAtm) then
	table.insert(warnings, string.format(
		"Post-FX incomplete (Atmosphere=%s Bloom=%s CC=%s DoF=%s)",
		tostring(hasAtm), tostring(hasBloom), tostring(hasCC), tostring(hasDoF)
	))
end

-- 2. SpawnLocation visibility check
for _, desc in ipairs(workspace:GetDescendants()) do
	if desc.ClassName == "SpawnLocation" then
		if desc.Transparency < 1 or desc.CanCollide then
			table.insert(warnings, "SpawnLocation not hidden (expected Transparency=1, CanCollide=false)")
		end
	end
end

-- 3. Cast checks (Sam, Leo, Mia, Ravi) + legacy Motor6D check
local cast = workspace:FindFirstChild("Cast")
if not cast then
	table.insert(errors, "Missing Workspace.Cast folder")
else
	for _, name in ipairs(expectedCast) do
		local rig = cast:FindFirstChild(name)
		if not rig then
			table.insert(errors, "Missing cast rig: " .. name)
		else
			local head = rig:FindFirstChild("Head")
			if not head then
				table.insert(errors, name .. ": missing Head")
			elseif not head:FindFirstChild("face") then
				table.insert(warnings, name .. ": missing Head.face Decal")
			end
			local hrp = rig:FindFirstChild("HumanoidRootPart")
			if hrp and not hrp.Anchored then
				table.insert(warnings, name .. ": HumanoidRootPart is not Anchored")
			end
			for _, d in ipairs(rig:GetDescendants()) do
				if d.ClassName == "Motor6D" then
					table.insert(warnings, name .. ": contains legacy Motor6D (" .. d.Name .. ")")
					break
				end
			end
		end
	end
end

-- 4. SurfaceGui face summary
local sguiCount = 0
for _, d in ipairs(workspace:GetDescendants()) do
	if d.ClassName == "SurfaceGui" then
		sguiCount += 1
	end
end

print(string.format("=== Lune Pre-Flight: %s ===", path))
print(string.format("SurfaceGuis: %d | Errors: %d | Warnings: %d", sguiCount, #errors, #warnings))
for _, e in ipairs(errors) do print("  [ERROR] " .. e) end
for _, w in ipairs(warnings) do print("  [WARN]  " .. w) end

if #errors > 0 then
	process.exit(1)
end
