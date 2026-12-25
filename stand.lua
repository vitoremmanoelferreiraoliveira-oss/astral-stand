-- Local-only cosmetic Requiem stand. No remotes, attacks, or physics interaction.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local modelName = "LocalRequiemStand_" .. player.UserId
local previous = workspace:FindFirstChild(modelName)
if previous then
	previous:Destroy()
end

local colors = {
	white = Color3.fromRGB(245, 248, 255),
	gold = Color3.fromRGB(255, 195, 72),
	cyan = Color3.fromRGB(105, 242, 255),
	blue = Color3.fromRGB(75, 86, 180),
	dark = Color3.fromRGB(28, 33, 61),
}

local model = Instance.new("Model")
model.Name = modelName
model.Parent = workspace

local parts = {}
local function add(name, size, offset, color, material, shape, kind, side, index)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Shape = shape or Enum.PartType.Block
	part.Color = color
	part.Material = material or Enum.Material.Metal
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.CFrame = offset
	part.Parent = model
	table.insert(parts, {
		part = part,
		offset = offset,
		kind = kind,
		side = side,
		index = index,
	})
end

-- Armor, helmet, and glowing face
add("Torso", Vector3.new(1.35, 1.55, 0.75), CFrame.new(0, 0.75, 0), colors.dark)
add("ChestArmor", Vector3.new(1.48, 0.7, 0.25), CFrame.new(0, 1.02, -0.46), colors.white)
add("ChestTrim", Vector3.new(1.22, 0.08, 0.12), CFrame.new(0, 1.34, -0.62), colors.gold)
add("WaistArmor", Vector3.new(1.15, 0.4, 0.7), CFrame.new(0, -0.18, 0), colors.blue)
add("Neck", Vector3.new(0.42, 0.25, 0.42), CFrame.new(0, 1.62, 0), colors.gold)
add("Head", Vector3.new(1.05, 1, 0.85), CFrame.new(0, 2.18, 0), colors.white, Enum.Material.SmoothPlastic, Enum.PartType.Ball)
add("Crown", Vector3.new(1.12, 0.2, 0.9), CFrame.new(0, 2.68, 0), colors.gold)
add("CrownPoint", Vector3.new(0.18, 0.38, 0.18), CFrame.new(0, 2.94, 0), colors.cyan, Enum.Material.Neon, Enum.PartType.Ball)
add("Visor", Vector3.new(0.78, 0.2, 0.08), CFrame.new(0, 2.25, -0.43), colors.dark)
add("EyeL", Vector3.new(0.15, 0.08, 0.05), CFrame.new(-0.2, 2.26, -0.49), colors.cyan, Enum.Material.Neon, nil, "pulse")
add("EyeR", Vector3.new(0.15, 0.08, 0.05), CFrame.new(0.2, 2.26, -0.49), colors.cyan, Enum.Material.Neon, nil, "pulse")
add("HeadGem", Vector3.new(0.16, 0.16, 0.08), CFrame.new(0, 2.54, -0.47), colors.cyan, Enum.Material.Neon, Enum.PartType.Ball, "pulse")

-- Layered clockwork core and animated hands
add("ClockRim", Vector3.new(0.15, 0.62, 0.62),
	CFrame.new(0, 0.86, -0.64) * CFrame.Angles(0, math.pi / 2, 0),
	colors.gold, Enum.Material.Metal, Enum.PartType.Cylinder)
add("ClockFace", Vector3.new(0.07, 0.47, 0.47),
	CFrame.new(0, 0.86, -0.73) * CFrame.Angles(0, math.pi / 2, 0),
	colors.dark, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
add("ClockCenter", Vector3.new(0.12, 0.12, 0.12), CFrame.new(0, 0.86, -0.81), colors.cyan, Enum.Material.Neon, Enum.PartType.Ball, "pulse")
add("ClockHandLong", Vector3.new(0.035, 0.3, 0.025), CFrame.new(0, 0.12, 0), colors.cyan, Enum.Material.Neon, nil, "clockLong")
add("ClockHandShort", Vector3.new(0.055, 0.2, 0.03), CFrame.new(0, 0.08, 0), colors.gold, Enum.Material.Neon, nil, "clockShort")
add("BackCore", Vector3.new(0.58, 0.58, 0.22), CFrame.new(0, 0.82, 0.48), colors.cyan, Enum.Material.Neon, Enum.PartType.Ball, "pulse")

for _, side in ipairs({-1, 1}) do
	add("Shoulder", Vector3.new(0.65, 0.48, 0.68),
		CFrame.new(side * 0.92, 1.18, 0), colors.gold, Enum.Material.Metal, Enum.PartType.Ball)
	add("ShoulderGem", Vector3.new(0.2, 0.2, 0.2),
		CFrame.new(side * 0.92, 1.2, -0.34), colors.cyan, Enum.Material.Neon, Enum.PartType.Ball, "pulse")
	add("UpperArm", Vector3.new(0.42, 0.72, 0.46),
		CFrame.new(0, -0.38, 0), side < 0 and colors.blue or colors.white,
		nil, nil, "arm", side)
	add("Forearm", Vector3.new(0.5, 0.58, 0.55),
		CFrame.new(0, -0.96, -0.04), colors.gold, nil, nil, "arm", side)
	add("Fist", Vector3.new(0.6, 0.5, 0.62),
		CFrame.new(0, -1.48, -0.1), colors.dark, Enum.Material.Metal, nil, "arm", side)
	add("KnuckleGlow", Vector3.new(0.42, 0.08, 0.04),
		CFrame.new(0, -1.43, -0.42), colors.cyan, Enum.Material.Neon, nil, "arm", side)

	for feather = 1, 5 do
		local offset = CFrame.new(side * (0.16 + feather * 0.23), feather * 0.1, 0)
			* CFrame.Angles(0, 0, side * math.rad(10 + feather * 5))
		add("RequiemFeather", Vector3.new(0.83 - feather * 0.035, 0.23, 0.15),
			offset, feather % 2 == 0 and colors.white or colors.gold,
			Enum.Material.Metal, nil, "wing", side)
		add("FeatherGlow", Vector3.new(0.56, 0.05, 0.04),
			offset * CFrame.new(0, 0, -0.09), colors.cyan,
			Enum.Material.Neon, nil, "wing", side)
	end
end

-- Halo runes and orbiting constellation stones
for i = 1, 10 do
	add("HaloRune", Vector3.new(0.15, 0.2, 0.15), CFrame.new(),
		i % 2 == 0 and colors.cyan or colors.gold,
		Enum.Material.Neon, Enum.PartType.Ball, "halo", nil, i)
end
for i = 1, 7 do
	add("OrbitingStar", Vector3.new(0.18, 0.18, 0.18), CFrame.new(),
		i % 2 == 0 and colors.cyan or colors.gold,
		Enum.Material.Neon, Enum.PartType.Ball, "orbit", nil, i)
end

local connection
model.Destroying:Connect(function()
	if connection then
		connection:Disconnect()
	end
end)

connection = RunService.RenderStepped:Connect(function()
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root or not humanoid or humanoid.Health <= 0 then
		model.Parent = nil
		return
	end

	model.Parent = workspace
	local t = os.clock()
	local bob = math.sin(t * 2.1) * 0.2
	local sway = math.sin(t * 0.75) * 0.1
	local base = root.CFrame * CFrame.new(-2.65, 1.25 + bob, 0.55)
		* CFrame.Angles(0, sway, math.sin(t * 1.2) * 0.025)

	for _, item in ipairs(parts) do
		if item.kind == "arm" then
			local swing = math.sin(t * 1.8 + item.side) * 0.11
			local pivot = base * CFrame.new(item.side * 1.02, 1.08, 0)
				* CFrame.Angles(swing, 0, item.side * (0.06 + math.sin(t * 1.4) * 0.035))
			item.part.CFrame = pivot * item.offset
		elseif item.kind == "wing" then
			local flap = item.side * (0.16 + math.sin(t * 2.7) * 0.3)
			local pivot = base * CFrame.new(item.side * 0.52, 1.12, 0.34)
				* CFrame.Angles(0, math.sin(t * 1.4) * 0.06, flap)
			item.part.CFrame = pivot * item.offset
		elseif item.kind == "halo" then
			local angle = t * 0.85 + item.index * math.pi * 2 / 10
			item.part.CFrame = base * CFrame.new(
				math.cos(angle) * 0.82,
				2.48 + math.sin(angle) * 0.58,
				-0.03
			)
		elseif item.kind == "orbit" then
			local angle = t * 1.15 + item.index * math.pi * 2 / 7
			item.part.CFrame = base * CFrame.new(
				math.cos(angle) * 1.85,
				0.5 + math.sin(angle * 2) * 0.4,
				math.sin(angle) * 1.3
			)
		elseif item.kind == "clockLong" then
			item.part.CFrame = base * CFrame.new(0, 0.86, -0.82)
				* CFrame.Angles(0, 0, t * 1.8) * item.offset
		elseif item.kind == "clockShort" then
			item.part.CFrame = base * CFrame.new(0, 0.86, -0.83)
				* CFrame.Angles(0, 0, -t * 0.45) * item.offset
		else
			item.part.CFrame = base * item.offset
			if item.kind == "pulse" then
				item.part.Transparency = 0.08 + (math.sin(t * 3.2) + 1) * 0.12
			end
		end
	end
end)
