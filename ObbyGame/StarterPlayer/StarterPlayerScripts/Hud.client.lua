local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local hud = playerGui:WaitForChild("HUD")
local shop = playerGui:WaitForChild("Shop")
local stats = player:WaitForChild("leaderstats")
local coins = stats:WaitForChild("Coins")
local level = stats:WaitForChild("Level")
local buyBoost = ReplicatedStorage:WaitForChild("BuyBoost")
local boosts = require(ReplicatedStorage:WaitForChild("BoostShop"))
local totalLevels = workspace:WaitForChild("Obby"):GetAttribute("Levels")

-- coins and level
local function showStats()
	hud.CoinBar.Amount.Text = coins.Value
	hud.LevelBar.Amount.Text = "Level " .. level.Value .. " / " .. totalLevels
end

coins.Changed:Connect(showStats)
level.Changed:Connect(showStats)
showStats()

-- shop window
hud.ShopButton.Activated:Connect(function()
	shop.Enabled = not shop.Enabled
end)

shop.Main.Exit.Activated:Connect(function()
	shop.Enabled = false
end)

for kind in boosts.bonuses do
	local item = shop.Main.Content[kind]
	item.PriceRow.Price.Text = boosts.price

	item.Buy.Activated:Connect(function()
		if not buyBoost:InvokeServer(kind) then return end
		item.Buy.Label.Text = "Active"

		task.delay(boosts.duration, function()
			item.Buy.Label.Text = "BUY"
		end)
	end)
end
