-- Install as StarterPlayer.StarterPlayerScripts.ChairFollow (OfficeV2 places).
-- Keeps each cast member's chair under them while seated and slides it aside when they stand.
-- Reads only the pose (thigh direction), so it works with any episode cinematic.
local RunService = game:GetService("RunService")
local props = workspace:WaitForChild("OfficeV2"):WaitForChild("Props")
local cast = workspace:WaitForChild("Cast")

local chairs, taken = {}, {}
-- claimed on first sit, because the cinematic places the cast after this script starts
local function claim(m, at)
	local seat, best = nil, 6 -- none within 6 studs (e.g. Ravi in the pantry)
	for _, p in ipairs(props:GetChildren()) do
		local d = ((p.Position - at) * Vector3.new(1, 0, 1)).Magnitude
		if p.Name == "ChairSeat" and not taken[p] and d < best then
			seat, best = p, d
		end
	end
	if not seat then return end
	taken[seat] = true
	local c = { seat = seat }
	for _, p in ipairs(props:GetChildren()) do
		local d = ((p.Position - seat.Position) * Vector3.new(1, 0, 1)).Magnitude
		if p.Name == "ChairBack" and d < 1.6 then c.back = p end
		if p.Name == "ChairPost" and d < 0.6 then c.post = p end
	end
	chairs[m] = c
end

local function place(part, at, look)
	if part then
		local pos = Vector3.new(at.X, part.Position.Y, at.Z)
		part.CFrame = CFrame.lookAt(pos, pos + look)
	end
end

RunService:BindToRenderStep("ChairFollow", Enum.RenderPriority.Last.Value, function()
	for _, m in ipairs(cast:GetChildren()) do
		local hips = m:FindFirstChild("LowerTorso")
		local thigh = m:FindFirstChild("LeftUpperLeg")
		local root = m:FindFirstChild("HumanoidRootPart")
		if hips and thigh and root then
			local seated = thigh.CFrame.UpVector.Y < 0.5
			local at = hips.Position
			if seated and not chairs[m] then claim(m, at) end
			local c = chairs[m]
			if c then
				local look = (root.CFrame.LookVector * Vector3.new(1, 0, 1)).Unit
				if not seated then at += root.CFrame.RightVector * 2.6 end -- clear the legs
				place(c.seat, at, look)
				place(c.post, at, look)
				place(c.back, at - look * 1.0, look)
			end
		end
	end
end)
