-- Script Bay cho Roblox Điện Thoại (Hỗ trợ Joystick + Nút bấm GUI)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- 1. Tạo giao diện nút bấm trên màn hình
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "MobileFlyGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

local flyButton = Instance.new("TextButton")
flyButton.Size = UDim2.new(0, 100, 0, 45)
flyButton.Position = UDim2.new(0.8, 0, 0.3, 0) -- Vị trí góc phải màn hình
flyButton.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
flyButton.TextColor3 = Color3.fromRGB(255, 255, 255)
flyButton.Text = "BAY: TẮT"
flyButton.Font = Enum.Font.SourceSansBold
flyButton.TextSize = 18
flyButton.Draggable = true -- Cho phép kéo thả nút đến vị trí tùy ý
flyButton.Active = true
flyButton.Parent = screenGui

local uiCorner = Instance.new("UICorner")
uiCorner.CornerRadius = UDim.new(0, 8)
uiCorner.Parent = flyButton

-- 2. Thiết lập thông số bay
local flying = false
local speed = 50 -- Tốc độ bay
local bodyGyro, bodyVelocity, renderConnection

local function startFlying()
	local character = player.Character
	if not character then return end
	local hrp = character:FindFirstChild("HumanoidRootPart")
	local humanoid = character:FindFirstChild("Humanoid")
	if not hrp or not humanoid then return end

	flying = true
	flyButton.Text = "BAY: BẬT"
	flyButton.BackgroundColor3 = Color3.fromRGB(0, 170, 0)
	humanoid.PlatformStand = true

	bodyGyro = Instance.new("BodyGyro")
	bodyGyro.P = 9e4
	bodyGyro.maxTorque = Vector3.new(9e9, 9e9, 9e9)
	bodyGyro.cframe = hrp.CFrame
	bodyGyro.Parent = hrp

	bodyVelocity = Instance.new("BodyVelocity")
	bodyVelocity.velocity = Vector3.new(0, 0, 0)
	bodyVelocity.maxForce = Vector3.new(9e9, 9e9, 9e9)
	bodyVelocity.Parent = hrp

	renderConnection = RunService.RenderStepped:Connect(function()
		if not flying then return end
		local camera = workspace.CurrentCamera
		-- Lấy hướng di chuyển từ cần điều khiển (Joystick) trên điện thoại
		local moveDir = humanoid.MoveDirection
		
		if moveDir.Magnitude > 0 then
			-- Tính hướng bay theo góc nhìn của camera kết hợp hướng kéo Joystick
			local camLook = camera.CFrame.LookVector
			local camRight = camera.CFrame.RightVector
			local flatLook = Vector3.new(camLook.X, 0, camLook.Z).Unit
			local flatRight = Vector3.new(camRight.X, 0, camRight.Z).Unit
			
			local forwardAmount = moveDir:Dot(flatLook)
			local rightAmount = moveDir:Dot(flatRight)
			
			local flyVector = (camLook * forwardAmount) + (camRight * rightAmount)
			bodyVelocity.velocity = flyVector.Unit * speed
		else
			bodyVelocity.velocity = Vector3.new(0, 0, 0)
		end
		
		bodyGyro.cframe = camera.CFrame
	end)
end

local function stopFlying()
	flying = false
	flyButton.Text = "BAY: TẮT"
	flyButton.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
	
	if renderConnection then renderConnection:Disconnect() end
	if bodyGyro then bodyGyro:Destroy() end
	if bodyVelocity then bodyVelocity:Destroy() end
	
	local character = player.Character
	if character and character:FindFirstChild("Humanoid") then
		character.Humanoid.PlatformStand = false
	end
end

-- Bấm nút để bật/tắt
flyButton.MouseButton1Click:Connect(function()
	if flying then
		stopFlying()
	else
		startFlying()
	end
end)
