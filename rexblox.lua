--[[
    REXXBLOX - Универсальный скрипт для всех устройств
    Версия: 3.9
    Тема: Чёрная с жёлтым логотипом
    Совместимость: PC, Mobile, Xeno, KRNL, Synapse X, Script-Ware, Fluxus, Vega X и др.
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
local Camera = workspace.CurrentCamera

local VirtualInputManager = nil
pcall(function()
    VirtualInputManager = game:GetService("VirtualInputManager")
end)

-- Определение устройства
local IsMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local IsPC = not IsMobile
local DeviceType = IsMobile and "MOBILE" or "PC"

-- Цветовая схема REXXBLOX
local Colors = {
    Background = Color3.fromRGB(15, 15, 15),
    Secondary = Color3.fromRGB(25, 25, 25),
    Accent = Color3.fromRGB(255, 200, 0),
    Text = Color3.fromRGB(255, 255, 255),
    TextDark = Color3.fromRGB(160, 160, 160),
    Green = Color3.fromRGB(0, 200, 0),
    Red = Color3.fromRGB(255, 60, 60),
    Blue = Color3.fromRGB(70, 130, 250)
}

-- Переменные состояния
local GuiEnabled = true
local AutoTPEnabled = false
local AutoTPMarkEnabled = false
local AntiAFKEnabled = true
local FlyEnabled = false
local NoclipEnabled = false
local MarkPosition = nil
local MarkModel = nil
local LastTPPosition = nil
local TPDelay = 0.1
local LastAutoTPTime = 0
local LastMarkTPTime = 0
local LastAntiAFKTime = 0
local AntiAFKDelay = 300 -- 5 минут = 300 секунд
local FlySpeed = 50
local NoclipConnection = nil
local FlyConnection = nil
local MenuMinimized = false
local BodyGyro = nil
local BodyVelocity = nil

-- Адаптивный размер окна
local WindowWidth = IsMobile and 280 or 340
local WindowHeight = IsMobile and 580 or 580
local ButtonHeight = IsMobile and 35 or 38
local FontSize = IsMobile and 11 or 14
local TitleSize = IsMobile and 14 or 18

-- Создание ScreenGui
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "REXBLOX_GUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local function findParent()
    local success = pcall(function()
        ScreenGui.Parent = game:GetService("CoreGui")
    end)
    if success then return end
    
    if gethui then
        success = pcall(function()
            ScreenGui.Parent = gethui()
        end)
        if success then return end
    end
    
    pcall(function()
        ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
    end)
end

findParent()

-- Функция создания закруглённой кнопки
local function CreateRoundedButton(parent, text, y, color, height)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, height or ButtonHeight)
    btn.Position = UDim2.new(0, 0, 0, y)
    btn.BackgroundColor3 = color or Color3.fromRGB(50, 50, 50)
    btn.BorderSizePixel = 0
    btn.Text = text
    btn.TextColor3 = Colors.Text
    btn.TextSize = FontSize
    btn.Font = Enum.Font.GothamBold
    btn.Parent = parent
    
    pcall(function()
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 8)
        corner.Parent = btn
    end)
    
    return btn
end

-- Функция создания закруглённого поля
local function CreateRoundedInput(parent, name, pos, y, width)
    local input = Instance.new("TextBox")
    input.Size = UDim2.new(width or 0.31, 0, 0, 30)
    input.Position = UDim2.new(pos, 0, y, 0)
    input.BackgroundColor3 = Colors.Secondary
    input.BorderSizePixel = 0
    input.PlaceholderText = name
    input.PlaceholderColor3 = Color3.fromRGB(100, 100, 100)
    input.Text = ""
    input.TextColor3 = Colors.Text
    input.TextSize = FontSize
    input.Font = Enum.Font.GothamBold
    input.ClearTextOnFocus = false
    input.Parent = parent
    
    pcall(function()
        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 6)
        corner.Parent = input
    end)
    
    return input
end

-- Главное окно (закруглённое)
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, WindowWidth, 0, WindowHeight)
MainFrame.Position = IsMobile and UDim2.new(0.5, -WindowWidth/2, 0.1, 0) or UDim2.new(0.5, -WindowWidth/2, 0.2, 0)
MainFrame.BackgroundColor3 = Colors.Background
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

pcall(function()
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 12)
    corner.Parent = MainFrame
end)

-- Заголовок
local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 40)
TitleBar.BackgroundColor3 = Colors.Secondary
TitleBar.BorderSizePixel = 0
TitleBar.Parent = MainFrame

pcall(function()
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 12)
    corner.Parent = TitleBar
end)

local LogoImage = Instance.new("ImageLabel")
LogoImage.Size = UDim2.new(0, 25, 0, 25)
LogoImage.Position = UDim2.new(0, 10, 0, 7)
LogoImage.BackgroundTransparency = 1
LogoImage.Image = "rbxassetid://112650204270787"
LogoImage.ScaleType = Enum.ScaleType.Fit
LogoImage.Parent = TitleBar

local TitleText = Instance.new("TextLabel")
TitleText.Size = UDim2.new(1, -120, 1, 0)
TitleText.Position = UDim2.new(0, 40, 0, 0)
TitleText.BackgroundTransparency = 1
TitleText.Text = "REXXBLOX"
TitleText.TextColor3 = Colors.Accent
TitleText.TextSize = TitleSize
TitleText.Font = Enum.Font.GothamBlack
TitleText.TextXAlignment = Enum.TextXAlignment.Left
TitleText.Parent = TitleBar

local CloseButton = Instance.new("TextButton")
CloseButton.Size = UDim2.new(0, 30, 0, 30)
CloseButton.Position = UDim2.new(1, -35, 0, 5)
CloseButton.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
CloseButton.BorderSizePixel = 0
CloseButton.Text = "✕"
CloseButton.TextColor3 = Color3.fromRGB(200, 200, 200)
CloseButton.TextSize = 16
CloseButton.Font = Enum.Font.GothamBold
CloseButton.Parent = TitleBar

pcall(function()
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = CloseButton
end)

CloseButton.MouseButton1Click:Connect(function()
    ScreenGui.Enabled = false
    GuiEnabled = false
end)

-- Кнопка скрытия меню
local HideButton = Instance.new("TextButton")
HideButton.Size = UDim2.new(0, 30, 0, 30)
HideButton.Position = UDim2.new(1, -70, 0, 5)
HideButton.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
HideButton.BorderSizePixel = 0
HideButton.Text = "—"
HideButton.TextColor3 = Color3.fromRGB(200, 200, 200)
HideButton.TextSize = 16
HideButton.Font = Enum.Font.GothamBold
HideButton.Parent = TitleBar

pcall(function()
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = HideButton
end)

-- Содержимое
local ContentFrame = Instance.new("Frame")
ContentFrame.Size = UDim2.new(1, -16, 1, -48)
ContentFrame.Position = UDim2.new(0, 8, 0, 44)
ContentFrame.BackgroundTransparency = 1
ContentFrame.Visible = true
ContentFrame.Parent = MainFrame

HideButton.MouseButton1Click:Connect(function()
    MenuMinimized = not MenuMinimized
    if MenuMinimized then
        MainFrame.Size = UDim2.new(0, WindowWidth, 0, 40)
        ContentFrame.Visible = false
        HideButton.Text = "+"
    else
        MainFrame.Size = UDim2.new(0, WindowWidth, 0, WindowHeight)
        ContentFrame.Visible = true
        HideButton.Text = "—"
    end
end)

-- Координаты
local CoordsLabel = Instance.new("TextLabel")
CoordsLabel.Size = UDim2.new(1, 0, 0, 25)
CoordsLabel.Position = UDim2.new(0, 0, 0, 0)
CoordsLabel.BackgroundColor3 = Colors.Secondary
CoordsLabel.BorderSizePixel = 0
CoordsLabel.Text = "..."
CoordsLabel.TextColor3 = Colors.TextDark
CoordsLabel.TextSize = FontSize - 2
CoordsLabel.Font = Enum.Font.Gotham
CoordsLabel.Parent = ContentFrame

pcall(function()
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = CoordsLabel
end)

-- Поля X Y Z
local CoordsContainer = Instance.new("Frame")
CoordsContainer.Size = UDim2.new(1, 0, 0, 30)
CoordsContainer.Position = UDim2.new(0, 0, 0, 30)
CoordsContainer.BackgroundTransparency = 1
CoordsContainer.Parent = ContentFrame

local InputX = CreateRoundedInput(CoordsContainer, "X", 0, 0)
local InputY = CreateRoundedInput(CoordsContainer, "Y", 0.345, 0)
local InputZ = CreateRoundedInput(CoordsContainer, "Z", 0.69, 0)

-- Кнопки
local yPos = 65
local TeleportButton = CreateRoundedButton(ContentFrame, "ТЕЛЕПОРТ", yPos, Color3.fromRGB(50, 50, 50))
yPos = yPos + ButtonHeight + 4
local MarkButton = CreateRoundedButton(ContentFrame, "ПОСТАВИТЬ МЕТКУ", yPos, Colors.Blue)
yPos = yPos + ButtonHeight + 4
local MarkTPButton = CreateRoundedButton(ContentFrame, "ТП ПО МЕТКЕ", yPos, Color3.fromRGB(50, 50, 50))
yPos = yPos + ButtonHeight + 4
local AutoTPButton = CreateRoundedButton(ContentFrame, "АВТО-ТП: ВЫКЛ", yPos, Colors.Red)
yPos = yPos + ButtonHeight + 4
local AutoTPMarkButton = CreateRoundedButton(ContentFrame, "АВТО-ТП ПО МЕТКЕ: ВЫКЛ", yPos, Colors.Red)
yPos = yPos + ButtonHeight + 4
local FlyButton = CreateRoundedButton(ContentFrame, "ФЛАЙ: ВЫКЛ", yPos, Colors.Red)
yPos = yPos + ButtonHeight + 4
local NoclipButton = CreateRoundedButton(ContentFrame, "НОУКЛИП: ВЫКЛ", yPos, Colors.Red)
yPos = yPos + ButtonHeight + 4
local AntiAFKText = IsMobile and "АНТИ-АФК: ВКЛ" or "АНТИ-АФК (W): ВКЛ"
local AntiAFKButton = CreateRoundedButton(ContentFrame, AntiAFKText, yPos, Colors.Green)
yPos = yPos + ButtonHeight + 4

-- Регулировка скорости флая
local SpeedContainer = Instance.new("Frame")
SpeedContainer.Size = UDim2.new(1, 0, 0, 35)
SpeedContainer.Position = UDim2.new(0, 0, 0, yPos)
SpeedContainer.BackgroundTransparency = 1
SpeedContainer.Parent = ContentFrame
yPos = yPos + 40

local SpeedLabel = Instance.new("TextLabel")
SpeedLabel.Size = UDim2.new(0.4, 0, 0, 30)
SpeedLabel.Position = UDim2.new(0, 0, 0, 0)
SpeedLabel.BackgroundColor3 = Colors.Secondary
SpeedLabel.BorderSizePixel = 0
SpeedLabel.Text = "Скорость: 50"
SpeedLabel.TextColor3 = Colors.TextDark
SpeedLabel.TextSize = FontSize - 2
SpeedLabel.Font = Enum.Font.Gotham
SpeedLabel.Parent = SpeedContainer

pcall(function()
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = SpeedLabel
end)

local SpeedSlider = Instance.new("TextBox")
SpeedSlider.Size = UDim2.new(0.55, 0, 0, 30)
SpeedSlider.Position = UDim2.new(0.45, 0, 0, 0)
SpeedSlider.BackgroundColor3 = Colors.Secondary
SpeedSlider.BorderSizePixel = 0
SpeedSlider.PlaceholderText = "1-500"
SpeedSlider.PlaceholderColor3 = Color3.fromRGB(100, 100, 100)
SpeedSlider.Text = "50"
SpeedSlider.TextColor3 = Colors.Text
SpeedSlider.TextSize = FontSize
SpeedSlider.Font = Enum.Font.GothamBold
SpeedSlider.Parent = SpeedContainer

pcall(function()
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = SpeedSlider
end)

SpeedSlider.FocusLost:Connect(function(enter)
    if enter then
        local speed = tonumber(SpeedSlider.Text)
        if speed and speed > 0 and speed <= 500 then
            FlySpeed = speed
            SpeedLabel.Text = "Скорость: " .. speed
        end
    end
end)

-- Статус
local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(1, 0, 0, 25)
StatusLabel.Position = UDim2.new(0, 0, 0, yPos)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = "REXXBLOX готов | " .. DeviceType
StatusLabel.TextColor3 = Colors.TextDark
StatusLabel.TextSize = FontSize - 2
StatusLabel.Font = Enum.Font.Gotham
StatusLabel.TextXAlignment = Enum.TextXAlignment.Left
StatusLabel.Parent = ContentFrame

-- Функции
local function UpdateStatus(msg, isError)
    StatusLabel.Text = msg .. " | " .. DeviceType
    StatusLabel.TextColor3 = isError and Colors.Red or Colors.TextDark
end

local function GetCoordinates()
    local x = tonumber(InputX.Text)
    local y = tonumber(InputY.Text)
    local z = tonumber(InputZ.Text)
    if not x or not y or not z then return nil end
    return Vector3.new(x, y, z)
end

local function TeleportTo(pos, fromMark)
    if not LocalPlayer.Character then return false end
    local hrp = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return false end
    
    if not fromMark then
        LastTPPosition = pos
    end
    
    pcall(function()
        hrp.CFrame = CFrame.new(pos)
    end)
    return true
end

local function HandleTeleport()
    local pos = GetCoordinates()
    if pos then
        TeleportTo(pos, false)
        UpdateStatus("ТП выполнен")
    else
        UpdateStatus("Введите координаты!", true)
    end
end

-- Создание манекена-метки (на земле)
local function CreateMark()
    if MarkModel then
        MarkModel:Destroy()
        MarkModel = nil
    end
    
    local character = LocalPlayer.Character
    if not character then
        UpdateStatus("Персонаж не загружен!", true)
        return
    end
    
    local hrp = character:FindFirstChild("HumanoidRootPart")
    if not hrp then
        UpdateStatus("HRP не найден!", true)
        return
    end
    
    local rayOrigin = hrp.Position
    local rayDirection = Vector3.new(0, -100, 0)
    local rayParams = RaycastParams.new()
    rayParams.FilterDescendantsInstances = {character}
    rayParams.FilterType = Enum.RaycastFilterType.Blacklist
    
    local rayResult = workspace:Raycast(rayOrigin, rayDirection, rayParams)
    
    local groundY = rayOrigin.Y - 3
    if rayResult then
        groundY = rayResult.Position.Y
    end
    
    MarkPosition = Vector3.new(hrp.Position.X, groundY, hrp.Position.Z)
    
    local dummy = Instance.new("Model")
    dummy.Name = "REXXBLOX_Dummy"
    dummy.Parent = workspace
    
    local head = Instance.new("Part")
    head.Name = "Head"
    head.Shape = Enum.PartType.Ball
    head.Size = Vector3.new(2, 2, 2)
    head.Position = MarkPosition + Vector3.new(0, 5, 0)
    head.Anchored = true
    head.CanCollide = false
    head.Transparency = 0.5
    head.Color = Color3.fromRGB(0, 255, 0)
    head.Material = Enum.Material.ForceField
    head.Parent = dummy
    
    local torso = Instance.new("Part")
    torso.Name = "Torso"
    torso.Size = Vector3.new(2, 2, 1)
    torso.Position = MarkPosition + Vector3.new(0, 3, 0)
    torso.Anchored = true
    torso.CanCollide = false
    torso.Transparency = 0.5
    torso.Color = Color3.fromRGB(0, 255, 0)
    torso.Material = Enum.Material.ForceField
    torso.Parent = dummy
    
    local leftArm = Instance.new("Part")
    leftArm.Name = "LeftArm"
    leftArm.Size = Vector3.new(1, 2, 1)
    leftArm.Position = MarkPosition + Vector3.new(-1.5, 3, 0)
    leftArm.Anchored = true
    leftArm.CanCollide = false
    leftArm.Transparency = 0.5
    leftArm.Color = Color3.fromRGB(0, 255, 0)
    leftArm.Material = Enum.Material.ForceField
    leftArm.Parent = dummy
    
    local rightArm = Instance.new("Part")
    rightArm.Name = "RightArm"
    rightArm.Size = Vector3.new(1, 2, 1)
    rightArm.Position = MarkPosition + Vector3.new(1.5, 3, 0)
    rightArm.Anchored = true
    rightArm.CanCollide = false
    rightArm.Transparency = 0.5
    rightArm.Color = Color3.fromRGB(0, 255, 0)
    rightArm.Material = Enum.Material.ForceField
    rightArm.Parent = dummy
    
    local leftLeg = Instance.new("Part")
    leftLeg.Name = "LeftLeg"
    leftLeg.Size = Vector3.new(1, 2, 1)
    leftLeg.Position = MarkPosition + Vector3.new(-0.5, 1, 0)
    leftLeg.Anchored = true
    leftLeg.CanCollide = false
    leftLeg.Transparency = 0.5
    leftLeg.Color = Color3.fromRGB(0, 255, 0)
    leftLeg.Material = Enum.Material.ForceField
    leftLeg.Parent = dummy
    
    local rightLeg = Instance.new("Part")
    rightLeg.Name = "RightLeg"
    rightLeg.Size = Vector3.new(1, 2, 1)
    rightLeg.Position = MarkPosition + Vector3.new(0.5, 1, 0)
    rightLeg.Anchored = true
    rightLeg.CanCollide = false
    rightLeg.Transparency = 0.5
    rightLeg.Color = Color3.fromRGB(0, 255, 0)
    rightLeg.Material = Enum.Material.ForceField
    rightLeg.Parent = dummy
    
    local light = Instance.new("PointLight")
    light.Color = Color3.fromRGB(0, 255, 0)
    light.Range = 15
    light.Brightness = 2
    light.Parent = torso
    
    MarkModel = dummy
    
    MarkTPButton.Text = "ТП ПО МЕТКЕ (ГОТОВО)"
    MarkTPButton.BackgroundColor3 = Colors.Green
    UpdateStatus("Манекен поставлен на землю")
end

-- ТП по метке
local function TeleportToMark()
    if MarkPosition then
        TeleportTo(MarkPosition, true)
        UpdateStatus("ТП к метке")
    else
        UpdateStatus("Метка не создана!", true)
    end
end

-- Флай (стабильный)
local function EnableFly()
    if FlyEnabled then return end
    FlyEnabled = true
    
    local character = LocalPlayer.Character
    if not character then
        character = LocalPlayer.CharacterAdded:Wait()
    end
    
    local humanoid = character:WaitForChild("Humanoid")
    local root = character:WaitForChild("HumanoidRootPart")
    
    humanoid:ChangeState(Enum.HumanoidStateType.Flying)
    
    BodyGyro = Instance.new("BodyGyro")
    BodyGyro.MaxTorque = Vector3.new(400000, 400000, 400000)
    BodyGyro.D = 500
    BodyGyro.P = 100000
    BodyGyro.Parent = root
    
    BodyVelocity = Instance.new("BodyVelocity")
    BodyVelocity.MaxForce = Vector3.new(400000, 400000, 400000)
    BodyVelocity.Velocity = Vector3.zero
    BodyVelocity.Parent = root
    
    FlyConnection = RunService.Heartbeat:Connect(function()
        if not FlyEnabled then return end
        if not LocalPlayer.Character then return end
        
        local char = LocalPlayer.Character
        local hum = char:FindFirstChild("Humanoid")
        local root = char:FindFirstChild("HumanoidRootPart")
        
        if not hum or not root then return end
        
        hum:ChangeState(Enum.HumanoidStateType.Flying)
        
        if BodyGyro and BodyGyro.Parent then
            BodyGyro.CFrame = Camera.CFrame
        end
        
        local moveDir = Vector3.zero
        
        if IsPC then
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then
                moveDir = moveDir + Camera.CFrame.LookVector
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then
                moveDir = moveDir - Camera.CFrame.LookVector
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then
                moveDir = moveDir - Camera.CFrame.RightVector
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then
                moveDir = moveDir + Camera.CFrame.RightVector
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                moveDir = moveDir + Vector3.new(0, 1, 0)
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
                moveDir = moveDir - Vector3.new(0, 1, 0)
            end
        else
            if UserInputService:IsKeyDown(Enum.KeyCode.Thumbstick1) then
                moveDir = moveDir + Camera.CFrame.LookVector
            end
        end
        
        if moveDir.Magnitude > 0 then
            moveDir = moveDir.Unit * FlySpeed
            if BodyVelocity and BodyVelocity.Parent then
                BodyVelocity.Velocity = moveDir
            end
        else
            if BodyVelocity and BodyVelocity.Parent then
                BodyVelocity.Velocity = Vector3.zero
            end
        end
    end)
    
    FlyButton.Text = "ФЛАЙ: ВКЛ"
    FlyButton.BackgroundColor3 = Colors.Green
    UpdateStatus("Флай активирован")
end

local function DisableFly()
    FlyEnabled = false
    if FlyConnection then
        FlyConnection:Disconnect()
        FlyConnection = nil
    end
    
    if BodyGyro then
        BodyGyro:Destroy()
        BodyGyro = nil
    end
    if BodyVelocity then
        BodyVelocity:Destroy()
        BodyVelocity = nil
    end
    
    local character = LocalPlayer.Character
    if character then
        local humanoid = character:FindFirstChild("Humanoid")
        if humanoid then
            humanoid:ChangeState(Enum.HumanoidStateType.Running)
        end
    end
    
    FlyButton.Text = "ФЛАЙ: ВЫКЛ"
    FlyButton.BackgroundColor3 = Colors.Red
    UpdateStatus("Флай отключен")
end

-- Ноуклип
local function EnableNoclip()
    if NoclipEnabled then return end
    NoclipEnabled = true
    
    NoclipConnection = RunService.Stepped:Connect(function()
        if not NoclipEnabled then return end
        if LocalPlayer.Character then
            for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = false
                end
            end
        end
    end)
    
    NoclipButton.Text = "НОУКЛИП: ВКЛ"
    NoclipButton.BackgroundColor3 = Colors.Green
    UpdateStatus("Ноуклип активирован")
end

local function DisableNoclip()
    NoclipEnabled = false
    if NoclipConnection then
        NoclipConnection:Disconnect()
        NoclipConnection = nil
    end
    
    if LocalPlayer.Character then
        for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = true
            end
        end
    end
    
    NoclipButton.Text = "НОУКЛИП: ВЫКЛ"
    NoclipButton.BackgroundColor3 = Colors.Red
    UpdateStatus("Ноуклип отключен")
end

-- Анти-АФК (адаптивный)
local function AntiAFKAction()
    local ct = tick()
    if ct - LastAntiAFKTime < AntiAFKDelay then return end
    LastAntiAFKTime = ct
    
    if IsMobile then
        -- Для мобильных: тыкаем в центр экрана
        pcall(function()
            local viewportSize = Camera.ViewportSize
            local centerX = viewportSize.X / 2
            local centerY = viewportSize.Y / 2
            
            if VirtualInputManager then
                VirtualInputManager:SendTouchEvent(Enum.UserInputType.Touch, {centerX, centerY}, false, game)
                task.wait(0.1)
                VirtualInputManager:SendTouchEvent(Enum.UserInputType.TouchEnd, {centerX, centerY}, false, game)
            end
        end)
        UpdateStatus("Анти-АФК: тап по экрану")
    else
        -- Для PC: нажимаем W
        if VirtualInputManager then
            pcall(function()
                VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.W, false, game)
                task.wait(0.1)
                VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.W, false, game)
            end)
        end
        UpdateStatus("Анти-АФК: клавиша W")
    end
end

-- Обновление координат
local function UpdateCoords()
    if not LocalPlayer.Character then return end
    local hrp = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if hrp then
        CoordsLabel.Text = string.format("%.0f | %.0f | %.0f", hrp.Position.X, hrp.Position.Y, hrp.Position.Z)
    end
end

-- Обработчики
TeleportButton.MouseButton1Click:Connect(HandleTeleport)

MarkButton.MouseButton1Click:Connect(function()
    CreateMark()
end)

MarkTPButton.MouseButton1Click:Connect(function()
    TeleportToMark()
end)

AutoTPButton.MouseButton1Click:Connect(function()
    AutoTPEnabled = not AutoTPEnabled
    if AutoTPEnabled then
        AutoTPButton.Text = "АВТО-ТП: ВКЛ"
        AutoTPButton.BackgroundColor3 = Colors.Green
        UpdateStatus("Авто-ТП включен")
    else
        AutoTPButton.Text = "АВТО-ТП: ВЫКЛ"
        AutoTPButton.BackgroundColor3 = Colors.Red
        UpdateStatus("Авто-ТП отключен")
    end
end)

AutoTPMarkButton.MouseButton1Click:Connect(function()
    AutoTPMarkEnabled = not AutoTPMarkEnabled
    if AutoTPMarkEnabled then
        if not MarkPosition then
            UpdateStatus("Сначала поставьте метку!", true)
            AutoTPMarkEnabled = false
            AutoTPMarkButton.BackgroundColor3 = Colors.Red
            return
        end
        AutoTPMarkButton.Text = "АВТО-ТП ПО МЕТКЕ: ВКЛ"
        AutoTPMarkButton.BackgroundColor3 = Colors.Green
        UpdateStatus("Авто-ТП по метке включен")
    else
        AutoTPMarkButton.Text = "АВТО-ТП ПО МЕТКЕ: ВЫКЛ"
        AutoTPMarkButton.BackgroundColor3 = Colors.Red
        UpdateStatus("Авто-ТП по метке отключен")
    end
end)

FlyButton.MouseButton1Click:Connect(function()
    if FlyEnabled then
        DisableFly()
    else
        EnableFly()
    end
end)

NoclipButton.MouseButton1Click:Connect(function()
    if NoclipEnabled then
        DisableNoclip()
    else
        EnableNoclip()
    end
end)

AntiAFKButton.MouseButton1Click:Connect(function()
    AntiAFKEnabled = not AntiAFKEnabled
    local btnText = IsMobile and "АНТИ-АФК" or "АНТИ-АФК (W)"
    if AntiAFKEnabled then
        AntiAFKButton.Text = btnText .. ": ВКЛ"
        AntiAFKButton.BackgroundColor3 = Colors.Green
        UpdateStatus("Анти-АФК включен")
    else
        AntiAFKButton.Text = btnText .. ": ВЫКЛ"
        AntiAFKButton.BackgroundColor3 = Colors.Red
        UpdateStatus("Анти-АФК отключен")
    end
end)

-- Главный цикл
RunService.Heartbeat:Connect(function()
    pcall(UpdateCoords)
    
    if AutoTPEnabled and LastTPPosition then
        local ct = tick()
        if ct - LastAutoTPTime >= TPDelay then
            LastAutoTPTime = ct
            TeleportTo(LastTPPosition, false)
        end
    end
    
    if AutoTPMarkEnabled and MarkPosition then
        local ct = tick()
        if ct - LastMarkTPTime >= TPDelay then
            LastMarkTPTime = ct
            TeleportTo(MarkPosition, true)
        end
    end
    
    if AntiAFKEnabled then
        pcall(AntiAFKAction)
    end
end)

-- Управление GUI
UserInputService.InputBegan:Connect(function(input, gp)
    if gp then return end
    if input.KeyCode == Enum.KeyCode.Insert or input.KeyCode == Enum.KeyCode.F then
        GuiEnabled = not GuiEnabled
        ScreenGui.Enabled = GuiEnabled
    end
end)

-- Очистка при смерти
LocalPlayer.CharacterAdded:Connect(function()
    if FlyEnabled then
        DisableFly()
    end
end)

UpdateStatus("REXXBLOX готов")

print("REXXBLOX v3.9 загружен")
print("Анти-АФК: PC - W, Mobile - тап по экрану")
print("Интервал: каждые 5 минут")
