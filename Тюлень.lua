-- ===== COOL KID PANEL V4 (Premium Hacker Edition) =====
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local plr = Players.LocalPlayer
local cam = workspace.CurrentCamera

local selectedTarget = nil
local lastClickTime = 0
local lastClickTarget = nil
local isFlyingSelf = false
local myFlyBV, myFlyBG
local flyUp, flyDown = false, false
local isMobile = UIS.TouchEnabled

local highlight = Instance.new("Highlight")
highlight.FillColor = Color3.fromRGB(0, 255, 0) -- Зеленая подсветка цели
highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
highlight.Parent = nil

-- === 1. МЕНЮ ВЫБОРА ЯЗЫКА ===
local langGui = Instance.new("ScreenGui")
langGui.Name = "LangSelect"
langGui.ResetOnSpawn = false
langGui.IgnoreGuiInset = true
langGui.Parent = plr:WaitForChild("PlayerGui")

local lFrame = Instance.new("Frame", langGui)
lFrame.Size = UDim2.new(0, 240, 0, 120)
lFrame.Position = UDim2.new(0.5, -120, 0.5, -60)
lFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
lFrame.Parent = langGui
Instance.new("UICorner", lFrame).CornerRadius = UDim.new(0, 10)
local lStroke = Instance.new("UIStroke", lFrame)
lStroke.Color = Color3.fromRGB(0, 255, 0) -- Неоновая зелень
lStroke.Thickness = 2

local lTitle = Instance.new("TextLabel", lFrame)
lTitle.Size = UDim2.new(1, 0, 0, 40)
lTitle.BackgroundTransparency = 1
lTitle.Text = "ВЫБЕРИ ЯЗЫК / CHOOSE LANGUAGE"
lTitle.TextColor3 = Color3.fromRGB(0, 255, 0)
lTitle.Font = Enum.Font.Code
lTitle.TextSize = 14
lTitle.Parent = lFrame

local function createLangBtn(txt, posX, type)
    local b = Instance.new("TextButton", lFrame)
    b.Size = UDim2.new(0, 100, 0, 40)
    b.Position = UDim2.new(0, posX, 0, 55)
    b.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    b.Text = txt
    b.TextColor3 = Color3.fromRGB(0, 255, 0)
    b.Font = Enum.Font.Code
    b.TextSize = 18
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 5)
    local bStroke = Instance.new("UIStroke", b)
    bStroke.Color = Color3.fromRGB(0, 255, 0)
    
    b.MouseButton1Click:Connect(function()
        langGui:Destroy()
        playIntroAnimation(type)
    end)
end

createLangBtn("РУССКИЙ", 20, "RU")
createLangBtn("ENGLISH", 120, "EN")

-- === 2. КРАСИВАЯ ЗАСТАВКА ===
local langText = {
    RU = { text = "COOL KID ВОЗВРАЩАЕТСЯ...", load = "ЗАГРУЗКА СКРИПТА...", success = "УСПЕШНО ЗАГРУЖЕНО!" },
    EN = { text = "COOL KID RETURNS...", load = "LOADING SCRIPT...", success = "SUCCESSFULLY LOADED!" }
}

function playIntroAnimation(langCode)
    local t = langText[langCode]
    
    local introGui = Instance.new("ScreenGui")
    introGui.Name = "Intro"
    introGui.ResetOnSpawn = false
    introGui.IgnoreGuiInset = true
    introGui.DisplayOrder = 999
    introGui.Parent = plr:WaitForChild("PlayerGui")

    -- Затемнение экрана
    local darkFrame = Instance.new("Frame", introGui)
    darkFrame.Size = UDim2.new(1, 0, 1, 0)
    darkFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    darkFrame.BackgroundTransparency = 0
    darkFrame.BorderSizePixel = 0

    -- Текст по центру
    local mainText = Instance.new("TextLabel", darkFrame)
    mainText.Size = UDim2.new(1, 0, 0, 50)
    mainText.Position = UDim2.new(0, 0, 0.5, -50)
    mainText.BackgroundTransparency = 1
    mainText.Text = t.text
    mainText.TextColor3 = Color3.fromRGB(0, 255, 0)
    mainText.Font = Enum.Font.Code
    mainText.TextSize = 30
    mainText.TextTransparency = 1 -- Скрыт для анимации

    -- Текст загрузки
    local subText = Instance.new("TextLabel", darkFrame)
    subText.Size = UDim2.new(1, 0, 0, 30)
    subText.Position = UDim2.new(0, 0, 0.5, 10)
    subText.BackgroundTransparency = 1
    subText.Text = t.load
    subText.TextColor3 = Color3.fromRGB(255, 255, 255)
    subText.Font = Enum.Font.Code
    subText.TextSize = 16
    subText.TextTransparency = 1

    -- Анимация появления текста (Хакерский эффект)
    TweenService:Create(mainText, TweenInfo.new(0.5), {TextTransparency = 0}):Play()
    task.wait(0.5)
    TweenService:Create(subText, TweenInfo.new(0.5), {TextTransparency = 0}):Play()
    
    task.wait(1.5)
    
    -- Успешная загрузка
    subText.Text = t.success
    subText.TextColor3 = Color3.fromRGB(0, 255, 0)
    
    task.wait(1)
    
    -- Плавно убираем заставку
    local fadeOut = TweenService:Create(darkFrame, TweenInfo.new(0.5), {BackgroundTransparency = 1})
    local fadeText = TweenService:Create(mainText, TweenInfo.new(0.5), {TextTransparency = 1})
    local fadeSub = TweenService:Create(subText, TweenInfo.new(0.5), {TextTransparency = 1})
    
    fadeOut:Play()
    fadeText:Play()
    fadeSub:Play()
    
    task.wait(0.6)
    introGui:Destroy()
    
    -- Запускаем саму панель
    loadPanel(langCode)
end

-- === 3. ОСНОВНАЯ ПАНЕЛЬ (Cool Kid) ===
function loadPanel(langCode)
    local txt = {
        RU = {
            title = "COOL KID PANEL", status = "Цель: Никто", heal = "ВЫЛЕЧИТЬ ЦЕЛЬ",
            kill = "СНЕСТИ ХП", item = "ВЫДАТЬ ПРЕДМЕТ", tp = "ТЕЛЕПОРТ К ЦЕЛИ",
            flyTarget = "FLY ДЛЯ ЦЕЛИ", spamOn = "ВКЛ СПАМ В ЧАТ", spamOff = "ВЫКЛ СПАМ",
            selfFly = "FLY (СЕБЕ)", god = "БЕСКОНЕЧНОЕ ХП", up = "ВВЕРХ", down = "ВНИЗ"
        },
        EN = {
            title = "COOL KID PANEL", status = "Target: None", heal = "HEAL TARGET",
            kill = "KILL TARGET", item = "GIVE ITEM", tp = "TP TO TARGET",
            flyTarget = "FLY TARGET", spamOn = "ENABLE CHAT SPAM", spamOff = "DISABLE SPAM",
            selfFly = "FLY (SELF)", god = "GODMODE", up = "UP", down = "DOWN"
        }
    }
    local t = txt[langCode]

    local gui = Instance.new("ScreenGui")
    gui.Name = "CoolKidV4"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.Parent = plr:WaitForChild("PlayerGui")

    local toggleBtn = Instance.new("TextButton", gui)
    toggleBtn.Size = UDim2.new(0, 45, 0, 45)
    toggleBtn.Position = UDim2.new(0, 10, 0.5, 0)
    toggleBtn.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
    toggleBtn.Text = "⚡"
    toggleBtn.TextColor3 = Color3.fromRGB(0, 255, 0)
    toggleBtn.Font = Enum.Font.Code
    toggleBtn.TextSize = 24
    Instance.new("UICorner", toggleBtn).CornerRadius = UDim.new(1,0)
    local tgStroke = Instance.new("UIStroke", toggleBtn) tgStroke.Color = Color3.fromRGB(0, 255, 0)

    local frame = Instance.new("Frame", gui)
    frame.Size = UDim2.new(0, 170, 0, 300)
    frame.Position = UDim2.new(0, 65, 0.5, -150)
    frame.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
    frame.Visible = false
    frame.Active = true
    frame.Draggable = true 
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)
    local fStroke = Instance.new("UIStroke", frame) fStroke.Color = Color3.fromRGB(0, 255, 0) fStroke.Thickness = 2

    local topBar = Instance.new("TextLabel", frame)
    topBar.Size = UDim2.new(1, 0, 0, 30)
    topBar.BackgroundTransparency = 1
    topBar.Text = t.title
    topBar.TextColor3 = Color3.fromRGB(0, 255, 0)
    topBar.Font = Enum.Font.Code
    topBar.TextSize = 14
    topBar.Parent = frame

    toggleBtn.MouseButton1Click:Connect(function() frame.Visible = not frame.Visible end)

    local scroll = Instance.new("ScrollingFrame", frame)
    scroll.Size = UDim2.new(1, 0, 1, -30)
    scroll.Position = UDim2.new(0, 0, 0, 30)
    scroll.BackgroundTransparency = 1
    scroll.ScrollBarThickness = 3
    scroll.CanvasSize = UDim2.new(0, 0, 0, 500)
    local layout = Instance.new("UIListLayout", scroll)
    layout.Padding = UDim.new(0, 4)
    layout.HorizontalAlignment = Enum.HorizontalAlignment.Center

    local statusLbl = Instance.new("TextLabel", scroll)
    statusLbl.Size = UDim2.new(0, 150, 0, 20)
    statusLbl.BackgroundTransparency = 1
    statusLbl.Text = t.status
    statusLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
    statusLbl.Font = Enum.Font.Code
    statusLbl.TextSize = 11

    local function createBtn(txtStr, col)
        local b = Instance.new("TextButton", scroll)
        b.Size = UDim2.new(0, 150, 0, 30)
        b.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
        b.Text = txtStr
        b.TextColor3 = col or Color3.fromRGB(0, 255, 0)
        b.Font = Enum.Font.Code
        b.TextSize = 11
        local bS = Instance.new("UIStroke", b) bS.Color = col or Color3.fromRGB(0, 255, 0)
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
        return b
    end

    -- Кнопки
    local healBtn = createBtn(t.heal, Color3.fromRGB(0, 255, 0))
    local killBtn = createBtn(t.kill, Color3.fromRGB(255, 0, 0))
    local itemBtn = createBtn(t.item, Color3.fromRGB(255, 255, 0))
    local tpBtn = createBtn(t.tp, Color3.fromRGB(0, 255, 255))
    local targetFlyBtn = createBtn(t.flyTarget, Color3.fromRGB(255, 0, 255))

    local spamBox = Instance.new("TextBox", scroll)
    spamBox.Size = UDim2.new(0, 150, 0, 25)
    spamBox.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    spamBox.PlaceholderText = "Текст для спама..."
    spamBox.TextColor3 = Color3.fromRGB(0, 255, 0)
    spamBox.Font = Enum.Font.Code
    spamBox.TextSize = 11
    Instance.new("UICorner", spamBox).CornerRadius = UDim.new(0, 4)

    local spamBtn = createBtn(t.spamOn, Color3.fromRGB(255, 100, 0))
    local selfFlyBtn = createBtn(t.selfFly, Color3.fromRGB(0, 150, 255))
    
    local mobileUp, mobileDown
    if isMobile then
        mobileUp = createBtn(t.up, Color3.fromRGB(0, 255, 0))
        mobileDown = createBtn(t.down, Color3.fromRGB(255, 0, 0))
        mobileUp.Visible = false
        mobileDown.Visible = false
        mobileUp.MouseButton1Down:Connect(function() flyUp = true end)
        mobileUp.MouseButton1Up:Connect(function() flyUp = false end)
        mobileDown.MouseButton1Down:Connect(function() flyDown = true end)
        mobileDown.MouseButton1Up:Connect(function() flyDown = false end)
    end

    local godBtn = createBtn(t.god, Color3.fromRGB(0, 255, 0))

    -- === ЛОГИКА ===
    UIS.InputBegan:Connect(function(input, gp)
        if gp then return end
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            local ray = cam:ScreenPointToRay(input.Position.X, input.Position.Y)
            local hit = workspace:Raycast(ray.Origin, ray.Direction * 2000)
            if hit and hit.Instance then
                local char = hit.Instance:FindFirstAncestorOfClass("Model")
                local targetPlr = Players:GetPlayerFromCharacter(char)
                if targetPlr and targetPlr ~= plr then
                    local currentTime = tick()
                    if lastClickTarget == char and (currentTime - lastClickTime) <= 0.4 then
                        selectedTarget = char
                        highlight.Parent = char
                        statusLbl.Text = t.status:gsub("Никто", targetPlr.Name):gsub("None", targetPlr.Name)
                        statusLbl.TextColor3 = Color3.fromRGB(0, 255, 0)
                    else
                        lastClickTarget = char
                        lastClickTime = currentTime
                    end
                end
            end
        end
    end)

    -- Взаимодействие (Клиентское)
    healBtn.MouseButton1Click:Connect(function()
        if selectedTarget and selectedTarget:FindFirstChild("Humanoid") then
            selectedTarget.Humanoid.Health = selectedTarget.Humanoid.MaxHealth
            for _, v in pairs(ReplicatedStorage:GetDescendants()) do
                if v:IsA("RemoteEvent") and string.find(string.lower(v.Name), "heal") then v:FireServer(selectedTarget) end
            end
        end
    end)

    killBtn.MouseButton1Click:Connect(function()
        if selectedTarget and selectedTarget:FindFirstChild("Humanoid") then
            for _, v in pairs(ReplicatedStorage:GetDescendants()) do
                if v:IsA("RemoteEvent") and (string.find(string.lower(v.Name), "damage") or string.find(string.lower(v.Name), "hit")) then
                    v:FireServer(selectedTarget.Humanoid, 100)
                end
            end
        end
    end)

    itemBtn.MouseButton1Click:Connect(function()
        if selectedTarget then
            local backpack = selectedTarget:FindFirstChild("Backpack")
            if backpack then
                local tool = nil
                for _, v in pairs(workspace:GetDescendants()) do
                    if v:IsA("Tool") then tool = v:Clone() break end
                end
                if tool then tool.Parent = backpack end
            end
        end
    end)

    tpBtn.MouseButton1Click:Connect(function()
        if selectedTarget and selectedTarget:FindFirstChild("HumanoidRootPart") and plr.Character then
            plr.Character.HumanoidRootPart.CFrame = selectedTarget.HumanoidRootPart.CFrame + Vector3.new(0, 3, 3)
        end
    end)

    targetFlyBtn.MouseButton1Click:Connect(function()
        if selectedTarget and selectedTarget:FindFirstChild("HumanoidRootPart") then
            local hrp = selectedTarget.HumanoidRootPart
            local bv = Instance.new("BodyVelocity", hrp) bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge) bv.Velocity = Vector3.new(0, 50, 0)
            local bg = Instance.new("BodyGyro", hrp) bg.MaxTorque = Vector3.new(math.huge, math.huge, math.huge) bg.P = 10000
            task.delay(5, function() if bv then bv:Destroy() end if bg then bg:Destroy() end end)
        end
    end)

    local spamming = false
    spamBtn.MouseButton1Click:Connect(function()
        spamming = not spamming
        if spamming then
            spamBtn.Text = t.spamOff
            spamBtn.TextColor3 = Color3.fromRGB(255, 0, 0)
            task.spawn(function()
                local chat = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
                if chat then
                    local sayMsg = chat:FindFirstChild("SayMessageRequest")
                    while spamming do sayMsg:FireServer(spamBox.Text, "All") task.wait(1) end
                end
            end)
        else
            spamBtn.Text = t.spamOn
            spamBtn.TextColor3 = Color3.fromRGB(0, 255, 0)
        end
    end)

    selfFlyBtn.MouseButton1Click:Connect(function()
        isFlyingSelf = not isFlyingSelf
        local char = plr.Character
        if not char then return end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        local hum = char:FindFirstChild("Humanoid")

        if isFlyingSelf then
            selfFlyBtn.Text = "ВЫКЛ FLY / STOP FLY"
            selfFlyBtn.TextColor3 = Color3.fromRGB(255, 0, 0)
            if hrp and hum then
                hum.PlatformStand = true
                myFlyBV = Instance.new("BodyVelocity", hrp) myFlyBV.MaxForce = Vector3.new(math.huge, math.huge, math.huge) myFlyBV.Velocity = Vector3.zero
                myFlyBG = Instance.new("BodyGyro", hrp) myFlyBG.MaxTorque = Vector3.new(math.huge, math.huge, math.huge) myFlyBG.P = 10000
            end
            if isMobile and mobileUp and mobileDown then mobileUp.Visible = true mobileDown.Visible = true end
        else
            selfFlyBtn.Text = t.selfFly
            selfFlyBtn.TextColor3 = Color3.fromRGB(0, 255, 0)
            if hum then hum.PlatformStand = false end
            if myFlyBV then myFlyBV:Destroy() myFlyBV = nil end
            if myFlyBG then myFlyBG:Destroy() myFlyBG = nil end
            if isMobile and mobileUp and mobileDown then mobileUp.Visible = false mobileDown.Visible = false end
        end
    end)

    RunService.RenderStepped:Connect(function()
        if isFlyingSelf and myFlyBV and myFlyBG and plr.Character then
            local move = Vector3.zero
            local md = plr.Character.Humanoid.MoveDirection
            if md.Magnitude > 0 then move = (cam.CFrame.LookVector * md.Z) + (cam.CFrame.RightVector * md.X) end
            if isMobile then
                if flyUp then move += Vector3.new(0, 1, 0) end
                if flyDown then move -= Vector3.new(0, 1, 0) end
            else
                if UIS:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.new(0, 1, 0) end
                if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then move -= Vector3.new(0, 1, 0) end
            end
            myFlyBV.Velocity = move * 60
            myFlyBG.CFrame = cam.CFrame
        end
    end)

    local godActive = false
    godBtn.MouseButton1Click:Connect(function()
        godActive = not godActive
        if godActive then
            godBtn.Text = "GODMODE: ON"
            godBtn.TextColor3 = Color3.fromRGB(255, 255, 0)
            if plr.Character and plr.Character:FindFirstChild("Humanoid") then
                plr.Character.Humanoid.HealthChanged:Connect(function(hp)
                    if godActive and hp < plr.Character.Humanoid.MaxHealth then plr.Character.Humanoid.Health = plr.Character.Humanoid.MaxHealth end
                end)
            end
        else
            godBtn.Text = t.god
            godBtn.TextColor3 = Color3.fromRGB(0, 255, 0)
        end
    end)
end
