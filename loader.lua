-- FTAP-hub-Qwen3.7/loader.lua
-- Desenvolvido por Qwen3.7 para o Desafio FTAP Hub

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService") -- Para futuras expansões, se permitido
local RunService = game:GetService("RunService")

local HUB_NAME = "FTAP-hub-Qwen3.7"
local LOADER_ID = "rbxassetid://12434169015"

-- Proteção contra duplicados
if CoreGui:FindFirstChild(HUB_NAME) then
    CoreGui[HUB_NAME]:Destroy()
end

-- Função de Splash Screen
local function showSplash(callback)
    local splash = Instance.new("ScreenGui")
    splash.Name = HUB_NAME .. "_Splash"
    splash.ResetOnSpawn = false
    splash.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 1, 0)
    frame.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
    frame.Parent = splash
    
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0.5, 0)
    title.Position = UDim2.new(0, 0, 0.3, 0)
    title.BackgroundTransparency = 1
    title.Text = "made by"
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 24
    title.Parent = frame
    
    local author = Instance.new("TextLabel")
    author.Size = UDim2.new(1, 0, 0.5, 0)
    author.Position = UDim2.new(0, 0, 0.5, 0)
    author.BackgroundTransparency = 1
    author.Text = "giselecorreglian"
    author.TextColor3 = Color3.fromRGB(138, 43, 226) -- Roxo solicitado
    author.Font = Enum.Font.GothamBlack
    author.TextSize = 32
    author.Parent = frame
    
    splash.Parent = CoreGui
    
    -- Animação simples de fade out
    task.wait(1.5)
    for i = 1, 10 do
        frame.BackgroundTransparency = i / 10
        title.TextTransparency = i / 10
        author.TextTransparency = i / 10
        task.wait(0.05)
    end
    
    splash:Destroy()
    callback()
end

-- Carregamento do Hub Principal
local function loadHub()
    -- Aqui simulamos o require/loadstring do hub.lua
    -- Em um cenário real de arquivo único, o conteúdo de hub.lua estaria aqui.
    -- Para este desafio, assumimos que o usuário executará o hub.lua após o loader
    -- ou injetaremos o código diretamente.
    
    local success, result = pcall(function()
        -- Tenta carregar do repositório global se disponível, senão espera o usuário injetar
        if getgenv and getgenv().FTAP_Hub_Source then
            return loadstring(getgenv().FTAP_Hub_Source)()
        else
            -- Fallback: O usuário deve executar o hub.lua manualmente ou o loader contém o código
            error("Por favor, execute o hub.lua agora.")
        end
    end)
    
    if not success then
        warn("[Loader] Hub não encontrado automaticamente. Certifique-se de que hub.lua foi carregado.")
    end
end

-- Iniciar
showSplash(loadHub)
