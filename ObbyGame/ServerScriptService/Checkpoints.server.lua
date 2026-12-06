local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")

local checkpoints = {}
for _, pad in CollectionService:GetTagged("Checkpoint") do
	checkpoints[pad:GetAttribute("Stage")] = pad
end

Players.PlayerAdded:Connect(function(player)
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"

	local level = Instance.new("IntValue")
	level.Name = "Level"
	level.Parent = leaderstats

	local coins = Instance.new("IntValue")
	coins.Name = "Coins"
	coins.Parent = leaderstats

	leaderstats.Parent = player

	-- respawn on the last checkpoint reached
	player.CharacterAdded:Connect(function(character)
		local pad = checkpoints[level.Value]
		if not pad then return end

		character:WaitForChild("HumanoidRootPart")
		task.wait()
		-- face forward, the course runs along +Z
		character:PivotTo(CFrame.lookAt(pad.Position + Vector3.new(0, 4, 0), pad.Position + Vector3.new(0, 4, 10)))
	end)
end)

-- each checkpoint only counts when it's the next one, so levels can't be skipped
for stage, pad in checkpoints do
	pad.Touched:Connect(function(hit)
		local player = Players:GetPlayerFromCharacter(hit.Parent)
		if not player then return end

		local stats = player.leaderstats
		if stats.Level.Value ~= stage - 1 then return end

		stats.Level.Value = stage
		stats.Coins.Value += 1
	end)
end
