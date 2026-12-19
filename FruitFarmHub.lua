-- FRUIT FARM HUB
-- Roblox Studio Demo

print("FRUIT FARM HUB Loaded!")

local Players = game:GetService("Players")
local player = Players.LocalPlayer

local gui = Instance.new("ScreenGui")
gui.Name = "FruitFarmHub"
gui.Parent = player:WaitForChild("PlayerGui")

local button = Instance.new("TextButton")
button.Size = UDim2.fromOffset(220, 55)
button.Position = UDim2.new(0.5, -110, 0.5, -27)
button.Text = "FRUIT FARM HUB"
button.TextSize = 20
button.Parent = gui

button.MouseButton1Click:Connect(function()
    print("Fruit Farm Hub is running!")
end)
