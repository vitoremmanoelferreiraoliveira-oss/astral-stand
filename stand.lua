local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer

local branco = Color3.fromRGB(245, 245, 255)
local dourado = Color3.fromRGB(255, 196, 60)
local anil = Color3.fromRGB(70, 60, 160)

local antigo = workspace:FindFirstChild("Relojoeiro_" .. player.UserId)
if antigo then antigo:Destroy() end

local modelo = Instance.new("Model")
modelo.Name = "Relojoeiro_" .. player.UserId
modelo.Parent = workspace

local partes = {}

local function criar(tipo, tamanho, posicao, cor, formato)
	local p = Instance.new("Part")
	p.Shape = formato or Enum.PartType.Block
	p.Size = tamanho
	p.Position = posicao
	p.Color = cor
	p.Material = Enum.Material.Neon
	p.Transparency = 0.25
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false
	p.Parent = modelo
	table.insert(partes, {
		parte = p,
		tipo = tipo,
		pos = posicao,
		destaque = cor == dourado,
	})
end

local bola = Enum.PartType.Ball

criar("corpo", Vector3.new(1.5, 1.8, 0.8), Vector3.zero, branco)
criar("corpo", Vector3.new(1.1, 1.1, 1.1), Vector3.new(0, 1.55, 0), branco, bola)
criar("corpo", Vector3.new(1.4, 0.2, 1.4), Vector3.new(0, 2.3, 0), dourado)
criar("corpo", Vector3.new(0.8, 0.8, 0.15), Vector3.new(0, 0.2, -0.5), anil)
criar("ponteiro", Vector3.new(0.08, 0.38, 0.05), Vector3.new(0, 0.2, -0.62), dourado)
criar("bracoE", Vector3.new(0.5, 1.7, 0.5), Vector3.new(-1.05, 0, 0), dourado)
criar("bracoD", Vector3.new(0.5, 1.7, 0.5), Vector3.new(1.05, 0, 0), dourado)
criar("corpo", Vector3.new(0.9, 1.4, 0.5), Vector3.new(0, -1.65, 0), anil)

for i = 1, 6 do
	criar("estrela", Vector3.new(0.25, 0.25, 0.25),
		Vector3.new(i, 0, 0), dourado, bola)
end

RunService.Heartbeat:Connect(function()
	local personagem = player.Character
	local raiz = personagem and personagem:FindFirstChild("HumanoidRootPart")

	if not raiz then
		modelo.Parent = nil
		return
	end

	local tempo = os.clock()
	modelo.Parent = workspace

	local base = raiz.CFrame
		* CFrame.new(-2.4, 1.3 + math.sin(tempo * 2) * 0.25, 0.8)

	for _, item in ipairs(partes) do
		local cf = base * CFrame.new(item.pos)

		if item.tipo == "bracoE" or item.tipo == "bracoD" then
			local lado = item.tipo == "bracoE" and -1 or 1
			cf = base * CFrame.new(item.pos + Vector3.new(0, 0.8, 0))
				* CFrame.Angles(
					math.sin(tempo * 2) * 0.15,
					0,
					lado * (0.2 + math.sin(tempo * 2) * 0.1)
				)
				* CFrame.new(0, -0.8, 0)
		elseif item.tipo == "ponteiro" then
			cf = cf * CFrame.Angles(0, 0, tempo * 3)
				* CFrame.new(0, 0.17, 0)
		elseif item.tipo == "estrela" then
			local angulo = tempo * 1.5 + item.pos.X * math.pi / 3
			cf = base * CFrame.new(
				math.cos(angulo) * 2,
				math.sin(angulo * 2) * 0.4,
				math.sin(angulo) * 2
			)
		end

		item.parte.CFrame = cf
	end
end)
