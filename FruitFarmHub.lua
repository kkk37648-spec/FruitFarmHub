local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer or Players.PlayerAdded:Wait()
local farming = false
local collectFruits = true
local autoEquipTool = true

local function getParent()
	local ok, core = pcall(function() return game:GetService("CoreGui") end)
	if ok and core then
		local t = Instance.new("ScreenGui")
		t.Name = "FFH_Probe"
		if pcall(function() t.Parent = core end) and t.Parent == core then
			t:Destroy()
			return core
		end
		t:Destroy()
	end
	return player:WaitForChild("PlayerGui")
end

local parentGui = getParent()
for _, name in ipairs({ "FruitFarmHub", "FruitFarmHub_Test" }) do
	local old = parentGui:FindFirstChild(name)
	if old then pcall(function() old:Destroy() end) end
end

local gui = Instance.new("ScreenGui")
gui.Name = "FruitFarmHub"
gui.ResetOnSpawn = false
gui.DisplayOrder = 999999
gui.Parent = parentGui

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(250, 310)
frame.Position = UDim2.new(0.5, -125, 0.5, -155)
frame.BackgroundColor3 = Color3.fromRGB(30, 22, 55)
frame.BorderSizePixel = 0
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 12)

do
	local dragging, dragStart, startPos = false, nil, nil
	frame.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = frame.Position
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)
	frame.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
end

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -12, 0, 32)
title.Position = UDim2.new(0, 6, 0, 6)
title.BackgroundTransparency = 1
title.Text = "FRUIT FARM HUB"
title.TextColor3 = Color3.new(1, 1, 1)
title.Font = Enum.Font.GothamBold
title.TextSize = 18
title.Parent = frame

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -12, 0, 22)
status.Position = UDim2.new(0, 6, 0, 38)
status.BackgroundTransparency = 1
status.Text = "Status: READY"
status.TextColor3 = Color3.fromRGB(200, 190, 255)
status.Font = Enum.Font.Gotham
status.TextSize = 12
status.Parent = frame

local function makeBtn(txt, y, col, fn)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(0.88, 0, 0, 34)
	b.Position = UDim2.new(0.06, 0, 0, y)
	b.BackgroundColor3 = col
	b.Text = txt
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 13
	b.BorderSizePixel = 0
	b.Parent = frame
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
	b.MouseButton1Click:Connect(fn)
	return b
end

local function findMob()
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return nil end
	local names = { "Enemies", "Mobs", "Monsters", "NPCs" }
	local best, distBest = nil, math.huge
	for _, n in ipairs(names) do
		local f = workspace:FindFirstChild(n)
		if f then
			for _, m in ipairs(f:GetChildren()) do
				local h = m:FindFirstChildOfClass("Humanoid")
				local mr = m:FindFirstChild("HumanoidRootPart") or m.PrimaryPart
				if h and h.Health > 0 and mr then
					local d = (mr.Position - root.Position).Magnitude
					if d < distBest then distBest, best = d, m end
				end
			end
		end
	end
	return best
end

local function findFruit()
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return nil end
	local best, distBest = nil, math.huge
	for _, obj in ipairs(workspace:GetDescendants()) do
		local cand = nil
		if obj:IsA("Tool") and obj:FindFirstChild("Handle") then
			cand = obj.Handle
		elseif obj:IsA("BasePart") and string.find(string.lower(obj.Name), "fruit") then
			if not (obj.Parent and obj.Parent:FindFirstChildOfClass("Humanoid")) then
				cand = obj
			end
		end
		if cand then
			local d = (cand.Position - root.Position).Magnitude
			if d < distBest then distBest, best = d, cand end
		end
	end
	return best
end

local cachedRemote
local function getRemote()
	if cachedRemote and cachedRemote.Parent then return cachedRemote end
	for _, d in ipairs(ReplicatedStorage:GetDescendants()) do
		if d:IsA("RemoteEvent") then
			local n = string.lower(d.Name)
			if string.find(n, "attack") or string.find(n, "hit") or string.find(n, "damage") then
				cachedRemote = d
				return d
			end
		end
	end
end

task.spawn(function()
	while gui.Parent do
		if farming then
			pcall(function()
				local char = player.Character
				local root = char and char:FindFirstChild("HumanoidRootPart")
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				if not (root and hum and hum.Health > 0) then
					status.Text = "Status: RESPAWNING"
					return
				end
				if autoEquipTool and not char:FindFirstChildOfClass("Tool") then
					local bp = player:FindFirstChild("Backpack")
					if bp then
						for _, t in ipairs(bp:GetChildren()) do
							if t:IsA("Tool") then hum:EquipTool(t) break end
						end
					end
				end
				local fruit = collectFruits and findFruit() or nil
				if fruit then
					status.Text = "Status: FRUIT"
					root.CFrame = fruit.CFrame * CFrame.new(0, 2, 0)
					return
				end
				local mob = findMob()
				if mob then
					local mr = mob:FindFirstChild("HumanoidRootPart") or mob.PrimaryPart
					if mr then
						status.Text = "Status: " .. mob.Name
						root.CFrame = CFrame.lookAt(mr.Position + Vector3.new(0, 0, 4.5), mr.Position)
						local tool = char:FindFirstChildOfClass("Tool")
						if tool then tool:Activate() end
						local rem = getRemote()
						if rem then rem:FireServer(mob) end
					end
				else
					status.Text = "Status: NO MOBS FOUND"
				end
			end)
		end
		task.wait(0.2)
	end
end)

makeBtn("START
