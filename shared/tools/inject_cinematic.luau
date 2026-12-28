-- inject_cinematic.luau
-- Programmatically injects/replaces a LocalScript inside StarterPlayer.StarterPlayerScripts
-- in a cloned episode .rbxl file using Lune (MPL-2.0).
-- Usage: lune run shared/tools/inject_cinematic.luau <place.rbxl> <path/to/EpXXCinematic.lua> [ScriptName]

local fs = require("@lune/fs")
local process = require("@lune/process")
local roblox = require("@lune/roblox")

local placePath = process.args[1]
local luaPath = process.args[2]
local scriptName = process.args[3]

if not placePath or not luaPath then
	print("Usage: lune run shared/tools/inject_cinematic.luau <place.rbxl> <EpXXCinematic.lua> [ScriptName]")
	process.exit(1)
end

if not scriptName then
	scriptName = string.match(luaPath, "([^/]+)%.lua$") or "EpCinematic"
end

local bytes = fs.readFile(placePath)
local game = roblox.deserializePlace(bytes)
local src = fs.readFile(luaPath)

local sp = game:GetService("StarterPlayer")
local sps = sp:FindFirstChild("StarterPlayerScripts")
if not sps then
	sps = roblox.Instance.new("StarterPlayerScripts")
	sps.Parent = sp
end

-- Remove any prior cinematic LocalScripts
for _, child in ipairs(sps:GetChildren()) do
	if child.ClassName == "LocalScript" and string.match(child.Name, "^Ep%d+Cinematic") then
		child:Destroy()
	end
end

local ls = roblox.Instance.new("LocalScript")
ls.Name = scriptName
ls.Source = src
ls.Parent = sps

local outBytes = roblox.serializePlace(game)
fs.writeFile(placePath, outBytes)
print(string.format("OK: Injected %s (%d bytes) into %s", scriptName, #src, placePath))
