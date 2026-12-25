-- Install as a Script in ServerScriptService alongside AstralStandServer.
-- Adds animated Requiem wings, a rotating halo, and a brighter chest core.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local states = setmetatable({}, { __mode = "k" })
local gold = Color3.fromRGB(255, 195, 72)
local ivory = Color3.fromRGB(246, 248, 255)
local cyan = Color3.fromRGB(105, 242, 255)

local function addPart(model, state, name, size, color, material, shape, entry)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Shape = shape or Enum.PartType.Block
	part.Color = color
	part.Material = material
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.Parent = model
	entry.part = part
	table.insert(state.parts, entry)
end

local function addModelDetails(model)
	if not model:IsA("Model") or string.sub(model.Name, 1, 11) ~= "Relojoeiro_" or states[model] then
		return
	end

	local ownerUserId = model:GetAttribute("OwnerUserId")
	if typeof(ownerUserId) ~= "number" then
		return
	end

	local state = { ownerUserId = ownerUserId, parts = {} }
	states[model] = state

	for _, side in ipairs({ -1, 1 }) do
		for feather = 1, 4 do
			local offset = CFrame.new(side * (0.2 + feather * 0.25), 0.02 + feather * 0.09, 0)
				* CFrame.Angles(0, 0, side * math.rad(10 + feather * 5))
			addPart(model, state, "RequiemFeather", Vector3.new(0.82 - feather * 0.04, 0.23, 0.16),
				feather % 2 == 0 and ivory or gold, Enum.Material.Metal, Enum.PartType.Block,
				{ wingSide = side, localCFrame = offset })
			addPart(model, state, "FeatherLight", Vector3.new(0.58 - feather * 0.03, 0.055, 0.045),
				cyan, Enum.Material.Neon, Enum.PartType.Block,
				{ wingSide = side, localCFrame = offset * CFrame.new(0, 0, -0.105) })
		end
	end

	for index = 1, 8 do
		addPart(model, state, "RequiemHaloRune", Vector3.new(0.16, 0.16, 0.16),
			index % 2 == 0 and cyan or gold, Enum.Material.Neon, Enum.PartType.Ball,
			{ haloIndex = index })
	end

	addPart(model, state, "RequiemCore", Vector3.new(0.25, 0.25, 0.12),
		cyan, Enum.Material.Neon, Enum.PartType.Ball,
		{ localCFrame = CFrame.new(0, 0.83, -0.84) })

	model.Destroying:Connect(function()
		states[model] = nil
	end)
end

for _, child in ipairs(workspace:GetChildren()) do
	addModelDetails(child)
end
workspace.ChildAdded:Connect(addModelDetails)

RunService.Heartbeat:Connect(function()
	local now = os.clock()
	for model, state in pairs(states) do
		local player = Players:GetPlayerByUserId(state.ownerUserId)
		local character = player and player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if root and humanoid and humanoid.Health > 0 then
			local bob = math.sin(now * 2.2) * 0.12
			local base = root.CFrame * CFrame.new(-2.65, 1.25 + bob, 0.55)
				* CFrame.Angles(0, math.sin(now * 0.7) * 0.08, 0)

			for _, entry in ipairs(state.parts) do
				if entry.wingSide then
					local flap = entry.wingSide * (0.12 + math.sin(now * 2.6) * 0.24)
					local pivot = base * CFrame.new(entry.wingSide * 0.52, 1.12, 0.34)
						* CFrame.Angles(0, 0, flap)
					entry.part.CFrame = pivot * entry.localCFrame
				elseif entry.haloIndex then
					local angle = now * 0.9 + entry.haloIndex * math.pi / 4
					entry.part.CFrame = base * CFrame.new(
						math.cos(angle) * 0.78,
						2.42 + math.sin(angle) * 0.5,
						-0.08
					)
				else
					entry.part.CFrame = base * entry.localCFrame
				end
			end
		end
	end
end)
