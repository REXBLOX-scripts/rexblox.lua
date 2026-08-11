--[[
    REXXBLOX - Универсальная версия для всех эксплойтов
    Версия: 2.3
    Тема: Чёрная с жёлтым логотипом и изображением
    Совместимость: Xeno, KRNL, Synapse X, Script-Ware, Fluxus, Vega X и др.
]]

-- Защита от повторного запуска
if getgenv().REXBLOX_Loaded then
    return
end
getgenv().REXBLOX_Loaded = true

-- Сервисы Roblox
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer

local VirtualInputManager = nil
pcall(function()
    VirtualInputManager = game:GetService("VirtualInputManager")
end)

-- Цветовая схема REXXBLOX
local Colors = {
    Background = Color3.fromRGB(15, 15, 15),
    Secondary = Color3.fromRGB(25, 25, 25),
    Accent = Color3.fromRGB(255, 200, 0),
    Text = Color3.fromRGB(255, 255, 255),
    TextDark = Color3.fromRGB(160, 160, 160),
    Success = Color3.fromRGB(0, 200, 0),
    Error = Color3.fromRGB(255, 60, 60),
    Border = Color3.fromRGB(50, 50, 50),
    Green = Color3.fromRGB(0, 200, 0),
    Red = Color3.fromRGB(255, 60, 60)
}

-- Переменные состояния
local GuiEnabled = true
local AutoTPEnabled = false
local AntiAFKEnabled = true
local LastTPPosition = nil
local TPDelay = 0.1
local LastAutoTPTime = 0
local LastAntiAFKTime = 0
local AntiAFKDelay = 600

-- Создание ScreenGui
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "REXBLOX_GUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

-- Расширенная совместимость
local function findParent()
    local success, err = pcall(function()
        ScreenGui.Parent = game:GetService("CoreGui")
    end)
    if success then return end
    
    if gethui then
        success, err = pcall(function()
            ScreenGui.Parent = gethui()
        end)
        if success then return end
    end
    
    pcall(function()
        ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    end)
end

findParent()

pcall(function()
    if syn and syn.protect_gui then
        syn.protect_gui(ScreenGui)
    end
end)

pcall(function()
    if get_hidden_gui then
        ScreenGui.Parent = get_hidden_gui()
    end
end)

-- Главное окно
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 340, 0, 370)
MainFrame.Position = UDim2.new(0.5, -170, 0.3, 0)
MainFrame.BackgroundColor3 = Colors.Background
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

pcall(function()
    local UICorner = Instance.new("UICorner")
    UICorner.CornerRadius = UDim.new(0, 10)
    UICorner.Parent = MainFrame
end)

pcall(function()
    local UIStroke = Instance.new("UIStroke")
    UIStroke.Thickness = 1
    UIStroke.Color = Colors.Border
    UIStroke.Parent = MainFrame
end)

-- Заголовок окна
local TitleBar = Instance.new("Frame")
TitleBar.Name = "TitleBar"
TitleBar.Size = UDim2.new(1, 0, 0, 45)
TitleBar.BackgroundColor3 = Colors.Secondary
TitleBar.BorderSizePixel = 0
TitleBar.Parent = MainFrame

pcall(function()
    local UICorner = Instance.new("UICorner")
    UICorner.CornerRadius = UDim.new(0, 10)
    UICorner.Parent = TitleBar
end)

-- Изображение (декаль) рядом с логотипом
local LogoImage = Instance.new("ImageLabel")
LogoImage.Name = "LogoImage"
LogoImage.Size = UDim2.new(0, 28, 0, 28)
LogoImage.Position = UDim2.new(0, 10, 0, 8)
LogoImage.BackgroundTransparency = 1
LogoImage.Image = "rbxassetid://112650204270787"
LogoImage.ScaleType = Enum.ScaleType.Fit
LogoImage.Parent = TitleBar

local TitleText = Instance.new("TextLabel")
TitleText.Name = "TitleText"
TitleText.Size = UDim2.new(1, -90, 1, 0)
TitleText.Position = UDim2.new(0, 42, 0, 0)
TitleText.BackgroundTransparency = 1
TitleText.Text = "REXXBLOX"
TitleText.TextColor3 = Colors.Accent
TitleText.TextSize = 18
TitleText.Font = Enum.Font.GothamBlack
TitleText.TextXAlignment = Enum.TextXAlignment.Left
TitleText.Parent = TitleBar

local CloseButton = Instance.new("TextButton")
CloseButton.Name = "CloseButton"
CloseButton.Size = UDim2.new(0, 32, 0, 32)
CloseButton.Position = UDim2.new(1, -40, 0, 7)
CloseButton.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
CloseButton.BorderSizePixel = 0
CloseButton.Text = "✕"
CloseButton.TextColor3 = Color3.fromRGB(200, 200, 200)
CloseButton.TextSize = 18
CloseButton.Font = Enum.Font.GothamBold
CloseButton.Parent = TitleBar

pcall(function()
    local UICorner = Instance.new("UICorner")
    UICorner.CornerRadius = UDim.new(0, 8)
    UICorner.Parent = CloseButton
end)

CloseButton.MouseEnter:Connect(function()
    CloseButton.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
    CloseButton.TextColor3 = Color3.fromRGB(255, 255, 255)
end)

CloseButton.MouseLeave:Connect(function()
    CloseButton.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    CloseButton.TextColor3 = Color3.fromRGB(200, 200, 200)
end)

-- Разделительная линия
local Divider = Instance.new("Frame")
Divider.Name = "Divider"
Divider.Size = UDim2.new(1, 0, 0, 1)
Divider.Position = UDim2.new(0, 0, 0, 45)
Divider.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
Divider.BorderSizePixel = 0
Divider.Parent = MainFrame

-- Содержимое окна
local ContentFrame = Instance.new("Frame")
ContentFrame.Name = "ContentFrame"
ContentFrame.Size = UDim2.new(1, -24, 1, -60)
ContentFrame.Position = UDim2.new(0, 12, 0, 52)
ContentFrame.BackgroundTransparency = 1
ContentFrame.BorderSizePixel = 0
ContentFrame.Parent = MainFrame

-- Текущие координаты
local CoordsLabel = Instance.new("TextLabel")
CoordsLabel.Name = "CoordsLabel"
CoordsLabel.Size = UDim2.new(1, 0, 0, 32)
CoordsLabel.Position = UDim2.new(0, 0, 0, 0)
CoordsLabel.BackgroundColor3 = Colors.Secondary
CoordsLabel.BorderSizePixel = 0
CoordsLabel.Text = "Загрузка координат..."
CoordsLabel.TextColor3 = Colors.TextDark
CoordsLabel.TextSize = 12
CoordsLabel.Font = Enum.Font.Gotham
CoordsLabel.Parent = ContentFrame

pcall(function()
    local UICorner = Instance.new("UICorner")
    UICorner.CornerRadius = UDim.new(0, 6)
    UICorner.Parent = CoordsLabel
end)

-- Заголовок для полей координат
local CoordTitle = Instance.new("TextLabel")
CoordTitle.Name = "CoordTitle"
CoordTitle.Size = UDim2.new(1, 0, 0, 20)
CoordTitle.Position = UDim2.new(0, 0, 0, 38)
CoordTitle.BackgroundTransparency = 1
CoordTitle.Text = "Введите координаты:"
CoordTitle.TextColor3 = Colors.TextDark
CoordTitle.TextSize = 12
CoordTitle.Font = Enum.Font.Gotham
CoordTitle.TextXAlignment = Enum.TextXAlignment.Left
CoordTitle.Parent = ContentFrame

-- Контейнер для полей X, Y, Z
local CoordsContainer = Instance.new("Frame")
CoordsContainer.Name = "CoordsContainer"
CoordsContainer.Size = UDim2.new(1, 0, 0, 40)
CoordsContainer.Position = UDim2.new(0, 0, 0, 60)
CoordsContainer.BackgroundTransparency = 1
CoordsContainer.BorderSizePixel = 0
CoordsContainer.Parent = ContentFrame

-- Поле X
local InputX = Instance.new("TextBox")
InputX.Name = "InputX"
InputX.Size = UDim2.new(0.31, 0, 1, 0)
InputX.Position = UDim2.new(0, 0, 0, 0)
InputX.BackgroundColor3 = Colors.Secondary
InputX.BorderSizePixel = 0
InputX.PlaceholderText = "X"
InputX.PlaceholderColor3 = Color3.fromRGB(100, 100, 100)
InputX.Text = ""
InputX.TextColor3 = Colors.Text
InputX.TextSize = 16
InputX.Font = Enum.Font.GothamBold
InputX.ClearTextOnFocus = false
InputX.Parent = CoordsContainer

pcall(function()
    local UICorner = Instance.new("UICorner")
    UICorner.CornerRadius = UDim.new(0, 6)
    UICorner.Parent = InputX
end)

local LabelX = Instance.new("TextLabel")
LabelX.Name = "LabelX"
LabelX.Size = UDim2.new(0.31, 0, 0, 15)
LabelX.Position = UDim2.new(0, 0, 1, 3)
LabelX.BackgroundTransparency = 1
LabelX.Text = "X"
LabelX.TextColor3 = Colors.TextDark
LabelX.TextSize = 10
LabelX.Font = Enum.Font.Gotham
LabelX.Parent = CoordsContainer

-- Поле Y
local InputY = Instance.new("TextBox")
InputY.Name = "InputY"
InputY.Size = UDim2.new(0.31, 0, 1, 0)
InputY.Position = UDim2.new(0.345, 0, 0, 0)
InputY.BackgroundColor3 = Colors.Secondary
InputY.BorderSizePixel = 0
InputY.PlaceholderText = "Y"
InputY.PlaceholderColor3 = Color3.fromRGB(100, 100, 100)
InputY.Text = ""
InputY.TextColor3 = Colors.Text
InputY.TextSize = 16
InputY.Font = Enum.Font.GothamBold
InputY.ClearTextOnFocus = false
InputY.Parent = CoordsContainer

pcall(function()
    local UICorner = Instance.new("UICorner")
    UICorner.CornerRadius = UDim.new(0, 6)
    UICorner.Parent = InputY
end)

local LabelY = Instance.new("TextLabel")
LabelY.Name = "LabelY"
LabelY.Size = UDim2.new(0.31, 0, 0, 15)
LabelY.Position = UDim2.new(0.345, 0, 1, 3)
LabelY.BackgroundTransparency = 1
LabelY.Text = "Y"
LabelY.TextColor3 = Colors.TextDark
LabelY.TextSize = 10
LabelY.Font = Enum.Font.Gotham
LabelY.Parent = CoordsContainer

-- Поле Z
local InputZ = Instance.new("TextBox")
InputZ.Name = "InputZ"
InputZ.Size = UDim2.new(0.31, 0, 1, 0)
InputZ.Position = UDim2.new(0.69, 0, 0, 0)
InputZ.BackgroundColor3 = Colors.Secondary
InputZ.BorderSizePixel = 0
InputZ.PlaceholderText = "Z"
InputZ.PlaceholderColor3 = Color3.fromRGB(100, 100, 100)
InputZ.Text = ""
InputZ.TextColor3 = Colors.Text
InputZ.TextSize = 16
InputZ.Font = Enum.Font.GothamBold
InputZ.ClearTextOnFocus = false
InputZ.Parent = CoordsContainer

pcall(function()
    local UICorner = Instance.new("UICorner")
    UICorner.CornerRadius = UDim.new(0, 6)
    UICorner.Parent = InputZ
end)

local LabelZ = Instance.new("TextLabel")
LabelZ.Name = "LabelZ"
LabelZ.Size = UDim2.new(0.31, 0, 0, 15)
LabelZ.Position = UDim2.new(0.69, 0, 1, 3)
LabelZ.BackgroundTransparency = 1
LabelZ.Text = "Z"
LabelZ.TextColor3 = Colors.TextDark
LabelZ.TextSize = 10
LabelZ.Font = Enum.Font.Gotham
LabelZ.Parent = CoordsContainer

-- Кнопка телепорта
local TeleportButton = Instance.new("TextButton")
TeleportButton.Name = "TeleportButton"
TeleportButton.Size = UDim2.new(1, 0, 0, 40)
TeleportButton.Position = UDim2.new(0, 0, 0, 120)
TeleportButton.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
TeleportButton.BorderSizePixel = 0
TeleportButton.Text = "ТЕЛЕПОРТ"
TeleportButton.TextColor3 = Colors.Text
TeleportButton.TextSize = 16
TeleportButton.Font = Enum.Font.GothamBold
TeleportButton.Parent = ContentFrame

pcall(function()
    local UICorner = Instance.new("UICorner")
    UICorner.CornerRadius = UDim.new(0, 6)
    UICorner.Parent = TeleportButton
end)

TeleportButton.MouseEnter:Connect(function()
    TeleportButton.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
end)

TeleportButton.MouseLeave:Connect(function()
    TeleportButton.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
end)

-- Кнопка авто-ТП
local AutoTPButton = Instance.new("TextButton")
AutoTPButton.Name = "AutoTPButton"
AutoTPButton.Size = UDim2.new(1, 0, 0, 38)
AutoTPButton.Position = UDim2.new(0, 0, 0, 170)
AutoTPButton.BackgroundColor3 = Colors.Red
AutoTPButton.BorderSizePixel = 0
AutoTPButton.Text = "АВТО-ТП: ВЫКЛ"
AutoTPButton.TextColor3 = Colors.Text
AutoTPButton.TextSize = 14
AutoTPButton.Font = Enum.Font.GothamBold
AutoTPButton.Parent = ContentFrame

pcall(function()
    local UICorner = Instance.new("UICorner")
    UICorner.CornerRadius = UDim.new(0, 6)
    UICorner.Parent = AutoTPButton
end)

AutoTPButton.MouseEnter:Connect(function()
    if not AutoTPEnabled then
        AutoTPButton.BackgroundColor3 = Color3.fromRGB(255, 80, 80)
    else
        AutoTPButton.BackgroundColor3 = Color3.fromRGB(0, 220, 0)
    end
end)

AutoTPButton.MouseLeave:Connect(function()
    if not AutoTPEnabled then
        AutoTPButton.BackgroundColor3 = Colors.Red
    else
        AutoTPButton.BackgroundColor3 = Colors.Green
    end
end)

-- Кнопка анти-АФК (на W)
local AntiAFKButton = Instance.new("TextButton")
AntiAFKButton.Name = "AntiAFKButton"
AntiAFKButton.Size = UDim2.new(1, 0, 0, 38)
AntiAFKButton.Position = UDim2.new(0, 0, 0, 218)
AntiAFKButton.BackgroundColor3 = Colors.Green
AntiAFKButton.BorderSizePixel = 0
AntiAFKButton.Text = "АНТИ-АФК (W): ВКЛ"
AntiAFKButton.TextColor3 = Colors.Text
AntiAFKButton.TextSize = 14
AntiAFKButton.Font = Enum.Font.GothamBold
AntiAFKButton.Parent = ContentFrame

pcall(function()
    local UICorner = Instance.new("UICorner")
    UICorner.CornerRadius = UDim.new(0, 6)
    UICorner.Parent = AntiAFKButton
end)

AntiAFKButton.MouseEnter:Connect(function()
    if AntiAFKEnabled then
        AntiAFKButton.BackgroundColor3 = Color3.fromRGB(0, 220, 0)
    else
        AntiAFKButton.BackgroundColor3 = Color3.fromRGB(255, 80, 80)
    end
end)

AntiAFKButton.MouseLeave:Connect(function()
    if AntiAFKEnabled then
        AntiAFKButton.BackgroundColor3 = Colors.Green
    else
        AntiAFKButton.BackgroundColor3 = Colors.Red
    end
end)

-- Статусная панель
local StatusPanel = Instance.new("Frame")
StatusPanel.Name = "StatusPanel"
StatusPanel.Size = UDim2.new(1, 0, 0, 50)
StatusPanel.Position = UDim2.new(0, 0, 0, 268)
StatusPanel.BackgroundColor3 = Colors.Secondary
StatusPanel.BorderSizePixel = 0
StatusPanel.Parent = ContentFrame

pcall(function()
    local UICorner = Instance.new("UICorner")
    UICorner.CornerRadius = UDim.new(0, 6)
    UICorner.Parent = StatusPanel
end)

local StatusLabel = Instance.new("TextLabel")
StatusLabel.Name = "StatusLabel"
StatusLabel.Size = UDim2.new(1, -20, 1, 0)
StatusLabel.Position = UDim2.new(0, 10, 0, 0)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = "REXXBLOX готов"
StatusLabel.TextColor3 = Colors.TextDark
StatusLabel.TextSize = 13
StatusLabel.Font = Enum.Font.Gotham
StatusLabel.TextXAlignment = Enum.TextXAlignment.Left
StatusLabel.Parent = StatusPanel

local VersionLabel = Instance.new("TextLabel")
VersionLabel.Name = "VersionLabel"
VersionLabel.Size = UDim2.new(1, -20, 0, 15)
VersionLabel.Position = UDim2.new(0, 10, 1, -20)
VersionLabel.BackgroundTransparency = 1
VersionLabel.Text = "v2.3"
VersionLabel.TextColor3 = Colors.TextDark
VersionLabel.TextSize = 10
VersionLabel.Font = Enum.Font.Gotham
VersionLabel.TextXAlignment = Enum.TextXAlignment.Left
VersionLabel.Parent = StatusPanel

-- Вспомогательные функции
local function UpdateStatus(message, isError)
    StatusLabel.Text = message
    StatusLabel.TextColor3 = isError and Colors.Error or Colors.TextDark
end

local function GetCoordinates()
    local x = tonumber(InputX.Text)
    local y = tonumber(InputY.Text)
    local z = tonumber(InputZ.Text)
    
    if not x then return nil, "Введите X!" end
    if not y then return nil, "Введите Y!" end
    if not z then return nil, "Введите Z!" end
    
    return Vector3.new(x, y, z), nil
end

local function TeleportTo(position)
    if not LocalPlayer or not LocalPlayer.Character then
        return false, "Персонаж не загружен"
    end
    
    local character = LocalPlayer.Character
    local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
    
    if not humanoidRootPart then
        return false, "HRP не найден"
    end
    
    LastTPPosition = position
    
    local success, err = pcall(function()
        humanoidRootPart.CFrame = CFrame.new(position)
    end)
    
    if not success then
        return false, "Ошибка: " .. tostring(err)
    end
    
    return true, "Готово"
end

local function HandleTeleport()
    local position, err = GetCoordinates()
    if not position then
        UpdateStatus(err, true)
        return
    end
    
    local success, message = TeleportTo(position)
    if success then
        UpdateStatus(message)
    else
        UpdateStatus(message, true)
    end
end

-- Анти-АФК функция (на W)
local function AntiAFKAction()
    local currentTime = tick()
    if currentTime - LastAntiAFKTime < AntiAFKDelay then return end
    
    LastAntiAFKTime = currentTime
    
    if VirtualInputManager then
        local success = pcall(function()
            VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.W, false, game)
            task.wait(0.1)
            VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.W, false, game)
        end)
        if success then return end
    end
    
    pcall(function()
        game:GetService("UserInputService"):SetKeyDown(Enum.KeyCode.W)
        task.wait(0.1)
        game:GetService("UserInputService"):SetKeyUp(Enum.KeyCode.W)
    end)
end

local function UpdateCoordsDisplay()
    if not LocalPlayer or not LocalPlayer.Character then
        CoordsLabel.Text = "Персонаж не загружен"
        return
    end
    
    local character = LocalPlayer.Character
    local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
    
    if humanoidRootPart then
        local pos = humanoidRootPart.Position
        CoordsLabel.Text = string.format("X: %.1f  |  Y: %.1f  |  Z: %.1f", pos.X, pos.Y, pos.Z)
    end
end

-- Обработчики событий
CloseButton.MouseButton1Click:Connect(function()
    ScreenGui.Enabled = false
    GuiEnabled = false
end)

TeleportButton.MouseButton1Click:Connect(HandleTeleport)

-- Авто-ТП переключатель
AutoTPButton.MouseButton1Click:Connect(function()
    AutoTPEnabled = not AutoTPEnabled
    
    if AutoTPEnabled then
        AutoTPButton.Text = "АВТО-ТП: ВКЛ"
        AutoTPButton.BackgroundColor3 = Colors.Green
        UpdateStatus("Авто-ТП активирован")
        
        if LastTPPosition then
            TeleportTo(LastTPPosition)
        else
            HandleTeleport()
        end
    else
        AutoTPButton.Text = "АВТО-ТП: ВЫКЛ"
        AutoTPButton.BackgroundColor3 = Colors.Red
        UpdateStatus("Авто-ТП отключен")
    end
end)

-- Анти-АФК переключатель
AntiAFKButton.MouseButton1Click:Connect(function()
    AntiAFKEnabled = not AntiAFKEnabled
    
    if AntiAFKEnabled then
        AntiAFKButton.Text = "АНТИ-АФК (W): ВКЛ"
        AntiAFKButton.BackgroundColor3 = Colors.Green
        UpdateStatus("Анти-АФК активирован")
    else
        AntiAFKButton.Text = "АНТИ-АФК (W): ВЫКЛ"
        AntiAFKButton.BackgroundColor3 = Colors.Red
        UpdateStatus("Анти-АФК отключен")
    end
end)

local function onEnterPress(input)
    input.FocusLost:Connect(function(enterPressed)
        if enterPressed then
            HandleTeleport()
        end
    end)
end

onEnterPress(InputX)
onEnterPress(InputY)
onEnterPress(InputZ)

local function AutoTPHandler()
    if not AutoTPEnabled then return end
    if not LastTPPosition then return end
    
    local currentTime = tick()
    if currentTime - LastAutoTPTime < TPDelay then return end
    
    LastAutoTPTime = currentTime
    TeleportTo(LastTPPosition)
end

local function AntiFallProtection()
    if not LocalPlayer or not LocalPlayer.Character then return end
    
    local character = LocalPlayer.Character
    local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
    
    if humanoidRootPart and humanoidRootPart.Position.Y < -100 then
        if LastTPPosition then
            TeleportTo(LastTPPosition)
        else
            local position, err = GetCoordinates()
            if position then
                TeleportTo(position)
            else
                TeleportTo(Vector3.new(0, 50, 0))
            end
        end
    end
end

-- Главный цикл
RunService.Heartbeat:Connect(function()
    pcall(UpdateCoordsDisplay)
    pcall(AutoTPHandler)
    pcall(AntiFallProtection)
    
    if AntiAFKEnabled then
        pcall(AntiAFKAction)
    end
end)

-- Управление GUI
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    
    if input.KeyCode == Enum.KeyCode.Insert or input.KeyCode == Enum.KeyCode.F then
        GuiEnabled = not GuiEnabled
        ScreenGui.Enabled = GuiEnabled
        
        if GuiEnabled then
            UpdateStatus("Интерфейс открыт")
        end
    end
end)

-- Анимация появления
pcall(function()
    MainFrame.Size = UDim2.new(0, 340, 0, 0)
    MainFrame.Position = UDim2.new(0.5, -170, 0.5, 0)
    local Tween = TweenService:Create(MainFrame, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Size = UDim2.new(0, 340, 0, 370),
        Position = UDim2.new(0.5, -170, 0.3, 0)
    })
    Tween:Play()
end)

UpdateStatus("REXXBLOX v2.3")

print("REXXBLOX v2.3 загружен")
print("Insert/F - показать/скрыть")
print("X | Y | Z - поля ввода")
print("Авто-ТП: зелёный = вкл / красный = выкл")
print("Анти-АФК: зелёный = вкл / красный = выкл (клавиша W)")
print("Авто-ТП: зелёный = вкл / красный = выкл")
print("Анти-АФК: зелёный = вкл / красный = выкл (клавиша W)")
