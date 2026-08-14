local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local AimEnabled = false
local WallCheck = true
local FOV = 250
local Smoothness = 0.15

local Gui = Instance.new("ScreenGui")
Gui.Name = "SouriHub"
Gui.ResetOnSpawn = false
Gui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local Main = Instance.new("Frame")
Main.Size = UDim2.fromOffset(260, 210)
Main.Position = UDim2.new(0.5, -130, 0.5, -105)
Main.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
Main.BorderSizePixel = 0
Main.Parent = Gui

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 10)
Corner.Parent = Main

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 40)
Title.BackgroundTransparency = 1
Title.Text = "SOURI HUB"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.TextSize = 22
Title.Font = Enum.Font.GothamBold
Title.Parent = Main

local AimButton = Instance.new("TextButton")
AimButton.Size = UDim2.new(1, -30, 0, 40)
AimButton.Position = UDim2.fromOffset(15, 50)
AimButton.Text = "Aimbot: OFF"
AimButton.TextSize = 16
AimButton.Font = Enum.Font.GothamBold
AimButton.TextColor3 = Color3.new(1, 1, 1)
AimButton.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
AimButton.Parent = Main

local AimCorner = Instance.new("UICorner")
AimCorner.CornerRadius = UDim.new(0, 7)
AimCorner.Parent = AimButton

local FOVLabel = Instance.new("TextLabel")
FOVLabel.Size = UDim2.new(1, -30, 0, 30)
FOVLabel.Position = UDim2.fromOffset(15, 100)
FOVLabel.BackgroundTransparency = 1
FOVLabel.Text = "FOV: 250"
FOVLabel.TextColor3 = Color3.new(1, 1, 1)
FOVLabel.TextSize = 16
FOVLabel.Font = Enum.Font.Gotham
FOVLabel.Parent = Main

local FOVBox = Instance.new("TextBox")
FOVBox.Size = UDim2.new(1, -30, 0, 35)
FOVBox.Position = UDim2.fromOffset(15, 135)
FOVBox.PlaceholderText = "1 - 10000"
FOVBox.Text = "250"
FOVBox.TextSize = 15
FOVBox.Font = Enum.Font.Gotham
FOVBox.TextColor3 = Color3.new(1, 1, 1)
FOVBox.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
FOVBox.Parent = Main

local BoxCorner = Instance.new("UICorner")
BoxCorner.CornerRadius = UDim.new(0, 7)
BoxCorner.Parent = FOVBox

AimButton.MouseButton1Click:Connect(function()
	AimEnabled = not AimEnabled
	AimButton.Text = AimEnabled and "Aimbot: ON" or "Aimbot: OFF"
end)

FOVBox.FocusLost:Connect(function()
	local value = tonumber(FOVBox.Text)

	if value then
		FOV = math.clamp(math.floor(value), 1, 10000)
		FOVBox.Text = tostring(FOV)
		FOVLabel.Text = "FOV: " .. FOV
	end
end)

local function GetClosestPlayer()
	local closest = nil
	local closestDistance = FOV

	local screenCenter = Vector2.new(
		Camera.ViewportSize.X / 2,
		Camera.ViewportSize.Y / 2
	)

	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= LocalPlayer and player.Character then
			local character = player.Character
			local humanoid = character:FindFirstChildOfClass("Humanoid")
			local head = character:FindFirstChild("Head")

			if humanoid and humanoid.Health > 0 and head then
				local screenPosition, onScreen =
					Camera:WorldToViewportPoint(head.Position)

				if onScreen then
					local distance = (
						Vector2.new(screenPosition.X, screenPosition.Y)
						- screenCenter
					).Magnitude

					if distance < closestDistance then
						local visible = true

						if WallCheck then
							local origin = Camera.CFrame.Position
							local direction = head.Position - origin

							local params = RaycastParams.new()
							params.FilterType = Enum.RaycastFilterType.Exclude
							params.FilterDescendantsInstances = {
								LocalPlayer.Character
							}

							local result = workspace:Raycast(
								origin,
								direction,
								params
							)

							visible =
								result == nil
								or result.Instance:IsDescendantOf(character)
						end

						if visible then
							closestDistance = distance
							closest = head
						end
					end
				end
			end
		end
	end

	return closest
end

RunService.RenderStepped:Connect(function()
	if not AimEnabled then
		return
	end

	local target = GetClosestPlayer()

	if target then
		local targetCFrame = CFrame.lookAt(
			Camera.CFrame.Position,
			target.Position
		)

		Camera.CFrame = Camera.CFrame:Lerp(
			targetCFrame,
			Smoothness
		)
	end
end)
