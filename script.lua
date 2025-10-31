local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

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
    main.BackgroundColor3 = Color3.fromRGB(120, 120, 120)
    main.BorderSizePixel = 0
    main.Position = UDim2.new(0.6, 0, 0.3, 0)
    main.Size = UDim2.new(0, 400, 0, 400)
    main.Active = true
    main.Draggable = true
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 12) -- Больше скругление
    corner.Parent = main
    
    -- Большая квадратная кнопка MVH - СГЛАЖЕННАЯ
    local compactBtn = Instance.new("TextButton")
    compactBtn.Name = "CompactButton"
    compactBtn.Parent = screen
    compactBtn.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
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
    compactCorner.CornerRadius = UDim.new(0, 12) -- Больше скругление
    compactCorner.Parent = compactBtn
    
    -- Панель управления (сверху) - СГЛАЖЕННАЯ
    local controlPanel = Instance.new("Frame")
    controlPanel.Name = "ControlPanel"
    controlPanel.Parent = main
    controlPanel.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
    controlPanel.BorderSizePixel = 0
    controlPanel.Size = UDim2.new(1, 0, 0, 25)
    
    local controlCorner = Instance.new("UICorner")
    controlCorner.CornerRadius = UDim.new(0, 12) -- Больше скругление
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
    controlCorner2.CornerRadius = UDim.new(0, 6) -- Больше скругление
    controlCorner2.Parent = closeBtn
    controlCorner2:Clone().Parent = minimizeBtn
    controlCorner2:Clone().Parent = expandBtn
    
    -- Заголовок - СГЛАЖЕННЫЙ
    local title = Instance.new("TextLabel")
    title.Name = "Header"
    title.Parent = main
    title.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
    title.Position = UDim2.new(0, 0, 0, 25)
    title.Size = UDim2.new(1, 0, 0, 40)
    title.Font = Enum.Font.GothamBold
    title.Text = "MaVoHUB"
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.TextSize = 18
    
    local titleCorner = Instance.new("UICorner")
    titleCorner.CornerRadius = UDim.new(0, 12) -- Больше скругление
    titleCorner.Parent = title
    
    -- Кнопки вкладок - СГЛАЖЕННЫЕ
    local tabs = {"Игрок", "Полёт", "Цвета"}
    local tabButtons = {}
    
    for i, tabName in ipairs(tabs) do
        local btn = Instance.new("TextButton")
        btn.Name = tabName
        btn.Parent = main
        btn.BackgroundColor3 = i == 1 and Color3.fromRGB(100, 100, 100) or Color3.fromRGB(150, 150, 150)
        btn.Position = UDim2.new((i-1)/3, 0, 0, 65)
        btn.Size = UDim2.new(1/3, 0, 0, 30)
        btn.Font = Enum.Font.Gotham
        btn.Text = tabName
        btn.TextColor3 = i == 1 and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(240, 240, 240)
        btn.TextSize = 13
        
        local btnCorner = Instance.new("UICorner")
        btnCorner.CornerRadius = UDim.new(0, 8) -- Больше скругление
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
    noclipFrame.BackgroundColor3 = Color3.fromRGB(140, 140, 140)
    noclipFrame.Position = UDim2.new(0.05, 0, 0.05, 0)
    noclipFrame.Size = UDim2.new(0.9, 0, 0, 70)
    
    local noclipCornerFrame = Instance.new("UICorner")
    noclipCornerFrame.CornerRadius = UDim.new(0, 10) -- Больше скругление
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
    noclipBtnCorner.CornerRadius = UDim.new(0, 10) -- Больше скругление
    noclipBtnCorner.Parent = noclipBtn
    
    -- Скорость - СГЛАЖЕННАЯ
    local speedFrame = Instance.new("Frame")
    speedFrame.Parent = playerTab
    speedFrame.BackgroundColor3 = Color3.fromRGB(140, 140, 140)
    speedFrame.Position = UDim2.new(0.05, 0, 0.3, 0)
    speedFrame.Size = UDim2.new(0.9, 0, 0, 80)
    
    local speedCornerFrame = Instance.new("UICorner")
    speedCornerFrame.CornerRadius = UDim.new(0, 10) -- Больше скругление
    speedCornerFrame.Parent = speedFrame
    
    local speedLabel = Instance.new("TextLabel")
    speedLabel.Parent = speedFrame
    speedLabel.BackgroundTransparency = 1
    speedLabel.Position = UDim2.new(0.05, 0, 0.1, 0)
    speedLabel.Size = UDim2.new(0.9, 0, 0, 20)
    speedLabel.Font = Enum.Font.Gotham
    speedLabel.Text = "Скорость (0-1000)"
    speedLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    speedLabel.TextSize = 12
    speedLabel.TextXAlignment = Enum.TextXAlignment.Left
    
    local speedBox = Instance.new("TextBox")
    speedBox.Parent = speedFrame
    speedBox.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
    speedBox.Position = UDim2.new(0.05, 0, 0.5, 0)
    speedBox.Size = UDim2.new(0.9, 0, 0, 25)
    speedBox.Font = Enum.Font.Gotham
    speedBox.PlaceholderText = "16"
    speedBox.Text = "16"
    speedBox.TextColor3 = Color3.fromRGB(255, 255, 255)
    speedBox.TextSize = 12
    
    local speedBoxCorner = Instance.new("UICorner")
    speedBoxCorner.CornerRadius = UDim.new(0, 8) -- Больше скругление
    speedBoxCorner.Parent = speedBox
    
    -- Прыжок - СГЛАЖЕННЫЙ
    local jumpFrame = Instance.new("Frame")
    jumpFrame.Parent = playerTab
    jumpFrame.BackgroundColor3 = Color3.fromRGB(140, 140, 140)
    jumpFrame.Position = UDim2.new(0.05, 0, 0.6, 0)
    jumpFrame.Size = UDim2.new(0.9, 0, 0, 80)
    
    local jumpCornerFrame = Instance.new("UICorner")
    jumpCornerFrame.CornerRadius = UDim.new(0, 10) -- Больше скругление
    jumpCornerFrame.Parent = jumpFrame
    
    local jumpLabel = Instance.new("TextLabel")
    jumpLabel.Parent = jumpFrame
    jumpLabel.BackgroundTransparency = 1
    jumpLabel.Position = UDim2.new(0.05, 0, 0.1, 0)
    jumpLabel.Size = UDim2.new(0.9, 0, 0, 20)
    jumpLabel.Font = Enum.Font.Gotham
    jumpLabel.Text = "Прыжок (0-1000)"
    jumpLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    jumpLabel.TextSize = 12
    jumpLabel.TextXAlignment = Enum.TextXAlignment.Left
    
    local jumpBox = Instance.new("TextBox")
    jumpBox.Parent = jumpFrame
    jumpBox.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
    jumpBox.Position = UDim2.new(0.05, 0, 0.5, 0)
    jumpBox.Size = UDim2.new(0.9, 0, 0, 25)
    jumpBox.Font = Enum.Font.Gotham
    jumpBox.PlaceholderText = "50"
    jumpBox.Text = "50"
    jumpBox.TextColor3 = Color3.fromRGB(255, 255, 255)
    jumpBox.TextSize = 12
    
    local jumpBoxCorner = Instance.new("UICorner")
    jumpBoxCorner.CornerRadius = UDim.new(0, 8) -- Больше скругление
    jumpBoxCorner.Parent = jumpBox
    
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
    flyToggleFrame.BackgroundColor3 = Color3.fromRGB(140, 140, 140)
    flyToggleFrame.Position = UDim2.new(0.05, 0, 0.05, 0)
    flyToggleFrame.Size = UDim2.new(0.9, 0, 0, 70)
    
    local flyToggleCorner = Instance.new("UICorner")
    flyToggleCorner.CornerRadius = UDim.new(0, 10) -- Больше скругление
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
    flyBtnCorner.CornerRadius = UDim.new(0, 10) -- Больше скругление
    flyBtnCorner.Parent = flyBtn
    
    -- Скорость полёта - СГЛАЖЕННАЯ
    local flySpeedFrame = Instance.new("Frame")
    flySpeedFrame.Parent = flyTab
    flySpeedFrame.BackgroundColor3 = Color3.fromRGB(140, 140, 140)
    flySpeedFrame.Position = UDim2.new(0.05, 0, 0.3, 0)
    flySpeedFrame.Size = UDim2.new(0.9, 0, 0, 80)
    
    local flySpeedCorner = Instance.new("UICorner")
    flySpeedCorner.CornerRadius = UDim.new(0, 10) -- Больше скругление
    flySpeedCorner.Parent = flySpeedFrame
    
    local flySpeedLabel = Instance.new("TextLabel")
    flySpeedLabel.Parent = flySpeedFrame
    flySpeedLabel.BackgroundTransparency = 1
    flySpeedLabel.Position = UDim2.new(0.05, 0, 0.1, 0)
    flySpeedLabel.Size = UDim2.new(0.9, 0, 0, 20)
    flySpeedLabel.Font = Enum.Font.Gotham
    flySpeedLabel.Text = "Скорость полёта (1-500)"
    flySpeedLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    flySpeedLabel.TextSize = 12
    flySpeedLabel.TextXAlignment = Enum.TextXAlignment.Left
    
    local flySpeedBox = Instance.new("TextBox")
    flySpeedBox.Parent = flySpeedFrame
    flySpeedBox.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
    flySpeedBox.Position = UDim2.new(0.05, 0, 0.5, 0)
    flySpeedBox.Size = UDim2.new(0.9, 0, 0, 25)
    flySpeedBox.Font = Enum.Font.Gotham
    flySpeedBox.PlaceholderText = "50"
    flySpeedBox.Text = "50"
    flySpeedBox.TextColor3 = Color3.fromRGB(255, 255, 255)
    flySpeedBox.TextSize = 12
    
    local flySpeedBoxCorner = Instance.new("UICorner")
    flySpeedBoxCorner.CornerRadius = UDim.new(0, 8) -- Больше скругление
    flySpeedBoxCorner.Parent = flySpeedBox
    
    local flyInfo = Instance.new("TextLabel")
    flyInfo.Parent = flyTab
    flyInfo.BackgroundTransparency = 1
    flyInfo.Position = UDim2.new(0.05, 0, 0.55, 0)
    flyInfo.Size = UDim2.new(0.9, 0, 0, 80)
    flyInfo.Font = Enum.Font.Gotham
    flyInfo.Text = "Управление полётом:\nW/S - Вперёд/Назад\nA/D - Влево/Вправо\nSpace - Вверх\nShift - Вниз"
    flyInfo.TextColor3 = Color3.fromRGB(220, 220, 220)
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
    colorsFrame.BackgroundColor3 = Color3.fromRGB(140, 140, 140)
    colorsFrame.Position = UDim2.new(0.05, 0, 0.05, 0)
    colorsFrame.Size = UDim2.new(0.9, 0, 0, 200)
    
    local colorsCorner = Instance.new("UICorner")
    colorsCorner.CornerRadius = UDim.new(0, 10) -- Больше скругление
    colorsCorner.Parent = colorsFrame
    
    local colorButtons = {
        {"Синий", Color3.fromRGB(70, 130, 200)},
        {"Зеленый", Color3.fromRGB(60, 180, 75)},
        {"Розовый", Color3.fromRGB(255, 105, 180)},
        {"Красный", Color3.fromRGB(220, 60, 60)},
        {"Голубой", Color3.fromRGB(70, 200, 200)},
        {"Черный", Color3.fromRGB(40, 40, 40)},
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
        btnCorner.CornerRadius = UDim.new(0, 8) -- Больше скругление
        btnCorner.Parent = btn
    end
    
    -- Информация о горячих клавишах
    local hotkeyInfo = Instance.new("TextLabel")
    hotkeyInfo.Parent = main
    hotkeyInfo.BackgroundTransparency = 1
    hotkeyInfo.Position = UDim2.new(0, 5, 1, -20)
    hotkeyInfo.Size = UDim2.new(1, -10, 0, 15)
    hotkeyInfo.Font = Enum.Font.Gotham
    hotkeyInfo.Text = "Hotkeys: RCTRL-скрыть, RSHIFT-свернуть, INSERT-расширить, N-NoClip, F-Полёт"
    hotkeyInfo.TextColor3 = Color3.fromRGB(220, 220, 220)
    hotkeyInfo.TextSize = 8
    hotkeyInfo.TextXAlignment = Enum.TextXAlignment.Left
    
    -- Функция для полной смены темы
    local function ChangeTheme(mainColor)
        -- Основные элементы
        main.BackgroundColor3 = mainColor
        controlPanel.BackgroundColor3 = Color3.fromRGB(
            math.clamp(mainColor.R * 255 - 40, 0, 255),
            math.clamp(mainColor.G * 255 - 40, 0, 255),
            math.clamp(mainColor.B * 255 - 40, 0, 255)
        )
        
        -- Заголовок
        title.BackgroundColor3 = Color3.fromRGB(
            math.clamp(mainColor.R * 255 - 20, 0, 255),
            math.clamp(mainColor.G * 255 - 20, 0, 255),
            math.clamp(mainColor.B * 255 - 20, 0, 255)
        )
        
        -- Вкладки
        for name, btn in pairs(tabButtons) do
            if name == "Игрок" then -- Активная вкладка
                btn.BackgroundColor3 = Color3.fromRGB(
                    math.clamp(mainColor.R * 255 - 20, 0, 255),
                    math.clamp(mainColor.G * 255 - 20, 0, 255),
                    math.clamp(mainColor.B * 255 - 20, 0, 255)
                )
            else -- Неактивные вкладки
                btn.BackgroundColor3 = Color3.fromRGB(
                    math.clamp(mainColor.R * 255 + 30, 0, 255),
                    math.clamp(mainColor.G * 255 + 30, 0, 255),
                    math.clamp(mainColor.B * 255 + 30, 0, 255)
                )
            end
        end
        
        -- Фреймы контента
        local contentFrames = {
            noclipFrame, speedFrame, jumpFrame, 
            flyToggleFrame, flySpeedFrame, colorsFrame
        }
        
        for _, frame in pairs(contentFrames) do
            if frame then
                frame.BackgroundColor3 = Color3.fromRGB(
                    math.clamp(mainColor.R * 255 + 20, 0, 255),
                    math.clamp(mainColor.G * 255 + 20, 0, 255),
                    math.clamp(mainColor.B * 255 + 20, 0, 255)
                )
            end
        end
        
        -- Текстбоксы
        local textBoxes = {speedBox, jumpBox, flySpeedBox}
        for _, box in pairs(textBoxes) do
            if box then
                box.BackgroundColor3 = Color3.fromRGB(
                    math.clamp(mainColor.R * 255 - 20, 0, 255),
                    math.clamp(mainColor.G * 255 - 20, 0, 255),
                    math.clamp(mainColor.B * 255 - 20, 0, 255)
                )
            end
        end
        
        -- Определяем цвет текста в зависимости от яркости фона
        local brightness = (mainColor.R * 0.299 + mainColor.G * 0.587 + mainColor.B * 0.114)
        local textColor = brightness > 0.5 and Color3.fromRGB(0, 0, 0) or Color3.fromRGB(255, 255, 255)
        local lightTextColor = brightness > 0.5 and Color3.fromRGB(60, 60, 60) or Color3.fromRGB(220, 220, 220)
        
        -- Текстовые метки
        local textLabels = {speedLabel, jumpLabel, flySpeedLabel, flyInfo, hotkeyInfo}
        for _, label in pairs(textLabels) do
            if label then
                if label == flyInfo or label == hotkeyInfo then
                    label.TextColor3 = lightTextColor
                else
                    label.TextColor3 = textColor
                end
            end
        end
        
        -- Текст в текстбоксах
        for _, box in pairs(textBoxes) do
            if box then
                box.TextColor3 = textColor
                box.PlaceholderColor3 = Color3.fromRGB(
                    math.clamp(textColor.R * 255 - 100, 0, 255),
                    math.clamp(textColor.G * 255 - 100, 0, 255),
                    math.clamp(textColor.B * 255 - 100, 0, 255)
                )
            end
        end
        
        -- Текст во вкладках
        for name, btn in pairs(tabButtons) do
            if name == "Игрок" then
                btn.TextColor3 = Color3.fromRGB(255, 255, 255)
            else
                btn.TextColor3 = textColor
            end
        end
    end
    
    -- Функции NoClip
    local function ToggleNoClip()
        _state.noclip = not _state.noclip
        
        if _state.noclip then
            noclipBtn.Text = "ВЫКЛЮЧИТЬ NOCLIP"
            noclipBtn.BackgroundColor3 = Color3.fromRGB(80, 200, 120)
            
            -- Включаем NoClip
            _state.noclipConnection = RunService.Stepped:Connect(function()
                if _state.noclip and character then
                    for _, part in pairs(character:GetDescendants()) do
                        if part:IsA("BasePart") then
                            part.CanCollide = false
                        end
                    end
                end
            end)
        else
            noclipBtn.Text = "ВКЛЮЧИТЬ NOCLIP"
            noclipBtn.BackgroundColor3 = Color3.fromRGB(150, 60, 200)
            
            -- Выключаем NoClip
            if _state.noclipConnection then
                _state.noclipConnection:Disconnect()
                _state.noclipConnection = nil
            end
            
            -- Восстанавливаем коллизии
            if character then
                for _, part in pairs(character:GetDescendants()) do
                    if part:IsA("BasePart") then
                        part.CanCollide = true
                    end
                end
            end
        end
    end
    
    -- Функции полёта (ИСПРАВЛЕННЫЕ)
    local function ToggleFly()
        _state.flying = not _state.flying
        
        if _state.flying then
            -- Включаем полёт
            flyBtn.Text = "ВЫКЛЮЧИТЬ ПОЛЁТ"
            flyBtn.BackgroundColor3 = Color3.fromRGB(80, 180, 80)
            
            -- Сохраняем исходное состояние
            if character and character:FindFirstChild("HumanoidRootPart") then
                humanoid.PlatformStand = true
                
                _state.flyConnection = RunService.Heartbeat:Connect(function()
                    if _state.flying and character and character:FindFirstChild("HumanoidRootPart") then
                        local root = character.HumanoidRootPart
                        local camera = workspace.CurrentCamera
                        
                        local move = Vector3.new(0, 0, 0)
                        
                        if UserInputService:IsKeyDown(Enum.KeyCode.W) then
                            move = move + camera.CFrame.LookVector
                        end
                        if UserInputService:IsKeyDown(Enum.KeyCode.S) then
                            move = move - camera.CFrame.LookVector
                        end
                        if UserInputService:IsKeyDown(Enum.KeyCode.A) then
                            move = move - camera.CFrame.RightVector
                        end
                        if UserInputService:IsKeyDown(Enum.KeyCode.D) then
                            move = move + camera.CFrame.RightVector
                        end
                        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                            move = move + Vector3.new(0, 1, 0)
                        end
                        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
                            move = move - Vector3.new(0, 1, 0)
                        end
                        
                        if move.Magnitude > 0 then
                            move = move.Unit * _state.flySpeed
                        end
                        
                        root.Velocity = move
                    end
                end)
            end
        else
            -- ВЫКЛЮЧАЕМ полёт (ИСПРАВЛЕНО)
            flyBtn.Text = "ВКЛЮЧИТЬ ПОЛЁТ"
            flyBtn.BackgroundColor3 = Color3.fromRGB(220, 80, 80)
            
            -- Отключаем соединение
            if _state.flyConnection then
                _state.flyConnection:Disconnect()
                _state.flyConnection = nil
            end
            
            -- Восстанавливаем нормальное состояние
            if character and character:FindFirstChild("HumanoidRootPart") then
                humanoid.PlatformStand = false
                character.HumanoidRootPart.Velocity = Vector3.new(0, 0, 0)
                character.HumanoidRootPart.RotVelocity = Vector3.new(0, 0, 0)
            end
        end
    end
    
    -- Функции управления меню
    local function CloseToCompact()
        main.Visible = false
        compactBtn.Visible = true
        _state.menuVisible = false
    end
    
    local function OpenFromCompact()
        main.Visible = true
        compactBtn.Visible = false
        _state.menuVisible = true
    end
    
    local function ToggleMenu()
        if main.Visible then
            CloseToCompact()
        else
            OpenFromCompact()
        end
    end
    
    local function MinimizeMenu()
        if _state.menuExpanded then
            -- Сворачиваем
            _state.menuExpanded = false
            main.Size = UDim2.new(0, 400, 0, 120)
            content.Visible = false
            title.Text = "MaVoHUB [Свернут]"
        else
            -- Разворачиваем
            _state.menuExpanded = true
            main.Size = UDim2.new(0, 400, 0, 400)
            content.Visible = true
            title.Text = "MaVoHUB"
        end
    end
    
    local function ExpandMenu()
        if main.Size == UDim2.new(0, 400, 0, 400) then
            -- Увеличиваем
            main.Size = UDim2.new(0, 500, 0, 450)
            title.Text = "MaVoHUB [Расширен]"
        else
            -- Возвращаем к обычному размеру
            main.Size = UDim2.new(0, 400, 0, 400)
            title.Text = "MaVoHUB"
        end
    end
    
    -- Функции функционала
    local function UpdateSpeed()
        local speed = tonumber(speedBox.Text) or 16
        if speed >= 0 and speed <= 1000 then
            _state.walkSpeed = speed
            humanoid.WalkSpeed = speed
        else
            speedBox.Text = tostring(_state.walkSpeed)
        end
    end
    
    local function UpdateJump()
        local jump = tonumber(jumpBox.Text) or 50
        if jump >= 0 and jump <= 1000 then
            _state.jumpPower = jump
            humanoid.JumpPower = jump
        else
            jumpBox.Text = tostring(_state.jumpPower)
        end
    end
    
    local function UpdateFlySpeed()
        local speed = tonumber(flySpeedBox.Text) or 50
        if speed >= 1 and speed <= 500 then
            _state.flySpeed = speed
        else
            flySpeedBox.Text = tostring(_state.flySpeed)
        end
    end
    
    local function SwitchTab(tabName)
        playerTab.Visible = (tabName == "Игрок")
        flyTab.Visible = (tabName == "Полёт")
        colorsTab.Visible = (tabName == "Цвета")
        
        for name, btn in pairs(tabButtons) do
            btn.BackgroundColor3 = (name == tabName) and Color3.fromRGB(
                math.clamp(main.BackgroundColor3.R * 255 - 20, 0, 255),
                math.clamp(main.BackgroundColor3.G * 255 - 20, 0, 255),
                math.clamp(main.BackgroundColor3.B * 255 - 20, 0, 255)
            ) or Color3.fromRGB(
                math.clamp(main.BackgroundColor3.R * 255 + 30, 0, 255),
                math.clamp(main.BackgroundColor3.G * 255 + 30, 0, 255),
                math.clamp(main.BackgroundColor3.B * 255 + 30, 0, 255)
            )
            btn.TextColor3 = (name == tabName) and Color3.fromRGB(255, 255, 255) or 
                           ((main.BackgroundColor3.R * 0.299 + main.BackgroundColor3.G * 0.587 + main.BackgroundColor3.B * 0.114) > 0.5 and 
                            Color3.fromRGB(0, 0, 0) or Color3.fromRGB(255, 255, 255))
        end
    end
    
    -- Горячие клавиши
    local function SetupHotkeys()
        UserInputService.InputBegan:Connect(function(input, gameProcessed)
            if gameProcessed then return end
            
            if input.KeyCode == Enum.KeyCode.RightControl then
                ToggleMenu()
            elseif input.KeyCode == Enum.KeyCode.RightShift then
                MinimizeMenu()
            elseif input.KeyCode == Enum.KeyCode.Insert then
                ExpandMenu()
            elseif input.KeyCode == Enum.KeyCode.N then
                ToggleNoClip()
            elseif input.KeyCode == Enum.KeyCode.F then
                ToggleFly()
            end
        end)
    end
    
    -- Обработчики событий
    speedBox.FocusLost:Connect(UpdateSpeed)
    jumpBox.FocusLost:Connect(UpdateJump)
    flySpeedBox.FocusLost:Connect(UpdateFlySpeed)
    flyBtn.MouseButton1Click:Connect(ToggleFly)
    noclipBtn.MouseButton1Click:Connect(ToggleNoClip)
    
    closeBtn.MouseButton1Click:Connect(CloseToCompact)
    minimizeBtn.MouseButton1Click:Connect(MinimizeMenu)
    expandBtn.MouseButton1Click:Connect(ExpandMenu)
    compactBtn.MouseButton1Click:Connect(OpenFromCompact)
    
    for name, btn in pairs(tabButtons) do
        btn.MouseButton1Click:Connect(function()
            SwitchTab(name)
        end)
    end
    
    for _, child in ipairs(colorsFrame:GetChildren()) do
        if child:IsA("TextButton") then
            child.MouseButton1Click:Connect(function()
                ChangeTheme(child.BackgroundColor3)
            end)
        end
    end
    
    -- Инициализация
    UpdateSpeed()
    UpdateJump()
    UpdateFlySpeed()
    SetupHotkeys()
    
    -- Устанавливаем серую тему при запуске
    ChangeTheme(Color3.fromRGB(120, 120, 120))
    
    return screen
end

-- Запуск с защитой от античитов
local success, result = pcall(function()
    return CreateGUI()
end)

if success then
    print("MaVoHUB успешно загружен!")
    print("Горячие клавиши:")
    print("Right CTRL - Скрыть/Показать меню")
    print("Right SHIFT - Свернуть/Развернуть")
    print("INSERT - Расширить/Обычный размер")
    print("N - Включить/Выключить NoClip")
    print("F - Включить/Выключить Полёт")
    print("При закрытии меню превращается в ПЕРЕТАСКИВАЕМУЮ кнопку MVH")
else
    warn("Ошибка загрузки MaVoHUB:", result)
end

-- Обработчик смены персонажа (ИСПРАВЛЕННЫЙ)
player.CharacterAdded:Connect(function(newCharacter)
    character = newCharacter
    humanoid = character:WaitForChild("Humanoid")
    
    wait(1)
    
    -- Выключаем все функции при смене персонажа
    if _state.flying then
        _state.flying = false
        if _state.flyConnection then
            _state.flyConnection:Disconnect()
            _state.flyConnection = nil
        end
        humanoid.PlatformStand = false
    end
    
    if _state.noclip then
        _state.noclip = false
        if _state.noclipConnection then
            _state.noclipConnection:Disconnect()
            _state.noclipConnection = nil
        end
    end
    
    humanoid.WalkSpeed = _state.walkSpeed
    humanoid.JumpPower = _state.jumpPower
end)
