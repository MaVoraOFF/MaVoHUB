-- StarterPlayerScripts/ShowClearReason.client.lua
local Players = game:GetService("Players")
local player = Players.LocalPlayer

local message = "выбыли обчищены by MaVoraOFF"

local gui = Instance.new("ScreenGui")
gui.Name = "KickReasonGui"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local label = Instance.new("TextLabel")
label.Size = UDim2.new(1, -40, 0, 80)
label.Position = UDim2.new(0, 20, 0, 50)
label.BackgroundTransparency = 1
label.Text = message
label.TextScaled = true
label.TextColor3 = Color3.fromRGB(255, 255, 255)
label.Font = Enum.Font.GothamBold
label.Parent = gui

-- Фейд/исчезновение (опционально)
local tweenService = game:GetService("TweenService")
local fadeInfo = TweenInfo.new(4, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
local startTransparency = 0
label.TextTransparency = startTransparency

-- сделаем прозрачность через UIGradient не нужно — просто быстро гасим текст
task.wait(2)
local tween = tweenService:Create(label, fadeInfo, {TextTransparency = 1})
tween:Play()
tween.Completed:Wait()

gui:Destroy()
