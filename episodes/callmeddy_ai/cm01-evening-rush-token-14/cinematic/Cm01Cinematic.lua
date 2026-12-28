-- Cm01Cinematic.lua
-- Pilot cinematic for callmeddy_ai / cm01-evening-rush-token-14 (30.0s).
-- State is a pure function of elapsed time t, so any shot can be entered cold.
-- Test entry: set Workspace attribute CineStartAt (seconds) and press Play.
-- Framing: FOV 54 wides, FOV 40 close-ups. Lighting.Technology is guarded with pcall.

local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")

pcall(function()
	Lighting.Technology = Enum.Technology.Future
end)

local TOTAL = 30.0          -- VO + brand beat
local HOLD = 1.0            -- black hold before loop restarts
local TOKEN_JUMP_AT = 16.92 -- "Token 14" lands (vo_timing.json)
local CTA_AT = 28.5         -- brand_beat start

local function v(x, y, z)
	return Vector3.new(x, y, z)
end

-- Each shot: window [t0, t1), vertical FOV, camera dolly pos0->pos1, look target look0->look1.
local SHOTS = {
	-- 1. Cold open wide: reception, token board, phone ring
	{ t0 = 0.0, t1 = 4.7, fov = 54, pos0 = v(-2, 11.0, 17.0), pos1 = v(-2, 10.5, 14.0), look0 = v(-4, 4.5, -6), look1 = v(-4, 4.5, -8.8) },
	-- 2. Priya at the desk, FOV 40 close-up, camera on +x so Sunita (x=-4, z=4.2) stays out of frame
	{ t0 = 4.7, t1 = 11.0, fov = 40, pos0 = v(3.0, 8.0, 3.0), pos1 = v(2.0, 8.0, 1.0), look0 = v(-4, 4.0, -8.8), look1 = v(-4, 4.0, -8.8) },
	-- 3. Token board punchline: 13 -> 14 jump. Raised and pulled back so the full board fits and Priya's head sits below the status strip
	{ t0 = 11.0, t1 = 18.5, fov = 54, pos0 = v(-4, 11.5, 4.0), pos1 = v(-4, 11.5, 2.7), look0 = v(-4, 7.0, -15.3), look1 = v(-4, 7.0, -15.3) },
	-- 4. Sunita's phone: WhatsApp confirmation
	{ t0 = 18.5, t1 = 23.0, fov = 40, pos0 = v(-11, 6.2, 0.5), pos1 = v(-10, 6.0, 1.0), look0 = v(-4, 4.6, 4.2), look1 = v(-4, 4.6, 4.2) },
	-- 5. Calm counter payoff: pulled back outside the open front, centred on the room so board and cabin door both sit in frame
	{ t0 = 23.0, t1 = 28.5, fov = 54, pos0 = v(-1, 9.0, 27.0), pos1 = v(1, 9.0, 24.0), look0 = v(0, 4.5, -8.0), look1 = v(0, 4.5, -9.0) },
	-- 6. Brand beat: pulled back so the full "TOKEN 14" board and the badge sit inside 9:16
	{ t0 = 28.5, t1 = TOTAL, fov = 40, pos0 = v(-4, 11.0, 8.8), pos1 = v(-4, 11.0, 6.8), look0 = v(-4, 11.4, -15.2), look1 = v(-4, 11.4, -15.2) },
}

local function smooth(u)
	return u * u * (3 - 2 * u)
end

local function shotAt(t)
	for _, s in ipairs(SHOTS) do
		if t >= s.t0 and t < s.t1 then
			return s, smooth((t - s.t0) / (s.t1 - s.t0))
		end
	end
	local last = SHOTS[#SHOTS]
	return last, 1
end

-- Board text: the base map already ships TextLabels in these SurfaceGuis; update the first one.
local function firstLabel(gui)
	if not gui then
		return nil
	end
	for _, d in ipairs(gui:GetDescendants()) do
		if d:IsA("TextLabel") then
			return d
		end
	end
	return nil
end

local function findPath(root, ...)
	local node = root
	for _, name in ipairs({ ... }) do
		if not node then
			return nil
		end
		node = node:FindFirstChild(name)
	end
	return node
end

local tokenGui = findPath(workspace, "ClinicSet", "token_queue_board", "led_token_display", "TokenBoardGui")
local badgeGui = findPath(workspace, "ClinicSet", "token_queue_board", "token_board_brand_badge", "TokenBadgeGui")
local tokenLabel = firstLabel(tokenGui)
local badgeLabel = firstLabel(badgeGui)

-- Hide the default avatar: the cast rigs carry the scene.
local function hideCharacter(character)
	for _, d in ipairs(character:GetDescendants()) do
		if d:IsA("BasePart") or d:IsA("Decal") then
			d.LocalTransparencyModifier = 1
		end
	end
end
local player = game:GetService("Players").LocalPlayer
if player.Character then
	hideCharacter(player.Character)
end
player.CharacterAdded:Connect(hideCharacter)

local cam = workspace.CurrentCamera
cam.CameraType = Enum.CameraType.Scriptable

local elapsed = workspace:GetAttribute("CineStartAt") or 0
local lastTokens = nil

RunService.RenderStepped:Connect(function(dt)
	elapsed += dt
	local t = elapsed % (TOTAL + HOLD)
	if t > TOTAL then
		t = TOTAL
	end

	local shot, u = shotAt(t)
	local pos = shot.pos0:Lerp(shot.pos1, u)
	local look = shot.look0:Lerp(shot.look1, u)
	cam.FieldOfView = shot.fov
	cam.CFrame = CFrame.lookAt(pos, look)

	local tokens = (t >= TOKEN_JUMP_AT) and 14 or 13
	if tokens ~= lastTokens then
		lastTokens = tokens
		workspace:SetAttribute("Tokens", tokens)
		if tokenLabel then
			tokenLabel.Text = "TOKEN " .. tokens .. " · SITTING"
		end
	end

	if badgeLabel then
		badgeLabel.Text = (t >= CTA_AT) and "CallMeddy · Comment DEMO" or "CallMeddy AI"
	end
end)
