-- RBLXC Luas - Advanced Animated & Resizable Admin Panel
-- Place inside StarterPlayerScripts as a LocalScript

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

-- Get Raw Control Input (For camera-directed flight on Mobile & PC)
local controlModule
task.spawn(function()
	local PlayerModule = require(player:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule"))
	controlModule = PlayerModule:GetControls()
end)

-- UI Setup
local gui = Instance.new("ScreenGui")
gui.Name = "RBLXC Luas"
gui.ResetOnSpawn = false
gui.Parent = player.PlayerGui

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(320, 390)
main.Position = UDim2.fromScale(.15, .25)
main.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
main.BorderSizePixel = 0
main.ClipsDescendants = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 15)

-- Top Bar
local top = Instance.new("Frame")
top.Size = UDim2.new(1, 0, 0, 55)
top.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
top.BorderSizePixel = 0
top.Parent = main
Instance.new("UICorner", top).CornerRadius = UDim.new(0, 15)

local filler = Instance.new("Frame")
filler.Size = UDim2.new(1, 0, 0, 15)
filler.Position = UDim2.new(0, 0, 1, -15)
filler.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
filler.BorderSizePixel = 0
filler.Parent = top

local title = Instance.new("TextLabel")
title.Size = UDim2.new(0.8, 0, 1, 0)
title.Position = UDim2.new(0, 15, 0, 0)
title.BackgroundTransparency = 1
title.Text = "★ RBLXC LUAS ★"
title.Font = Enum.Font.Michroma -- Sleek geometric scifi font
title.TextScaled = true
title.TextColor3 = Color3.fromRGB(230, 240, 255)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = top

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(32, 32)
close.Position = UDim2.new(1, -45, 0, 11)
close.Text = "×"
close.Font = Enum.Font.GothamBold
close.TextSize = 24
close.TextColor3 = Color3.fromRGB(200, 200, 200)
close.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
close.Parent = top
Instance.new("UICorner", close).CornerRadius = UDim.new(1, 0)

-- Content Scaling Wrapper to auto-adjust contents on panel resize
local container = Instance.new("Frame")
container.Size = UDim2.new(1, -40, 1, -75)
container.Position = UDim2.fromOffset(20, 65)
container.BackgroundTransparency = 1
container.Parent = main

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 12)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
layout.Parent = container

-- Reopen Button
local reopen = Instance.new("TextButton")
reopen.Size = UDim2.fromOffset(150, 45)
reopen.Position = UDim2.fromOffset(20, 20)
reopen.Text = "★ RBLXC"
reopen.Font = Enum.Font.Michroma
reopen.TextSize = 14
reopen.TextColor3 = Color3.new(1, 1, 1)
reopen.BackgroundColor3 = Color3.fromRGB(22, 22, 28)
reopen.Visible = false
reopen.Parent = gui
Instance.new("UICorner", reopen).CornerRadius = UDim.new(1, 0)

close.MouseButton1Click:Connect(function() main.Visible = false reopen.Visible = true end)
reopen.MouseButton1Click:Connect(function() main.Visible = true reopen.Visible = false end)

-- Resize Handle (Bottom Right Corner)
local resizeHandle = Instance.new("ImageLabel")
resizeHandle.Size = UDim2.fromOffset(18, 18)
resizeHandle.Position = UDim2.new(1, -18, 1, -18)
resizeHandle.BackgroundTransparency = 1
resizeHandle.Image = "rbxassetid://6031305716" -- Diagonal resize arrow icon
resizeHandle.ImageColor3 = Color3.fromRGB(100, 100, 120)
resizeHandle.ZIndex = 10
resizeHandle.Parent = main

-- Window Drag Engine
local dragActive, resizeActive = false, false
local dragStart, startPos, startSize

top.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragActive = true
		dragStart = input.Position
		startPos = main.Position
	end
end)

resizeHandle.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		resizeActive = true
		dragStart = input.Position
		startSize = main.Size
		input.Intercepted = true
	end
end)

UIS.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		if dragActive then
			local delta = input.Position - dragStart
			main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		elseif resizeActive then
			local delta = input.Position - dragStart
			local newX = math.clamp(startSize.X.Offset + delta.X, 260, 600)
			local newY = math.clamp(startSize.Y.Offset + delta.Y, 320, 700)
			main.Size = UDim2.fromOffset(newX, newY)
		end
	end
end)

local function endDrag() dragActive = false resizeActive = false end
UIS.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		endDrag()
	end
end)

-- Visual Flash and FX Pipeline Engine
local function applyEffects(element, isActiveSignal)
	-- White Flash overlay frame
	local flash = Instance.new("Frame")
	flash.Size = UDim2.fromScale(1, 1)
	flash.BackgroundColor3 = Color3.new(1, 1, 1)
	flash.BackgroundTransparency = 0
	flash.ZIndex = 4
	flash.Parent = element
	Instance.new("UICorner", flash).CornerRadius = UDim.new(1, 0)
	
	TweenService:Create(flash, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundTransparency = 1}):Play()
	task.delay(0.4, function() flash:Destroy() end)
	
	-- Theme Swap Based on State Toggle
	if isActiveSignal ~= nil then
		if isActiveSignal then
			TweenService:Create(element, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(0, 0, 0)}):Play()
			element.TextColor3 = Color3.fromRGB(255, 255, 255)
			
			-- Launch particle thread loop for shooting stars animation
			task.spawn(function()
				while element:GetAttribute("ActiveFX") == true do
					task.wait(math.random(1, 3) * 0.1)
					if not element:GetAttribute("ActiveFX") then break end
					
					local star = Instance.new("Frame")
					star.Size = UDim2.fromOffset(math.random(15, 35), 2)
					star.Position = UDim2.new(0, -40, math.random(20, 80) * 0.01, 0)
					star.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					star.ZIndex = 2
					star.Parent = element
					Instance.new("UICorner", star).CornerRadius = UDim.new(1, 0)
					
					local targetPos = UDim2.new(1, 10, star.Position.Y.Scale, 0)
					local t = TweenService:Create(star, TweenInfo.new(0.6, Enum.EasingStyle.Linear), {Position = targetPos, BackgroundTransparency = 0.5})
					t:Play()
					t.Completed:Connect(function() star:Destroy() end)
				end
			end)
		else
			TweenService:Create(element, TweenInfo.new(0.2), {BackgroundColor3 = Color3.fromRGB(35, 35, 42)}):Play()
			element.TextColor3 = Color3.fromRGB(180, 190, 200)
		end
	end
end

-- UI Component Generation Builders
local function createPillBox(placeholder)
	local b = Instance.new("TextBox")
	b.Size = UDim2.new(1, 0, 0, 45)
	b.PlaceholderText = placeholder
	b.PlaceholderColor3 = Color3.fromRGB(100, 110, 120)
	b.Text = ""
	b.TextScaled = true
	b.Font = Enum.Font.GothamMedium
	b.TextColor3 = Color3.fromRGB(180, 190, 200)
	b.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
	b.ClipsDescendants = true
	b.Parent = container
	Instance.new("UICorner", b).CornerRadius = UDim.new(1, 0)
	
	local padding = Instance.new("UIPadding")
	padding.PaddingTop, padding.PaddingBottom = UDim.new(0, 8), UDim.new(0, 8)
	padding.Parent = b
	
	b.FocusLost:Connect(function() applyEffects(b, false) end)
	return b
end

local flyButton = Instance.new("TextButton")
flyButton.Size = UDim2.new(1, 0, 0, 45)
flyButton.Text = "Fly OFF"
flyButton.Font = Enum.Font.Michroma
flyButton.TextScaled = true
flyButton.TextColor3 = Color3.fromRGB(180, 190, 200)
flyButton.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
flyButton.ClipsDescendants = true
flyButton.Parent = container
Instance.new("UICorner", flyButton).CornerRadius = UDim.new(1, 0)

local speedBox = createPillBox("Walk Speed")
local jumpBox = createPillBox("Jump Power")

-- Slider UI Component Frame
local sliderContainer = Instance.new("Frame")
sliderContainer.Size = UDim2.new(1, 0, 0, 55)
sliderContainer.BackgroundTransparency = 1
sliderContainer.Parent = container

local sliderLabel = Instance.new("TextLabel")
sliderLabel.Size = UDim2.new(1, 0, 0, 20)
sliderLabel.BackgroundTransparency = 1
sliderLabel.Text = "Fly Speed: 100"
sliderLabel.Font = Enum.Font.Michroma
sliderLabel.TextColor3 = Color3.fromRGB(150, 160, 180)
sliderLabel.TextSize = 13
sliderLabel.Parent = sliderContainer

local sliderTrack = Instance.new("Frame")
sliderTrack.Size = UDim2.new(1, 0, 0, 16)
sliderTrack.Position = UDim2.new(0, 0, 0, 25)
sliderTrack.BackgroundColor3 = Color3.fromRGB(28, 28, 35)
sliderTrack.Parent = sliderContainer
Instance.new("UICorner", sliderTrack).CornerRadius = UDim.new(1, 0)

local sliderFill = Instance.new("Frame")
sliderFill.Size = UDim2.new(0.2, 0, 1, 0)
sliderFill.BackgroundColor3 = Color3.fromRGB(60, 60, 75)
sliderFill.Parent = sliderTrack
Instance.new("UICorner", sliderFill).CornerRadius = UDim.new(1, 0)

local sliderKnob = Instance.new("TextButton")
sliderKnob.Size = UDim2.fromOffset(24, 24)
sliderKnob.Position = UDim2.new(1, -12, 0.5, 0)
sliderKnob.AnchorPoint = Vector2.new(0.5, 0.5)
sliderKnob.BackgroundColor3 = Color3.new(1, 1, 1)
sliderKnob.Text = ""
sliderKnob.Parent = sliderFill
Instance.new("UICorner", sliderKnob).CornerRadius = UDim.new(1, 0)

-- State Logic variables
local char, hum, root
local targetWalkSpeed = 16
local targetJumpPower = 50
local flySpeed = 100
local flying = false
local bodyVelocity, bodyGyro

local function updateCharacterReferences(character)
	char = character
	hum = character:WaitForChild("Humanoid")
	root = character:WaitForChild("HumanoidRootPart")
	
	hum.WalkSpeed = targetWalkSpeed
	hum.UseJumpPower = true
	hum.JumpPower = targetJumpPower
	
	if flying then
		flying = false
		flyButton:SetAttribute("ActiveFX", false)
		flyButton.Text = "Fly OFF"
		applyEffects(flyButton, false)
	end
end

if player.Character then updateCharacterReferences(player.Character) end
player.CharacterAdded:Connect(updateCharacterReferences)

-- TextBox Handlers
speedBox.FocusLost:Connect(function()
	local n = tonumber(speedBox.Text)
	if n then 
		targetWalkSpeed = math.clamp(n, 1, 500)
		if hum then hum.WalkSpeed = targetWalkSpeed end
	end
end)

jumpBox.FocusLost:Connect(function()
	local n = tonumber(jumpBox.Text)
	if n then
		targetJumpPower = math.clamp(n, 1, 500)
		if hum then
			hum.UseJumpPower = true
			hum.JumpPower = targetJumpPower
		end
	end
end)

-- Slider Controller Mechanics
local sliderDragging = false
local minSpeed, maxSpeed = 10, 500

sliderKnob.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		sliderDragging = true
	end
end)

UIS.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		sliderDragging = false
	end
end)

UIS.InputChanged:Connect(function(input)
	if sliderDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		local mouseX = input.Position.X
		local trackX = sliderTrack.AbsolutePosition.X
		local trackWidth = sliderTrack.AbsoluteSize.X
		
		local alpha = math.clamp((mouseX - trackX) / trackWidth, 0, 1)
		sliderFill.Size = UDim2.new(alpha, 0, 1, 0)
		
		flySpeed = math.floor(minSpeed + ((maxSpeed - minSpeed) * alpha))
		sliderLabel.Text = "Fly Speed: " .. tostring(flySpeed)
	end
end)

-- HD Admin Engine Initialization
flyButton.MouseButton1Click:Connect(function()
	if not root or not hum then return end
	flying = not flying
	flyButton:SetAttribute("ActiveFX", flying)
	flyButton.Text = flying and "Fly ON" or "Fly OFF"
	applyEffects(flyButton, flying)

	if flying then
		bodyVelocity = Instance.new("BodyVelocity")
		bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
		bodyVelocity.Velocity = Vector3.zero
		bodyVelocity.Parent = root

		bodyGyro = Instance.new("BodyGyro")
		bodyGyro.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
		bodyGyro.D = 500
		bodyGyro.P = 10000
		bodyGyro.CFrame = camera.CFrame
		bodyGyro.Parent = root
		
		hum.PlatformStand = true
	else
		if bodyVelocity then bodyVelocity:Destroy() end
		if bodyGyro then bodyGyro:Destroy() end
		hum.PlatformStand = false
	end
end)

-- True Spatial 3D Vector Flight Execution Loop
RunService.RenderStepped:Connect(function()
	if hum and not flying then
		if hum.WalkSpeed ~= targetWalkSpeed then hum.WalkSpeed = targetWalkSpeed end
		if hum.JumpPower ~= targetJumpPower then hum.JumpPower = targetJumpPower end
	end

	if flying and root and bodyVelocity and bodyGyro then
		local moveVector = controlModule and controlModule:GetMoveVector() or Vector3.zero
		local camCF = camera.CFrame
		
		-- Full 3D camera forward vector calculation mapping
		local flightDir = (camCF.RightVector * moveVector.X) - (camCF.LookVector * moveVector.Z)

		if flightDir.Magnitude > 0 then
			bodyVelocity.Velocity = flightDir.Unit * flySpeed
		else
			bodyVelocity.Velocity = Vector3.zero
		end

		bodyGyro.CFrame = camCF
	end
end)
