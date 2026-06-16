-- [[ Royal XPE - Premium Joker UI with Integrated Comprehensive Inventory ESP ]] --

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPack = game:GetService("StarterPack")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

local MAX_DISTANCE = 2000 
local VISUAL_COLOR = Color3.fromRGB(0, 255, 100) -- أخضر جوكر نيون
local JOKER_PURPLE = Color3.fromRGB(130, 0, 180) -- بنفسجي الجوكر الفخم
local UPDATE_INTERVAL = 1

_G.ESP_Enabled = false
local BillboardCache = {}
local nameCache = {} 

local RARITY_COLORS = {
    ["Common"] = Color3.fromRGB(220, 220, 220),
    ["Uncommon"] = Color3.fromRGB(0, 255, 100),
    ["Rare"] = Color3.fromRGB(0, 170, 255),
    ["Epic"] = Color3.fromRGB(200, 0, 255),
    ["Legendary"] = Color3.fromRGB(255, 215, 0),
    ["Omega"] = Color3.fromRGB(255, 0, 0),
}

if CoreGui:FindFirstChild("XPE_Premium_Hub") then
    CoreGui["XPE_Premium_Hub"]:Destroy()
end

-- دالة السحب السلس (Mobile & PC)
local function MakeDraggable(frame, handle)
    local dragging, dragInput, dragStart, startPos
    handle = handle or frame
    
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
            
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    
    handle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

-- دالة تنظيف وتدقيق أسماء الأدوات ديناميكيًا
local function getRealName(t)
    if not t or not t.Name then return nil end
    
    local originalName = t.Name
    local lowerName = originalName:lower()

    local cleaned = lowerName
        :gsub("%d+$", "")
        :gsub("_%d+$", "")
        :gsub("%s*%d+%s*$", "")
        :gsub("[%s_]+", " ")
        :gsub("([^%w%s])", "")
        :match("^%s*(.-)%s*$")

    if cleaned:find("fishing") or cleaned:find("rod") or cleaned:find("canne") or cleaned:find("pêche") then
        if cleaned:find("ultimate") or cleaned:find("ult") then
            return "Ultimate Fishing Rod"
        elseif cleaned:find("advanced") then
            return "Advanced Fishing Rod"
        elseif cleaned:find("pro") then
            return "Pro Fishing Rod"
        else
            return "Regular Fishing Rod"
        end
    end

    if nameCache[originalName] then 
        return nameCache[originalName] 
    end
    
    local h = t:FindFirstChild("Handle")
    local fallbackName = cleaned:match("^%l") and cleaned:sub(1,1):upper()..cleaned:sub(2) or originalName
    
    for _, folder in ipairs({ReplicatedStorage:FindFirstChild("Items"), StarterPack}) do
        if folder then
            for _, item in ipairs(folder:GetDescendants()) do
                if item:IsA("Tool") and item:FindFirstChild("Handle") then
                    local match = true
                    if h then
                        for _, c in ipairs(h:GetChildren()) do
                            if not item.Handle:FindFirstChild(c.Name) then 
                                match = false 
                                break 
                            end
                        end
                    else
                        match = false
                    end
                    if match then 
                        nameCache[originalName] = item.Name 
                        return item.Name 
                    end
                end
            end
        end
    end
    
    nameCache[originalName] = fallbackName
    return fallbackName
end

-- ================= إنشاء الواجهة الأساسية =================
local ScreenGui = Instance.new("ScreenGui", CoreGui)
ScreenGui.Name = "XPE_Premium_Hub"
ScreenGui.ResetOnSpawn = false

-- 1. الزر العائم الصغير الفخم (☠️)
local MainIcon = Instance.new("TextButton", ScreenGui)
MainIcon.Size = UDim2.new(0, 50, 0, 50)
MainIcon.Position = UDim2.new(0.02, 0, 0.4, 0)
MainIcon.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
MainIcon.Text = "☠️"
MainIcon.TextSize = 24
MainIcon.TextColor3 = Color3.fromRGB(255, 50, 50)
Instance.new("UICorner", MainIcon).CornerRadius = UDim.new(0, 12)
local iconStroke = Instance.new("UIStroke", MainIcon)
iconStroke.Color = JOKER_PURPLE
iconStroke.Thickness = 2
MakeDraggable(MainIcon)

-- 2. القائمة الرئيسية الكبيرة - ثيم الجوكر
local MainMenu = Instance.new("Frame", ScreenGui)
MainMenu.Size = UDim2.new(0, 0, 0, 0)
MainMenu.Position = UDim2.new(0.5, 0, 0.5, 0)
MainMenu.AnchorPoint = Vector2.new(0.5, 0.5)
MainMenu.BackgroundColor3 = Color3.fromRGB(15, 10, 20)
MainMenu.Visible = false
MainMenu.ClipsDescendants = true
Instance.new("UICorner", MainMenu).CornerRadius = UDim.new(0, 14)
local menuStroke = Instance.new("UIStroke", MainMenu)
menuStroke.Color = JOKER_PURPLE
menuStroke.Thickness = 1.5
MakeDraggable(MainMenu)

-- زر الإغلاق الأحمر
local CloseBtn = Instance.new("TextButton", MainMenu)
CloseBtn.Size = UDim2.new(0, 30, 0, 30)
CloseBtn.Position = UDim2.new(1, -35, 0, 5)
CloseBtn.BackgroundTransparency = 1
CloseBtn.Text = "×"
CloseBtn.TextSize = 26
CloseBtn.TextColor3 = Color3.fromRGB(255, 50, 50)
CloseBtn.Font = Enum.Font.GothamBold

-- ================= واجهة نظام المفتاح (Key System) =================
local KeyFrame = Instance.new("Frame", MainMenu)
KeyFrame.Size = UDim2.new(1, 0, 1, 0)
KeyFrame.BackgroundTransparency = 1

local KeyTitle = Instance.new("TextLabel", KeyFrame)
KeyTitle.Size = UDim2.new(1, 0, 0, 40)
KeyTitle.Position = UDim2.new(0, 0, 0.15, 0)
KeyTitle.BackgroundTransparency = 1
KeyTitle.Text = "ENTER SYSTEM KEY"
KeyTitle.Font = Enum.Font.GothamBold
KeyTitle.TextSize = 15
KeyTitle.TextColor3 = Color3.new(1, 1, 1)

local KeyInput = Instance.new("TextBox", KeyFrame)
KeyInput.Size = UDim2.new(0, 220, 0, 38)
KeyInput.Position = UDim2.new(0.5, 0, 0.45, 0)
KeyInput.AnchorPoint = Vector2.new(0.5, 0.5)
KeyInput.BackgroundColor3 = Color3.fromRGB(25, 20, 30)
KeyInput.Text = ""
KeyInput.PlaceholderText = "Key code..."
KeyInput.TextColor3 = Color3.new(1, 1, 1)
KeyInput.Font = Enum.Font.Gotham
KeyInput.TextSize = 14
Instance.new("UICorner", KeyInput).CornerRadius = UDim.new(0, 8)
local inputStroke = Instance.new("UIStroke", KeyInput)
inputStroke.Color = JOKER_PURPLE

local KeyCheckBtn = Instance.new("TextButton", KeyFrame)
KeyCheckBtn.Size = UDim2.new(0, 120, 0, 35)
KeyCheckBtn.Position = UDim2.new(0.5, 0, 0.7, 0)
KeyCheckBtn.AnchorPoint = Vector2.new(0.5, 0.5)
KeyCheckBtn.BackgroundColor3 = VISUAL_COLOR
KeyCheckBtn.Text = "Check Key"
KeyCheckBtn.TextColor3 = Color3.fromRGB(10, 10, 10)
KeyCheckBtn.Font = Enum.Font.GothamBold
KeyCheckBtn.TextSize = 13
Instance.new("UICorner", KeyCheckBtn).CornerRadius = UDim.new(0, 6)

-- ================= لوحة التحكم الثنائية (يمين ويسار) =================
local ContentFrame = Instance.new("Frame", MainMenu)
ContentFrame.Size = UDim2.new(1, 0, 1, 0)
ContentFrame.BackgroundTransparency = 1
ContentFrame.Visible = false

-- اللوحة اليسرى
local LeftPanel = Instance.new("Frame", ContentFrame)
LeftPanel.Size = UDim2.new(0.46, 0, 0.8, 0)
LeftPanel.Position = UDim2.new(0.03, 0, 0.12, 0)
LeftPanel.BackgroundColor3 = Color3.fromRGB(22, 15, 30)
Instance.new("UICorner", LeftPanel).CornerRadius = UDim.new(0, 8)
local leftTitle = Instance.new("TextLabel", LeftPanel)
leftTitle.Size = UDim2.new(1, 0, 0, 30)
leftTitle.Text = "MAIN VISUALS"
leftTitle.Font = Enum.Font.GothamBold
leftTitle.TextSize = 12
leftTitle.TextColor3 = VISUAL_COLOR
leftTitle.BackgroundTransparency = 1

local ESPToggleBtn = Instance.new("TextButton", LeftPanel)
ESPToggleBtn.Size = UDim2.new(0.9, 0, 0, 40)
ESPToggleBtn.Position = UDim2.new(0.05, 0, 0.25, 0)
ESPToggleBtn.BackgroundColor3 = Color3.fromRGB(80, 20, 20)
ESPToggleBtn.Text = "ESP: OFF"
ESPToggleBtn.TextColor3 = Color3.new(1, 1, 1)
ESPToggleBtn.Font = Enum.Font.GothamBold
ESPToggleBtn.TextSize = 13
Instance.new("UICorner", ESPToggleBtn).CornerRadius = UDim.new(0, 6)

-- اللوحة اليمنى
local RightPanel = Instance.new("Frame", ContentFrame)
RightPanel.Size = UDim2.new(0.46, 0, 0.8, 0)
RightPanel.Position = UDim2.new(0.51, 0, 0.12, 0)
RightPanel.BackgroundColor3 = Color3.fromRGB(22, 15, 30)
Instance.new("UICorner", RightPanel).CornerRadius = UDim.new(0, 8)
local rightTitle = Instance.new("TextLabel", RightPanel)
rightTitle.Size = UDim2.new(1, 0, 0, 30)
rightTitle.Text = "INFO / STATUS"
rightTitle.Font = Enum.Font.GothamBold
rightTitle.TextSize = 12
rightTitle.TextColor3 = Color3.fromRGB(150, 150, 150)
rightTitle.BackgroundTransparency = 1

local infoLabel = Instance.new("TextLabel", RightPanel)
infoLabel.Size = UDim2.new(0.9, 0, 0.6, 0)
infoLabel.Position = UDim2.new(0.05, 0, 0.25, 0)
infoLabel.Text = "Status: Active\nBrand: Royal XPE\nThm: Joker Edition"
infoLabel.Font = Enum.Font.Gotham
infoLabel.TextSize = 11
infoLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
infoLabel.BackgroundTransparency = 1
infoLabel.TextXAlignment = Enum.TextXAlignment.Left

-- ================= أنيميشن فتح وإغلاق القائمة =================
local menuOpen = false
MainIcon.MouseButton1Click:Connect(function()
    if not menuOpen then
        MainMenu.Visible = true
        TweenService:Create(MainIcon, TweenInfo.new(0.4, Enum.EasingStyle.Back), {Rotation = 180}):Play()
        TweenService:Create(MainMenu, TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Size = UDim2.new(0, 420, 0, 260)}):Play()
        menuOpen = true
    end
end)

CloseBtn.MouseButton1Click:Connect(function()
    if menuOpen then
        TweenService:Create(MainIcon, TweenInfo.new(0.4, Enum.EasingStyle.Back), {Rotation = 0}):Play()
        local t = TweenService:Create(MainMenu, TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {Size = UDim2.new(0, 0, 0, 0)})
        t:Play()
        t.Completed:Connect(function() MainMenu.Visible = false end)
        menuOpen = false
    end
end)

KeyCheckBtn.MouseButton1Click:Connect(function()
    if KeyInput.Text == "1234" then
        KeyTitle.Text = "ACCESS GRANTED!"
        KeyTitle.TextColor3 = VISUAL_COLOR
        task.wait(0.4)
        KeyFrame.Visible = false
        ContentFrame.Visible = true
    else
        KeyTitle.Text = "WRONG KEY!"
        KeyTitle.TextColor3 = Color3.fromRGB(255, 50, 50)
        task.wait(0.8)
        KeyTitle.Text = "ENTER SYSTEM KEY"
        KeyTitle.TextColor3 = Color3.new(1, 1, 1)
    end
end)

-- ================= محرك الـ ESP المدمج والشامل =================
local function removeESP(char)
    if char then
        local root = char:FindFirstChild("HumanoidRootPart")
        if root then
            local b = root:FindFirstChild("XPE_CleanESP")
            if b then b:Destroy() end
        end
        local h = char:FindFirstChild("XPE_Glow")
        if h then h:Destroy() end
    end
end

local function updateInventoryESP(p)
    local root = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
    if not root then return end
    
    local bb = root:FindFirstChild("XPE_CleanESP")
    if not bb then return end
    
    local container = bb:FindFirstChild("EspContainer")
    if not container then return end
    
    -- إبقاء اسم اللاعب وشريط الـ HP وحذف الأدوات القديمة لتحديثها
    for _, child in ipairs(container:GetChildren()) do
        if child:IsA("TextLabel") and child.Name == "ToolLabel" then
            child:Destroy()
        end
    end

    local tools = {}
    if p:FindFirstChild("Backpack") then
        for _, t in ipairs(p.Backpack:GetChildren()) do
            if t:IsA("Tool") and t.Name:lower() ~= "fists" then table.insert(tools, t) end
        end
    end
    if p.Character then
        for _, t in ipairs(p.Character:GetChildren()) do
            if t:IsA("Tool") and t.Name:lower() ~= "fists" then table.insert(tools, t) end
        end
    end
    
    for _, tool in ipairs(tools) do
        local name = getRealName(tool)
        if name then
            local lbl = Instance.new("TextLabel", container)
            lbl.Name = "ToolLabel"
            lbl.Size = UDim2.new(0, 180, 0, 12)
            lbl.BackgroundTransparency = 1
            lbl.Text = "[" .. name .. "]"
            lbl.Font = Enum.Font.GothamBold
            lbl.TextSize = 10
            lbl.TextStrokeTransparency = 0.5
            local rarity = tool:GetAttribute("RarityName") or tool:GetAttribute("Rarity")
            lbl.TextColor3 = RARITY_COLORS[rarity] or VISUAL_COLOR
            lbl.TextXAlignment = Enum.TextXAlignment.Center
        end
    end
end

local function applyCleanESP(char)
    if not _G.ESP_Enabled then return end
    local plr = Players:GetPlayerFromCharacter(char)
    if not plr or plr == LocalPlayer then return end
    removeESP(char)

    local root = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not root or not hum then return end

    local bill = Instance.new("BillboardGui", root)
    bill.Name = "XPE_CleanESP"
    bill.Size = UDim2.new(0, 180, 0, 130)
    bill.StudsOffset = Vector3.new(0, -4.8, 0)
    bill.AlwaysOnTop = true
    bill.MaxDistance = MAX_DISTANCE

    local container = Instance.new("Frame", bill)
    container.Name = "EspContainer"
    container.Size = UDim2.new(1, 0, 1, 0)
    container.BackgroundTransparency = 1

    local layout = Instance.new("UIListLayout", container)
    layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
    layout.Padding = UDim.new(0, 2)

    -- اسم اللاعب
    local nameLabel = Instance.new("TextLabel", container)
    nameLabel.Size = UDim2.new(1, 0, 0, 14)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Text = plr.DisplayName ~= plr.Name and (plr.DisplayName .. " (@" .. plr.Name .. ")") or plr.Name
    nameLabel.TextColor3 = Color3.new(1, 1, 1)
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.TextSize = 11

    -- شريط الحياة
    local hpBg = Instance.new("Frame", container)
    hpBg.Size = UDim2.new(0.5, 0, 0, 3)
    hpBg.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    hpBg.BorderSizePixel = 0

    local hpFill = Instance.new("Frame", hpBg)
    hpFill.Size = UDim2.new(1, 0, 1, 0)
    hpFill.BackgroundColor3 = VISUAL_COLOR
    hpFill.BorderSizePixel = 0

    local function updateHP()
        if hum.Parent and hum.Health > 0 then
            hpFill.Size = UDim2.new(math.clamp(hum.Health / hum.MaxHealth, 0, 1), 0, 1, 0)
        else removeESP(char) end
    end
    hum.HealthChanged:Connect(updateHP)
    updateHP()

    -- الوميض المحيط (Glow)
    local hl = Instance.new("Highlight", char)
    hl.Name = "XPE_Glow"
    hl.OutlineColor = JOKER_PURPLE
    hl.OutlineTransparency = 0.2
    hl.FillColor = VISUAL_COLOR
    hl.FillTransparency = 0.92

    -- تحديث عرض جرد الأدوات
    updateInventoryESP(plr)
end

-- زر تشغيل وإطفاء الـ ESP من الواجهة
ESPToggleBtn.MouseButton1Click:Connect(function()
    _G.ESP_Enabled = not _G.ESP_Enabled
    if _G.ESP_Enabled then
        ESPToggleBtn.Text = "ESP: ON"
        ESPToggleBtn.BackgroundColor3 = Color3.fromRGB(0, 140, 60)
        for _, p in ipairs(Players:GetPlayers()) do
            if p.Character then applyCleanESP(p.Character) end
        end
    else
        ESPToggleBtn.Text = "ESP: OFF"
        ESPToggleBtn.BackgroundColor3 = Color3.fromRGB(80, 20, 20)
        for _, p in ipairs(Players:GetPlayers()) do
            if p.Character then removeESP(p.Character) end
        end
    end
end)

-- مراقبة مستمرة لتغير حقيبة الأدوات والأسلحة لدى اللاعبين بشكل فوري
local function setupInventoryListener(plr, char)
    if not plr or not char then return end
    
    char.ChildAdded:Connect(function(child)
        if child:IsA("Tool") and _G.ESP_Enabled then
            task.wait(0.05)
            updateInventoryESP(plr)
        end
    end)
    
    char.ChildRemoved:Connect(function(child)
        if child:IsA("Tool") and _G.ESP_Enabled then
            task.wait(0.05)
            updateInventoryESP(plr)
        end
    end)

    local bp = plr:WaitForChild("Backpack", 5)
    if bp then
        bp.ChildAdded:Connect(function() if _G.ESP_Enabled then task.wait(0.05); updateInventoryESP(plr) end end)
        bp.ChildRemoved:Connect(function() if _G.ESP_Enabled then task.wait(0.05); updateInventoryESP(plr) end end)
    end
end

local function onCharAdded(char)
    local p = Players:GetPlayerFromCharacter(char)
    if not p or p == LocalPlayer then return end
    task.delay(0.5, function()
        if char.Parent and _G.ESP_Enabled then 
            applyCleanESP(char)
            setupInventoryListener(p, char)
        end
    end)
end

for _, p in ipairs(Players:GetPlayers()) do
    if p ~= LocalPlayer then
        p.CharacterAdded:Connect(onCharAdded)
        if p.Character then 
            onCharAdded(p.Character)
            setupInventoryListener(p, p.Character)
        end
    end
end

Players.PlayerAdded:Connect(function(p)
    p.CharacterAdded:Connect(onCharAdded)
end)

Players.PlayerRemoving:Connect(function(p)
    if p.Character then removeESP(p.Character) end
end)

-- ملقم الفحص والنبض المستمر لضمان عدم سقوط الـ ESP
RunService.Heartbeat:Connect(function()
    if _G.ESP_Enabled then
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                local lChar = LocalPlayer.Character
                if lChar and lChar:FindFirstChild("HumanoidRootPart") then
                    local dist = (lChar.HumanoidRootPart.Position - p.Character.HumanoidRootPart.Position).Magnitude
                    if dist <= MAX_DISTANCE then
                        if not p.Character.HumanoidRootPart:FindFirstChild("XPE_CleanESP") then
                            applyCleanESP(p.Character)
                            setupInventoryListener(p, p.Character)
                        end
                    else
                        removeESP(p.Character)
                    end
                end
            end
        end
    end
end)

print("Royal XPE Premium Hub Mapped & Connected Successfully!")
