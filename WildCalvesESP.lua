-- WildCalves ESP - Optimized + Rarity + Auto Lasso
-- Lasso: game:GetService("ReplicatedStorage").Remotes.LassoTap:FireServer()
-- Paste in Delta, - to minimize, X to destroy

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer

local function getUIParent()
	local ok, hui = pcall(gethui)
	if ok and hui then return hui end
	return game:GetService("CoreGui")
end
local UIParent = getUIParent()

if UIParent:FindFirstChild("WildCalves_ESP") then UIParent:FindFirstChild("WildCalves_ESP"):Destroy() end
if UIParent:FindFirstChild("Wild15918_ESP") then UIParent:FindFirstChild("Wild15918_ESP"):Destroy() end

-- // LASSO REMOTE //
local LassoRemote = nil
pcall(function()
	local remotes = ReplicatedStorage:WaitForChild("Remotes", 5)
	if remotes then
		LassoRemote = remotes:WaitForChild("LassoTap", 5)
	end
end)

-- // RARITY DATA //
local RARITY_INFO = {
	Common = {Tier = 1, Color = Color3.fromRGB(170, 170, 170)},
	Uncommon = {Tier = 2, Color = Color3.fromRGB(0, 200, 90)},
	Rare = {Tier = 3, Color = Color3.fromRGB(0, 140, 255)},
	Epic = {Tier = 4, Color = Color3.fromRGB(170, 0, 255)},
	Legendary = {Tier = 5, Color = Color3.fromRGB(255, 200, 0)},
	Mythic = {Tier = 6, Color = Color3.fromRGB(255, 0, 170)},
	Secret = {Tier = 7, Color = Color3.fromRGB(255, 255, 255)},
	Celestial = {Tier = 8, Color = Color3.fromRGB(0, 255, 255)},
}
local RARITY_ORDER = {"Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Secret", "Celestial"}

local Settings = {
	ESPEnabled = true,
	ShowHighlight = true,
	ShowLabels = true,
	PerformanceMode = false,
	MaxDistance = 400,
	MaxESP = 40,
	UpdateInterval = 0.25,
	AutoLasso = false,
	LassoInterval = 0.2,
}
local EnabledRarities = {
	Common = true, Uncommon = true, Rare = true, Epic = true,
	Legendary = true, Mythic = true, Secret = true, Celestial = true,
}

local destroyed = false
local espData = {}
local connections = {}
local rarityButtons = {}

local function disconnectAll()
	for _, c in ipairs(connections) do pcall(function() c:Disconnect() end) end
	connections = {}
end

-- // RARITY DETECTION //
local function normalizeRarity(text)
	if type(text) ~= "string" then return nil end
	local lower = text:lower()
	if lower:find("celestial") then return "Celestial" end
	if lower:find("secret") then return "Secret" end
	if lower:find("mythic") then return "Mythic" end
	if lower:find("legendary") or lower:find("legend") then return "Legendary" end
	if lower:find("epic") then return "Epic" end
	if lower:find("uncommon") then return "Uncommon" end
	if lower:find("rare") then return "Rare" end
	if lower:find("common") then return "Common" end
	return nil
end

local function detectRarity(target)
	for _, name in ipairs({"Rarity", "rarity", "Tier", "tier", "CowRarity", "RarityName"}) do
		local ok, val = pcall(function() return target:GetAttribute(name) end)
		if ok and type(val) == "string" then
			local r = normalizeRarity(val)
			if r then return r end
		end
	end
	for _, child in ipairs(target:GetChildren()) do
		if child:IsA("StringValue") then
			local r = normalizeRarity(child.Value) or normalizeRarity(child.Name)
			if r then return r end
		end
	end
	local checked = 0
	for _, desc in ipairs(target:GetDescendants()) do
		if desc:IsA("TextLabel") then
			checked = checked + 1
			if checked > 12 then break end
			local r = normalizeRarity(desc.Text)
			if r then return r end
		end
	end
	local r = normalizeRarity(target.Name)
	if r then return r end
	return "Common"
end

-- // GUI //
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "WildCalves_ESP"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = UIParent

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 292, 0, 402)
MainFrame.Position = UDim2.new(0.5, -146, 0.26, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui
local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 12)
MainCorner.Parent = MainFrame
local MainStroke = Instance.new("UIStroke")
MainStroke.Color = Color3.fromRGB(0, 255, 120)
MainStroke.Thickness = 1.5
MainStroke.Parent = MainFrame

local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 38)
TitleBar.BackgroundTransparency = 1
TitleBar.Active = true
TitleBar.Parent = MainFrame

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -80, 1, 0)
TitleLabel.Position = UDim2.new(0, 12, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "WildCalves ESP + Rarity + Lasso"
TitleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TitleLabel.TextSize = 13
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = TitleBar

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 30, 0, 30)
MinBtn.Position = UDim2.new(1, -68, 0, 4)
MinBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
MinBtn.Text = "-"
MinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinBtn.TextSize = 18
MinBtn.Font = Enum.Font.GothamBold
MinBtn.Parent = TitleBar
local MinCorner = Instance.new("UICorner")
MinCorner.CornerRadius = UDim.new(0, 8)
MinCorner.Parent = MinBtn

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 30, 0, 30)
CloseBtn.Position = UDim2.new(1, -34, 0, 4)
CloseBtn.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.TextSize = 14
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Parent = TitleBar
local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(0, 8)
CloseCorner.Parent = CloseBtn

local function makeBtn(text, pos, size, color)
	local b = Instance.new("TextButton")
	b.Size = size
	b.Position = pos
	b.BackgroundColor3 = color
	b.Text = text
	b.TextColor3 = Color3.fromRGB(255, 255, 255)
	b.TextSize = 12
	b.Font = Enum.Font.GothamBold
	b.Parent = MainFrame
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, 8)
	c.Parent = b
	return b
end

local ToggleBtn = makeBtn("ESP: ON", UDim2.new(0, 12, 0, 44), UDim2.new(1, -24, 0, 36), Color3.fromRGB(0, 200, 90))

local RarityLabel = Instance.new("TextLabel")
RarityLabel.Size = UDim2.new(1, -24, 0, 16)
RarityLabel.Position = UDim2.new(0, 12, 0, 86)
RarityLabel.BackgroundTransparency = 1
RarityLabel.Text = "FILTER - Tap to hide/show rarity:"
RarityLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
RarityLabel.TextSize = 11
RarityLabel.Font = Enum.Font.GothamBold
RarityLabel.TextXAlignment = Enum.TextXAlignment.Left
RarityLabel.Parent = MainFrame

for i, rarity in ipairs(RARITY_ORDER) do
	local col = (i - 1) % 4
	local row = math.floor((i - 1) / 4)
	local btn = makeBtn(rarity, UDim2.new(0, 12 + col * 68, 0, 106 + row * 32), UDim2.new(0, 62, 0, 28), RARITY_INFO[rarity].Color)
	btn.TextSize = 10
	if rarity == "Common" or rarity == "Secret" or rarity == "Celestial" then
		btn.TextColor3 = Color3.fromRGB(0, 0, 0)
	end
	rarityButtons[rarity] = btn
	btn.MouseButton1Click:Connect(function()
		EnabledRarities[rarity] = not EnabledRarities[rarity]
		for _, r in ipairs(RARITY_ORDER) do
			local b = rarityButtons[r]
			if EnabledRarities[r] then
				b.BackgroundColor3 = RARITY_INFO[r].Color
				b.Text = r
				b.TextColor3 = (r == "Common" or r == "Secret" or r == "Celestial") and Color3.fromRGB(0, 0, 0) or Color3.fromRGB(255, 255, 255)
			else
				b.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
				b.Text = r .. " X"
				b.TextColor3 = Color3.fromRGB(150, 150, 150)
			end
		end
		for _, d in pairs(espData) do d.lastText = "" end
	end)
end

local ShowAllBtn = makeBtn("Show ALL", UDim2.new(0, 12, 0, 174), UDim2.new(0.5, -16, 0, 30), Color3.fromRGB(45, 45, 55))
local RarePlusBtn = makeBtn("RARE+ Only", UDim2.new(0.5, 4, 0, 174), UDim2.new(0.5, -16, 0, 30), Color3.fromRGB(90, 60, 0))
local HighlightBtn = makeBtn("Highlight: ON", UDim2.new(0, 12, 0, 210), UDim2.new(0.5, -16, 0, 30), Color3.fromRGB(0, 150, 70))
local LabelBtn = makeBtn("Labels: ON", UDim2.new(0.5, 4, 0, 210), UDim2.new(0.5, -16, 0, 30), Color3.fromRGB(0, 150, 70))
local DistanceBtn = makeBtn("Dist: 400", UDim2.new(0, 12, 0, 246), UDim2.new(0.5, -16, 0, 30), Color3.fromRGB(45, 45, 55))
local CountBtn = makeBtn("Max: 40", UDim2.new(0.5, 4, 0, 246), UDim2.new(0.5, -16, 0, 30), Color3.fromRGB(45, 45, 55))
local PerfBtn = makeBtn("Performance: OFF", UDim2.new(0, 12, 0, 282), UDim2.new(1, -24, 0, 30), Color3.fromRGB(45, 45, 55))

-- AUTO LASSO BUTTON - ON/OFF
local LassoBtn = makeBtn("Auto Lasso: OFF", UDim2.new(0, 12, 0, 318), UDim2.new(1, -24, 0, 34), Color3.fromRGB(120, 120, 120))
LassoBtn.TextSize = 13

local CountLabel = Instance.new("TextLabel")
CountLabel.Size = UDim2.new(1, -24, 0, 18)
CountLabel.Position = UDim2.new(0, 12, 0, 358)
CountLabel.BackgroundTransparency = 1
CountLabel.Text = "ESP: 0 calves"
CountLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
CountLabel.TextSize = 11
CountLabel.Font = Enum.Font.Gotham
CountLabel.TextXAlignment = Enum.TextXAlignment.Left
CountLabel.Parent = MainFrame

local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(1, -24, 0, 18)
StatusLabel.Position = UDim2.new(0, 12, 0, 376)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = "Status: Ready"
StatusLabel.TextColor3 = Color3.fromRGB(0, 255, 120)
StatusLabel.TextSize = 11
StatusLabel.Font = Enum.Font.Gotham
StatusLabel.TextXAlignment = Enum.TextXAlignment.Left
StatusLabel.Parent = MainFrame

local MiniBubble = Instance.new("TextButton")
MiniBubble.Size = UDim2.new(0, 52, 0, 52)
MiniBubble.Position = UDim2.new(0, 20, 0.5, -26)
MiniBubble.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
MiniBubble.Text = "ESP"
MiniBubble.TextColor3 = Color3.fromRGB(0, 0, 0)
MiniBubble.TextSize = 12
MiniBubble.Font = Enum.Font.GothamBold
MiniBubble.Visible = false
MiniBubble.Active = true
MiniBubble.Parent = ScreenGui
local BubbleCorner = Instance.new("UICorner")
BubbleCorner.CornerRadius = UDim.new(1, 0)
BubbleCorner.Parent = MiniBubble
local BubbleStroke = Instance.new("UIStroke")
BubbleStroke.Color = Color3.fromRGB(0, 255, 120)
BubbleStroke.Thickness = 3
BubbleStroke.Parent = MiniBubble

-- // ESP CORE //
local function getFolder() return Workspace:FindFirstChild("WildCalves") end
local function getRootPart(target)
	if not target then return nil end
	if target:IsA("BasePart") then return target end
	if target:IsA("Model") then
		return target:FindFirstChild("HumanoidRootPart") or target.PrimaryPart or target:FindFirstChildWhichIsA("BasePart")
	end
	return nil
end

local function cleanupOldESP()
	local folder = getFolder()
	if not folder then return end
	for _, calf in ipairs(folder:GetChildren()) do
		for _, child in ipairs(calf:GetDescendants()) do
			if child:IsA("Highlight") or (child:IsA("BillboardGui") and child.Name:find("WildCalves")) then
				pcall(function() child:Destroy() end)
			end
		end
	end
end
cleanupOldESP()

local function applyRarityVisual(data)
	local info = RARITY_INFO[data.rarity]
	if not info then return end
	if data.highlight then
		data.highlight.FillColor = info.Color
		data.highlight.FillTransparency = data.rarity == "Secret" and 0.3 or 0.55
		data.highlight.OutlineColor = data.rarity == "Secret" and Color3.fromRGB(0, 0, 0) or Color3.fromRGB(255, 255, 255)
	end
	if data.label then
		data.label.TextColor3 = info.Color
		if data.rarity == "Secret" then data.label.TextColor3 = Color3.fromRGB(255, 255, 255) end
	end
end

local function createESPFor(target)
	if destroyed then return end
	if not target or not target.Parent then return end
	if espData[target] then return end
	local root = getRootPart(target)
	if not root then return end
	local rarity = detectRarity(target)
	local info = RARITY_INFO[rarity]
	local highlight = Instance.new("Highlight")
	highlight.Name = "WildCalves_Highlight"
	highlight.FillColor = info.Color
	highlight.FillTransparency = rarity == "Secret" and 0.3 or 0.55
	highlight.OutlineColor = rarity == "Secret" and Color3.fromRGB(0, 0, 0) or Color3.fromRGB(255, 255, 255)
	highlight.OutlineTransparency = 0.1
	highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	highlight.Enabled = Settings.ESPEnabled and Settings.ShowHighlight
	highlight.Parent = target
	local billboard = Instance.new("BillboardGui")
	billboard.Name = "WildCalves_Billboard"
	billboard.Size = UDim2.new(0, 160, 0, 36)
	billboard.StudsOffset = Vector3.new(0, 3.5, 0)
	billboard.AlwaysOnTop = true
	billboard.LightInfluence = 0
	billboard.Enabled = Settings.ESPEnabled and Settings.ShowLabels
	billboard.Parent = root
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, 0, 1, 0)
	label.BackgroundTransparency = 1
	label.Text = target.Name
	label.TextColor3 = info.Color
	if rarity == "Secret" then label.TextColor3 = Color3.fromRGB(255, 255, 255) end
	label.TextStrokeTransparency = 0
	label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
	label.TextSize = 12
	label.Font = Enum.Font.GothamBold
	label.Parent = billboard
	espData[target] = {highlight = highlight, billboard = billboard, label = label, root = root, rarity = rarity, lastText = "", needsRefresh = false}
	table.insert(connections, target.ChildAdded:Connect(function()
		local d = espData[target]
		if d then d.needsRefresh = true end
	end))
end

local function removeESPFor(target)
	local data = espData[target]
	if not data then return end
	pcall(function() if data.highlight then data.highlight:Destroy() end end)
	pcall(function() if data.billboard then data.billboard:Destroy() end end)
	espData[target] = nil
end

local function clearAllESP()
	for t, _ in pairs(espData) do removeESPFor(t) end
end

local function updateAll()
	if destroyed then return end
	if not Settings.ESPEnabled then return end
	local char = LocalPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hrpPos = hrp and hrp.Position
	if not hrpPos then return end
	for target, data in pairs(espData) do
		if data.needsRefresh then
			data.needsRefresh = false
			local newRarity = detectRarity(target)
			if newRarity ~= data.rarity then
				data.rarity = newRarity
				applyRarityVisual(data)
				data.lastText = ""
			end
		end
	end
	local list = {}
	for target, data in pairs(espData) do
		if not target.Parent then
			removeESPFor(target)
		elseif EnabledRarities[data.rarity] then
			local dist = 99999
			if data.root and data.root.Parent then dist = (hrpPos - data.root.Position).Magnitude end
			local tier = RARITY_INFO[data.rarity].Tier
			table.insert(list, {target = target, data = data, dist = dist, tier = tier})
		else
			if data.highlight then data.highlight.Enabled = false end
			if data.billboard then data.billboard.Enabled = false end
		end
	end
	table.sort(list, function(a, b)
		if a.tier ~= b.tier then return a.tier > b.tier end
		return a.dist < b.dist
	end)
	local shown = 0
	local counts = {}
	local hasSecret = false
	local hasCelestial = false
	for i, entry in ipairs(list) do
		local bypass = entry.tier >= 5
		local show = (bypass or entry.dist <= Settings.MaxDistance) and i <= Settings.MaxESP
		if show then
			shown = shown + 1
			counts[entry.data.rarity] = (counts[entry.data.rarity] or 0) + 1
			if entry.data.rarity == "Secret" then hasSecret = true end
			if entry.data.rarity == "Celestial" then hasCelestial = true end
		end
		if entry.data.highlight then
			local useH = show and Settings.ShowHighlight and not Settings.PerformanceMode
			if entry.data.highlight.Enabled ~= useH then entry.data.highlight.Enabled = useH end
		end
		if entry.data.billboard then
			local useL = show and Settings.ShowLabels
			if entry.data.billboard.Enabled ~= useL then entry.data.billboard.Enabled = useL end
		end
		if show and entry.data.label then
			local newText = entry.target.Name .. "\n" .. entry.data.rarity:upper() .. " [" .. math.floor(entry.dist) .. "m]"
			if entry.data.lastText ~= newText then
				entry.data.label.Text = newText
				entry.data.lastText = newText
			end
		end
	end
	local countStr = "ESP: " .. shown .. " / " .. #list .. " | "
	for _, r in ipairs({"Mythic", "Legendary", "Epic", "Rare"}) do
		if counts[r] then countStr = countStr .. r .. ":" .. counts[r] .. " " end
	end
	CountLabel.Text = countStr
	if hasSecret or hasCelestial then
		StatusLabel.Text = hasSecret and "SECRET FOUND!" or "CELESTIAL FOUND!"
		StatusLabel.TextColor3 = hasSecret and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(0, 255, 255)
	elseif Settings.AutoLasso then
		StatusLabel.Text = "Status: Auto Lasso ON"
		StatusLabel.TextColor3 = Color3.fromRGB(255, 200, 0)
	elseif shown > 0 then
		StatusLabel.Text = "Status: ON - Rarity priority"
		StatusLabel.TextColor3 = Color3.fromRGB(0, 255, 120)
	else
		StatusLabel.Text = "Status: No match in range / filter"
		StatusLabel.TextColor3 = Color3.fromRGB(255, 200, 0)
	end
end

local function hookFolder(folder)
	if not folder then return end
	for _, child in ipairs(folder:GetChildren()) do task.spawn(function() createESPFor(child) end) end
	table.insert(connections, folder.ChildAdded:Connect(function(child)
		task.wait(0.1)
		createESPFor(child)
	end))
	table.insert(connections, folder.ChildRemoved:Connect(function(child) removeESPFor(child) end))
end

task.spawn(function()
	local folder = getFolder()
	if not folder then
		for _ = 1, 50 do
			if destroyed then return end
			folder = getFolder()
			if folder then break end
			task.wait(0.2)
		end
	end
	if folder then hookFolder(folder) end
	table.insert(connections, Workspace.ChildAdded:Connect(function(child)
		if child.Name == "WildCalves" then task.wait(0.2) hookFolder(child) end
	end))
end)

task.spawn(function()
	while not destroyed do
		pcall(updateAll)
		task.wait(Settings.UpdateInterval)
	end
end)

-- // AUTO LASSO LOOP - separate thread, does not block ESP //
task.spawn(function()
	while not destroyed do
		if Settings.AutoLasso and LassoRemote then
			pcall(function()
				game:GetService("ReplicatedStorage").Remotes.LassoTap:FireServer()
			end)
		end
		task.wait(Settings.LassoInterval)
	end
end)

-- // GUI Buttons //
local function refreshButtons()
	ToggleBtn.Text = Settings.ESPEnabled and "ESP: ON" or "ESP: OFF"
	ToggleBtn.BackgroundColor3 = Settings.ESPEnabled and Color3.fromRGB(0, 200, 90) or Color3.fromRGB(120, 120, 120)
	HighlightBtn.Text = "Highlight: " .. (Settings.ShowHighlight and "ON" or "OFF")
	LabelBtn.Text = "Labels: " .. (Settings.ShowLabels and "ON" or "OFF")
	DistanceBtn.Text = "Dist: " .. Settings.MaxDistance
	CountBtn.Text = "Max: " .. Settings.MaxESP
	PerfBtn.Text = "Performance: " .. (Settings.PerformanceMode and "ON" or "OFF")
	LassoBtn.Text = Settings.AutoLasso and "Auto Lasso: ON" or "Auto Lasso: OFF"
	LassoBtn.BackgroundColor3 = Settings.AutoLasso and Color3.fromRGB(255, 180, 0) or Color3.fromRGB(120, 120, 120)
end

ToggleBtn.MouseButton1Click:Connect(function()
	Settings.ESPEnabled = not Settings.ESPEnabled
	refreshButtons()
	if not Settings.ESPEnabled then
		for _, d in pairs(espData) do
			if d.highlight then d.highlight.Enabled = false end
			if d.billboard then d.billboard.Enabled = false end
		end
	else task.spawn(updateAll) end
end)

-- Lasso ON/OFF button
LassoBtn.MouseButton1Click:Connect(function()
	Settings.AutoLasso = not Settings.AutoLasso
	refreshButtons()
	if Settings.AutoLasso and not LassoRemote then
		StatusLabel.Text = "Status: Lasso remote not found!"
		StatusLabel.TextColor3 = Color3.fromRGB(255, 60, 60)
	elseif Settings.AutoLasso then
		StatusLabel.Text = "Status: Auto Lasso ON"
		StatusLabel.TextColor3 = Color3.fromRGB(255, 200, 0)
	else
		StatusLabel.Text = "Status: Auto Lasso OFF"
		StatusLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
	end
end)

ShowAllBtn.MouseButton1Click:Connect(function()
	for _, r in ipairs(RARITY_ORDER) do EnabledRarities[r] = true end
	for _, r in ipairs(RARITY_ORDER) do
		local b = rarityButtons[r]
		b.BackgroundColor3 = RARITY_INFO[r].Color
		b.Text = r
		b.TextColor3 = (r == "Common" or r == "Secret" or r == "Celestial") and Color3.fromRGB(0, 0, 0) or Color3.fromRGB(255, 255, 255)
	end
end)

RarePlusBtn.MouseButton1Click:Connect(function()
	for _, r in ipairs(RARITY_ORDER) do EnabledRarities[r] = RARITY_INFO[r].Tier >= 3 end
	for _, r in ipairs(RARITY_ORDER) do
		local b = rarityButtons[r]
		if EnabledRarities[r] then
			b.BackgroundColor3 = RARITY_INFO[r].Color
			b.Text = r
			b.TextColor3 = (r == "Secret" or r == "Celestial") and Color3.fromRGB(0, 0, 0) or Color3.fromRGB(255, 255, 255)
		else
			b.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
			b.Text = r .. " X"
			b.TextColor3 = Color3.fromRGB(150, 150, 150)
		end
	end
end)

HighlightBtn.MouseButton1Click:Connect(function() Settings.ShowHighlight = not Settings.ShowHighlight refreshButtons() task.spawn(updateAll) end)
LabelBtn.MouseButton1Click:Connect(function() Settings.ShowLabels = not Settings.ShowLabels refreshButtons() task.spawn(updateAll) end)

local distOptions = {200, 400, 800, 1500, 100000}
local distIdx = 2
DistanceBtn.MouseButton1Click:Connect(function()
	distIdx = distIdx + 1 if distIdx > #distOptions then distIdx = 1 end
	Settings.MaxDistance = distOptions[distIdx]
	refreshButtons() task.spawn(updateAll)
end)

local countOptions = {20, 40, 60, 100, 100000}
local countIdx = 2
CountBtn.MouseButton1Click:Connect(function()
	countIdx = countIdx + 1 if countIdx > #countOptions then countIdx = 1 end
	Settings.MaxESP = countOptions[countIdx]
	refreshButtons() task.spawn(updateAll)
end)

PerfBtn.MouseButton1Click:Connect(function()
	Settings.PerformanceMode = not Settings.PerformanceMode
	if Settings.PerformanceMode then Settings.UpdateInterval = 0.5 Settings.ShowHighlight = false else Settings.UpdateInterval = 0.25 Settings.ShowHighlight = true end
	refreshButtons() task.spawn(updateAll)
end)

MinBtn.MouseButton1Click:Connect(function() MainFrame.Visible = false MiniBubble.Visible = true end)
CloseBtn.MouseButton1Click:Connect(function() destroyed = true Settings.AutoLasso = false disconnectAll() clearAllESP() pcall(function() ScreenGui:Destroy() end) end)

-- // Mini Bubble: Touch ONLY, inside white circle ONLY, tap vs drag //
local bubbleDragging = false
local bubbleTouchStartTime = 0
local bubbleMoved = false
local bubbleDragStartPos = nil
local bubbleStartGuiPos = nil
MiniBubble.InputBegan:Connect(function(input)
	if destroyed then return end
	if input.UserInputType ~= Enum.UserInputType.Touch then return end
	local center = Vector2.new(MiniBubble.AbsolutePosition.X + MiniBubble.AbsoluteSize.X / 2, MiniBubble.AbsolutePosition.Y + MiniBubble.AbsoluteSize.Y / 2)
	local tapPos = Vector2.new(input.Position.X, input.Position.Y)
	if (tapPos - center).Magnitude > MiniBubble.AbsoluteSize.X / 2 then return end
	bubbleDragging = true bubbleTouchStartTime = tick() bubbleMoved = false bubbleDragStartPos = tapPos bubbleStartGuiPos = MiniBubble.Position
end)
MiniBubble.InputChanged:Connect(function(input)
	if destroyed then return end
	if input.UserInputType ~= Enum.UserInputType.Touch then return end
	if not bubbleDragging then return end
	local curPos = Vector2.new(input.Position.X, input.Position.Y)
	local delta = curPos - bubbleDragStartPos
	if delta.Magnitude > 10 then bubbleMoved = true end
	if bubbleMoved and bubbleStartGuiPos then
		MiniBubble.Position = UDim2.new(bubbleStartGuiPos.X.Scale, bubbleStartGuiPos.X.Offset + delta.X, bubbleStartGuiPos.Y.Scale, bubbleStartGuiPos.Y.Offset + delta.Y)
	end
end)
table.insert(connections, UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType ~= Enum.UserInputType.Touch then return end
	if not bubbleDragging then return end
	bubbleDragging = false
	if not bubbleMoved and (tick() - bubbleTouchStartTime) < 0.5 then MiniBubble.Visible = false MainFrame.Visible = true end
end))

local mainDragging = false
local mainDragStart = Vector2.new(0, 0)
local mainStartPos = nil
TitleBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
		mainDragging = true mainDragStart = Vector2.new(input.Position.X, input.Position.Y) mainStartPos = MainFrame.Position
	end
end)
TitleBar.InputChanged:Connect(function(input)
	if not mainDragging then return end
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement then
		local cur = Vector2.new(input.Position.X, input.Position.Y)
		local delta = cur - mainDragStart
		MainFrame.Position = UDim2.new(mainStartPos.X.Scale, mainStartPos.X.Offset + delta.X, mainStartPos.Y.Scale, mainStartPos.Y.Offset + delta.Y)
	end
end)
table.insert(connections, UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then mainDragging = false end
end))

refreshButtons()
