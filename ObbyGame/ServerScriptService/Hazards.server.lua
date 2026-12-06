local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

-- lava and kill floors
local function kill(hit)
	local humanoid = hit.Parent:FindFirstChildWhichIsA("Humanoid")
	if humanoid then humanoid.Health = 0 end
end

for _, part in CollectionService:GetTagged("Kill") do
	part.Touched:Connect(kill)
end

-- gravel that drops away after you step on it, then comes back
for _, part in CollectionService:GetTagged("Vanish") do
	local busy = false

	part.Touched:Connect(function(hit)
		if busy or not hit.Parent:FindFirstChildWhichIsA("Humanoid") then return end
		busy = true

		task.wait(part:GetAttribute("Delay"))
		part.Transparency = 0.8
		part.CanCollide = false

		task.wait(3)
		part.Transparency = 0
		part.CanCollide = true
		busy = false
	end)
end

-- moving platforms and spinning lava bars
local movers = {}
for _, part in CollectionService:GetTagged("Mover") do
	table.insert(movers, {part = part, origin = part.CFrame, offset = part:GetAttribute("Offset"), period = part:GetAttribute("Period")})
end

local spinners = {}
for _, part in CollectionService:GetTagged("Spinner") do
	table.insert(spinners, {part = part, origin = part.CFrame, speed = part:GetAttribute("Speed")})
end

RunService.Heartbeat:Connect(function()
	local now = workspace:GetServerTimeNow()

	for _, mover in movers do
		local phase = now * 2 * math.pi / mover.period
		mover.part.CFrame = mover.origin + mover.offset * (0.5 - 0.5 * math.cos(phase))
		-- the velocity is what carries players standing on it
		mover.part.AssemblyLinearVelocity = mover.offset * (math.pi / mover.period) * math.sin(phase)
	end

	for _, spinner in spinners do
		-- wrap the angle first, server time is too big for CFrame precision
		local angle = (now * spinner.speed) % (2 * math.pi)
		spinner.part.CFrame = spinner.origin * CFrame.Angles(0, angle, 0)
	end
end)
