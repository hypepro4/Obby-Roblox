local CollectionService = game:GetService("CollectionService")

local character = script.Parent
local humanoid = character:WaitForChild("Humanoid")
local root = character:WaitForChild("HumanoidRootPart")
local lastBounce = 0

-- slime blocks launch you up; done here because the player owns their character's physics
humanoid.Touched:Connect(function(part)
	if not CollectionService:HasTag(part, "JumpPad") or os.clock() - lastBounce < 0.3 then return end
	lastBounce = os.clock()

	local velocity = root.AssemblyLinearVelocity
	root.AssemblyLinearVelocity = Vector3.new(velocity.X, part:GetAttribute("Power"), velocity.Z)
end)
