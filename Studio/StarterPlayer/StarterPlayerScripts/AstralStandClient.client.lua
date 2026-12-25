-- Install as a LocalScript in StarterPlayerScripts in your own Roblox experience.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local remote = ReplicatedStorage:WaitForChild("AstralStandAttack")
local playerGui = player:WaitForChild("PlayerGui")

local gui = Instance.new("ScreenGui")
gui.Name = "AstralStandControls"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local button = Instance.new("TextButton")
button.Name = "PunchButton"
button.AnchorPoint = Vector2.new(1, 1)
button.Position = UDim2.new(1, -28, 1, -34)
button.Size = UDim2.fromOffset(154, 58)
button.BackgroundColor3 = Color3.fromRGB(35, 41, 74)
button.Text = "SOCO  [F]"
button.TextColor3 = Color3.fromRGB(245, 245, 255)
button.TextSize = 20
button.Font = Enum.Font.GothamBold
button.AutoButtonColor = true
button.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 14)
corner.Parent = button

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(255, 190, 62)
stroke.Thickness = 2
stroke.Parent = button

local lastRequest = 0
local function punch()
	local now = os.clock()
	if now - lastRequest < 0.2 then
		return
	end
	lastRequest = now
	remote:FireServer("Punch")
end

button.Activated:Connect(punch)
UserInputService.InputBegan:Connect(function(input, processed)
	if not processed and input.KeyCode == Enum.KeyCode.F then
		punch()
	end
end)
