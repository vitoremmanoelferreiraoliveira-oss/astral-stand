-- Install as a Script in ServerScriptService in your own Roblox experience.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ATTACK_RANGE = 5.5
local ATTACK_COOLDOWN = 1.1
local HIT_DELAY = 0.16
local PUNCH_DURATION = 0.46
local MAX_HORIZONTAL_SPEED = 28

local remote = ReplicatedStorage:FindFirstChild("AstralStandAttack")
if remote and not remote:IsA("RemoteEvent") then
	error("ReplicatedStorage.AstralStandAttack must be a RemoteEvent")
end
if not remote then
	remote = Instance.new("RemoteEvent")
	remote.Name = "AstralStandAttack"
	remote.Parent = ReplicatedStorage
end

local colors = {
	ivory = Color3.fromRGB(235, 239, 255),
	gold = Color3.fromRGB(255, 190, 62),
	blue = Color3.fromRGB(70, 91, 190),
	cyan = Color3.fromRGB(93, 235, 255),
	dark = Color3.fromRGB(28, 33, 61),
}

local stands = {}
local statesByUserId = {}

local function addPart(model, name, size, offset, color, material, shape, armSide, orbitIndex)
	local part = Instance.new("Part")
	part.Name = name
	part.Size = size
	part.Shape = shape or Enum.PartType.Block
	part.Color = color
	part.Material = material or Enum.Material.Metal
	part.Transparency = 0
	part.Anchored = true
	part.CanCollide = false
	part.CanTouch = false
	part.CanQuery = false
	part.CastShadow = false
	part.CFrame = offset
	part.Parent = model

	local entry = {
		part = part,
		localCFrame = offset,
		armSide = armSide,
		orbitIndex = orbitIndex,
	}
	local state = statesByUserId[model:GetAttribute("OwnerUserId")]
	if not state then
		error("Stand state was not initialized before creating its parts")
	end
	table.insert(state.parts, entry)
	return part
end

local function createStand(player)
	local previous = stands[player]
	if previous then
		previous.model:Destroy()
		statesByUserId[player.UserId] = nil
		stands[player] = nil
	end

	local model = Instance.new("Model")
	model.Name = "Relojoeiro_" .. player.UserId
	model:SetAttribute("OwnerUserId", player.UserId)
	model.Parent = workspace

	local state = {
		model = model,
		parts = {},
		nextPunchAt = 0,
		punchStart = nil,
		punchResolved = false,
		lastHitAt = {},
	}
	stands[player] = state
	statesByUserId[player.UserId] = state

	local function add(name, size, offset, color, material, shape)
		return addPart(model, name, size, offset, color, material, shape)
	end

	local function armPart(name, side, size, offset, color, material, shape)
		return addPart(model, name, size, offset, color, material, shape, side)
	end

	add("CoreBody", Vector3.new(1.35, 1.55, 0.78), CFrame.new(0, 0.75, 0), colors.dark)
	add("ChestArmor", Vector3.new(1.48, 0.72, 0.28), CFrame.new(0, 1.02, -0.48), colors.ivory)
	add("WaistArmor", Vector3.new(1.16, 0.38, 0.72), CFrame.new(0, -0.18, 0), colors.blue)
	add("Neck", Vector3.new(0.42, 0.28, 0.42), CFrame.new(0, 1.63, 0), colors.gold)
	add("Head", Vector3.new(1.08, 1.02, 0.88), CFrame.new(0, 2.2, 0), colors.ivory, Enum.Material.SmoothPlastic, Enum.PartType.Ball)
	add("Crown", Vector3.new(1.12, 0.22, 0.94), CFrame.new(0, 2.72, 0), colors.gold)
	add("Visor", Vector3.new(0.78, 0.22, 0.12), CFrame.new(0, 2.27, -0.44), colors.dark, Enum.Material.Metal)
	add("EyeLeft", Vector3.new(0.16, 0.09, 0.06), CFrame.new(-0.2, 2.28, -0.51), colors.cyan, Enum.Material.Neon)
	add("EyeRight", Vector3.new(0.16, 0.09, 0.06), CFrame.new(0.2, 2.28, -0.51), colors.cyan, Enum.Material.Neon)
	add("ChestClock", Vector3.new(0.16, 0.58, 0.58), CFrame.new(0, 0.83, -0.66) * CFrame.Angles(0, math.pi / 2, 0), colors.gold, Enum.Material.Metal, Enum.PartType.Cylinder)
	add("ClockFace", Vector3.new(0.05, 0.4, 0.4), CFrame.new(0, 0.83, -0.76) * CFrame.Angles(0, math.pi / 2, 0), colors.dark, Enum.Material.SmoothPlastic, Enum.PartType.Cylinder)
	add("ClockHand", Vector3.new(0.04, 0.25, 0.035), CFrame.new(0, 0.88, -0.79) * CFrame.Angles(0, 0, -0.45), colors.cyan, Enum.Material.Neon)
	add("LeftShoulder", Vector3.new(0.68, 0.48, 0.72), CFrame.new(-0.92, 1.2, 0), colors.gold, Enum.Material.Metal, Enum.PartType.Ball)
	add("RightShoulder", Vector3.new(0.68, 0.48, 0.72), CFrame.new(0.92, 1.2, 0), colors.gold, Enum.Material.Metal, Enum.PartType.Ball)
	add("BackCore", Vector3.new(0.62, 0.62, 0.22), CFrame.new(0, 0.82, 0.48), colors.cyan, Enum.Material.Neon, Enum.PartType.Ball)

	for _, side in ipairs({-1, 1}) do
		local armColor = side < 0 and colors.blue or colors.ivory
		armPart("UpperArm", side, Vector3.new(0.42, 0.72, 0.46), CFrame.new(0, -0.38, 0), armColor)
		armPart("Forearm", side, Vector3.new(0.52, 0.58, 0.56), CFrame.new(0, -0.96, -0.04), colors.gold)
		armPart("Fist", side, Vector3.new(0.62, 0.5, 0.64), CFrame.new(0, -1.48, -0.12), colors.dark, Enum.Material.Metal)
		armPart("KnucklePlate", side, Vector3.new(0.48, 0.16, 0.14), CFrame.new(0, -1.39, -0.46), colors.cyan, Enum.Material.Neon)
	end

	for i = 1, 6 do
		addPart(model, "OrbitingStar", Vector3.new(0.22, 0.22, 0.22), CFrame.new(), colors.gold, Enum.Material.Neon, Enum.PartType.Ball, nil, i)
	end
end

local function getLivingCharacter(player)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not humanoid or humanoid.Health <= 0 or not root then
		return nil
	end
	return character, humanoid, root
end

local function resolvePunch(player, state, now)
	local _, _, attackerRoot = getLivingCharacter(player)
	if not attackerRoot then
		return
	end

	local bestPlayer
	local bestRoot
	local bestDistance = ATTACK_RANGE
	for _, targetPlayer in ipairs(Players:GetPlayers()) do
		if targetPlayer ~= player and not (player.Team and targetPlayer.Team == player.Team) then
			local targetCharacter, targetHumanoid, targetRoot = getLivingCharacter(targetPlayer)
			if targetCharacter and targetHumanoid and targetRoot and not targetCharacter:FindFirstChildOfClass("ForceField") then
				local delta = targetRoot.Position - attackerRoot.Position
				local horizontal = Vector3.new(delta.X, 0, delta.Z)
				local distance = horizontal.Magnitude
				local direction = distance > 0 and horizontal.Unit or attackerRoot.CFrame.LookVector
				local facing = attackerRoot.CFrame.LookVector:Dot(direction)
				if distance <= bestDistance and math.abs(delta.Y) <= 4.5 and facing >= 0.25 then
					bestPlayer = targetPlayer
					bestRoot = targetRoot
					bestDistance = distance
				end
			end
		end
	end

	if not bestPlayer or not bestRoot then
		return
	end
	if now - (state.lastHitAt[bestPlayer] or 0) < 0.8 then
		return
	end
	state.lastHitAt[bestPlayer] = now

	local offset = bestRoot.Position - attackerRoot.Position
	local direction = Vector3.new(offset.X, 0, offset.Z)
	if direction.Magnitude < 0.001 then
		direction = Vector3.new(attackerRoot.CFrame.LookVector.X, 0, attackerRoot.CFrame.LookVector.Z)
	end
	direction = direction.Unit

	local velocity = bestRoot.AssemblyLinearVelocity
	local horizontalVelocity = Vector3.new(velocity.X, 0, velocity.Z) + direction * 12
	if horizontalVelocity.Magnitude > MAX_HORIZONTAL_SPEED then
		horizontalVelocity = horizontalVelocity.Unit * MAX_HORIZONTAL_SPEED
	end
	bestRoot.AssemblyLinearVelocity = Vector3.new(
		horizontalVelocity.X,
		math.clamp(velocity.Y + 5, -20, 12),
		horizontalVelocity.Z
	)
end

remote.OnServerEvent:Connect(function(player, action)
	if action ~= "Punch" then
		return
	end
	local state = stands[player]
	if not state or not getLivingCharacter(player) then
		return
	end

	local now = os.clock()
	if now < state.nextPunchAt then
		return
	end
	state.nextPunchAt = now + ATTACK_COOLDOWN
	state.punchStart = now
	state.punchResolved = false
end)

Players.PlayerAdded:Connect(createStand)
Players.PlayerRemoving:Connect(function(player)
	local state = stands[player]
	if state then
		state.model:Destroy()
		stands[player] = nil
		statesByUserId[player.UserId] = nil
	end
end)

for _, player in ipairs(Players:GetPlayers()) do
	createStand(player)
end

RunService.Heartbeat:Connect(function()
	local now = os.clock()
	for player, state in pairs(stands) do
		local _, _, root = getLivingCharacter(player)
		if not root then
			state.model.Parent = nil
			continue
		end
		state.model.Parent = workspace

		local bob = math.sin(now * 2.2) * 0.12
		local base = root.CFrame * CFrame.new(-2.65, 1.25 + bob, 0.55) * CFrame.Angles(0, math.sin(now * 0.7) * 0.08, 0)
		local punch = 0
		if state.punchStart then
			local elapsed = now - state.punchStart
			if elapsed >= HIT_DELAY and not state.punchResolved then
				state.punchResolved = true
				resolvePunch(player, state, now)
			end
			if elapsed <= PUNCH_DURATION then
				punch = math.sin(math.pi * math.clamp(elapsed / PUNCH_DURATION, 0, 1))
			else
				state.punchStart = nil
			end
		end

		for _, entry in ipairs(state.parts) do
			local partCFrame
			if entry.armSide then
				local angle = entry.armSide > 0 and math.rad(76) * punch or math.rad(-6) * punch
				local pivot = base * CFrame.new(entry.armSide * 1.02, 1.08, 0)
					* CFrame.Angles(angle, 0, entry.armSide * math.rad(7))
				partCFrame = pivot * entry.localCFrame
			elseif entry.orbitIndex then
				local angle = now * 1.35 + entry.orbitIndex * math.pi / 3
				partCFrame = base * CFrame.new(math.cos(angle) * 1.9, 0.45 + math.sin(angle * 2) * 0.35, math.sin(angle) * 1.35)
			else
				partCFrame = base * entry.localCFrame
			end
			entry.part.CFrame = partCFrame
		end
	end
end)
