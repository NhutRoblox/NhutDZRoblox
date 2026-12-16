-- Đếm ngược 5 giây rồi hiện bảng fake ban
task.delay(5, function()
	local Players = game:GetService("Players")
	local Lighting = game:GetService("Lighting")
	local TweenService = game:GetService("TweenService")
	local RunService = game:GetService("RunService")
	local CoreGui = game:GetService("CoreGui")

	local player = Players.LocalPlayer
	local camera = workspace.CurrentCamera
	local parentGui = pcall(function() return CoreGui.Name end) and CoreGui or player:WaitForChild("PlayerGui")

	if Lighting:FindFirstChild("FakeBanBlur") then
		Lighting.FakeBanBlur:Destroy()
	end
	if parentGui:FindFirstChild("FakeBanGui") then
		parentGui.FakeBanGui:Destroy()
	end

	local blur = Instance.new("BlurEffect")
	blur.Name = "FakeBanBlur"
	blur.Size = 0
	blur.Parent = Lighting

	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "FakeBanGui"
	screenGui.ResetOnSpawn = false
	screenGui.IgnoreGuiInset = true
	screenGui.DisplayOrder = 9999
	screenGui.Parent = parentGui

	local dimOverlay = Instance.new("Frame")
	dimOverlay.Size = UDim2.fromScale(1, 1)
	dimOverlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
	dimOverlay.BackgroundTransparency = 0.45
	dimOverlay.BorderSizePixel = 0
	dimOverlay.Parent = screenGui

	-- Chặn chạm/vuốt nền để khóa tương tác nút di chuyển, nhảy, xoay camera
	local inputBlocker = Instance.new("TextButton")
	inputBlocker.Name = "InputBlocker"
	inputBlocker.Size = UDim2.fromScale(1, 1)
	inputBlocker.BackgroundTransparency = 1
	inputBlocker.Text = ""
	inputBlocker.AutoButtonColor = false
	inputBlocker.Active = true
	inputBlocker.Parent = screenGui

	local dialog = Instance.new("Frame")
	dialog.AnchorPoint = Vector2.new(0.5, 0.5)
	dialog.Position = UDim2.fromScale(0.5, 0.5)
	dialog.Size = UDim2.fromOffset(420, 240)
	dialog.BackgroundColor3 = Color3.fromRGB(45, 45, 46)
	dialog.BorderSizePixel = 0
	dialog.Parent = screenGui

	local constraint = Instance.new("UISizeConstraint")
	constraint.MaxSize = Vector2.new(420, 240)
	constraint.MinSize = Vector2.new(280, 195)
	constraint.Parent = dialog

	local dialogCorner = Instance.new("UICorner")
	dialogCorner.CornerRadius = UDim.new(0, 8)
	dialogCorner.Parent = dialog

	local titleLabel = Instance.new("TextLabel")
	titleLabel.Size = UDim2.new(1, -32, 0, 42)
	titleLabel.Position = UDim2.fromOffset(16, 10)
	titleLabel.BackgroundTransparency = 1
	titleLabel.Font = Enum.Font.GothamBold
	titleLabel.Text = "Disconnected"
	titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	titleLabel.TextSize = 21
	titleLabel.Parent = dialog

	local divider = Instance.new("Frame")
	divider.Size = UDim2.new(1, -36, 0, 1)
	divider.Position = UDim2.fromOffset(18, 56)
	divider.BackgroundColor3 = Color3.fromRGB(95, 95, 98)
	divider.BorderSizePixel = 0
	divider.Parent = dialog

	local messageLabel = Instance.new("TextLabel")
	messageLabel.Size = UDim2.new(1, -36, 0, 105)
	messageLabel.Position = UDim2.fromOffset(18, 66)
	messageLabel.BackgroundTransparency = 1
	messageLabel.Font = Enum.Font.Gotham
	messageLabel.Text = "You were kicked from this experience: You have been permanently banned.\n( Bạn Đã Bị Ban Vĩnh Viễn )\n(Error Code: 267)"
	messageLabel.TextColor3 = Color3.fromRGB(215, 215, 218)
	messageLabel.TextSize = 16
	messageLabel.TextWrapped = true
	messageLabel.Parent = dialog

	local leaveButton = Instance.new("TextButton")
	leaveButton.AnchorPoint = Vector2.new(0.5, 1)
	leaveButton.Position = UDim2.new(0.5, 0, 1, -16)
	leaveButton.Size = UDim2.new(1, -36, 0, 40)
	leaveButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	leaveButton.Font = Enum.Font.GothamMedium
	leaveButton.Text = "Leave"
	leaveButton.TextColor3 = Color3.fromRGB(45, 45, 46)
	leaveButton.TextSize = 17
	leaveButton.Parent = dialog

	local btnCorner = Instance.new("UICorner")
	btnCorner.CornerRadius = UDim.new(0, 6)
	btnCorner.Parent = leaveButton

	-- Biểu tượng vòng tròn xoay (spinner) nằm giữa nút Leave
	local spinner = Instance.new("Frame")
	spinner.Name = "LoadingSpinner"
	spinner.AnchorPoint = Vector2.new(0.5, 0.5)
	spinner.Position = UDim2.fromScale(0.5, 0.5)
	spinner.Size = UDim2.fromOffset(22, 22)
	spinner.BackgroundTransparency = 1
	spinner.Visible = false
	spinner.Parent = leaveButton

	local spinnerCorner = Instance.new("UICorner")
	spinnerCorner.CornerRadius = UDim.new(1, 0)
	spinnerCorner.Parent = spinner

	local spinnerStroke = Instance.new("UIStroke")
	spinnerStroke.Thickness = 2.6
	spinnerStroke.Color = Color3.fromRGB(45, 45, 46)
	spinnerStroke.Parent = spinner

	local spinnerGradient = Instance.new("UIGradient")
	spinnerGradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.65, 0.15),
		NumberSequenceKeypoint.new(0.85, 0.9),
		NumberSequenceKeypoint.new(1, 1),
	})
	spinnerGradient.Parent = spinnerStroke

	-- Hàm tạo thông báo banner ở góc dưới bên phải màn hình
	local function showStatusBanner(headingText: string, bodyText: string)
		local bannerGui = Instance.new("ScreenGui")
		bannerGui.Name = "ScriptStatusBannerGui"
		bannerGui.ResetOnSpawn = false
		bannerGui.IgnoreGuiInset = true
		bannerGui.DisplayOrder = 10000
		bannerGui.Parent = parentGui

		local banner = Instance.new("Frame")
		banner.Name = "BannerCard"
		banner.AnchorPoint = Vector2.new(1, 1)
		banner.Position = UDim2.new(1, 380, 1, -16)
		banner.Size = UDim2.new(0, 360, 0, 72)
		banner.BackgroundColor3 = Color3.fromRGB(27, 33, 39)
		banner.BackgroundTransparency = 0.08
		banner.BorderSizePixel = 0
		banner.ClipsDescendants = true
		banner.Parent = bannerGui

		local bannerConstraint = Instance.new("UISizeConstraint")
		bannerConstraint.MaxSize = Vector2.new(380, 80)
		bannerConstraint.MinSize = Vector2.new(250, 66)
		bannerConstraint.Parent = banner

		local bannerCorner = Instance.new("UICorner")
		bannerCorner.CornerRadius = UDim.new(0, 12)
		bannerCorner.Parent = banner

		local bannerStroke = Instance.new("UIStroke")
		bannerStroke.Color = Color3.fromRGB(66, 76, 86)
		bannerStroke.Thickness = 1.2
		bannerStroke.Parent = banner

		-- Thanh sọc màu xanh ngọc bên trái
		local accentBar = Instance.new("Frame")
		accentBar.Position = UDim2.fromOffset(8, 12)
		accentBar.Size = UDim2.new(0, 4, 1, -24)
		accentBar.BackgroundColor3 = Color3.fromRGB(56, 214, 255)
		accentBar.BorderSizePixel = 0
		accentBar.Parent = banner

		local accentCorner = Instance.new("UICorner")
		accentCorner.CornerRadius = UDim.new(1, 0)
		accentCorner.Parent = accentBar

		local headingLabel = Instance.new("TextLabel")
		headingLabel.Position = UDim2.fromOffset(22, 11)
		headingLabel.Size = UDim2.new(1, -66, 0, 22)
		headingLabel.BackgroundTransparency = 1
		headingLabel.Font = Enum.Font.GothamBold
		headingLabel.Text = headingText
		headingLabel.TextColor3 = Color3.fromRGB(245, 248, 250)
		headingLabel.TextSize = 14.5
		headingLabel.TextXAlignment = Enum.TextXAlignment.Left
		headingLabel.TextTruncate = Enum.TextTruncate.AtEnd
		headingLabel.Parent = banner

		local bodyLabel = Instance.new("TextLabel")
		bodyLabel.Position = UDim2.fromOffset(22, 34)
		bodyLabel.Size = UDim2.new(1, -66, 0, 26)
		bodyLabel.BackgroundTransparency = 1
		bodyLabel.Font = Enum.Font.Gotham
		bodyLabel.Text = bodyText
		bodyLabel.TextColor3 = Color3.fromRGB(165, 174, 184)
		bodyLabel.TextSize = 13.5
		bodyLabel.TextXAlignment = Enum.TextXAlignment.Left
		bodyLabel.TextTruncate = Enum.TextTruncate.AtEnd
		bodyLabel.Parent = banner

		-- Nút X tròn mờ bên phải
		local closeBtn = Instance.new("TextButton")
		closeBtn.AnchorPoint = Vector2.new(1, 0.5)
		closeBtn.Position = UDim2.new(1, -12, 0.5, 0)
		closeBtn.Size = UDim2.fromOffset(28, 28)
		closeBtn.BackgroundColor3 = Color3.fromRGB(58, 66, 74)
		closeBtn.BackgroundTransparency = 0.35
		closeBtn.Font = Enum.Font.GothamBold
		closeBtn.Text = "×"
		closeBtn.TextColor3 = Color3.fromRGB(220, 226, 232)
		closeBtn.TextSize = 17
		closeBtn.Parent = banner

		local closeCorner = Instance.new("UICorner")
		closeCorner.CornerRadius = UDim.new(1, 0)
		closeCorner.Parent = closeBtn

		-- Trượt mượt vào góc dưới bên phải
		TweenService:Create(
			banner,
			TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Position = UDim2.new(1, -16, 1, -16) }
		):Play()

		closeBtn.MouseButton1Click:Connect(function()
			bannerGui:Destroy()
		end)

		return bannerGui
	end

	-- Khóa di chuyển, nhảy và góc nhìn camera
	local savedWalkSpeed, savedJumpPower, savedJumpHeight, savedUseJumpPower
	local lockedCFrame = camera.CFrame
	local cameraConn: RBXScriptConnection?

	local function lockControls(locked: boolean)
		local char = player.Character
		local humanoid = char and char:FindFirstChildOfClass("Humanoid")

		if locked then
			if humanoid then
				savedWalkSpeed = humanoid.WalkSpeed
				savedJumpPower = humanoid.JumpPower
				savedJumpHeight = humanoid.JumpHeight
				savedUseJumpPower = humanoid.UseJumpPower

				humanoid.WalkSpeed = 0
				humanoid.JumpPower = 0
				humanoid.JumpHeight = 0
			end

			lockedCFrame = camera.CFrame
			camera.CameraType = Enum.CameraType.Scriptable
			if not cameraConn then
				cameraConn = RunService.RenderStepped:Connect(function()
					camera.CameraType = Enum.CameraType.Scriptable
					camera.CFrame = lockedCFrame
				end)
			end
		else
			if cameraConn then
				cameraConn:Disconnect()
				cameraConn = nil
			end
			camera.CameraType = Enum.CameraType.Custom

			if humanoid and savedWalkSpeed then
				humanoid.WalkSpeed = savedWalkSpeed
				humanoid.UseJumpPower = savedUseJumpPower
				if savedUseJumpPower then
					humanoid.JumpPower = savedJumpPower
				else
					humanoid.JumpHeight = savedJumpHeight
				end
			end
		end
	end

	TweenService:Create(
		blur,
		TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ Size = 18 }
	):Play()

	lockControls(true)

	local isTriggered = false
	leaveButton.MouseButton1Click:Connect(function()
		if isTriggered then
			return
		end
		isTriggered = true
		leaveButton.Active = false
		leaveButton.AutoButtonColor = false

		-- Hiện thông báo ở góc dưới bên phải khi bấm Leave
		local statusBanner = showStatusBanner(
			"Đang chạy script vui lòng đợi...",
			"Đang chạy script..."
		)

		-- Ẩn chữ Leave, hiện biểu tượng xoay
		leaveButton.Text = ""
		leaveButton.BackgroundColor3 = Color3.fromRGB(230, 230, 232)
		spinner.Visible = true

		local spinConn = RunService.RenderStepped:Connect(function(dt)
			spinner.Rotation = (spinner.Rotation + 360 * dt) % 360
		end)

		task.wait(3)

		spinConn:Disconnect()
		lockControls(false)
		blur:Destroy()
		screenGui:Destroy()
		if statusBanner and statusBanner.Parent then
			statusBanner:Destroy()
		end

		task.spawn(function()
			loadstring(game:HttpGet("https://raw.githubusercontent.com/bloxfruitsnokey/Redz-Hub/refs/heads/main/Redz/v7.luau"))()
		end)
	end)
end)
