local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local shop = require(ReplicatedStorage:WaitForChild("BoostShop"))
local active = {}

-- sets speed and jump from the boosts the player has running
local function apply(player)
	local humanoid = player.Character and player.Character:FindFirstChildWhichIsA("Humanoid")
	if not humanoid then return end

	local boosts = active[player] or {}
	humanoid.WalkSpeed = StarterPlayer.CharacterWalkSpeed + (boosts.Speed and shop.bonuses.Speed or 0)
	humanoid.JumpHeight = StarterPlayer.CharacterJumpHeight + (boosts.Jump and shop.bonuses.Jump or 0)
end

ReplicatedStorage:WaitForChild("BuyBoost").OnServerInvoke = function(player, kind)
	if not shop.bonuses[kind] then return false end

	active[player] = active[player] or {}
	if active[player][kind] then return false end

	local coins = player.leaderstats.Coins
	if coins.Value < shop.price then return false end

	coins.Value -= shop.price
	active[player][kind] = true
	apply(player)

	task.delay(shop.duration, function()
		if not active[player] then return end
		active[player][kind] = nil
		apply(player)
	end)

	return true
end

-- keep boosts after dying
Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function(character)
		character:WaitForChild("Humanoid")
		apply(player)
	end)
end)

Players.PlayerRemoving:Connect(function(player)
	active[player] = nil
end)
