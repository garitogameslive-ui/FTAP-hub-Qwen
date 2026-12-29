-- FTAP-hub-Qwen3.7/hub.lua
-- Desenvolvido por Qwen3.7
-- Compatível com Mobile, Tablet e PC

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")

local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

-- Configurações Globais
local HUB_NAME = "FTAP-hub-Qwen3.7"
local ICON_ID = "rbxassetid://12434169015"
local SAVE_KEY = "FTAP_Qwen3.7_Config"

-- Estado da Hub
local IsOpen = true
local Settings = {
    Theme = {
        Main = Color3.fromRGB(30, 30, 30),
        Accent = Color3.fromRGB(138, 43, 226), -- Roxo Gisele
        Text = Color3.fromRGB(255, 255, 255)
    },
    ESPEnabled = false,
    FlySpeed = 50,
    GrabForce = 5000
}

-- Utilitários
local function Create(instanceType, properties)
    local obj = Instance.new(instanceType)
    for k, v in pairs(properties) do
        if k ~= "Parent" then
            obj[k] = v
        end
    end
    if properties.Parent then obj.Parent = properties.Parent end
    return obj
end

local function Dragify(Frame)
    local dragging, dragInput, dragStart, startPos
    local function update(input)
        local delta = input.Position - dragStart
        Frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
    Frame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = Frame.Position
            
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    Frame.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            update(input)
        end
    end)
end

-- Sistema de Notificações (Toasts)
local NotificationContainer = Create("ScreenGui", {Name = HUB_NAME.."_Notifs", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = CoreGui})
local function Notify(title, message)
    local toast = Create("Frame", {
        Size = UDim2.new(0, 300, 0, 60),
        Position = UDim2.new(1, -320, 1, -80),
        BackgroundColor3 = Color3.fromRGB(40, 40, 40),
        BorderSizePixel = 0,
        Parent = NotificationContainer
    })
    
    Create("UICorner", {CornerRadius = UDim.new(0, 8), Parent = toast})
    Create("UIStroke", {Color = Settings.Theme.Accent, Thickness = 2, Parent = toast})
    
    local titleLabel = Create("TextLabel", {
        Size = UDim2.new(1, -20, 0.5, 0),
        Position = UDim2.new(0, 10, 0, 5),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = Settings.Theme.Accent,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = toast
    })
    
    local msgLabel = Create("TextLabel", {
        Size = UDim2.new(1, -20, 0.5, 0),
        Position = UDim2.new(0, 10, 0.5, 0),
        BackgroundTransparency = 1,
        Text = message,
        TextColor3 = Color3.fromRGB(200, 200, 200),
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = toast
    })
    
    TweenService:Create(toast, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {Position = UDim2.new(1, -320, 1, -80)}):Play()
    task.wait(3)
    TweenService:Create(toast, TweenInfo.new(0.5, Enum.EasingStyle.Quart, Enum.EasingDirection.In), {Position = UDim2.new(1, 10, 1, -80)}):Play()
    task.wait(0.5)
    toast:Destroy()
end

-- Persistência JSON
local function SaveSettings()
    local success, encoded = pcall(HttpService.JSONEncode, HttpService, Settings)
    if success then
        writefile(SAVE_KEY, encoded)
    end
end

local function LoadSettings()
    if isfile(SAVE_KEY) then
        local success, decoded = pcall(HttpService.JSONDecode, HttpService, readfile(SAVE_KEY))
        if success then
            -- Merge simples para evitar erros de versão
            for k, v in pairs(decoded) do
                if type(Settings[k]) == "table" then
                    for k2, v2 in pairs(v) do
                        Settings[k][k2] = v2
                    end
                else
                    Settings[k] = v
                end
            end
        end
    end
end

LoadSettings()

-- Construção da Interface Principal
local HubGui = Create("ScreenGui", {Name = HUB_NAME, ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = CoreGui})

-- Janela Principal
local MainFrame = Create("Frame", {
    Name = "MainFrame",
    Size = UDim2.new(0, 600, 0, 400),
    Position = UDim2.new(0.5, -300, 0.5, -200),
    BackgroundColor3 = Settings.Theme.Main,
    BorderSizePixel = 0,
    Parent = HubGui
})
Create("UICorner", {CornerRadius = UDim.new(0, 12), Parent = MainFrame})
Create("UIStroke", {Color = Settings.Theme.Accent, Thickness = 1, Parent = MainFrame})
Dragify(MainFrame)

-- Header
local Header = Create("Frame", {
    Size = UDim2.new(1, 0, 0, 40),
    BackgroundColor3 = Color3.fromRGB(20, 20, 20),
    Parent = MainFrame
})
Create("UICorner", {CornerRadius = UDim.new(0, 12), ApplyTopCurve = true, Parent = Header}) -- Simplificado para UICorner padrão

local Icon = Create("ImageLabel", {
    Size = UDim2.new(0, 30, 0, 30),
    Position = UDim2.new(0, 10, 0, 5),
    Image = ICON_ID,
    BackgroundTransparency = 1,
    Parent = Header
})

local Title = Create("TextLabel", {
    Size = UDim2.new(1, -60, 1, 0),
    Position = UDim2.new(0, 50, 0, 0),
    BackgroundTransparency = 1,
    Text = "FTAP Hub [Qwen3.7]",
    TextColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.GothamBold,
    TextSize = 16,
    TextXAlignment = Enum.TextXAlignment.Left,
    Parent = Header
})

-- Botão Minimizar (Bolinha)
local MinBtn = Create("ImageButton", {
    Name = "MinBtn",
    Size = UDim2.new(0, 15, 0, 15),
    Position = UDim2.new(1, -25, 0, 12),
    Image = ICON_ID, -- Usando o ID solicitado como ícone da bolinha também
    BackgroundColor3 = Color3.fromRGB(255, 50, 50),
    BorderSizePixel = 0,
    Parent = Header
})
Create("UICorner", {CornerRadius = UDim.new(1, 0), Parent = MinBtn})

-- Conteúdo e Abas
local TabContainer = Create("Frame", {
    Size = UDim2.new(0, 150, 1, -40),
    Position = UDim2.new(0, 0, 0, 40),
    BackgroundColor3 = Color3.fromRGB(25, 25, 25),
    Parent = MainFrame
})

local ContentContainer = Create("Frame", {
    Size = UDim2.new(1, -150, 1, -40),
    Position = UDim2.new(0, 150, 0, 40),
    BackgroundTransparency = 1,
    Parent = MainFrame
})

local TabLayout = Create("UIListLayout", {Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder, Parent = TabContainer})
local ContentLayout = Create("UIPageLayout", {Parent = ContentContainer})

-- Função para criar abas
local Tabs = {}
local function AddTab(name)
    local btn = Create("TextButton", {
        Size = UDim2.new(1, -10, 0, 30),
        Position = UDim2.new(0, 5, 0, 0),
        BackgroundColor3 = Color3.fromRGB(40, 40, 40),
        Text = name,
        TextColor3 = Color3.fromRGB(200, 200, 200),
        Font = Enum.Font.Gotham,
        TextSize = 14,
        AutoButtonColor = false,
        Parent = TabContainer
    })
    Create("UICorner", {CornerRadius = UDim.new(0, 4), Parent = btn})
    
    local page = Create("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        CanvasSize = UDim2.new(0, 0, 0, 800),
        ScrollBarThickness = 4,
        Parent = ContentContainer
    })
    Create("UIListLayout", {Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder, Parent = page})
    Create("UIPadding", {PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), PaddingTop = UDim.new(0, 10), Parent = page})
    
    btn.MouseButton1Click:Connect(function()
        ContentLayout:JumpTo(page)
        for _, t in pairs(Tabs) do t.btn.BackgroundColor3 = Color3.fromRGB(40, 40, 40) end
        btn.BackgroundColor3 = Settings.Theme.Accent
    end)
    
    table.insert(Tabs, {btn = btn, page = page})
    return page
end

-- Criar Abas
local TabPlayer = AddTab("Player")
local TabPhysics = AddTab("Física / Grab")
local TabESP = AddTab("ESP")
local TabTeleport = AddTab("Teleporte")
local TabSystem = AddTab("Sistema")

-- Componentes de UI Reutilizáveis
local function CreateToggle(parent, text, default, callback)
    local container = Create("Frame", {Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, LayoutOrder = #parent:GetChildren(), Parent = parent})
    local label = Create("TextLabel", {Size = UDim2.new(1, -40, 1, 0), BackgroundTransparency = 1, Text = text, TextColor3 = Color3.fromRGB(255,255,255), Font = Enum.Font.Gotham, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left, Parent = container})
    local toggleBtn = Create("TextButton", {Size = UDim2.new(0, 30, 0, 15), Position = UDim2.new(1, -35, 0.5, -7.5), BackgroundColor3 = default and Settings.Theme.Accent or Color3.fromRGB(100,100,100), Text = "", Parent = container})
    Create("UICorner", {CornerRadius = UDim.new(1, 0), Parent = toggleBtn})
    
    local state = default
    toggleBtn.MouseButton1Click:Connect(function()
        state = not state
        toggleBtn.BackgroundColor3 = state and Settings.Theme.Accent or Color3.fromRGB(100,100,100)
        callback(state)
        SaveSettings()
    end)
    return state
end

local function CreateSlider(parent, text, min, max, default, callback)
    local container = Create("Frame", {Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, LayoutOrder = #parent:GetChildren(), Parent = parent})
    Create("TextLabel", {Size = UDim2.new(1, 0, 0.5, 0), BackgroundTransparency = 1, Text = text, TextColor3 = Color3.fromRGB(255,255,255), Font = Enum.Font.Gotham, TextSize = 14, TextXAlignment = Enum.TextXAlignment.Left, Parent = container})
    
    local sliderBg = Create("Frame", {Size = UDim2.new(1, 0, 0.5, 0), Position = UDim2.new(0, 0, 0.5, 0), BackgroundColor3 = Color3.fromRGB(50,50,50), Parent = container})
    Create("UICorner", {CornerRadius = UDim.new(0, 4), Parent = sliderBg})
    
    local sliderFill = Create("Frame", {Size = UDim2.new((default-min)/(max-min), 0, 1, 0), BackgroundColor3 = Settings.Theme.Accent, Parent = sliderBg})
    Create("UICorner", {CornerRadius = UDim.new(0, 4), Parent = sliderFill})
    
    local valLabel = Create("TextLabel", {Size = UDim2.new(0, 50, 1, 0), Position = UDim2.new(1, -50, 0, 0), BackgroundTransparency = 1, Text = tostring(default), TextColor3 = Color3.fromRGB(255,255,255), Font = Enum.Font.GothamBold, TextSize = 12, Parent = sliderBg})
    
    local dragging = false
    sliderBg.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local xPos = math.clamp((input.Position.X - sliderBg.AbsolutePosition.X) / sliderBg.AbsoluteSize.X, 0, 1)
            local value = math.floor(min + (max - min) * xPos)
            sliderFill.Size = UDim2.new(xPos, 0, 1, 0)
            valLabel.Text = tostring(value)
            callback(value)
        end
    end)
end

local function CreateButton(parent, text, callback)
    local btn = Create("TextButton", {Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = Color3.fromRGB(50,50,50), Text = text, TextColor3 = Color3.fromRGB(255,255,255), Font = Enum.Font.GothamBold, TextSize = 14, AutoButtonColor = false, LayoutOrder = #parent:GetChildren(), Parent = parent})
    Create("UICorner", {CornerRadius = UDim.new(0, 4), Parent = btn})
    btn.MouseButton1Click:Connect(function()
        btn.BackgroundColor3 = Settings.Theme.Accent
        task.wait(0.1)
        btn.BackgroundColor3 = Color3.fromRGB(50,50,50)
        callback()
    end)
end

-- ================= LÓGICA DAS ABAS =================

-- 1. Player
do
    CreateToggle(TabPlayer, "WalkSpeed Infinito", false, function(state)
        LocalPlayer.Character.Humanoid.WalkSpeed = state and 100 or 16
    end)
    CreateToggle(TabPlayer, "JumpPower Alto", false, function(state)
        LocalPlayer.Character.Humanoid.JumpPower = state and 100 or 50
    end)
    CreateButton(TabPlayer, "Reset Character", function()
        LocalPlayer.Character:BreakJoints()
    end)
end

-- 2. Física / Grab (FTAP Core)
local GrabPart = nil
local Weld = nil
do
    CreateSlider(TabPhysics, "Força do Grab", 1000, 10000, Settings.GrabForce, function(val)
        Settings.GrabForce = val
        SaveSettings()
    end)
    
    CreateToggle(TabPhysics, "Ativar Grab (Segurar E)", false, function(state)
        if state then
            Notify("Grab", "Segure 'E' para pegar objetos próximos.")
        end
    end)
    
    -- Lógica de Grab simples
    UserInputService.InputBegan:Connect(function(input)
        if input.KeyCode == Enum.KeyCode.E then
            -- Encontrar parte mais próxima
            local char = LocalPlayer.Character
            if char and char:FindFirstChild("HumanoidRootPart") then
                local root = char.HumanoidRootPart
                local closest, dist = nil, 10
                for _, v in ipairs(Workspace:GetDescendants()) do
                    if v:IsA("BasePart") and v.CanCollide and not v.Anchored and v ~= root then
                        local d = (root.Position - v.Position).Magnitude
                        if d < dist then
                            dist = d
                            closest = v
                        end
                    end
                end
                
                if closest then
                    GrabPart = closest
                    Weld = Instance.new("WeldConstraint")
                    Weld.Part0 = root
                    Weld.Part1 = GrabPart
                    Weld.Parent = root
                    -- Aplicar força visual ou física aqui se desejar
                end
            end
        end
    end)
    
    UserInputService.InputEnded:Connect(function(input)
        if input.KeyCode == Enum.KeyCode.E and Weld then
            Weld:Destroy()
            Weld = nil
            GrabPart = nil
        end
    end)
end

-- 3. ESP
local ESPFolder = Instance.new("Folder", CoreGui)
ESPFolder.Name = "FTAP_ESP"
do
    CreateToggle(TabESP, "Ativar ESP", Settings.ESPEnabled, function(state)
        Settings.ESPEnabled = state
        SaveSettings()
        if state then
            Notify("ESP", "ESP Ativado")
        else
            Notify("ESP", "ESP Desativado")
            for _, child in ipairs(ESPFolder:GetChildren()) do child:Destroy() end
        end
    end)
    
    -- Loop ESP
    RunService.RenderStepped:Connect(function()
        if not Settings.ESPEnabled then return end
        
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("Head") then
                local head = player.Character.Head
                local espBox = ESPFolder:FindFirstChild(player.Name)
                
                if not espBox then
                    espBox = Create("BillboardGui", {
                        Name = player.Name,
                        Adornee = head,
                        Size = UDim2.new(0, 100, 0, 150),
                        StudsOffset = Vector3.new(0, 2, 0),
                        Parent = ESPFolder
                    })
                    Create("Frame", {Size = UDim2.new(1,0,1,0), BackgroundTransparency = 1, BorderSizePixel = 2, BorderColor3 = Settings.Theme.Accent, Parent = espBox})
                    Create("TextLabel", {Size = UDim2.new(1,0,0,20), Position = UDim2.new(0,0,1,0), BackgroundTransparency = 1, Text = player.Name, TextColor3 = Color3.fromRGB(255,255,255), Font = Enum.Font.GothamBold, TextSize = 14, Parent = espBox})
                end
            else
                local espBox = ESPFolder:FindFirstChild(player.Name)
                if espBox then espBox:Destroy() end
            end
        end
    end)
end

-- 4. Teleporte
do
    CreateButton(TabTeleport, "Teleportar para Mapa Centro", function()
        local char = LocalPlayer.Character
        if char and char:FindFirstChild("HumanoidRootPart") then
            char.HumanoidRootPart.CFrame = CFrame.new(0, 50, 0)
            Notify("Teleporte", "Viajado para o centro.")
        end
    end)
    
    CreateButton(TabTeleport, "Teleportar para Jogador Aleatório", function()
        local plrs = Players:GetPlayers()
        if #plrs > 1 then
            local target = plrs[math.random(1, #plrs)]
            if target ~= LocalPlayer and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
                LocalPlayer.Character.HumanoidRootPart.CFrame = target.Character.HumanoidRootPart.CFrame + Vector3.new(0, 5, 0)
                Notify("Teleporte", "Teleportado para " .. target.Name)
            end
        else
            Notify("Erro", "Nenhum outro jogador encontrado.")
        end
    end)
end

-- 5. Sistema
do
    CreateButton(TabSystem, "Salvar Configurações", function()
        SaveSettings()
        Notify("Sistema", "Configurações salvas com sucesso!")
    end)
    
    CreateButton(TabSystem, "Restaurar Padrões", function()
        Settings = {
            Theme = {Main = Color3.fromRGB(30, 30, 30), Accent = Color3.fromRGB(138, 43, 226), Text = Color3.fromRGB(255, 255, 255)},
            ESPEnabled = false,
            FlySpeed = 50,
            GrabForce = 5000
        }
        SaveSettings()
        Notify("Sistema", "Configurações restauradas.")
        -- Recarregar UI seria ideal, mas para simplificar, apenas salvamos
    end)
    
    Create("TextLabel", {
        Size = UDim2.new(1, 0, 0, 20),
        Position = UDim2.new(0, 0, 1, -20),
        BackgroundTransparency = 1,
        Text = "FTAP-hub-Qwen3.7 | Made by giselecorreglian",
        TextColor3 = Color3.fromRGB(100, 100, 100),
        Font = Enum.Font.Gotham,
        TextSize = 10,
        Parent = MainFrame
    })
end

-- Controle de Visibilidade (F8 e Minimizar)
local function ToggleHub()
    IsOpen = not IsOpen
    MainFrame.Visible = IsOpen
end

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if not gameProcessed and input.KeyCode == Enum.KeyCode.F8 then
        ToggleHub()
    end
end)

MinBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
    -- Criar botão flutuante para reabrir
    local floatBtn = Create("ImageButton", {
        Name = "FloatBtn",
        Size = UDim2.new(0, 40, 0, 40),
        Position = UDim2.new(0.5, -20, 0.5, -20),
        Image = ICON_ID,
        BackgroundColor3 = Settings.Theme.Accent,
        BorderSizePixel = 0,
        Parent = HubGui
    })
    Create("UICorner", {CornerRadius = UDim.new(1, 0), Parent = floatBtn})
    Dragify(floatBtn)
    
    floatBtn.MouseButton1Click:Connect(function()
        MainFrame.Visible = true
        floatBtn:Destroy()
    end)
end)

Notify("Sucesso", "FTAP Hub Qwen3.7 Iniciada!")
