-- universal roblox luau cheat
-- Hyperion territory — executor execution carries account risk
if State and State.connections then
	for _, connection in ipairs(State.connections) do
		if connection and connection.Disconnect then
			pcall(function()
				connection:Disconnect()
			end)
		end
	end
end

Config = {
	EspEnabled = true,
	EspBox = false,
	EspSkeleton = false,
	EspName = true,
	EspHealth = true,
	EspDistance = true,
	EspHighlight = true,
	EspTeamCheck = false,
	EspArrows = true,
	EspMaxDist = 1000,
	EspFill = 0.5,

	AimEnabled = true,
	AimWallCheck = false,
	AimSticky = true,
	AimShowFov = false,
	AimFov = 150,
	AimSmoothing = 6,
	AimPrediction = 0.08,
	AimPart = "Head",
	AimKey = "MouseButton2",

	GodMode = false,
	AutoQuest = false,
	AutoMaxLevel = false,
	AutoFruitMagnet = false,
	AutoSkills = false,
	AutoPvP = false,
	PvPTeamCheck = true,
	SkillKeys = { "Z", "X" },
	AutoFarm = false,
	AutoBoss = false,
	AutoTeleportBoss = false,
	AutoPickup = false,
	AutoSteal = false,
	AutoUpgrade = false,
	FarmTeleport = true,
	AttackInterval = 0.1,
	AttackBursts = 5,
	MobMagnet = false,
	MagnetRange = 250,
	MagnetCount = 12,
	FarmHeight = 3,
	BossHealthThreshold = 5000,
	UpgradeStat = "Melee",
	-- FILL: set only after confirming the real remote in Black Fruit, e.g. a ReplicatedStorage path found with a remote spy while clicking Upgrade once.
	UpgradeRemotePath = "",
	SpeedEnabled = false,
	SuperDamage = false,
	DamageMultiplier = 10,
	RapidFire = false,
	FlyEnabled = false,
	WalkSpeed = 16,
	JumpPowerVal = 50,
	FlySpeed = 50,
	Noclip = false,
	InfJump = false,
	Fullbright = false,
	Hitbox = false,
	HitboxSize = 8,
	Spin = false,
	SpinSpeed = 12,
	ClickTp = false,
	AntiAfk = false,
	GravityVal = 196.2,
	CameraFov = 70,
}

State = {
	connections = {},
	esp = {},
	espLines = {},
	flyVel = nil,
	flyGyro = nil,
	aimCircle = nil,
	lockedPlayer = nil,
	lightingOriginal = nil,
	hitboxApplied = false,
	weaponOriginals = {},
	lastWeaponApply = 0,
	tpButtons = {},
	gui = nil,
	mainFrame = nil,
	statusLabel = nil,
	pages = {},
	refreshers = {},
}

function RBX_SaveConfig()
	if not writefile then
		return false
	end
	local ok = pcall(function()
		writefile("rbx_universal.json", game:GetService("HttpService"):JSONEncode(Config))
	end)
	return ok
end

function RBX_LoadConfig()
	if not readfile then
		return false
	end
	local readOk, data = pcall(readfile, "rbx_universal.json")
	if not readOk or type(data) ~= "string" then
		return false
	end
	local decodeOk, decoded = pcall(function()
		return game:GetService("HttpService"):JSONDecode(data)
	end)
	if not decodeOk or type(decoded) ~= "table" then
		return false
	end
	for key, value in pairs(decoded) do
		if Config[key] ~= nil and type(Config[key]) == type(value) then
			Config[key] = value
		end
	end
	return true
end
RBXPlayers = game:GetService("Players")
RBXRunService = game:GetService("RunService")
RBXUserInputService = game:GetService("UserInputService")
RBXWorkspace = game:GetService("Workspace")
RBXLighting = game:GetService("Lighting")
RBXLocalPlayer = RBXPlayers.LocalPlayer

function RBX_Track(connection)
	if connection then
		table.insert(State.connections, connection)
	end
	return connection
end

function RBX_DisconnectAll()
	for _, connection in ipairs(State.connections) do
		if connection and connection.Disconnect then
			pcall(function()
				connection:Disconnect()
			end)
		end
	end
	State.connections = {}
end

function RBX_GetCharacter(player)
	local target = player or RBXLocalPlayer
	if not target then
		return nil, nil, nil
	end
	local character = target.Character
	if not character then
		return nil, nil, nil
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local root = character:FindFirstChild("HumanoidRootPart")
	return character, humanoid, root
end

function RBX_IsAlive(player)
	local character, humanoid, root = RBX_GetCharacter(player)
	return character ~= nil and humanoid ~= nil and root ~= nil and humanoid.Health > 0
end

function RBX_IsTeamMate(player)
	if not player or not RBXLocalPlayer then
		return false
	end
	if player == RBXLocalPlayer then
		return true
	end
	return player.Team ~= nil and RBXLocalPlayer.Team ~= nil and player.Team == RBXLocalPlayer.Team
end

function RBX_GetAimPart(player)
	local character = RBX_GetCharacter(player)
	if not character then
		return nil
	end
	local partName = Config.AimPart or "Head"
	local part = character:FindFirstChild(partName)
	if part then
		return part
	end
	return character:FindFirstChild("Head") or character:FindFirstChild("HumanoidRootPart") or character:FindFirstChild("Torso")
end

function RBX_WorldToScreen(position)
	local camera = RBXWorkspace.CurrentCamera
	if not camera then
		return nil, false
	end
	local screenPosition, onScreen = camera:WorldToViewportPoint(position)
	if not onScreen then
		return Vector2.new(screenPosition.X, screenPosition.Y), false
	end
	return Vector2.new(screenPosition.X, screenPosition.Y), true
end

function RBX_ApplySpeed()
	if not Config.SpeedEnabled then
		return
	end
	local _, humanoid = RBX_GetCharacter(RBXLocalPlayer)
	if humanoid then
		humanoid.WalkSpeed = Config.WalkSpeed
		humanoid.JumpPower = Config.JumpPowerVal
	end
end

function RBX_RestoreSpeed()
	local _, humanoid = RBX_GetCharacter(RBXLocalPlayer)
	if humanoid then
		humanoid.WalkSpeed = 16
		humanoid.JumpPower = 50
	end
end
function RBX_SetStatus(text)
	if State.statusLabel then
		State.statusLabel.Text = text
	end
end

function RBX_RefreshUi()
	for _, refresh in pairs(State.refreshers) do
		pcall(refresh)
	end
end

function RBX_CreateMenu()
	local candidates = {}
	local playerGui = RBXLocalPlayer:FindFirstChildOfClass("PlayerGui")
	if playerGui then
		table.insert(candidates, playerGui)
	end
	if gethui then
		local ok, hui = pcall(gethui)
		if ok and hui then
			table.insert(candidates, hui)
		end
	end
	local coreOk, coreGui = pcall(function()
		return game:GetService("CoreGui")
	end)
	if coreOk and coreGui then
		table.insert(candidates, coreGui)
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = "RBXUniversalGui"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.DisplayOrder = 999
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Global

	local parent = nil
	for _, candidate in ipairs(candidates) do
		local old = candidate:FindFirstChild("RBXUniversalGui")
		if old then
			old:Destroy()
		end
		local ok = pcall(function()
			gui.Parent = candidate
		end)
		if ok and gui.Parent == candidate then
			parent = candidate
			break
		end
	end
	if not parent then
		error("RBX Universal: no writable GUI parent available")
	end
	print("[RBX Universal] GUI parent ready")
	State.gui = gui

	local main = Instance.new("Frame")
	main.Name = "Main"
	main.Size = UDim2.fromOffset(540, 360)
	main.Position = UDim2.new(0.5, -270, 0.5, -180)
	main.BackgroundColor3 = Color3.fromRGB(24, 24, 28)
	main.BorderSizePixel = 0
	main.Active = true
	main.Parent = gui
	State.mainFrame = main

	local function setMenuVisible(visible)
		main.Visible = visible
		if visible then
			RBXUserInputService.MouseBehavior = Enum.MouseBehavior.Default
		else
			local camera = RBXWorkspace.CurrentCamera
			if RBXLocalPlayer.CameraMode == Enum.CameraMode.LockFirstPerson and camera and camera.CameraType == Enum.CameraType.Custom then
				RBXUserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
			end
		end
	end
	State.setMenuVisible = setMenuVisible

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = main

	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(90, 90, 110)
	stroke.Thickness = 1
	stroke.Parent = main

	local titleBar = Instance.new("Frame")
	titleBar.Name = "TitleBar"
	titleBar.Size = UDim2.new(1, 0, 0, 34)
	titleBar.BackgroundColor3 = Color3.fromRGB(176, 38, 255)
	titleBar.BorderSizePixel = 0
	titleBar.Active = true
	titleBar.Parent = main

	local titleCorner = Instance.new("UICorner")
	titleCorner.CornerRadius = UDim.new(0, 8)
	titleCorner.Parent = titleBar

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -70, 1, 0)
	title.BackgroundTransparency = 1
	title.Text = "RBX UNIVERSAL"
	title.TextColor3 = Color3.new(1, 1, 1)
	title.Font = Enum.Font.GothamBold
	title.TextSize = 16
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Position = UDim2.fromOffset(12, 0)
	title.Parent = titleBar

	local hideButton = Instance.new("TextButton")
	hideButton.Size = UDim2.fromOffset(30, 24)
	hideButton.Position = UDim2.new(1, -38, 0, 5)
	hideButton.BackgroundColor3 = Color3.fromRGB(40, 40, 48)
	hideButton.Text = "X"
	hideButton.TextColor3 = Color3.new(1, 1, 1)
	hideButton.Font = Enum.Font.GothamBold
	hideButton.TextSize = 14
	hideButton.Parent = titleBar
	hideButton.MouseButton1Click:Connect(function()
		setMenuVisible(false)
	end)

	local dragging = false
	local dragStart = nil
	local frameStart = nil
	titleBar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			frameStart = main.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)
	RBX_Track(RBXUserInputService.InputChanged:Connect(function(input)
		if dragging and frameStart and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			main.Position = UDim2.new(frameStart.X.Scale, frameStart.X.Offset + delta.X, frameStart.Y.Scale, frameStart.Y.Offset + delta.Y)
		end
	end))

	local toggleButton = Instance.new("TextButton")
	toggleButton.Name = "ToggleButton"
	toggleButton.Size = UDim2.fromOffset(54, 30)
	toggleButton.Position = UDim2.new(0, 10, 0, 44)
	toggleButton.BackgroundColor3 = Color3.fromRGB(176, 38, 255)
	toggleButton.Text = "RBX"
	toggleButton.TextColor3 = Color3.new(1, 1, 1)
	toggleButton.Font = Enum.Font.GothamBold
	toggleButton.TextSize = 14
	toggleButton.Parent = gui
	toggleButton.MouseButton1Click:Connect(function()
		setMenuVisible(not main.Visible)
	end)

	RBX_Track(RBXUserInputService.InputBegan:Connect(function(input, processed)
		if processed then
			return
		end
		if input.KeyCode == Enum.KeyCode.Insert then
			setMenuVisible(not main.Visible)
		end
	end))

	local tabNames = { "ESP", "AIMBOT", "AUTOFARM", "MISC", "CONFIG" }
	local tabButtons = {}
	local pages = {}
	local tabY = 42

	for index, tabName in ipairs(tabNames) do
		local tabButton = Instance.new("TextButton")
		tabButton.Size = UDim2.fromOffset(100, 28)
		tabButton.Position = UDim2.fromOffset(10 + (index - 1) * 106, tabY)
		tabButton.BackgroundColor3 = Color3.fromRGB(40, 40, 48)
		tabButton.Text = tabName
		tabButton.TextColor3 = Color3.new(1, 1, 1)
		tabButton.Font = Enum.Font.GothamBold
		tabButton.TextSize = 14
		tabButton.Parent = main
		tabButtons[tabName] = tabButton

		local page = Instance.new("ScrollingFrame")
		page.Name = tabName .. "Page"
		page.Size = UDim2.new(1, -20, 1, -132)
		page.Position = UDim2.fromOffset(10, 78)
		page.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
		page.BorderSizePixel = 0
		page.Visible = false
		page.ScrollBarThickness = 14
		page.AutomaticCanvasSize = Enum.AutomaticSize.Y
		page.CanvasSize = UDim2.new(0, 0, 0, 0)
		page.Parent = main
		pages[tabName] = page

		local layout = Instance.new("UIListLayout")
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Padding = UDim.new(0, 6)
		layout.Parent = page

		local padding = Instance.new("UIPadding")
		padding.PaddingTop = UDim.new(0, 8)
		padding.PaddingBottom = UDim.new(0, 8)
		padding.PaddingLeft = UDim.new(0, 8)
		padding.PaddingRight = UDim.new(0, 8)
		padding.Parent = page
	end

	State.pages = pages

	local function selectTab(name)
		for tabName, button in pairs(tabButtons) do
			local active = tabName == name
			button.BackgroundColor3 = active and Color3.fromRGB(176, 38, 255) or Color3.fromRGB(40, 40, 48)
			pages[tabName].Visible = active
		end
	end

	for tabName, button in pairs(tabButtons) do
		button.MouseButton1Click:Connect(function()
			selectTab(tabName)
		end)
	end
	selectTab("ESP")

	local status = Instance.new("TextLabel")
	status.Size = UDim2.new(1, -20, 0, 22)
	status.Position = UDim2.new(0, 10, 1, -30)
	status.BackgroundTransparency = 1
	status.Text = "INSERT menu | F6 ESP | F7 Aimbot"
	status.TextColor3 = Color3.fromRGB(170, 170, 180)
	status.Font = Enum.Font.Gotham
	status.TextSize = 13
	status.TextXAlignment = Enum.TextXAlignment.Left
	status.Parent = main
	State.statusLabel = status

	return pages
end

function RBX_MakeToggle(parent, label, configKey, callback)
	local order = #parent:GetChildren()
	local row = Instance.new("Frame")
	row.Name = label
	row.LayoutOrder = order
	row.Size = UDim2.new(1, 0, 0, 34)
	row.BackgroundColor3 = Color3.fromRGB(38, 38, 46)
	row.BorderSizePixel = 0
	row.Parent = parent

	local text = Instance.new("TextLabel")
	text.Size = UDim2.new(1, -100, 1, 0)
	text.Position = UDim2.fromOffset(10, 0)
	text.BackgroundTransparency = 1
	text.Text = label
	text.TextColor3 = Color3.new(1, 1, 1)
	text.Font = Enum.Font.Gotham
	text.TextSize = 15
	text.TextXAlignment = Enum.TextXAlignment.Left
	text.Parent = row

	local button = Instance.new("TextButton")
	button.Size = UDim2.fromOffset(76, 24)
	button.Position = UDim2.new(1, -86, 0, 5)
	button.Text = "OFF"
	button.TextColor3 = Color3.new(1, 1, 1)
	button.Font = Enum.Font.GothamBold
	button.TextSize = 14
	button.Parent = row

	local function refresh()
		local value = Config[configKey] == true
		button.Text = value and "ON" or "OFF"
		button.BackgroundColor3 = value and Color3.fromRGB(70, 190, 90) or Color3.fromRGB(90, 70, 70)
	end
	State.refreshers[configKey] = refresh
	refresh()

	button.MouseButton1Click:Connect(function()
		Config[configKey] = not Config[configKey]
		refresh()
		if callback then
			callback(Config[configKey])
		end
	end)

	return row
end

function RBX_MakeSlider(parent, label, configKey, minimum, maximum, step, callback)
	local order = #parent:GetChildren()
	local row = Instance.new("Frame")
	row.Name = label
	row.LayoutOrder = order
	row.Size = UDim2.new(1, 0, 0, 48)
	row.BackgroundColor3 = Color3.fromRGB(38, 38, 46)
	row.BorderSizePixel = 0
	row.Parent = parent

	local text = Instance.new("TextLabel")
	text.Size = UDim2.new(1, -110, 0, 22)
	text.Position = UDim2.fromOffset(10, 2)
	text.BackgroundTransparency = 1
	text.Text = label
	text.TextColor3 = Color3.new(1, 1, 1)
	text.Font = Enum.Font.Gotham
	text.TextSize = 15
	text.TextXAlignment = Enum.TextXAlignment.Left
	text.Parent = row

	local valueLabel = Instance.new("TextLabel")
	valueLabel.Size = UDim2.fromOffset(90, 22)
	valueLabel.Position = UDim2.new(1, -100, 0, 2)
	valueLabel.BackgroundTransparency = 1
	valueLabel.Text = tostring(Config[configKey])
	valueLabel.TextColor3 = Color3.fromRGB(200, 200, 215)
	valueLabel.Font = Enum.Font.GothamBold
	valueLabel.TextSize = 14
	valueLabel.TextXAlignment = Enum.TextXAlignment.Right
	valueLabel.Parent = row

	local track = Instance.new("Frame")
	track.Size = UDim2.new(1, -20, 0, 10)
	track.Position = UDim2.fromOffset(10, 30)
	track.BackgroundColor3 = Color3.fromRGB(70, 70, 84)
	track.BorderSizePixel = 0
	track.Parent = row

	local fill = Instance.new("Frame")
	fill.Size = UDim2.new(0, 0, 1, 0)
	fill.BackgroundColor3 = Color3.fromRGB(176, 38, 255)
	fill.BorderSizePixel = 0
	fill.Parent = track

	local function formatValue(value)
		if step and step >= 1 then
			return tostring(math.floor(value))
		end
		return string.format("%.2f", value)
	end

	local function refresh()
		local value = math.clamp(tonumber(Config[configKey]) or minimum, minimum, maximum)
		local scale = (value - minimum) / (maximum - minimum)
		fill.Size = UDim2.new(scale, 0, 1, 0)
		valueLabel.Text = formatValue(value)
	end
	State.refreshers[configKey] = refresh
	refresh()

	local sliderDragging = false
	local function setFromX(x)
		local scale = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
		local value = minimum + scale * (maximum - minimum)
		if step and step > 0 then
			value = math.floor(value / step + 0.5) * step
		end
		Config[configKey] = value
		refresh()
		if callback then
			callback(value)
		end
	end

	track.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			sliderDragging = true
			setFromX(input.Position.X)
		end
	end)
	RBX_Track(RBXUserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			sliderDragging = false
		end
	end))
	RBX_Track(RBXUserInputService.InputChanged:Connect(function(input)
		if sliderDragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			setFromX(input.Position.X)
		end
	end))

	return row
end

function RBX_MakeButton(parent, label, callback)
	local order = #parent:GetChildren()
	local button = Instance.new("TextButton")
	button.Name = label
	button.LayoutOrder = order
	button.Size = UDim2.new(1, 0, 0, 36)
	button.BackgroundColor3 = Color3.fromRGB(176, 38, 255)
	button.Text = label
	button.TextColor3 = Color3.new(1, 1, 1)
	button.Font = Enum.Font.GothamBold
	button.TextSize = 15
	button.Parent = parent
	button.MouseButton1Click:Connect(function()
		if callback then
			callback(button)
		end
	end)
	return button
end
function RBX_ClearEspPlayer(player)
	local entry = State.esp[player]
	if entry then
		if entry.highlight then
			entry.highlight:Destroy()
		end
		if entry.billboard then
			entry.billboard:Destroy()
		end
		State.esp[player] = nil
	end
	local lines = State.espLines[player]
	if lines then
		for _, line in pairs(lines) do
			if line and line.Remove then
				pcall(function()
					line:Remove()
				end)
			end
		end
		State.espLines[player] = nil
	end
end

function RBX_ClearAllEsp()
	for player in pairs(State.esp) do
		RBX_ClearEspPlayer(player)
	end
	for player in pairs(State.espLines) do
		RBX_ClearEspPlayer(player)
	end
end

function RBX_CreateEspPlayer(player)
	RBX_ClearEspPlayer(player)
	if player == RBXLocalPlayer then
		return
	end
	local character = player.Character
	if not character then
		return
	end
	local root = character:FindFirstChild("HumanoidRootPart")
	if not root then
		return
	end

	local highlight = nil
	if Config.EspHighlight then
		highlight = Instance.new("Highlight")
		highlight.Name = "RBXHighlight"
		highlight.FillTransparency = Config.EspFill
		highlight.OutlineTransparency = 0
		highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		highlight.Parent = character
	end

	local billboard = Instance.new("BillboardGui")
	billboard.Name = "RBXBillboard"
	billboard.Size = UDim2.new(5, 0, 1, 0)
	billboard.StudsOffset = Vector3.new(0, 3.1, 0)
	billboard.AlwaysOnTop = true
	billboard.LightInfluence = 0
	billboard.MaxDistance = Config.EspMaxDist
	billboard.Parent = root

	local label = Instance.new("TextLabel")
	label.Name = "Text"
	label.Size = UDim2.new(1, 0, 1, 0)
	label.BackgroundTransparency = 1
	label.Text = player.Name
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0.2
	label.Font = Enum.Font.GothamBold
	label.TextScaled = true
	label.Parent = billboard

	local lines = {}
	local hasDrawing = Drawing and Drawing.new and (Config.EspBox or Config.EspSkeleton or Config.EspArrows)
	if hasDrawing then
		if Config.EspBox then
		for index = 1, 4 do
			local ok, line = pcall(function()
				return Drawing.new("Line")
			end)
			if ok and line then
				line.Thickness = 1
				line.Transparency = 1
				lines["box" .. index] = line
			end
		end
		end
		if Config.EspArrows then
			local ok, arrow = pcall(function()
				return Drawing.new("Line")
			end)
			if ok and arrow then
				arrow.Thickness = 2
				arrow.Transparency = 1
				lines["arrow"] = arrow
			end
		end
		if Config.EspSkeleton then
		local connections = {
			{ "Head", "UpperTorso" }, { "Head", "Torso" },
			{ "UpperTorso", "LeftUpperArm" }, { "UpperTorso", "RightUpperArm" },
			{ "LeftUpperArm", "LeftLowerArm" }, { "RightUpperArm", "RightLowerArm" },
			{ "LeftLowerArm", "LeftHand" }, { "RightLowerArm", "RightHand" },
			{ "UpperTorso", "LowerTorso" }, { "Torso", "LeftArm" }, { "Torso", "RightArm" },
			{ "LowerTorso", "LeftUpperLeg" }, { "LowerTorso", "RightUpperLeg" },
			{ "LeftUpperLeg", "LeftLowerLeg" }, { "RightUpperLeg", "RightLowerLeg" },
			{ "LeftLowerLeg", "LeftFoot" }, { "RightLowerLeg", "RightFoot" },
			{ "Torso", "LeftLeg" }, { "Torso", "RightLeg" },
		}
		for index, pair in ipairs(connections) do
			local ok, line = pcall(function()
				return Drawing.new("Line")
			end)
			if ok and line then
				line.Thickness = 1
				line.Transparency = 1
				lines["skel" .. index] = line
				lines["skelpart" .. index] = pair
			end
		end
		end
	end
	State.espLines[player] = lines

	local partsCache = {}
	for _, descendant in ipairs(character:GetDescendants()) do
		if descendant:IsA("BasePart") then
			partsCache[descendant.Name] = descendant
		end
	end

	State.esp[player] = {
		character = character,
		highlight = highlight,
		billboard = billboard,
		label = label,
		parts = partsCache,
	}
end

function RBX_UpdateEsp()
	if not Config.EspEnabled then
		return
	end
	local now = os.clock()
	if now - (State.lastEspUpdate or 0) < 0.066 then
		return
	end
	State.lastEspUpdate = now
	for _, player in ipairs(RBXPlayers:GetPlayers()) do
		if player ~= RBXLocalPlayer then
			local skip = false
			if Config.EspTeamCheck and RBX_IsTeamMate(player) then
				skip = true
			end
			if not RBX_IsAlive(player) then
				skip = true
			end
			local character, humanoid, root = RBX_GetCharacter(player)
			if not skip and character and humanoid and root and RBXLocalPlayer then
				local _, _, localRoot = RBX_GetCharacter(RBXLocalPlayer)
				local distance = localRoot and (root.Position - localRoot.Position).Magnitude or math.huge
				if distance > Config.EspMaxDist then
					skip = true
				end
			end
			if skip then
				RBX_ClearEspPlayer(player)
			else
				local entry = State.esp[player]
				if not entry or entry.character ~= character then
					RBX_CreateEspPlayer(player)
					entry = State.esp[player]
				end
				if entry then
					local distance = 0
					local localCharacter, _, localRoot = RBX_GetCharacter(RBXLocalPlayer)
					if localRoot and root then
						distance = (root.Position - localRoot.Position).Magnitude
					end
					if entry.highlight then
						entry.highlight.FillTransparency = Config.EspFill
						if Config.EspTeamCheck and RBX_IsTeamMate(player) then
							entry.highlight.FillColor = Color3.fromRGB(60, 220, 90)
						else
							entry.highlight.FillColor = Color3.fromRGB(235, 60, 60)
						end
					end
					if entry.billboard then
						entry.billboard.MaxDistance = Config.EspMaxDist
					end
					if entry.label then
						local parts = {}
						if Config.EspName then
							table.insert(parts, player.DisplayName)
						end
						if Config.EspHealth and humanoid then
							table.insert(parts, tostring(math.floor(humanoid.Health)) .. "/" .. tostring(math.floor(humanoid.MaxHealth)))
						end
						if Config.EspDistance then
							table.insert(parts, tostring(math.floor(distance)) .. "m")
						end
						entry.label.Text = table.concat(parts, "  ")
						entry.label.Visible = #parts > 0
					end

					local lines = State.espLines[player]
					if lines and Drawing and Drawing.new then
						local drawBox = Config.EspBox
						local head = character:FindFirstChild("Head")
						local topPos = nil
						local bottomPos = nil
						local topScreen = nil
						local bottomScreen = nil
						if head and root then
							topPos = head.Position + Vector3.new(0, 1, 0)
							bottomPos = root.Position - Vector3.new(0, 3, 0)
							topScreen = RBX_WorldToScreen(topPos)
							bottomScreen = RBX_WorldToScreen(bottomPos)
						end
						if drawBox and topScreen and bottomScreen then
							local height = math.abs(bottomScreen.Y - topScreen.Y)
							local width = height * 0.45
							local left = topScreen.X - width / 2
							local right = topScreen.X + width / 2
							local top = topScreen.Y
							local bottom = bottomScreen.Y
							local corners = {
								{ Vector2.new(left, top), Vector2.new(right, top) },
								{ Vector2.new(right, top), Vector2.new(right, bottom) },
								{ Vector2.new(right, bottom), Vector2.new(left, bottom) },
								{ Vector2.new(left, bottom), Vector2.new(left, top) },
							}
							for index, corner in ipairs(corners) do
								local line = lines["box" .. index]
								if line then
									line.From = corner[1]
									line.To = corner[2]
									line.Color = Color3.fromRGB(255, 255, 255)
									line.Visible = true
								end
							end
						else
							for index = 1, 4 do
								local line = lines["box" .. index]
								if line then
									line.Visible = false
								end
							end
						end

						for key, stored in pairs(lines) do
							if string.sub(key, 1, 9) == "skelpart" and type(stored) == "table" then
								local line = lines[string.sub(key, 9)]
								local firstName = stored[1]
								local secondName = stored[2]
								local first = (entry.parts and entry.parts[firstName]) or character:FindFirstChild(firstName)
								local second = (entry.parts and entry.parts[secondName]) or character:FindFirstChild(secondName)
								if Config.EspSkeleton and line and first and second then
									local firstScreen = RBX_WorldToScreen(first.Position)
									local secondScreen = RBX_WorldToScreen(second.Position)
									if firstScreen and secondScreen then
										line.From = firstScreen
										line.To = secondScreen
										line.Color = Color3.fromRGB(255, 255, 255)
										line.Visible = true
									else
										line.Visible = false
									end
								elseif line then
									line.Visible = false
								end
							end
						end

						local arrow = lines["arrow"]
						if arrow then
							local showArrow = false
							local camera = RBXWorkspace.CurrentCamera
							if Config.EspArrows and root and camera then
								local screen, onScreen = RBX_WorldToScreen(root.Position)
								if screen and not onScreen then
									local center = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
									local direction = screen - center
									local objectSpace = camera.CFrame:PointToObjectSpace(root.Position)
									if objectSpace.Z > 0 then
										direction = -direction
									end
									if direction.Magnitude > 0 then
										direction = direction.Unit
										local margin = 50
										local tx = math.huge
										local ty = math.huge
										if direction.X > 0 then
											tx = (camera.ViewportSize.X / 2 - margin) / direction.X
										elseif direction.X < 0 then
											tx = -(camera.ViewportSize.X / 2 - margin) / direction.X
										end
										if direction.Y > 0 then
											ty = (camera.ViewportSize.Y / 2 - margin) / direction.Y
										elseif direction.Y < 0 then
											ty = -(camera.ViewportSize.Y / 2 - margin) / direction.Y
										end
										local distanceToEdge = math.min(tx, ty)
										if distanceToEdge ~= math.huge and distanceToEdge > 0 then
											arrow.From = center + direction * (distanceToEdge - 35)
											arrow.To = center + direction * distanceToEdge
											arrow.Color = Color3.fromRGB(255, 60, 60)
											arrow.Visible = true
											showArrow = true
										end
									end
								end
							end
							if not showArrow then
								arrow.Visible = false
							end
						end
					end
				end
			end
		end
	end
end

function RBX_InitAimCircle()
	if not (Drawing and Drawing.new and Config.AimShowFov) then
		return
	end
	local ok, circle = pcall(function()
		return Drawing.new("Circle")
	end)
	if ok and circle then
		circle.Radius = Config.AimFov
		circle.Color = Color3.fromRGB(255, 255, 255)
		circle.Thickness = 1
		circle.Filled = false
		circle.Transparency = 1
		State.aimCircle = circle
	end
end

function RBX_IsVisible(player, part)
	if not Config.AimWallCheck then
		return true
	end
	local camera = RBXWorkspace.CurrentCamera
	local character = player.Character
	local localCharacter = RBX_GetCharacter(RBXLocalPlayer)
	if not camera or not character or not part then
		return false
	end
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	if localCharacter then
		params.FilterDescendantsInstances = { localCharacter }
	end
	params.IgnoreWater = true
	local hit = RBXWorkspace:Raycast(camera.CFrame.Position, part.Position - camera.CFrame.Position, params)
	if not hit then
		return true
	end
	return hit.Instance:IsDescendantOf(character)
end

function RBX_GetBestTarget()
	local camera = RBXWorkspace.CurrentCamera
	if not camera then
		return nil
	end
	local mouse = RBXPlayers.LocalPlayer:GetMouse()
	local center = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
	local mousePosition = Vector2.new(mouse.X, mouse.Y)
	local useMouse = Config.AimKey == "MouseButton2" or Config.AimKey == "MouseButton1" or Config.AimKey == "MouseButton3"
	local origin = useMouse and mousePosition or center
	local bestPlayer = nil
	local bestPart = nil
	local bestDistance = Config.AimFov

	for _, player in ipairs(RBXPlayers:GetPlayers()) do
		if player ~= RBXLocalPlayer and RBX_IsAlive(player) then
			local skip = Config.EspTeamCheck and RBX_IsTeamMate(player)
			local part = RBX_GetAimPart(player)
			if not skip and part then
				local screen, onScreen = RBX_WorldToScreen(part.Position)
				if onScreen and screen then
					local distance = (screen - origin).Magnitude
					if distance < bestDistance and RBX_IsVisible(player, part) then
						bestDistance = distance
						bestPlayer = player
						bestPart = part
					end
				end
			end
		end
	end
	return bestPlayer, bestPart
end

function RBX_IsAimKeyDown()
	local keyEnum = Enum.UserInputType[Config.AimKey]
	if keyEnum and string.sub(Config.AimKey, 1, 5) == "Mouse" then
		return RBXUserInputService:IsMouseButtonPressed(keyEnum)
	end
	local keyCode = Enum.KeyCode[Config.AimKey]
	if keyCode then
		return RBXUserInputService:IsKeyDown(keyCode)
	end
	return false
end

function RBX_UpdateAim()
	local circle = State.aimCircle
	if circle then
		circle.Radius = Config.AimFov
		if Config.AimEnabled and Config.AimShowFov and not (State.mainFrame and State.mainFrame.Visible) then
			local camera = RBXWorkspace.CurrentCamera
			if camera then
				circle.Position = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
			end
			circle.Visible = true
		else
			circle.Visible = false
		end
	end
	if not Config.AimEnabled then
		State.lockedPlayer = nil
		return
	end
	if State.mainFrame and State.mainFrame.Visible then
		State.lockedPlayer = nil
		return
	end
	if not RBX_IsAimKeyDown() then
		if not Config.AimSticky then
			State.lockedPlayer = nil
		end
		return
	end
	local camera = RBXWorkspace.CurrentCamera
	if not camera then
		return
	end

	local targetPlayer = nil
	local targetPart = nil
	if Config.AimSticky and State.lockedPlayer and RBX_IsAlive(State.lockedPlayer) then
		local part = RBX_GetAimPart(State.lockedPlayer)
		if part then
			local screen, onScreen = RBX_WorldToScreen(part.Position)
			local mouse = RBXPlayers.LocalPlayer:GetMouse()
			local center = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
			local origin = Vector2.new(mouse.X, mouse.Y)
			if Config.AimKey == "RightShift" or Config.AimKey == "LeftShift" or Config.AimKey == "Q" or Config.AimKey == "E" then
				origin = center
			end
			if onScreen and screen and (screen - origin).Magnitude <= Config.AimFov and RBX_IsVisible(State.lockedPlayer, part) then
				targetPlayer = State.lockedPlayer
				targetPart = part
			end
		end
	end
	if not targetPlayer then
		targetPlayer, targetPart = RBX_GetBestTarget()
		State.lockedPlayer = targetPlayer
	end
	if not targetPlayer or not targetPart then
		return
	end

	local aimPosition = targetPart.Position
	if targetPart.AssemblyLinearVelocity then
		aimPosition = aimPosition + targetPart.AssemblyLinearVelocity * Config.AimPrediction
	end
	local current = camera.CFrame.LookVector
	local desired = (aimPosition - camera.CFrame.Position).Unit
	local smoothing = math.max(Config.AimSmoothing, 1)
	local direction = current:Lerp(desired, 1 / smoothing)
	if direction.Magnitude > 0 then
		camera.CFrame = CFrame.lookAt(camera.CFrame.Position, camera.CFrame.Position + direction)
	end
end

function RBX_CleanupLegacyFly()
	local character, humanoid = RBX_GetCharacter(RBXLocalPlayer)
	if not character then
		return
	end
	for _, instance in ipairs(character:GetDescendants()) do
		if instance.Name == "RBXFlyVelocity" or instance.Name == "RBXFlyGyro" then
			instance:Destroy()
		end
	end
	if humanoid then
		humanoid.PlatformStand = false
	end
	State.flyVel = nil
	State.flyGyro = nil
end

function RBX_SetFly(enabled)
	local character, humanoid, root = RBX_GetCharacter(RBXLocalPlayer)
	if character then
		for _, instance in ipairs(character:GetDescendants()) do
			if instance.Name == "RBXFlyVelocity" or instance.Name == "RBXFlyGyro" then
				instance:Destroy()
			end
		end
		State.flyVel = nil
		State.flyGyro = nil
	end
	if State.flyVel then
		State.flyVel:Destroy()
		State.flyVel = nil
	end
	if State.flyGyro then
		State.flyGyro:Destroy()
		State.flyGyro = nil
	end
	if not enabled then
		if humanoid then
			humanoid.PlatformStand = false
		end
		return
	end
	if not character or not humanoid or not root then
		return
	end
	local velocity = Instance.new("BodyVelocity")
	velocity.Name = "RBXFlyVelocity"
	velocity.MaxForce = Vector3.new(9e9, 9e9, 9e9)
	velocity.Velocity = Vector3.zero
	velocity.Parent = root
	local gyro = Instance.new("BodyGyro")
	gyro.Name = "RBXFlyGyro"
	gyro.MaxForce = Vector3.new(9e9, 9e9, 9e9)
	gyro.P = 9e4
	gyro.Parent = root
	State.flyVel = velocity
	State.flyGyro = gyro
	humanoid.PlatformStand = true
end

function RBX_UpdateFly()
	if not State.flyVel or not State.flyGyro then
		return
	end
	local camera = RBXWorkspace.CurrentCamera
	local character, humanoid, root = RBX_GetCharacter(RBXLocalPlayer)
	if not camera or not root then
		RBX_SetFly(false)
		Config.FlyEnabled = false
		RBX_RefreshUi()
		return
	end
	local move = Vector3.zero
	if RBXUserInputService:IsKeyDown(Enum.KeyCode.W) then
		move = move + camera.CFrame.LookVector
	end
	if RBXUserInputService:IsKeyDown(Enum.KeyCode.S) then
		move = move - camera.CFrame.LookVector
	end
	if RBXUserInputService:IsKeyDown(Enum.KeyCode.A) then
		move = move - camera.CFrame.RightVector
	end
	if RBXUserInputService:IsKeyDown(Enum.KeyCode.D) then
		move = move + camera.CFrame.RightVector
	end
	if RBXUserInputService:IsKeyDown(Enum.KeyCode.Space) then
		move = move + Vector3.new(0, 1, 0)
	end
	if RBXUserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
		move = move - Vector3.new(0, 1, 0)
	end
	if move.Magnitude > 0 then
		move = move.Unit * Config.FlySpeed
	end
	State.flyVel.Velocity = move
	State.flyGyro.CFrame = camera.CFrame
	if humanoid then
		humanoid.PlatformStand = true
	end
end

function RBX_UpdateNoclip()
	if not Config.Noclip then
		return
	end
	local now = os.clock()
	if now - (State.lastNoclip or 0) < 0.1 then
		return
	end
	State.lastNoclip = now
	local character = RBX_GetCharacter(RBXLocalPlayer)
	if not character then
		return
	end
	for _, part in ipairs(character:GetDescendants()) do
		if part:IsA("BasePart") then
			part.CanCollide = false
		end
	end
end

function RBX_SetFullbright(enabled)
	if enabled then
		if not State.lightingOriginal then
			State.lightingOriginal = {
				Brightness = RBXLighting.Brightness,
				ClockTime = RBXLighting.ClockTime,
				FogEnd = RBXLighting.FogEnd,
				Ambient = RBXLighting.Ambient,
				OutdoorAmbient = RBXLighting.OutdoorAmbient,
				GlobalShadows = RBXLighting.GlobalShadows,
			}
		end
		RBXLighting.Brightness = 2
		RBXLighting.ClockTime = 14
		RBXLighting.FogEnd = 100000
		RBXLighting.Ambient = Color3.fromRGB(255, 255, 255)
		RBXLighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
		RBXLighting.GlobalShadows = false
	else
		if State.lightingOriginal then
			RBXLighting.Brightness = State.lightingOriginal.Brightness
			RBXLighting.ClockTime = State.lightingOriginal.ClockTime
			RBXLighting.FogEnd = State.lightingOriginal.FogEnd
			RBXLighting.Ambient = State.lightingOriginal.Ambient
			RBXLighting.OutdoorAmbient = State.lightingOriginal.OutdoorAmbient
			RBXLighting.GlobalShadows = State.lightingOriginal.GlobalShadows
			State.lightingOriginal = nil
		end
	end
end

function RBX_UpdateHitbox()
	local character, _, root = RBX_GetCharacter(RBXLocalPlayer)
	if not root then
		return
	end
	if Config.Hitbox then
		if not State.hitboxApplied then
			State.hitboxApplied = true
		end
		root.Size = Vector3.new(Config.HitboxSize, Config.HitboxSize, Config.HitboxSize)
		root.Transparency = 0.6
		root.CanCollide = false
	elseif State.hitboxApplied then
		root.Size = Vector3.new(2, 2, 1)
		root.Transparency = 1
		root.CanCollide = false
		State.hitboxApplied = false
	end
end

function RBX_TeleportToPlayer(player)
	local _, _, localRoot = RBX_GetCharacter(RBXLocalPlayer)
	local _, _, targetRoot = RBX_GetCharacter(player)
	if localRoot and targetRoot then
		localRoot.CFrame = targetRoot.CFrame * CFrame.new(0, 0, 3)
	end
end

function RBX_RestoreWeapon()
	for instance, properties in pairs(State.weaponOriginals) do
		for property, value in pairs(properties) do
			pcall(function()
				if property == "Value" then
					instance.Value = value
				else
					instance[property] = value
				end
			end)
		end
	end
	State.weaponOriginals = {}
end

function RBX_ApplyWeaponProperty(instance, propertyName, multiplier, cap)
	local ok, current = pcall(function()
		return instance[propertyName]
	end)
	if not ok or type(current) ~= "number" or current ~= current or current == math.huge or current <= 0 then
		return
	end
	if not State.weaponOriginals[instance] then
		State.weaponOriginals[instance] = {}
	end
	if State.weaponOriginals[instance][propertyName] == nil then
		State.weaponOriginals[instance][propertyName] = current
	end
	local original = State.weaponOriginals[instance][propertyName]
	local target = math.min(original * multiplier, cap)
	if current ~= target then
		pcall(function()
			instance[propertyName] = target
		end)
	end
end

function RBX_UpdateWeaponModifier()
	if not Config.SuperDamage and not Config.RapidFire then
		if next(State.weaponOriginals) ~= nil then
			RBX_RestoreWeapon()
		end
		return
	end
	local now = os.clock()
	if now - (State.lastWeaponApply or 0) < 0.25 then
		return
	end
	State.lastWeaponApply = now

	local character = RBX_GetCharacter(RBXLocalPlayer)
	local backpack = RBXLocalPlayer:FindFirstChildOfClass("Backpack")
	local tools = {}
	if character then
		for _, child in ipairs(character:GetChildren()) do
			if child:IsA("Tool") then
				table.insert(tools, child)
			end
		end
	end
	if backpack then
		for _, child in ipairs(backpack:GetChildren()) do
			if child:IsA("Tool") then
				table.insert(tools, child)
			end
		end
	end

	local damageProperties = { "Damage", "BulletDamage", "DamagePerHit", "HitDamage", "DamageMultiplier", "HeadshotMultiplier", "HeadDamageMultiplier" }
	local rateProperties = { "FireRate", "Firerate", "FireSpeed", "RPM", "RoundsPerMinute" }

	for _, tool in ipairs(tools) do
		local instances = { tool }
		for _, descendant in ipairs(tool:GetDescendants()) do
			table.insert(instances, descendant)
		end
		for _, instance in ipairs(instances) do
			if Config.SuperDamage then
				for _, propertyName in ipairs(damageProperties) do
					RBX_ApplyWeaponProperty(instance, propertyName, Config.DamageMultiplier, 1000000)
				end
			end
			if Config.RapidFire then
				for _, propertyName in ipairs(rateProperties) do
					RBX_ApplyWeaponProperty(instance, propertyName, 3, 100000)
				end
			end
			if instance:IsA("NumberValue") then
				local lowerName = string.lower(instance.Name)
				if Config.SuperDamage and string.find(lowerName, "damage", 1, true) then
					RBX_ApplyWeaponProperty(instance, "Value", Config.DamageMultiplier, 1000000)
				end
				if Config.RapidFire and (string.find(lowerName, "firerate", 1, true) or string.find(lowerName, "firespeed", 1, true)) then
					RBX_ApplyWeaponProperty(instance, "Value", 3, 100000)
				end
			end
		end
	end
end

function RBX_IsBossTarget(name, health)
	local lowerName = string.lower(name or "")
	return string.find(lowerName, "boss", 1, true) ~= nil or health >= (Config.BossHealthThreshold or 5000)
end

function RBX_GetScanInstances()
	local roots = {}
	for _, child in ipairs(RBXWorkspace:GetChildren()) do
		local lowerName = string.lower(child.Name)
		if string.find(lowerName, "enem", 1, true) or string.find(lowerName, "mob", 1, true) or string.find(lowerName, "npc", 1, true) or string.find(lowerName, "spawn", 1, true) or string.find(lowerName, "bandit", 1, true) then
			table.insert(roots, child)
		end
	end
	if #roots == 0 then
		return RBXWorkspace:GetDescendants()
	end
	local instances = {}
	for _, root in ipairs(roots) do
		table.insert(instances, root)
		for _, descendant in ipairs(root:GetDescendants()) do
			table.insert(instances, descendant)
		end
	end
	return instances
end

function RBX_FindFarmTarget(wantBoss, nameFilter)
	local _, _, localRoot = RBX_GetCharacter(RBXLocalPlayer)
	if not localRoot then
		return nil
	end
	local excluded = {}
	for _, player in ipairs(RBXPlayers:GetPlayers()) do
		if player.Character then
			excluded[player.Character] = true
		end
	end
	local best = nil
	local bestScore = math.huge
	local fallback = nil
	local fallbackScore = math.huge
	local lowerFilter = nil
	local singularFilter = nil
	if nameFilter and nameFilter ~= "" then
		lowerFilter = string.lower(nameFilter)
		singularFilter = string.gsub(lowerFilter, "s$", "")
	end
	local magnetCandidates = {}
	for _, instance in ipairs(RBX_GetScanInstances()) do
		if instance:IsA("Model") and not excluded[instance] then
			local humanoid = instance:FindFirstChildOfClass("Humanoid")
			if humanoid and humanoid.Health > 0 then
				local root = humanoid.RootPart or instance:FindFirstChild("HumanoidRootPart") or instance:FindFirstChild("RootPart") or instance:FindFirstChild("Torso") or instance:FindFirstChild("Hitbox")
				if root then
					local isBoss = RBX_IsBossTarget(instance.Name, humanoid.Health)
					if (wantBoss and isBoss) or (not wantBoss and not isBoss) then
						local distance = (root.Position - localRoot.Position).Magnitude
						local candidate = {
							model = instance,
							humanoid = humanoid,
							root = root,
							name = instance.Name,
							isBoss = isBoss,
							distance = distance,
						}
						if distance < fallbackScore then
							fallbackScore = distance
							fallback = candidate
						end
						if Config.MobMagnet and distance <= (Config.MagnetRange or 250) then
							table.insert(magnetCandidates, candidate)
						end
						if lowerFilter then
							local lowerModel = string.lower(instance.Name)
							if string.find(lowerModel, lowerFilter, 1, true) or string.find(lowerModel, singularFilter, 1, true) then
								if distance < bestScore then
									bestScore = distance
									best = candidate
								end
							end
						end
					end
				end
			end
		end
	end
	table.sort(magnetCandidates, function(a, b)
		return a.distance < b.distance
	end)
	State.magnetMobs = {}
	for index = 1, math.min(#magnetCandidates, Config.MagnetCount or 12) do
		table.insert(State.magnetMobs, magnetCandidates[index])
	end
	return best or fallback
end

function RBX_UpdateMobMagnet()
	if not Config.MobMagnet or not State.magnetMobs then
		return
	end
	local _, _, localRoot = RBX_GetCharacter(RBXLocalPlayer)
	if not localRoot then
		return
	end
	local alive = {}
	for _, target in ipairs(State.magnetMobs) do
		if target.humanoid and target.humanoid.Health > 0 and target.root and target.root.Parent then
			table.insert(alive, target)
		end
	end
	State.magnetMobs = alive
	local count = #alive
	for index, target in ipairs(alive) do
		local angle = (index / math.max(count, 1)) * math.pi * 2
		local ringPosition = localRoot.Position + Vector3.new(math.cos(angle) * 4, Config.FarmHeight or 3, math.sin(angle) * 4)
		pcall(function()
			target.root.CFrame = CFrame.lookAt(ringPosition, Vector3.new(localRoot.Position.X, ringPosition.Y, localRoot.Position.Z))
			target.root.AssemblyLinearVelocity = Vector3.zero
		end)
	end
end

function RBX_EquipBestTool()
	local character, humanoid = RBX_GetCharacter(RBXLocalPlayer)
	local backpack = RBXLocalPlayer:FindFirstChildOfClass("Backpack")
	if not character or not humanoid then
		return nil
	end
	local function toolScore(tool)
		local score = 0
		local ok, damage = pcall(function()
			return tool.Damage
		end)
		if ok and type(damage) == "number" then
			score = score + damage
		end
		local lowerName = string.lower(tool.Name)
		if string.find(lowerName, "sword", 1, true) or string.find(lowerName, "katana", 1, true) then
			score = score + 100
		elseif string.find(lowerName, "blade", 1, true) then
			score = score + 80
		elseif string.find(lowerName, "gun", 1, true) or string.find(lowerName, "rifle", 1, true) or string.find(lowerName, "pistol", 1, true) then
			score = score + 60
		elseif string.find(lowerName, "fist", 1, true) or string.find(lowerName, "claw", 1, true) then
			score = score + 40
		end
		return score
	end

	local equipped = character:FindFirstChildOfClass("Tool")
	local best = nil
	local bestScore = -1
	local function consider(tool)
		local score = toolScore(tool)
		if score > bestScore then
			bestScore = score
			best = tool
		end
	end
	for _, child in ipairs(character:GetChildren()) do
		if child:IsA("Tool") then
			consider(child)
		end
	end
	if backpack then
		for _, child in ipairs(backpack:GetChildren()) do
			if child:IsA("Tool") then
				consider(child)
			end
		end
	end
	if best and backpack and best.Parent == backpack and equipped ~= best then
		pcall(function()
			humanoid:EquipTool(best)
		end)
		return best
	end
	return equipped or best
end

function RBX_FindCombatRemote()
	if State.combatRemote and State.combatRemote.Parent then
		return State.combatRemote
	end
	local now = os.clock()
	if now - (State.lastCombatScan or 0) < 5 then
		return nil
	end
	State.lastCombatScan = now
	local remotes = RBXWorkspace:FindFirstChild("Remotes")
	if not remotes then
		local ok, storage = pcall(function()
			return game:GetService("ReplicatedStorage")
		end)
		if ok then
			remotes = storage:FindFirstChild("Remotes")
		end
	end
	if not remotes then
		return nil
	end
	for _, instance in ipairs(remotes:GetDescendants()) do
		if instance:IsA("RemoteEvent") and instance.Name == "Combat" then
			State.combatRemote = instance
			return instance
		end
	end
	return nil
end

function RBX_FarmAttack()
	local tool = RBX_EquipBestTool()
	if tool then
		pcall(function()
			tool:Activate()
		end)
	end
	local combatRemote = RBX_FindCombatRemote()
	if combatRemote then
		local bursts = math.clamp(math.floor(Config.AttackBursts or 1), 1, 10)
		for _ = 1, bursts do
			pcall(function()
				combatRemote:FireServer()
			end)
		end
	end
	local menuOpen = State.mainFrame and State.mainFrame.Visible
	if mouse1click and not menuOpen then
		pcall(mouse1click)
	end
	if Config.AutoSkills and keypress and Config.SkillKeys and #Config.SkillKeys > 0 then
		local now = os.clock()
		if now - (State.lastSkill or 0) >= 1 then
			State.lastSkill = now
			State.skillIndex = (State.skillIndex or 0) % #Config.SkillKeys + 1
			local key = Config.SkillKeys[State.skillIndex]
			local pressArg = Enum.KeyCode[string.upper(key)] or string.lower(key)
			pcall(keypress, pressArg)
			if keyrelease then
				task.delay(0.05, function()
					pcall(keyrelease, pressArg)
				end)
			end
		end
	end
	local virtualUser = game:GetService("VirtualUser")
	pcall(function()
		if not State.virtualCaptured then
			virtualUser:CaptureController()
			State.virtualCaptured = true
		end
		local camera = RBXWorkspace.CurrentCamera
		if camera then
			local mousePosition = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)
			local mouse = RBXLocalPlayer:GetMouse()
			if mouse then
				mousePosition = Vector2.new(mouse.X, mouse.Y)
			end
			virtualUser:Button2Down(mousePosition, camera.CFrame)
			virtualUser:Button2Up(mousePosition, camera.CFrame)
		end
	end)
end

function RBX_FarmMoveTo(targetPosition, targetRoot)
	local _, humanoid, root = RBX_GetCharacter(RBXLocalPlayer)
	if not root then
		return
	end
	if Config.FarmTeleport then
		local offset = Vector3.zero
		if targetRoot then
			offset = targetRoot.CFrame.LookVector * 4
		end
		local destination = targetPosition + offset + Vector3.new(0, Config.FarmHeight or 3, 0)
		root.CFrame = CFrame.lookAt(destination, Vector3.new(targetPosition.X, destination.Y, targetPosition.Z))
		root.AssemblyLinearVelocity = Vector3.zero
	elseif humanoid then
		humanoid:MoveTo(targetPosition)
	end
end

function RBX_FindPickup(wantSteal)
	local _, _, localRoot = RBX_GetCharacter(RBXLocalPlayer)
	if not localRoot then
		return nil
	end
	local function instancePosition(instance)
		if instance:IsA("BasePart") then
			return instance.Position
		end
		if instance:IsA("Model") then
			return instance:GetPivot().Position
		end
		if instance:IsA("Attachment") then
			return instance.WorldCFrame.Position
		end
		local parent = instance.Parent
		if parent and parent:IsA("BasePart") then
			return parent.Position
		end
		if parent and parent:IsA("Model") then
			return parent:GetPivot().Position
		end
		return nil
	end

	local itemWords = { "fruit", "item", "chest", "drop", "crate", "loot", "gem", "rare", "key", "scroll" }
	local excluded = {}
	for _, player in ipairs(RBXPlayers:GetPlayers()) do
		if player.Character then
			excluded[player.Character] = true
		end
	end

	local best = nil
	local bestScore = math.huge
	for _, instance in ipairs(RBXWorkspace:GetDescendants()) do
		local found = nil
		if instance:IsA("ProximityPrompt") and instance.Enabled ~= false then
			local position = instancePosition(instance)
			if position then
				found = { prompt = instance, detector = nil, position = position, name = instance.Name }
			end
		elseif instance:IsA("ClickDetector") then
			local position = instancePosition(instance)
			if position then
				found = { prompt = nil, detector = instance, position = position, name = instance.Name }
			end
		elseif (instance:IsA("Model") and not excluded[instance]) or instance:IsA("BasePart") then
			local lowerName = string.lower(instance.Name)
			for _, word in ipairs(itemWords) do
				if string.find(lowerName, word, 1, true) then
					local position = instancePosition(instance)
					if position then
						found = { prompt = nil, detector = nil, position = position, name = instance.Name }
					end
					break
				end
			end
		end

		if found then
			local localDistance = (found.position - localRoot.Position).Magnitude
			local score = localDistance
			if wantSteal then
				local nearestOther = math.huge
				for _, player in ipairs(RBXPlayers:GetPlayers()) do
					if player ~= RBXLocalPlayer and player.Character then
						local otherRoot = player.Character:FindFirstChild("HumanoidRootPart")
						if otherRoot then
							nearestOther = math.min(nearestOther, (found.position - otherRoot.Position).Magnitude)
						end
					end
				end
				if nearestOther > 120 then
					score = math.huge
				else
					score = localDistance - (120 - nearestOther)
				end
			end
			if score < bestScore then
				bestScore = score
				best = found
			end
		end
	end
	return best
end

function RBX_RunPickup(found)
	local now = os.clock()
	if now - (State.lastPickupRun or 0) < 0.8 then
		return
	end
	State.lastPickupRun = now
	local _, _, root = RBX_GetCharacter(RBXLocalPlayer)
	if not root then
		return
	end
	local destination = found.position + Vector3.new(0, 3, 0)
	root.CFrame = CFrame.lookAt(destination, found.position)
	root.AssemblyLinearVelocity = Vector3.zero
	if found.prompt and fireproximityprompt then
		pcall(fireproximityprompt, found.prompt, 0)
	end
	if found.detector and fireclickdetector then
		pcall(fireclickdetector, found.detector)
	end
end

function RBX_AutoUpgradeTick()
	local now = os.clock()
	if now - (State.lastUpgrade or 0) < 2 then
		return
	end
	State.lastUpgrade = now
	if not Config.UpgradeRemotePath or Config.UpgradeRemotePath == "" then
		return
	end
	local parts = {}
	for part in string.gmatch(Config.UpgradeRemotePath, "[^.]+") do
		table.insert(parts, part)
	end
	local current = game
	for _, part in ipairs(parts) do
		if part == "" or not current then
			return
		end
		current = current:FindFirstChild(part)
	end
	if not current then
		return
	end
	if current:IsA("RemoteEvent") then
		pcall(function()
			current:FireServer(Config.UpgradeStat)
		end)
	elseif current:IsA("RemoteFunction") then
		pcall(function()
			current:InvokeServer(Config.UpgradeStat)
		end)
	end
end

function RBX_TeleportToBossNow()
	local target = RBX_FindFarmTarget(true)
	if target then
		RBX_FarmMoveTo(target.root.Position, target.root)
		RBX_SetStatus("Boss: " .. target.name)
	end
	return target
end

function RBX_RestoreGod()
	local character = RBX_GetCharacter(RBXLocalPlayer)
	if character then
		local field = character:FindFirstChild("RBXGodField")
		if field then
			field:Destroy()
		end
	end
	State.godApplied = false
end

function RBX_UpdateGodMode()
	if not Config.GodMode then
		if State.godApplied then
			RBX_RestoreGod()
		end
		return
	end
	local character, humanoid = RBX_GetCharacter(RBXLocalPlayer)
	if not character or not humanoid or humanoid.Health <= 0 then
		return
	end
	if not character:FindFirstChild("RBXGodField") then
		local field = Instance.new("ForceField")
		field.Name = "RBXGodField"
		field.Visible = false
		field.Parent = character
	end
	State.godApplied = true
	if humanoid.MaxHealth > 0 and humanoid.Health < humanoid.MaxHealth then
		humanoid.Health = humanoid.MaxHealth
	end
end

function RBX_GetQuestTargetName()
	local playerGui = RBXLocalPlayer:FindFirstChildOfClass("PlayerGui")
	if not playerGui then
		return nil
	end
	for _, instance in ipairs(playerGui:GetDescendants()) do
		if instance:IsA("TextLabel") and instance:IsA("GuiObject") then
			if not (State.gui and instance:IsDescendantOf(State.gui)) then
				local text = instance.Text or ""
				local mob = string.match(text, "Defeat%s+%d+%s+([%w][%w%s]-)%s*%(")
					or string.match(text, "Kill%s+%d+%s+([%w][%w%s]-)%s*%(")
					or string.match(text, "Defeat%s+%d+%s+(.+)")
					or string.match(text, "Kill%s+%d+%s+(.+)")
				if mob then
					mob = string.gsub(mob, "^%s+", "")
					mob = string.gsub(mob, "%s+$", "")
					mob = string.gsub(mob, "%s*[%(%[].*$", "")
					if mob ~= "" then
						return mob
					end
				end
			end
		end
	end
	return nil
end

function RBX_FindQuestGiver()
	local now = os.clock()
	if now - (State.lastGiverScan or 0) < 3 then
		return State.questGiverCache
	end
	State.lastGiverScan = now
	State.questGiverCache = nil
	for _, instance in ipairs(RBXWorkspace:GetDescendants()) do
		if instance:IsA("ProximityPrompt") or instance:IsA("ClickDetector") then
			local node = instance
			local matched = false
			for _ = 1, 6 do
				if node and string.find(string.lower(node.Name), "quest", 1, true) then
					matched = true
					break
				end
				node = node and node.Parent or nil
			end
			if matched and instance.Enabled ~= false then
				local parent = instance.Parent
				local position = nil
				if parent and parent:IsA("BasePart") then
					position = parent.Position
				elseif parent and parent:IsA("Model") then
					position = parent:GetPivot().Position
				end
				if position then
					State.questGiverCache = {
						prompt = instance:IsA("ProximityPrompt") and instance or nil,
						detector = instance:IsA("ClickDetector") and instance or nil,
						position = position,
					}
					return State.questGiverCache
				end
			end
		end
	end
	return nil
end

function RBX_RunQuestGiver(giver)
	local now = os.clock()
	if now - (State.lastQuestPrompt or 0) < 2 then
		return
	end
	State.lastQuestPrompt = now
	RBX_FarmMoveTo(giver.position)
	if giver.prompt and fireproximityprompt then
		pcall(fireproximityprompt, giver.prompt, 0)
	end
	if giver.detector and fireclickdetector then
		pcall(fireclickdetector, giver.detector)
	end
end

function RBX_FindPvPTarget()
	local _, _, localRoot = RBX_GetCharacter(RBXLocalPlayer)
	if not localRoot then
		return nil
	end
	local best = nil
	local bestDistance = math.huge
	for _, player in ipairs(RBXPlayers:GetPlayers()) do
		if player ~= RBXLocalPlayer and RBX_IsAlive(player) then
			local skip = Config.PvPTeamCheck and RBX_IsTeamMate(player)
			local character, humanoid, root = RBX_GetCharacter(player)
			if not skip and character and humanoid and root then
				local distance = (root.Position - localRoot.Position).Magnitude
				if distance < bestDistance then
					bestDistance = distance
					best = {
						model = character,
						humanoid = humanoid,
						root = root,
						name = player.Name,
						isBoss = false,
						isPlayer = true,
						distance = distance,
					}
				end
			end
		end
	end
	return best
end

function RBX_UpdateAutoQuest()
	local now = os.clock()
	if now - (State.lastQuestScan or 0) >= 1.25 then
		State.lastQuestScan = now
		local mobName = RBX_GetQuestTargetName()
		local level = Config.AutoMaxLevel and RBX_GetLevel() or nil
		if mobName then
			State.questTarget = RBX_FindFarmTarget(false, mobName)
			if State.questTarget and State.questTarget.name ~= State.lastFarmTargetName and State.questTarget.humanoid then
				State.lastFarmTargetName = State.questTarget.name
				print("[RBX Farm] quest target=" .. State.questTarget.name .. " dist=" .. tostring(math.floor(State.questTarget.distance or 0)) .. " hp=" .. tostring(math.floor(State.questTarget.humanoid.Health)))
			end
			if not State.questTarget then
				State.questGiver = RBX_FindQuestGiver()
			else
				State.questGiver = nil
			end
		else
			State.questGiver = RBX_FindQuestGiver()
			if State.questGiver then
				State.questTarget = nil
			else
				State.questTarget = RBX_FindFarmTarget(false)
			end
		end

		local statusText = nil
		if State.questTarget then
			statusText = "Quest target: " .. State.questTarget.name .. " dist~" .. tostring(math.floor((State.questTarget.distance or 0) / 10) * 10)
		elseif mobName then
			statusText = "Quest mob not loaded: " .. mobName .. " giver=" .. (State.questGiver and "found" or "none")
		elseif State.questGiver then
			statusText = "Quest giver found"
		else
			statusText = "No quest/giver/mob loaded"
		end
		if level then
			statusText = "Lv." .. level .. " | " .. statusText
		end
		if statusText ~= State.lastFarmStatus then
			State.lastFarmStatus = statusText
			RBX_SetStatus(statusText)
			print("[RBX Farm] " .. statusText)
		end
	end
	local target = State.questTarget
	if target and target.humanoid and target.humanoid.Health > 0 and target.root and target.root.Parent then
		RBX_FarmMoveTo(target.root.Position, target.root)
		if now - (State.lastFarmAttack or 0) >= (Config.AttackInterval or 0.15) then
			State.lastFarmAttack = now
			RBX_FarmAttack()
		end
		return true
	end
	if State.questGiver then
		RBX_RunQuestGiver(State.questGiver)
	end
	return true
end

function RBX_GetLevel()
	local playerGui = RBXLocalPlayer and RBXLocalPlayer:FindFirstChildOfClass("PlayerGui")
	if not playerGui then
		return nil
	end
	for _, instance in ipairs(playerGui:GetDescendants()) do
		if instance:IsA("TextLabel") and not (State.gui and instance:IsDescendantOf(State.gui)) then
			local text = instance.Text or ""
			local level = string.match(text, "Lv%.%s*(%d+)") or string.match(text, "Level%s+(%d+)") or string.match(text, "Level%s*(%d+)")
			if level then
				return tonumber(level)
			end
		end
	end
	return nil
end

function RBX_FindFruit()
	local _, _, localRoot = RBX_GetCharacter(RBXLocalPlayer)
	if not localRoot then
		return nil
	end
	local best = nil
	local bestDistance = math.huge
	for _, instance in ipairs(RBXWorkspace:GetDescendants()) do
		local containsFruit = string.find(string.lower(instance.Name), "fruit", 1, true) ~= nil
		local rootPart = nil
		local prompt = nil
		local detector = nil
		local position = nil
		if instance:IsA("Model") and containsFruit then
			for _, descendant in ipairs(instance:GetDescendants()) do
				if descendant:IsA("BasePart") and not rootPart then
					rootPart = descendant
				end
				if descendant:IsA("ProximityPrompt") and not prompt then
					prompt = descendant
				end
				if descendant:IsA("ClickDetector") and not detector then
					detector = descendant
				end
			end
			if rootPart then
				position = rootPart.Position
			end
		elseif instance:IsA("Tool") and containsFruit then
			rootPart = instance:FindFirstChild("Handle", true) or instance:FindFirstChildWhichIsA("BasePart", true)
			if rootPart then
				position = rootPart.Position
			end
		elseif instance:IsA("BasePart") and containsFruit then
			rootPart = instance
			position = instance.Position
		elseif instance:IsA("ProximityPrompt") or instance:IsA("ClickDetector") then
			local node = instance
			local matched = false
			for _ = 1, 6 do
				if node and string.find(string.lower(node.Name), "fruit", 1, true) then
					matched = true
					break
				end
				node = node and node.Parent or nil
			end
			if matched then
				if instance:IsA("ProximityPrompt") then
					prompt = instance
				else
					detector = instance
				end
				local parent = instance.Parent
				if parent and parent:IsA("BasePart") then
					rootPart = parent
					position = parent.Position
				elseif parent and parent:IsA("Model") then
					position = parent:GetPivot().Position
				end
			end
		end
		if position then
			local distance = (position - localRoot.Position).Magnitude
			if distance < bestDistance then
				bestDistance = distance
				best = {
					prompt = prompt,
					detector = detector,
					rootPart = rootPart,
					position = position,
					name = instance.Name,
				}
			end
		end
	end
	return best
end

function RBX_UpdateFruitMagnet()
	local now = os.clock()
	if now - (State.lastFruitScan or 0) >= 2 then
		State.lastFruitScan = now
		State.autoFruit = RBX_FindFruit()
	end
	local found = State.autoFruit
	if not found then
		return
	end
	local _, _, root = RBX_GetCharacter(RBXLocalPlayer)
	if root and found.rootPart then
		pcall(function()
			found.rootPart.CFrame = CFrame.new(root.Position)
		end)
	end
	RBX_RunPickup(found)
end

function RBX_UpdateAutoFarm()
	local now = os.clock()
	RBX_UpdateMobMagnet()
	if Config.AutoQuest or Config.AutoMaxLevel then
		RBX_UpdateAutoQuest()
	else
		local anyFarm = Config.AutoFarm or Config.AutoBoss or Config.AutoTeleportBoss or Config.AutoPvP
		if anyFarm then
			if now - (State.lastFarmScan or 0) >= 1.25 then
				State.lastFarmScan = now
				local target = nil
				if Config.AutoPvP then
					target = RBX_FindPvPTarget()
				end
				if not target and (Config.AutoBoss or (Config.AutoTeleportBoss and not Config.AutoFarm)) then
					target = RBX_FindFarmTarget(true)
				end
				if not target and Config.AutoFarm then
					target = RBX_FindFarmTarget(false)
				end
				State.autoTarget = target
				if target and target.name ~= State.lastFarmTargetName and target.humanoid then
					State.lastFarmTargetName = target.name
					print("[RBX Farm] target=" .. target.name .. " dist=" .. tostring(math.floor(target.distance or 0)) .. " hp=" .. tostring(math.floor(target.humanoid.Health)))
				end
			end
			local target = State.autoTarget
			if target and target.humanoid and target.humanoid.Health > 0 and target.root and target.root.Parent then
				local shouldAttack = (Config.AutoFarm and not target.isBoss) or Config.AutoBoss or (Config.AutoPvP and target.isPlayer)
				RBX_FarmMoveTo(target.root.Position, target.root)
				if shouldAttack and now - (State.lastFarmAttack or 0) >= (Config.AttackInterval or 0.15) then
					State.lastFarmAttack = now
					RBX_FarmAttack()
				end
			end
		end
	end

	if Config.AutoPickup or Config.AutoSteal then
		if now - (State.lastPickupScan or 0) >= 2 then
			State.lastPickupScan = now
			State.autoPickup = RBX_FindPickup(Config.AutoSteal)
		end
		if State.autoPickup then
			RBX_RunPickup(State.autoPickup)
		end
	end

	if Config.AutoFruitMagnet then
		RBX_UpdateFruitMagnet()
	end

	if Config.AutoUpgrade then
		RBX_AutoUpgradeTick()
	end
end

function RBX_RestoreAll()
	pcall(function()
		RBXRunService:UnbindFromRenderStep("RBXUniversalAim")
	end)
	RBX_SetFly(false)
	Config.FlyEnabled = false
	RBX_ClearAllEsp()
	RBX_RestoreGod()
	RBX_RestoreWeapon()
	RBX_RestoreSpeed()
	RBX_SetFullbright(false)
	RBXWorkspace.Gravity = 196.2
	local camera = RBXWorkspace.CurrentCamera
	if camera then
		camera.FieldOfView = 70
	end
	if State.aimCircle then
		pcall(function()
			State.aimCircle:Remove()
		end)
		State.aimCircle = nil
	end
end
RBX_LoadConfig()
RBX_CleanupLegacyFly()
local pages = RBX_CreateMenu()
print("[RBX Universal] menu created")

RBX_MakeToggle(pages.ESP, "Enable ESP", "EspEnabled", function(value)
	if not value then
		RBX_ClearAllEsp()
	end
end)
RBX_MakeToggle(pages.ESP, "ESP Box", "EspBox")
RBX_MakeToggle(pages.ESP, "ESP Skeleton", "EspSkeleton")
RBX_MakeToggle(pages.ESP, "ESP Name", "EspName")
RBX_MakeToggle(pages.ESP, "ESP Health", "EspHealth")
RBX_MakeToggle(pages.ESP, "ESP Distance", "EspDistance")
RBX_MakeToggle(pages.ESP, "ESP Highlight Chams", "EspHighlight", function(value)
	RBX_ClearAllEsp()
end)
RBX_MakeToggle(pages.ESP, "Team Check", "EspTeamCheck", function(value)
	RBX_ClearAllEsp()
end)
RBX_MakeToggle(pages.ESP, "Offscreen Arrows", "EspArrows", function(value)
	RBX_ClearAllEsp()
end)
RBX_MakeSlider(pages.ESP, "ESP Max Distance", "EspMaxDist", 100, 5000, 50)
RBX_MakeSlider(pages.ESP, "Highlight Fill Transparency", "EspFill", 0, 0.9, 0.05)

RBX_MakeToggle(pages.AIMBOT, "Enable Aimbot", "AimEnabled")
RBX_MakeToggle(pages.AIMBOT, "Wall Check", "AimWallCheck")
RBX_MakeToggle(pages.AIMBOT, "Sticky Target", "AimSticky")
RBX_MakeToggle(pages.AIMBOT, "Show FOV Circle", "AimShowFov", function(value)
	if value and not State.aimCircle then
		RBX_InitAimCircle()
	end
end)
RBX_MakeSlider(pages.AIMBOT, "Aim FOV Radius", "AimFov", 10, 600, 5)
RBX_MakeSlider(pages.AIMBOT, "Aim Smoothing", "AimSmoothing", 1, 20, 1)
RBX_MakeSlider(pages.AIMBOT, "Aim Prediction", "AimPrediction", 0, 0.5, 0.01)
RBX_MakeButton(pages.AIMBOT, "Cycle Aim Part: " .. tostring(Config.AimPart), function(button)
	local parts = { "Head", "HumanoidRootPart", "Torso" }
	local current = table.find(parts, Config.AimPart) or 1
	local nextIndex = current % #parts + 1
	Config.AimPart = parts[nextIndex]
	button.Text = "Cycle Aim Part: " .. Config.AimPart
end)
RBX_MakeButton(pages.AIMBOT, "Cycle Aim Key: " .. tostring(Config.AimKey), function(button)
	local keys = { "MouseButton2", "MouseButton1", "MouseButton3", "LeftShift", "RightShift", "Q", "E" }
	local current = table.find(keys, Config.AimKey) or 1
	local nextIndex = current % #keys + 1
	Config.AimKey = keys[nextIndex]
	button.Text = "Cycle Aim Key: " .. Config.AimKey
end)

RBX_MakeToggle(pages.AUTOFARM, "Auto Max Level", "AutoMaxLevel", function(value)
	if value then
		Config.AutoQuest = true
		Config.AutoSkills = true
		Config.AutoPickup = true
		Config.FarmTeleport = true
		RBX_RefreshUi()
		RBX_SetStatus("Max Level grind started")
	end
end)
RBX_MakeToggle(pages.AUTOFARM, "Mob Magnet", "MobMagnet")
RBX_MakeSlider(pages.AUTOFARM, "Magnet Range", "MagnetRange", 50, 500, 25)
RBX_MakeSlider(pages.AUTOFARM, "Magnet Count", "MagnetCount", 1, 20, 1)
RBX_MakeToggle(pages.AUTOFARM, "Auto Fruit Magnet", "AutoFruitMagnet")
RBX_MakeToggle(pages.AUTOFARM, "Auto Quest Farm", "AutoQuest")
RBX_MakeToggle(pages.AUTOFARM, "Auto Skills Z/X", "AutoSkills")
RBX_MakeToggle(pages.AUTOFARM, "Auto PvP", "AutoPvP")
RBX_MakeToggle(pages.AUTOFARM, "Auto Farm Mobs", "AutoFarm")
RBX_MakeToggle(pages.AUTOFARM, "Auto Boss TP + Kill", "AutoBoss")
RBX_MakeToggle(pages.AUTOFARM, "Auto Teleport Boss", "AutoTeleportBoss")
RBX_MakeToggle(pages.AUTOFARM, "Auto Pickup Items", "AutoPickup")
RBX_MakeToggle(pages.AUTOFARM, "Auto Steal Drops", "AutoSteal")
RBX_MakeToggle(pages.AUTOFARM, "Auto Upgrade", "AutoUpgrade")
RBX_MakeToggle(pages.AUTOFARM, "Farm Teleport", "FarmTeleport")
RBX_MakeSlider(pages.AUTOFARM, "Attack Interval", "AttackInterval", 0.05, 1, 0.05)
RBX_MakeSlider(pages.AUTOFARM, "Attack Bursts", "AttackBursts", 1, 10, 1)
RBX_MakeSlider(pages.AUTOFARM, "Farm Height", "FarmHeight", 2, 20, 1)
RBX_MakeSlider(pages.AUTOFARM, "Boss HP Threshold", "BossHealthThreshold", 500, 100000, 500)
RBX_MakeButton(pages.AUTOFARM, "Teleport to Boss Now", function()
	if RBX_TeleportToBossNow() then
		RBX_SetStatus("Teleported to boss")
	else
		RBX_SetStatus("No boss target found")
	end
end)
RBX_MakeButton(pages.AUTOFARM, "Equip Best Weapon", function()
	RBX_EquipBestTool()
	RBX_SetStatus("Best weapon equipped")
end)

RBX_MakeToggle(pages.MISC, "Speed Enabled", "SpeedEnabled", function(value)
	if value then
		RBX_ApplySpeed()
	else
		RBX_RestoreSpeed()
	end
end)
RBX_MakeToggle(pages.MISC, "Super Damage", "SuperDamage", function(value)
	if not value and not Config.RapidFire then
		RBX_RestoreWeapon()
	end
end)
RBX_MakeToggle(pages.MISC, "Rapid Fire", "RapidFire", function(value)
	if not value and not Config.SuperDamage then
		RBX_RestoreWeapon()
	end
end)
RBX_MakeSlider(pages.MISC, "Damage Multiplier", "DamageMultiplier", 1, 50, 1)
RBX_MakeToggle(pages.MISC, "God Mode", "GodMode", function(value)
	if not value then
		RBX_RestoreGod()
	end
end)
RBX_MakeToggle(pages.MISC, "Fly", "FlyEnabled", function(value)
	RBX_SetFly(value)
end)
RBX_MakeToggle(pages.MISC, "Noclip", "Noclip")
RBX_MakeToggle(pages.MISC, "Infinite Jump", "InfJump")
RBX_MakeToggle(pages.MISC, "Fullbright", "Fullbright", function(value)
	RBX_SetFullbright(value)
end)
RBX_MakeToggle(pages.MISC, "Hitbox Expander", "Hitbox", function(value)
	if not value then
		RBX_UpdateHitbox()
	end
end)
RBX_MakeToggle(pages.MISC, "Spinbot", "Spin")
RBX_MakeToggle(pages.MISC, "Ctrl Click Teleport", "ClickTp")
RBX_MakeToggle(pages.MISC, "Anti AFK", "AntiAfk")
RBX_MakeSlider(pages.MISC, "WalkSpeed", "WalkSpeed", 16, 200, 1, function()
	RBX_ApplySpeed()
end)
RBX_MakeSlider(pages.MISC, "JumpPower", "JumpPowerVal", 50, 300, 1, function()
	RBX_ApplySpeed()
end)
RBX_MakeSlider(pages.MISC, "Fly Speed", "FlySpeed", 10, 300, 5)
RBX_MakeSlider(pages.MISC, "Gravity", "GravityVal", 0, 500, 5)
RBX_MakeSlider(pages.MISC, "Hitbox Size", "HitboxSize", 2, 20, 1)
RBX_MakeSlider(pages.MISC, "Camera FOV", "CameraFov", 30, 120, 1)
RBX_MakeSlider(pages.MISC, "Spin Speed", "SpinSpeed", 1, 60, 1)

RBX_MakeButton(pages.CONFIG, "Save Config", function()
	if RBX_SaveConfig() then
		RBX_SetStatus("Config saved to rbx_universal.json")
	else
		RBX_SetStatus("Save failed: executor file functions unavailable")
	end
end)
RBX_MakeButton(pages.CONFIG, "Load Config", function()
	if RBX_LoadConfig() then
		RBX_RefreshUi()
		RBX_SetStatus("Config loaded")
	else
		RBX_SetStatus("Load failed: no saved config")
	end
end)

local function buildTeleportButtons()
	for _, button in ipairs(State.tpButtons) do
		if button then
			button:Destroy()
		end
	end
	State.tpButtons = {}
	for _, player in ipairs(RBXPlayers:GetPlayers()) do
		if player ~= RBXLocalPlayer then
			local target = player
			local button = RBX_MakeButton(pages.CONFIG, "Teleport to " .. player.DisplayName, function()
				RBX_TeleportToPlayer(target)
				RBX_SetStatus("Teleported to " .. target.DisplayName)
			end)
			table.insert(State.tpButtons, button)
		end
	end
end

RBX_MakeButton(pages.CONFIG, "Refresh Teleport Targets", function()
	buildTeleportButtons()
	RBX_SetStatus("Teleport targets refreshed")
end)

RBX_MakeButton(pages.CONFIG, "Unload Cheat", function()
	RBX_RestoreAll()
	RBX_DisconnectAll()
	if State.gui then
		State.gui:Destroy()
		State.gui = nil
	end
end)

print("[RBX Universal] controls built")
RBX_InitAimCircle()
if Config.FlyEnabled then
	RBX_SetFly(true)
end
if Config.Fullbright then
	RBX_SetFullbright(true)
end
buildTeleportButtons()
RBX_RefreshUi()
RBX_SetStatus("Loaded. INSERT toggles menu. Hold aim key to lock.")

RBX_Track(RBXPlayers.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function()
		task.wait(0.5)
		if Config.EspEnabled then
			RBX_CreateEspPlayer(player)
		end
	end)
end))

RBX_Track(RBXPlayers.PlayerRemoving:Connect(function(player)
	RBX_ClearEspPlayer(player)
	State.lockedPlayer = nil
end))

RBX_Track(RBXLocalPlayer.CharacterAdded:Connect(function()
	task.wait(0.3)
	RBX_ClearAllEsp()
	State.lockedPlayer = nil
	State.questTarget = nil
	State.questGiver = nil
	State.autoTarget = nil
	State.lastQuestScan = 0
	State.lastFarmScan = 0
	State.hitboxApplied = false
	if Config.FlyEnabled then
		RBX_SetFly(true)
	end
	RBX_ApplySpeed()
end))

RBX_Track(RBXRunService.RenderStepped:Connect(function(deltaTime)
	RBX_UpdateEsp()
	RBX_UpdateFly()
	RBX_ApplySpeed()
	RBX_UpdateHitbox()
	RBX_UpdateWeaponModifier()
	RBX_UpdateGodMode()
	RBX_UpdateAutoFarm()
	RBXWorkspace.Gravity = Config.GravityVal
	local camera = RBXWorkspace.CurrentCamera
	if camera then
		camera.FieldOfView = Config.CameraFov
	end
	if Config.Spin then
		local _, _, root = RBX_GetCharacter(RBXLocalPlayer)
		if root then
			root.CFrame = root.CFrame * CFrame.Angles(0, math.rad(Config.SpinSpeed * deltaTime), 0)
		end
	end
end))

pcall(function()
	RBXRunService:UnbindFromRenderStep("RBXUniversalAim")
end)
RBXRunService:BindToRenderStep("RBXUniversalAim", Enum.RenderPriority.Last.Value, function()
	RBX_UpdateAim()
end)

RBX_Track(RBXRunService.Stepped:Connect(function()
	RBX_UpdateNoclip()
end))

RBX_Track(RBXUserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end
	if input.KeyCode == Enum.KeyCode.F6 then
		Config.EspEnabled = not Config.EspEnabled
		if not Config.EspEnabled then
			RBX_ClearAllEsp()
		end
		RBX_RefreshUi()
		print("[RBX Universal] ESP " .. (Config.EspEnabled and "ON" or "OFF"))
	elseif input.KeyCode == Enum.KeyCode.F7 then
		Config.AimEnabled = not Config.AimEnabled
		RBX_RefreshUi()
		print("[RBX Universal] Aimbot " .. (Config.AimEnabled and "ON" or "OFF"))
	end
end))

RBX_Track(RBXUserInputService.JumpRequest:Connect(function()
	if not Config.InfJump then
		return
	end
	local _, humanoid = RBX_GetCharacter(RBXLocalPlayer)
	if humanoid then
		humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
	end
end))

RBX_Track(RBXUserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end
	if Config.ClickTp and input.UserInputType == Enum.UserInputType.MouseButton1 and RBXUserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
		local camera = RBXWorkspace.CurrentCamera
		local _, _, root = RBX_GetCharacter(RBXLocalPlayer)
		if camera and root then
			local mouse = RBXPlayers.LocalPlayer:GetMouse()
			local ray = camera:ScreenPointToRay(mouse.X, mouse.Y)
			local hit = RBXWorkspace:Raycast(ray.Origin, ray.Direction * 1000)
			if hit then
				root.CFrame = CFrame.new(hit.Position + Vector3.new(0, 3, 0))
			end
		end
	end
end))

if RBXLocalPlayer then
	RBX_Track(RBXLocalPlayer.Idled:Connect(function()
		if not Config.AntiAfk then
			return
		end
		local virtualUser = game:GetService("VirtualUser")
		virtualUser:Button2Down(Vector2.new(0, 0), RBXWorkspace.CurrentCamera.CFrame)
		task.wait(1)
		virtualUser:Button2Up(Vector2.new(0, 0), RBXWorkspace.CurrentCamera.CFrame)
	end))
end

print("[RBX Universal] loaded. Press INSERT for the menu.")
