-- BugCounterClient: drives the overhead bug counters from each cast model's "Bugs" attribute.
local TweenService = game:GetService("TweenService")
local MINT = Color3.fromRGB(92, 255, 200)
local RED = Color3.fromRGB(255, 59, 59)

local function render(bb, n, pop)
	local card = bb:FindFirstChild("Card")
	if not card then return end
	local count = card:FindFirstChild("Count")
	local cap = card:FindFirstChild("Caption")
	local stroke = card:FindFirstChildOfClass("UIStroke")
	local col = n > 0 and RED or MINT
	count.Text = tostring(n)
	cap.TextColor3 = col
	stroke.Color = col
	if pop then
		local s = card:FindFirstChild("PopScale") or Instance.new("UIScale")
		s.Name = "PopScale"
		s.Parent = card
		s.Scale = 1.35
		TweenService:Create(s, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	end
end

local function watch(model)
	-- parts and GUIs can replicate after this script starts, so wait for them
	local head = model:WaitForChild("Head", 10)
	local bb = head and head:WaitForChild("BugCounter", 10)
	if not bb then return end
	bb:WaitForChild("Card"):WaitForChild("Count")
	render(bb, model:GetAttribute("Bugs") or 0, false)
	model:GetAttributeChangedSignal("Bugs"):Connect(function()
		render(bb, model:GetAttribute("Bugs") or 0, true)
	end)
end

local cast = workspace:WaitForChild("Cast")
for _, m in ipairs(cast:GetChildren()) do task.spawn(watch, m) end
cast.ChildAdded:Connect(watch)

-- Distance guard: counters keep full size within REF studs of the camera and shrink beyond it,
-- so the wide aerial shot doesn't stack them. Close-up shots are unaffected.
local RunService = game:GetService("RunService")
local REF = 40
RunService.RenderStepped:Connect(function()
	local cpos = workspace.CurrentCamera.CFrame.Position
	for _, m in ipairs(cast:GetChildren()) do
		local head = m:FindFirstChild("Head")
		local bb = head and head:FindFirstChild("BugCounter")
		if bb then
			local d = (head.Position - cpos).Magnitude
			local k = math.clamp(REF / math.max(d, 1), 0.4, 1)
			bb.Size = UDim2.new(0, 150 * k, 0, 120 * k)
		end
	end
end)
