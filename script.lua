-- MaVoHUB Stealth Mode with Compact Button
-- Упрощенная версия для обхода античитов

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")

-- Скрытые переменные
local _state = {
    flying = false,
    flySpeed = 50,
    walkSpeed = 16,
    jumpPower = 50,
    flyConnection = nil,
    noclip = false,
    noclipConnection = nil,
    esp = false,
    espConnections = {},
    music = false,
    musicSound = nil,
    menuExpanded = true,
    menuVisible = true
}

-- Создание GUI с задержкой
wait(2)

local function CreateGUI()
    -- Основной GUI
    local screen = Instance.new("ScreenGui")
    screen.Name = "UI_Storage"
    screen.Parent = game.CoreGui
    
    -- Главное меню (широкое) - СГЛАЖЕННОЕ
    local main = Instance.new("Frame")
    main.Name = "MainContainer"
    main.Parent = screen
    main.BackgroundColor3 = Color3.fromRGB(0, 0, 0) -- Черная тема
    main.BorderSizePixel = 0
    main.Position = UDim2.new(0.6, 0, 0.3, 0)
    main.Size = UDim2.new(0, 400, 0, 500) -- Увеличил высоту для новых функций
    main.Active = true
    main.Draggable = true
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 12)
    corner.Parent = main
    
    -- Большая квадратная кнопка MVH - СГЛАЖЕННАЯ
    local compactBtn = Instance.new("TextButton")
    compactBtn.Name = "CompactButton"
    compactBtn.Parent = screen
    compactBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 20) -- Темно-серая кнопка
    compactBtn.BorderSizePixel = 0
    compactBtn.Position = UDim2.new(0, 10, 0, 10)
    compactBtn.Size = UDim2.new(0, 80, 0, 80)
    compactBtn.Visible = false
    compactBtn.ZIndex = 10
    compactBtn.Font = Enum.Font.GothamBlack
    compactBtn.Text = "MVH"
    compactBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    compactBtn.TextSize = 24
    compactBtn.TextScaled = true
    compactBtn.Active = true
    compactBtn.Draggable = true
    
    local compactCorner = Instance.new("UICorner")
    compactCorner.CornerRadius = UDim.new(0, 12)
    compactCorner.Parent = compactBtn
    
    -- Панель управления (сверху) - СГЛАЖЕННАЯ
    local controlPanel = Instance.new("Frame")
    controlPanel.Name = "ControlPanel"
    controlPanel.Parent = main
    controlPanel.BackgroundColor3 = Color3.fromRGB(30, 30, 30) -- Темно-серая панель
    controlPanel.BorderSizePixel = 0
    controlPanel.Size = UDim2.new(1, 0, 0, 25)
    
    local controlCorner = Instance.new("UICorner")
    controlCorner.CornerRadius = UDim.new(0, 12)
    controlCorner.Parent = controlPanel
    
    -- Кнопки управления - СГЛАЖЕННЫЕ
    local closeBtn = Instance.new("TextButton")
    closeBtn.Name = "CloseBtn"
    closeBtn.Parent = controlPanel
    closeBtn.BackgroundColor3 = Color3.fromRGB(220, 60, 60)
    closeBtn.BorderSizePixel = 0
    closeBtn.Position = UDim2.new(0.85, 0, 0.2, 0)
    closeBtn.Size = UDim2.new(0, 18, 0, 18)
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.Text = "×"
    closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    closeBtn.TextSize = 16
    
    local minimizeBtn = Instance.new("TextButton")
    minimizeBtn.Name = "MinimizeBtn"
    minimizeBtn.Parent = controlPanel
    minimizeBtn.BackgroundColor3 = Color3.fromRGB(240, 180, 60)
    minimizeBtn.BorderSizePixel = 0
    minimizeBtn.Position = UDim2.new(0.75, 0, 0.2, 0)
    minimizeBtn.Size = UDim2.new(0, 18, 0, 18)
    minimizeBtn.Font = Enum.Font.GothamBold
    minimizeBtn.Text = "−"
    minimizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    minimizeBtn.TextSize = 16
    
    local expandBtn = Instance.new("TextButton")
    expandBtn.Name = "ExpandBtn"
    expandBtn.Parent = controlPanel
    expandBtn.BackgroundColor3 = Color3.fromRGB(60, 180, 60)
    expandBtn.BorderSizePixel = 0
    expandBtn.Position = UDim2.new(0.65, 0, 0.2, 0)
    expandBtn.Size = UDim2.new(0, 18, 0, 18)
    expandBtn.Font = Enum.Font.GothamBold
    expandBtn.Text = "+"
    expandBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    expandBtn.TextSize = 14
    
    local controlCorner2 = Instance.new("UICorner")
    controlCorner2.CornerRadius = UDim.new(0, 6)
    controlCorner2.Parent = closeBtn
    controlCorner2:Clone().Parent = minimizeBtn
    controlCorner2:Clone().Parent = expandBtn
    
    -- Заголовок - СГЛАЖЕННЫЙ
    local title = Instance.new("TextLabel")
    title.Name = "Header"
    title.Parent = main
    title.BackgroundColor3 = Color3.fromRGB(40, 40, 40) -- Темно-серый заголовок
    title.Position = UDim2.new(0, 0, 0, 25)
    title.Size = UDim2.new(1, 0, 0, 40)
    title.Font = Enum.Font.GothamBold
    title.Text = "MaVoHUB"
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.TextSize = 18
    
    local titleCorner = Instance.new("UICorner")
    titleCorner.CornerRadius = UDim.new(0, 12)
    titleCorner.Parent = title
    
    -- Кнопки вкладок - СГЛАЖЕННЫЕ
    local tabs = {"Игрок", "Визуал", "Полёт", "Цвета"}
    local tabButtons = {}
    
    for i, tabName in ipairs(tabs) do
        local btn = Instance.new("TextButton")
        btn.Name = tabName
        btn.Parent = main
        btn.BackgroundColor3 = i == 1 and Color3.fromRGB(60, 60, 60) or Color3.fromRGB(30, 30, 30) -- Темные вкладки
        btn.Position = UDim2.new((i-1)/4, 0, 0, 65)
        btn.Size = UDim2.new(1/4, 0, 0, 30)
        btn.Font = Enum.Font.Gotham
        btn.Text = tabName
        btn.TextColor3 = i == 1 and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(200, 200, 200)
        btn.TextSize = 11
        
        local btnCorner = Instance.new("UICorner")
        btnCorner.CornerRadius = UDim.new(0, 8)
        btnCorner.Parent = btn
        
        tabButtons[tabName] = btn
    end
    
    -- Контент
    local content = Instance.new("Frame")
    content.Name = "ContentArea"
    content.Parent = main
    content.BackgroundTransparency = 1
    content.Position = UDim2.new(0, 0, 0, 95)
    content.Size = UDim2.new(1, 0, 1, -95)
    
    -- Вкладка Игрок
    local playerTab = Instance.new("Frame")
    playerTab.Name = "PlayerTab"
    playerTab.Parent = content
    playerTab.BackgroundTransparency = 1
    playerTab.Size = UDim2.new(1, 0, 1, 0)
    
    -- NoClip - СГЛАЖЕННЫЙ
    local noclipFrame = Instance.new("Frame")
    noclipFrame.Parent = playerTab
    noclipFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 40) -- Темный фон
    noclipFrame.Position = UDim2.new(0.05, 0, 0.05, 0)
    noclipFrame.Size = UDim2.new(0.9, 0, 0, 70)
    
    local noclipCornerFrame = Instance.new("UICorner")
    noclipCornerFrame.CornerRadius = UDim.new(0, 10)
    noclipCornerFrame.Parent = noclipFrame
    
    local noclipBtn = Instance.new("TextButton")
    noclipBtn.Parent = noclipFrame
    noclipBtn.BackgroundColor3 = Color3.fromRGB(150, 60, 200)
    noclipBtn.Position = UDim2.new(0.1, 0, 0.2, 0)
    noclipBtn.Size = UDim2.new(0.8, 0, 0, 40)
    noclipBtn.Font = Enum.Font.GothamBold
    noclipBtn.Text = "ВКЛЮЧИТЬ NOCLIP"
    noclipBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    noclipBtn.TextSize = 13
    
    local noclipBtnCorner = Instance.new("UICorner")
    noclipBtnCorner.CornerRadius = UDim.new(0, 10)
    noclipBtnCorner.Parent = noclipBtn
    
    -- Скорость - СГЛАЖЕННАЯ С ПОЛЗУНКОМ
    local speedFrame = Instance.new("Frame")
    speedFrame.Parent = playerTab
    speedFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 40) -- Темный фон
    speedFrame.Position = UDim2.new(0.05, 0, 0.25, 0)
    speedFrame.Size = UDim2.new(0.9, 0, 0, 80)
    
    local speedCornerFrame = Instance.new("UICorner")
    speedCornerFrame.CornerRadius = UDim.new(0, 10)
    speedCornerFrame.Parent = speedFrame
    
    local speedLabel = Instance.new("TextLabel")
    speedLabel.Parent = speedFrame
    speedLabel.BackgroundTransparency = 1
    speedLabel.Position = UDim2.new(0.05, 0, 0.1, 0)
    speedLabel.Size = UDim2.new(0.9, 0, 0, 20)
    speedLabel.Font = Enum.Font.Gotham
    speedLabel.Text = "Скорость: 16"
    speedLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    speedLabel.TextSize = 12
    speedLabel.TextXAlignment = Enum.TextXAlignment.Left
    
    -- Ползунок скорости
    local speedSliderFrame = Instance.new("Frame")
    speedSliderFrame.Parent = speedFrame
    speedSliderFrame.BackgroundColor3 = Color3.fromRGB(60, 60, 60) -- Темный ползунок
    speedSliderFrame.Position = UDim2.new(0.05, 0, 0.5, 0)
    speedSliderFrame.Size = UDim2.new(0.7, 0, 0, 15)
    
    local speedSliderCorner = Instance.new("UICorner")
    speedSliderCorner.CornerRadius = UDim.new(0, 8)
    speedSliderCorner.Parent = speedSliderFrame
    
    local speedSliderFill = Instance.new("Frame")
    speedSliderFill.Parent = speedSliderFrame
    speedSliderFill.BackgroundColor3 = Color3.fromRGB(70, 130, 200)
    speedSliderFill.BorderSizePixel = 0
    speedSliderFill.Size = UDim2.new(0.16, 0, 1, 0)
    
    local speedSliderFillCorner = Instance.new("UICorner")
    speedSliderFillCorner.CornerRadius = UDim.new(0, 8)
    speedSliderFillCorner.Parent = speedSliderFill
    
    local speedSliderButton = Instance.new("TextButton")
    speedSliderButton.Parent = speedSliderFrame
    speedSliderButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    speedSliderButton.BorderSizePixel = 0
    speedSliderButton.Size = UDim2.new(0, 20, 0, 20)
    speedSliderButton.Position = UDim2.new(0.16, -10, 0.5, -10)
    speedSliderButton.Text = ""
    speedSliderButton.ZIndex = 2
    
    local speedSliderButtonCorner = Instance.new("UICorner")
    speedSliderButtonCorner.CornerRadius = UDim.new(1, 0)
    speedSliderButtonCorner.Parent = speedSliderButton
    
    -- Значение скорости
    local speedValue = Instance.new("TextLabel")
    speedValue.Parent = speedFrame
    speedValue.BackgroundTransparency = 1
    speedValue.Position = UDim2.new(0.8, 0, 0.5, 0)
    speedValue.Size = UDim2.new(0.15, 0, 0, 20)
    speedValue.Font = Enum.Font.GothamBold
    speedValue.Text = "16"
    speedValue.TextColor3 = Color3.fromRGB(255, 255, 255)
    speedValue.TextSize = 12
    speedValue.TextXAlignment = Enum.TextXAlignment.Center
    
    -- Прыжок - СГЛАЖЕННЫЙ С ПОЛЗУНКОМ
    local jumpFrame = Instance.new("Frame")
    jumpFrame.Parent = playerTab
    jumpFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 40) -- Темный фон
    jumpFrame.Position = UDim2.new(0.05, 0, 0.55, 0)
    jumpFrame.Size = UDim2.new(0.9, 0, 0, 80)
    
    local jumpCornerFrame = Instance.new("UICorner")
    jumpCornerFrame.CornerRadius = UDim.new(0, 10)
    jumpCornerFrame.Parent = jumpFrame
    
    local jumpLabel = Instance.new("TextLabel")
    jumpLabel.Parent = jumpFrame
    jumpLabel.BackgroundTransparency = 1
    jumpLabel.Position = UDim2.new(0.05, 0, 0.1, 0)
    jumpLabel.Size = UDim2.new(0.9, 0, 0, 20)
    jumpLabel.Font = Enum.Font.Gotham
    jumpLabel.Text = "Прыжок: 50"
    jumpLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    jumpLabel.TextSize = 12
    jumpLabel.TextXAlignment = Enum.TextXAlignment.Left
    
    -- Ползунок прыжка
    local jumpSliderFrame = Instance.new("Frame")
    jumpSliderFrame.Parent = jumpFrame
    jumpSliderFrame.BackgroundColor3 = Color3.fromRGB(60, 60, 60) -- Темный ползунок
    jumpSliderFrame.Position = UDim2.new(0.05, 0, 0.5, 0)
    jumpSliderFrame.Size = UDim2.new(0.7, 0, 0, 15)
    
    local jumpSliderCorner = Instance.new("UICorner")
    jumpSliderCorner.CornerRadius = UDim.new(0, 8)
    jumpSliderCorner.Parent = jumpSliderFrame
    
    local jumpSliderFill = Instance.new("Frame")
    jumpSliderFill.Parent = jumpSliderFrame
    jumpSliderFill.BackgroundColor3 = Color3.fromRGB(70, 130, 200)
    jumpSliderFill.BorderSizePixel = 0
    jumpSliderFill.Size = UDim2.new(0.5, 0, 1, 0)
    
    local jumpSliderFillCorner = Instance.new("UICorner")
    jumpSliderFillCorner.CornerRadius = UDim.new(0, 8)
    jumpSliderFillCorner.Parent = jumpSliderFill
    
    local jumpSliderButton = Instance.new("TextButton")
    jumpSliderButton.Parent = jumpSliderFrame
    jumpSliderButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    jumpSliderButton.BorderSizePixel = 0
    jumpSliderButton.Size = UDim2.new(0, 20, 0, 20)
    jumpSliderButton.Position = UDim2.new(0.5, -10, 0.5, -10)
    jumpSliderButton.Text = ""
    jumpSliderButton.ZIndex = 2
    
    local jumpSliderButtonCorner = Instance.new("UICorner")
    jumpSliderButtonCorner.CornerRadius = UDim.new(1, 0)
    jumpSliderButtonCorner.Parent = jumpSliderButton
    
    -- Значение прыжка
    local jumpValue = Instance.new("TextLabel")
    jumpValue.Parent = jumpFrame
    jumpValue.BackgroundTransparency = 1
    jumpValue.Position = UDim2.new(0.8, 0, 0.5, 0)
    jumpValue.Size = UDim2.new(0.15, 0, 0, 20)
    jumpValue.Font = Enum.Font.GothamBold
    jumpValue.Text = "50"
    jumpValue.TextColor3 = Color3.fromRGB(255, 255, 255)
    jumpValue.TextSize = 12
    jumpValue.TextXAlignment = Enum.TextXAlignment.Center
    
    -- Вкладка Визуал
    local visualTab = Instance.new("Frame")
    visualTab.Name = "VisualTab"
    visualTab.Parent = content
    visualTab.BackgroundTransparency = 1
    visualTab.Size = UDim2.new(1, 0, 1, 0)
    visualTab.Visible = false
    
    -- ESP - СГЛАЖЕННЫЙ
    local espFrame = Instance.new("Frame")
    espFrame.Parent = visualTab
    espFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 40) -- Темный фон
    espFrame.Position = UDim2.new(0.05, 0, 0.05, 0)
    espFrame.Size = UDim2.new(0.9, 0, 0, 70)
    
    local espCornerFrame = Instance.new("UICorner")
    espCornerFrame.CornerRadius = UDim.new(0, 10)
    espCornerFrame.Parent = espFrame
    
    local espBtn = Instance.new("TextButton")
    espBtn.Parent = espFrame
    espBtn.BackgroundColor3 = Color3.fromRGB(200, 60, 60)
    espBtn.Position = UDim2.new(0.1, 0, 0.2, 0)
    espBtn.Size = UDim2.new(0.8, 0, 0, 40)
    espBtn.Font = Enum.Font.GothamBold
    espBtn.Text = "ВКЛЮЧИТЬ ESP"
    espBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    espBtn.TextSize = 13
    
    local espBtnCorner = Instance.new("UICorner")
    espBtnCorner.CornerRadius = UDim.new(0, 10)
    espBtnCorner.Parent = espBtn
    
    -- Музыка - СГЛАЖЕННАЯ
    local musicFrame = Instance.new("Frame")
    musicFrame.Parent = visualTab
    musicFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 40) -- Темный фон
    musicFrame.Position = UDim2.new(0.05, 0, 0.25, 0)
    musicFrame.Size = UDim2.new(0.9, 0, 0, 120)
    
    local musicCornerFrame = Instance.new("UICorner")
    musicCornerFrame.CornerRadius = UDim.new(0, 10)
    musicCornerFrame.Parent = musicFrame
    
    local musicBtn = Instance.new("TextButton")
    musicBtn.Parent = musicFrame
    musicBtn.BackgroundColor3 = Color3.fromRGB(60, 150, 200)
    musicBtn.Position = UDim2.new(0.1, 0, 0.15, 0)
    musicBtn.Size = UDim2.new(0.8, 0, 0, 40)
    musicBtn.Font = Enum.Font.GothamBold
    musicBtn.Text = "ВКЛЮЧИТЬ МУЗЫКУ"
    musicBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    musicBtn.TextSize = 13
    
    local musicBtnCorner = Instance.new("UICorner")
    musicBtnCorner.CornerRadius = UDim.new(0, 10)
    musicBtnCorner.Parent = musicBtn
    
    -- Поле для ввода ID музыки
    local musicIdLabel = Instance.new("TextLabel")
    musicIdLabel.Parent = musicFrame
    musicIdLabel.BackgroundTransparency = 1
    musicIdLabel.Position = UDim2.new(0.05, 0, 0.6, 0)
    musicIdLabel.Size = UDim2.new(0.9, 0, 0, 20)
    musicIdLabel.Font = Enum.Font.Gotham
    musicIdLabel.Text = "ID музыки (Roblox):"
    musicIdLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    musicIdLabel.TextSize = 11
    musicIdLabel.TextXAlignment = Enum.TextXAlignment.Left
    
    local musicIdBox = Instance.new("TextBox")
    musicIdBox.Parent = musicFrame
    musicIdBox.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    musicIdBox.Position = UDim2.new(0.05, 0, 0.8, 0)
    musicIdBox.Size = UDim2.new(0.9, 0, 0, 25)
    musicIdBox.Font = Enum.Font.Gotham
    musicIdBox.PlaceholderText = "9118468330"
    musicIdBox.Text = "9118468330"
    musicIdBox.TextColor3 = Color3.fromRGB(255, 255, 255)
    musicIdBox.TextSize = 12
    
    local musicIdBoxCorner = Instance.new("UICorner")
    musicIdBoxCorner.CornerRadius = UDim.new(0, 6)
    musicIdBoxCorner.Parent = musicIdBox
    
    -- Информация ESP
    local espInfo = Instance.new("TextLabel")
    espInfo.Parent = visualTab
    espInfo.BackgroundTransparency = 1
    espInfo.Position = UDim2.new(0.05, 0, 0.7, 0)
    espInfo.Size = UDim2.new(0.9, 0, 0, 80)
    espInfo.Font = Enum.Font.Gotham
    espInfo.Text = "ESP показывает:\n• Игроков через стены\n• Их имена и расстояние\n• Авто-обновление"
    espInfo.TextColor3 = Color3.fromRGB(200, 200, 200)
    espInfo.TextSize = 11
    espInfo.TextWrapped = true
    espInfo.TextXAlignment = Enum.TextXAlignment.Left
    
    -- Вкладка Полёт
    local flyTab = Instance.new("Frame")
    flyTab.Name = "FlyTab"
    flyTab.Parent = content
    flyTab.BackgroundTransparency = 1
    flyTab.Size = UDim2.new(1, 0, 1, 0)
    flyTab.Visible = false
    
    -- Полёт - СГЛАЖЕННЫЙ
    local flyToggleFrame = Instance.new("Frame")
    flyToggleFrame.Parent = flyTab
    flyToggleFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 40) -- Темный фон
    flyToggleFrame.Position = UDim2.new(0.05, 0, 0.05, 0)
    flyToggleFrame.Size = UDim2.new(0.9, 0, 0, 70)
    
    local flyToggleCorner = Instance.new("UICorner")
    flyToggleCorner.CornerRadius = UDim.new(0, 10)
    flyToggleCorner.Parent = flyToggleFrame
    
    local flyBtn = Instance.new("TextButton")
    flyBtn.Parent = flyToggleFrame
    flyBtn.BackgroundColor3 = Color3.fromRGB(220, 80, 80)
    flyBtn.Position = UDim2.new(0.1, 0, 0.2, 0)
    flyBtn.Size = UDim2.new(0.8, 0, 0, 40)
    flyBtn.Font = Enum.Font.GothamBold
    flyBtn.Text = "ВКЛЮЧИТЬ ПОЛЁТ"
    flyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    flyBtn.TextSize = 13
    
    local flyBtnCorner = Instance.new("UICorner")
    flyBtnCorner.CornerRadius = UDim.new(0, 10)
    flyBtnCorner.Parent = flyBtn
    
    -- Скорость полёта - СГЛАЖЕННАЯ С ПОЛЗУНКОМ
    local flySpeedFrame = Instance.new("Frame")
    flySpeedFrame.Parent = flyTab
    flySpeedFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 40) -- Темный фон
    flySpeedFrame.Position = UDim2.new(0.05, 0, 0.3, 0)
    flySpeedFrame.Size = UDim2.new(0.9, 0, 0, 80)
    
    local flySpeedCorner = Instance.new("UICorner")
    flySpeedCorner.CornerRadius = UDim.new(0, 10)
    flySpeedCorner.Parent = flySpeedFrame
    
    local flySpeedLabel = Instance.new("TextLabel")
    flySpeedLabel.Parent = flySpeedFrame
    flySpeedLabel.BackgroundTransparency = 1
    flySpeedLabel.Position = UDim2.new(0.05, 0, 0.1, 0)
    flySpeedLabel.Size = UDim2.new(0.9, 0, 0, 20)
    flySpeedLabel.Font = Enum.Font.Gotham
    flySpeedLabel.Text = "Скорость полёта: 50"
    flySpeedLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    flySpeedLabel.TextSize = 12
    flySpeedLabel.TextXAlignment = Enum.TextXAlignment.Left
    
    -- Ползунок скорости полёта
    local flySpeedSliderFrame = Instance.new("Frame")
    flySpeedSliderFrame.Parent = flySpeedFrame
    flySpeedSliderFrame.BackgroundColor3 = Color3.fromRGB(60, 60, 60) -- Темный ползунок
    flySpeedSliderFrame.Position = UDim2.new(0.05, 0, 0.5, 0)
    flySpeedSliderFrame.Size = UDim2.new(0.7, 0, 0, 15)
    
    local flySpeedSliderCorner = Instance.new("UICorner")
    flySpeedSliderCorner.CornerRadius = UDim.new(0, 8)
    flySpeedSliderCorner.Parent = flySpeedSliderFrame
    
    local flySpeedSliderFill = Instance.new("Frame")
    flySpeedSliderFill.Parent = flySpeedSliderFrame
    flySpeedSliderFill.BackgroundColor3 = Color3.fromRGB(70, 130, 200)
    flySpeedSliderFill.BorderSizePixel = 0
    flySpeedSliderFill.Size = UDim2.new(0.1, 0, 1, 0)
    
    local flySpeedSliderFillCorner = Instance.new("UICorner")
    flySpeedSliderFillCorner.CornerRadius = UDim.new(0, 8)
    flySpeedSliderFillCorner.Parent = flySpeedSliderFill
    
    local flySpeedSliderButton = Instance.new("TextButton")
    flySpeedSliderButton.Parent = flySpeedSliderFrame
    flySpeedSliderButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    flySpeedSliderButton.BorderSizePixel = 0
    flySpeedSliderButton.Size = UDim2.new(0, 20, 0, 20)
    flySpeedSliderButton.Position = UDim2.new(0.1, -10, 0.5, -10)
    flySpeedSliderButton.Text = ""
    flySpeedSliderButton.ZIndex = 2
    
    local flySpeedSliderButtonCorner = Instance.new("UICorner")
    flySpeedSliderButtonCorner.CornerRadius = UDim.new(1, 0)
    flySpeedSliderButtonCorner.Parent = flySpeedSliderButton
    
    -- Значение скорости полёта
    local flySpeedValue = Instance.new("TextLabel")
    flySpeedValue.Parent = flySpeedFrame
    flySpeedValue.BackgroundTransparency = 1
    flySpeedValue.Position = UDim2.new(0.8, 0, 0.5, 0)
    flySpeedValue.Size = UDim2.new(0.15, 0, 0, 20)
    flySpeedValue.Font = Enum.Font.GothamBold
    flySpeedValue.Text = "50"
    flySpeedValue.TextColor3 = Color3.fromRGB(255, 255, 255)
    flySpeedValue.TextSize = 12
    flySpeedValue.TextXAlignment = Enum.TextXAlignment.Center
    
    local flyInfo = Instance.new("TextLabel")
    flyInfo.Parent = flyTab
    flyInfo.BackgroundTransparency = 1
    flyInfo.Position = UDim2.new(0.05, 0, 0.55, 0)
    flyInfo.Size = UDim2.new(0.9, 0, 0, 80)
    flyInfo.Font = Enum.Font.Gotham
    flyInfo.Text = "Управление полётом:\nW/S - Вперёд/Назад\nA/D - Влево/Вправо\nSpace - Вверх\nShift - Вниз"
    flyInfo.TextColor3 = Color3.fromRGB(200, 200, 200)
    flyInfo.TextSize = 11
    flyInfo.TextWrapped = true
    flyInfo.TextXAlignment = Enum.TextXAlignment.Left
    
    -- Вкладка Цвета
    local colorsTab = Instance.new("Frame")
    colorsTab.Name = "ColorsTab"
    colorsTab.Parent = content
    colorsTab.BackgroundTransparency = 1
    colorsTab.Size = UDim2.new(1, 0, 1, 0)
    colorsTab.Visible = false
    
    -- Фрейм цветов - СГЛАЖЕННЫЙ
    local colorsFrame = Instance.new("Frame")
    colorsFrame.Parent = colorsTab
    colorsFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 40) -- Темный фон
    colorsFrame.Position = UDim2.new(0.05, 0, 0.05, 0)
    colorsFrame.Size = UDim2.new(0.9, 0, 0, 200)
    
    local colorsCorner = Instance.new("UICorner")
    colorsCorner.CornerRadius = UDim.new(0, 10)
    colorsCorner.Parent = colorsFrame
    
    local colorButtons = {
        {"Синий", Color3.fromRGB(70, 130, 200)},
        {"Зеленый", Color3.fromRGB(60, 180, 75)},
        {"Розовый", Color3.fromRGB(255, 105, 180)},
        {"Красный", Color3.fromRGB(220, 60, 60)},
        {"Голубой", Color3.fromRGB(70, 200, 200)},
        {"Черный", Color3.fromRGB(0, 0, 0)},
        {"Белый", Color3.fromRGB(255, 255, 255)},
        {"Серый", Color3.fromRGB(120, 120, 120)}
    }
    
    for i, colorData in ipairs(colorButtons) do
        local name, color = colorData[1], colorData[2]
        local btn = Instance.new("TextButton")
        btn.Parent = colorsFrame
        btn.BackgroundColor3 = color
        btn.Position = UDim2.new(0.05 + ((i-1) % 2) * 0.45, 0, 0.05 + math.floor((i-1)/2) * 0.15, 0)
        btn.Size = UDim2.new(0.4, 0, 0, 35)
        btn.Font = Enum.Font.Gotham
        btn.Text = name
        btn.TextColor3 = color.r < 0.5 and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(0, 0, 0)
        btn.TextSize = 11
        
        local btnCorner = Instance.new("UICorner")
        btnCorner.CornerRadius = UDim.new(0, 8)
        btnCorner.Parent = btn
    end
    
    -- Информация о горячих клавишах
    local hotkeyInfo = Instance.new("TextLabel")
    hotkeyInfo.Parent = main
    hotkeyInfo.BackgroundTransparency = 1
    hotkeyInfo.Position = UDim2.new(0, 5, 1, -20)
    hotkeyInfo.Size = UDim2.new(1, -10, 0, 15)
    hotkeyInfo.Font = Enum.Font.Gotham
    hotkeyInfo.Text = "Hotkeys: RCTRL-скрыть, RSHIFT-свернуть, INSERT-расширить, N-NoClip, F-Полёт, E-ESP, M-Музыка"
    hotkeyInfo.TextColor3 = Color3.fromRGB(200, 200, 200)
    hotkeyInfo.TextSize = 7
    hotkeyInfo.TextXAlignment = Enum.TextXAlignment.Left
    
    -- Функции ESP
    local function CreateESP(player)
        if player == game.Players.LocalPlayer then return end
        
        local espFolder = Instance.new("Folder")
        espFolder.Name = player.Name .. "_ESP"
        espFolder.Parent = screen
        
        local function updateESP()
            if not _state.esp or not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") then
                espFolder:ClearAllChildren()
                return
            end
            
            local rootPart = player.Character.HumanoidRootPart
            
            -- Создаем рамку вокруг игрока
            local highlight = espFolder:FindFirstChild("Highlight")
            if not highlight then
                highlight = Instance.new("Highlight")
                highlight.Name = "Highlight"
                highlight.Parent = espFolder
                highlight.Adornee = player.Character
                highlight.FillColor = Color3.fromRGB(255, 0, 0)
                highlight.FillTransparency = 0.8
                highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
                highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            end
            
            -- Создаем billboard GUI с информацией
            local billboard = espFolder:FindFirstChild("Billboard")
            if not billboard then
                billboard = Instance.new("BillboardGui")
                billboard.Name = "Billboard"
                billboard.Parent = espFolder
                billboard.Adornee = rootPart
                billboard.Size = UDim2.new(0, 200, 0, 100)
                billboard.StudsOffset = Vector3.new(0, 3, 0)
                billboard.AlwaysOnTop = true
                
                local nameLabel = Instance.new("TextLabel")
                nameLabel.Parent = billboard
                nameLabel.BackgroundTransparency = 1
                nameLabel.Size = UDim2.new(1, 0, 0.5, 0)
                nameLabel.Font = Enum.Font.GothamBold
                nameLabel.Text = player.Name
                nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
                nameLabel.TextSize = 14
                nameLabel.TextStrokeTransparency = 0
                
                local distanceLabel = Instance.new("TextLabel")
                distanceLabel.Parent = billboard
                distanceLabel.BackgroundTransparency = 1
                distanceLabel.Position = UDim2.new(0, 0, 0.5, 0)
                distanceLabel.Size = UDim2.new(1, 0, 0.5, 0)
                distanceLabel.Font = Enum.Font.Gotham
                distanceLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
                distanceLabel.TextSize = 12
                distanceLabel.TextStrokeTransparency = 0
            end
            
            -- Обновляем расстояние
            local distanceLabel = billboard:FindFirstChildOfClass("TextLabel")
            if distanceLabel then
                local localPlayer = game.Players.LocalPlayer
                if localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart") then
                    local distance = (rootPart.Position - localPlayer.Character.HumanoidRootPart.Position).Magnitude
                    distanceLabel.Text = "Расстояние: " .. math.floor(distance) .. " studs"
                end
            end
        end
        
        -- Обновляем ESP при изменении персонажа
        local connection
        connection = player.CharacterAdded:Connect(function()
            wait(1)
            updateESP()
        end)
        
        table.insert(_state.espConnections, connection)
        updateESP()
    end

    -- Функция включения/выключения ESP
    local function ToggleESP()
        _state.esp = not _state.esp
        
        if _state.esp then
            espBtn.Text = "ВЫКЛЮЧИТЬ ESP"
            espBtn.BackgroundColor3 = Color3.fromRGB(60, 180, 75)
            
            -- Создаем ESP для всех игроков
            for _, player in ipairs(Players:GetPlayers()) do
                CreateESP(player)
            end
            
            -- Создаем ESP для новых игроков
            local connection = Players.PlayerAdded:Connect(function(player)
                CreateESP(player)
            end)
            table.insert(_state.espConnections, connection)
        else
            espBtn.Text = "ВКЛЮЧИТЬ ESP"
            espBtn.BackgroundColor3 = Color3.fromRGB(200, 60, 60)
            
            -- Удаляем все ESP
            for _, connection in ipairs(_state.espConnections) do
                connection:Disconnect()
            end
            _state.espConnections = {}
            
            -- Удаляем все ESP папки
            for _, child in ipairs(screen:GetChildren()) do
                if string.find(child.Name, "_ESP") then
                    child:Destroy()
                end
            end
        end
    end

    -- Функция полета
    local function ToggleFly()
        _state.flying = not _state.flying
        
        if _state.flying then
            flyBtn.Text = "ВЫКЛЮЧИТЬ ПОЛЁТ"
            flyBtn.BackgroundColor3 = Color3.fromRGB(60, 180, 75)
            
            local bodyVelocity = Instance.new("BodyVelocity")
            bodyVelocity.Velocity = Vector3.new(0, 0, 0)
            bodyVelocity.MaxForce = Vector3.new(0, 0, 0)
            bodyVelocity.Parent = character.HumanoidRootPart
            
            _state.flyConnection = RunService.Heartbeat:Connect(function()
                if not _state.flying or not character or not character:FindFirstChild("HumanoidRootPart") then
                    return
                end
                
                local rootPart = character.HumanoidRootPart
                local camera = workspace.CurrentCamera
                
                local direction = Vector3.new(0, 0, 0)
                
                if UserInputService:IsKeyDown(Enum.KeyCode.W) then
                    direction = direction + camera.CFrame.LookVector
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.S) then
                    direction = direction - camera.CFrame.LookVector
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.A) then
                    direction = direction - camera.CFrame.RightVector
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.D) then
                    direction = direction + camera.CFrame.RightVector
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                    direction = direction + Vector3.new(0, 1, 0)
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
                    direction = direction + Vector3.new(0, -1, 0)
                end
                
                if direction.Magnitude > 0 then
                    direction = direction.Unit * _state.flySpeed
                end
                
                bodyVelocity.Velocity = direction
                bodyVelocity.MaxForce = Vector3.new(40000, 40000, 40000)
            end)
        else
            flyBtn.Text = "ВКЛЮЧИТЬ ПОЛЁТ"
            flyBtn.BackgroundColor3 = Color3.fromRGB(220, 80, 80)
            
            if _state.flyConnection then
                _state.flyConnection:Disconnect()
                _state.flyConnection = nil
            end
            
            -- Удаляем BodyVelocity
            for _, child in ipairs(character.HumanoidRootPart:GetChildren()) do
                if child:IsA("BodyVelocity") then
                    child:Destroy()
                end
            end
        end
    end

    -- Функция NoClip
    local function ToggleNoClip()
        _state.noclip = not _state.noclip
        
        if _state.noclip then
            noclipBtn.Text = "ВЫКЛЮЧИТЬ NOCLIP"
            noclipBtn.BackgroundColor3 = Color3.fromRGB(60, 180, 75)
            
            _state.noclipConnection = RunService.Stepped:Connect(function()
                if not _state.noclip or not character then return end
                
                for _, part in ipairs(character:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part.CanCollide = false
                    end
                end
            end)
        else
            noclipBtn.Text = "ВКЛЮЧИТЬ NOCLIP"
            noclipBtn.BackgroundColor3 = Color3.fromRGB(150, 60, 200)
            
            if _state.noclipConnection then
                _state.noclipConnection:Disconnect()
                _state.noclipConnection = nil
            end
            
            -- Восстанавливаем коллизии
            for _, part in ipairs(character:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = true
                end
            end
        end
    end

    -- Функция музыки
    local function ToggleMusic()
        _state.music = not _state.music
        
        if _state.music then
            musicBtn.Text = "ВЫКЛЮЧИТЬ МУЗЫКУ"
            musicBtn.BackgroundColor3 = Color3.fromRGB(60, 180, 75)
            
            if not _state.musicSound then
                _state.musicSound = Instance.new("Sound")
                _state.musicSound.SoundId = "rbxassetid://" .. musicIdBox.Text
                _state.musicSound.Looped = true
                _state.musicSound.Volume = 0.5
                _state.musicSound.Parent = SoundService
            end
            
            _state.musicSound:Play()
        else
            musicBtn.Text = "ВКЛЮЧИТЬ МУЗЫКУ"
            musicBtn.BackgroundColor3 = Color3.fromRGB(60, 150, 200)
            
            if _state.musicSound then
                _state.musicSound:Stop()
            end
        end
    end

    -- Функции для слайдеров
    local function UpdateSpeed(value)
        _state.walkSpeed = value
        humanoid.WalkSpeed = value
        speedLabel.Text = "Скорость: " .. value
        speedValue.Text = tostring(value)
        speedSliderFill.Size = UDim2.new(value / 100, 0, 1, 0)
        speedSliderButton.Position = UDim2.new(value / 100, -10, 0.5, -10)
    end

    local function UpdateJump(value)
        _state.jumpPower = value
        humanoid.JumpPower = value
        jumpLabel.Text = "Прыжок: " .. value
        jumpValue.Text = tostring(value)
        jumpSliderFill.Size = UDim2.new(value / 100, 0, 1, 0)
        jumpSliderButton.Position = UDim2.new(value / 100, -10, 0.5, -10)
    end

    local function UpdateFlySpeed(value)
        _state.flySpeed = value
        flySpeedLabel.Text = "Скорость полёта: " .. value
        flySpeedValue.Text = tostring(value)
        flySpeedSliderFill.Size = UDim2.new(value / 100, 0, 1, 0)
        flySpeedSliderButton.Position = UDim2.new(value / 100, -10, 0.5, -10)
    end

    -- Обработчики событий для слайдеров
    local function SetupSlider(sliderButton, sliderFrame, sliderFill, updateFunction, maxValue)
        local dragging = false
        
        sliderButton.MouseButton1Down:Connect(function()
            dragging = true
        end)
        
        UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                dragging = false
            end
        end)
        
        UserInputService.InputChanged:Connect(function(input)
            if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
                local mousePos = UserInputService:GetMouseLocation()
                local sliderAbsolutePos = sliderFrame.AbsolutePosition
                local sliderAbsoluteSize = sliderFrame.AbsoluteSize
                
                local relativeX = (mousePos.X - sliderAbsolutePos.X) / sliderAbsoluteSize.X
                relativeX = math.clamp(relativeX, 0, 1)
                
                local value = math.floor(relativeX * maxValue)
                updateFunction(value)
            end
        end)
    end

    -- Настройка слайдеров
    SetupSlider(speedSliderButton, speedSliderFrame, speedSliderFill, UpdateSpeed, 100)
    SetupSlider(jumpSliderButton, jumpSliderFrame, jumpSliderFill, UpdateJump, 100)
    SetupSlider(flySpeedSliderButton, flySpeedSliderFrame, flySpeedSliderFill, UpdateFlySpeed, 100)

    -- Обработчики кнопок
    noclipBtn.MouseButton1Click:Connect(ToggleNoClip)
    espBtn.MouseButton1Click:Connect(ToggleESP)
    flyBtn.MouseButton1Click:Connect(ToggleFly)
    musicBtn.MouseButton1Click:Connect(ToggleMusic)

    -- Обработчики вкладок
    for tabName, btn in pairs(tabButtons) do
        btn.MouseButton1Click:Connect(function()
            -- Скрываем все вкладки
            playerTab.Visible = false
            visualTab.Visible = false
            flyTab.Visible = false
            colorsTab.Visible = false
            
            -- Показываем выбранную вкладку
            if tabName == "Игрок" then
                playerTab.Visible = true
            elseif tabName == "Визуал" then
                visualTab.Visible = true
            elseif tabName == "Полёт" then
                flyTab.Visible = true
            elseif tabName == "Цвета" then
                colorsTab.Visible = true
            end
            
            -- Обновляем цвета кнопок вкладок
            for name, tabBtn in pairs(tabButtons) do
                if name == tabName then
                    tabBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
                    tabBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
                else
                    tabBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
                    tabBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
                end
            end
        end)
    end

    -- Функции управления GUI
    closeBtn.MouseButton1Click:Connect(function()
        screen:Destroy()
    end)

    minimizeBtn.MouseButton1Click:Connect(function()
        _state.menuVisible = false
        main.Visible = false
        compactBtn.Visible = true
    end)

    expandBtn.MouseButton1Click:Connect(function()
        if _state.menuExpanded then
            main.Size = UDim2.new(0, 400, 0, 100)
            content.Visible = false
            _state.menuExpanded = false
        else
            main.Size = UDim2.new(0, 400, 0, 500)
            content.Visible = true
            _state.menuExpanded = true
        end
    end)

    compactBtn.MouseButton1Click:Connect(function()
        _state.menuVisible = true
        main.Visible = true
        compactBtn.Visible = false
    end)

    -- Горячие клавиши
    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        
        if input.KeyCode == Enum.KeyCode.RightControl then
            _state.menuVisible = not _state.menuVisible
            main.Visible = _state.menuVisible
            compactBtn.Visible = not _state.menuVisible
        elseif input.KeyCode == Enum.KeyCode.RightShift then
            _state.menuVisible = false
            main.Visible = false
            compactBtn.Visible = true
        elseif input.KeyCode == Enum.KeyCode.Insert then
            if _state.menuExpanded then
                main.Size = UDim2.new(0, 400, 0, 100)
                content.Visible = false
                _state.menuExpanded = false
            else
                main.Size = UDim2.new(0, 400, 0, 500)
                content.Visible = true
                _state.menuExpanded = true
            end
        elseif input.KeyCode == Enum.KeyCode.N then
            ToggleNoClip()
        elseif input.KeyCode == Enum.KeyCode.F then
            ToggleFly()
        elseif input.KeyCode == Enum.KeyCode.E then
            ToggleESP()
        elseif input.KeyCode == Enum.KeyCode.M then
            ToggleMusic()
        end
    end)

    -- Инициализация значений
    UpdateSpeed(16)
    UpdateJump(50)
    UpdateFlySpeed(50)
end

-- Запуск
CreateGUI()
