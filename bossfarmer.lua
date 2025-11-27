local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
   Name = "Boss Farmer V1.2",
   LoadingTitle = "Carregando...",
   LoadingSubtitle = "by Yois",
   ConfigurationSaving = {Enabled = true, FolderName = "UniversalFarm", FileName = "Config"},
   KeySystem = false
})

local MainTab = Window:CreateTab("Farm", 4483362458)
local InfoTab = Window:CreateTab("Info", 4483362458)

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local VirtualInputManager = game:GetService("VirtualInputManager")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local lp = Players.LocalPlayer
local enemies = Workspace.Enemies
_G.AutoFarm = false
_G.Height = 10
_G.EmergencyUnfreeze = false
_G.TargetNPCName = "Heian Era Sukuna"

MainTab:CreateInput({
    Name = "Nome do NPC (exato)",
    PlaceholderText = "Heian Era Sukuna",
    RemoveTextAfterFocusLost = false,
    Flag = "NPCNameInput",
    Callback = function(text)
        _G.TargetNPCName = text
        Rayfield:Notify({Title="NPC Alterado",Content="Farmando: "..text,Duration=4})
    end
})

MainTab:CreateButton({
    Name = "Tabela de Bosses",
    Callback = function()
        local bossList = {}
        for _, obj in pairs(enemies:GetChildren()) do
            if obj:IsA("Model") and obj:FindFirstChild("Humanoid") then
                table.insert(bossList, obj.Name)
            end
        end
        
        if #bossList == 0 then
            Rayfield:Notify({Title="Tabela de Bosses",Content="Nenhum boss encontrado no momento.",Duration=8})
        else
            local listText = "Bosses no servidor:\n\n"
            for i, name in ipairs(bossList) do
                listText = listText .. i .. ". " .. name .. "\n"
            end
            Rayfield:Notify({
                Title = "Tabela de Bosses ("..#bossList.." encontrados)",
                Content = listText,
                Duration = 15
            })
        end
    end
})

local function getTargetNPC()
    return enemies:FindFirstChild(_G.TargetNPCName)
end

local AutoFarmPart = nil
local lookConnection

local function createPart()
    if AutoFarmPart then AutoFarmPart:Destroy() end
    AutoFarmPart = Instance.new("Part")
    AutoFarmPart.Name = "AutoFarmPart"
    AutoFarmPart.Size = Vector3.new(5,0.2,5)
    AutoFarmPart.Material = Enum.Material.Neon
    AutoFarmPart.Color = Color3.fromRGB(0,255,255)
    AutoFarmPart.Anchored = true
    AutoFarmPart.CanCollide = false
    AutoFarmPart.Transparency = 0.5
    AutoFarmPart.Parent = Workspace
end

local function spam()
    local keys = {Enum.KeyCode.Z,Enum.KeyCode.X,Enum.KeyCode.C,Enum.KeyCode.V,Enum.KeyCode.Y,Enum.KeyCode.U,Enum.KeyCode.J,Enum.KeyCode.K}
    for i = 1,10 do
        for _,k in pairs(keys) do
            VirtualInputManager:SendKeyEvent(true,k,false,game)
            task.wait(0.011)
            VirtualInputManager:SendKeyEvent(false,k,false,game)
        end
    end
end

local function forceLookDown()
    if lookConnection then lookConnection:Disconnect() end
    lookConnection = RunService.Heartbeat:Connect(function()
        if not _G.AutoFarm or _G.EmergencyUnfreeze or not lp.Character then return end
        local hrp = lp.Character:FindFirstChild("HumanoidRootPart")
        local target = getTargetNPC()
        if hrp and target and target:FindFirstChild("Head") then
            hrp.CFrame = CFrame.lookAt(hrp.Position, target.Head.Position)
        end
    end)
end

local function startQuickUnfreezeLoop()
    task.spawn(function()
        while _G.AutoFarm do
            task.wait(1.5)
            if not _G.AutoFarm or _G.EmergencyUnfreeze then continue end
            local hrp = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
            local hum = lp.Character and lp.Character:FindFirstChild("Humanoid")
            if hrp and hum then
                hrp.Anchored = false
                hum.PlatformStand = false
                task.wait(0.0005)
                if _G.AutoFarm and AutoFarmPart and not _G.EmergencyUnfreeze then
                    hrp.CFrame = AutoFarmPart.CFrame
                    hrp.Anchored = true
                    hum.PlatformStand = true
                end
            end
        end
    end)
end

local function lockToPart()
    if not AutoFarmPart or not lp.Character or _G.EmergencyUnfreeze then return end
    local hrp = lp.Character:FindFirstChild("HumanoidRootPart")
    local hum = lp.Character:FindFirstChild("Humanoid")
    if hrp and hum then
        hrp.CFrame = AutoFarmPart.CFrame
        hrp.Anchored = true
        hum.PlatformStand = true
    end
end

local function updatePart()
    local target = getTargetNPC()
    if target and target:FindFirstChild("Humanoid") and target.Humanoid.Health > 0 then
        local head = target:FindFirstChild("Head") or target:FindFirstChild("HumanoidRootPart")
        if head then
            AutoFarmPart.CFrame = CFrame.new(head.Position + Vector3.new(0, _G.Height, 0))
        end
    end
end

local function farmLoop()
    createPart()
    forceLookDown()
    startQuickUnfreezeLoop()

    while _G.AutoFarm do
        local target = getTargetNPC()
        if not target or not target:FindFirstChild("Humanoid") or target.Humanoid.Health <= 0 then
            if AutoFarmPart then AutoFarmPart:Destroy() AutoFarmPart = nil end
            task.wait(1.5)
        else
            if not AutoFarmPart then createPart() end
            updatePart()
            if not _G.EmergencyUnfreeze then
                lockToPart()
            end
            spam()
        end
        task.wait(0.13)
    end

    if AutoFarmPart then AutoFarmPart:Destroy() end
    if lookConnection then lookConnection:Disconnect() end
end

MainTab:CreateToggle({
    Name = "Auto Farm (NPC do Input)",
    CurrentValue = false,
    Flag = "FarmToggle",
    Callback = function(v)
        _G.AutoFarm = v
        if v then task.spawn(farmLoop) end
    end
})

MainTab:CreateSlider({
    Name = "Altura acima da cabeça",
    Range = {8,60},
    Increment = 1,
    Suffix = " studs",
    CurrentValue = 10,
    Flag = "Height",
    Callback = function(v) _G.Height = v end
})

MainTab:CreateButton({
    Name = "Setar Posição Manual",
    Callback = function()
        if lp.Character and lp.Character:FindFirstChild("HumanoidRootPart") then
            createPart()
            AutoFarmPart.CFrame = lp.Character.HumanoidRootPart.CFrame
            Rayfield:Notify({Title="Setado",Content="Part criada na sua posição!",Duration=3})
        end
    end
})

MainTab:CreateToggle({
    Name = "Emergency Unfreeze (Tecla T)",
    CurrentValue = false,
    Flag = "Emergency",
    Callback = function(v)
        _G.EmergencyUnfreeze = v
        if lp.Character then
            local hrp = lp.Character:FindFirstChild("HumanoidRootPart")
            local hum = lp.Character:FindFirstChild("Humanoid")
            if v then
                if hrp then hrp.Anchored = false end
                if hum then hum.PlatformStand = false end
            else
                if _G.AutoFarm and AutoFarmPart and hrp then
                    hrp.CFrame = AutoFarmPart.CFrame
                    hrp.Anchored = true
                    hum.PlatformStand = true
                end
            end
        end
    end
})

UserInputService.InputBegan:Connect(function(i)
    if i.KeyCode == Enum.KeyCode.T then
        local flag = Rayfield.Flags["Emergency"]
        flag:Set(not flag.CurrentValue)
    end
end)

local status = MainTab:CreateParagraph({Title="Status",Content="Desligado"})
task.spawn(function()
    while task.wait(0.6) do
        local t = getTargetNPC()
        local txt = _G.AutoFarm and (t and t:FindFirstChild("Humanoid") and t.Humanoid.Health > 0 and ("FARM: ".._G.TargetNPCName) or "NPC morto / não encontrado") or "Desligado"
        status:Set({Title="Status",Content=txt})
    end
end)

lp.CharacterAdded:Connect(function()
    task.wait(3)
    if _G.AutoFarm then task.spawn(farmLoop) end
end)

InfoTab:CreateParagraph({Title="v1.2",Content="FARMA O BOSS QUE VOCE SELECIONOU\nFeito por yois.\nScript gratuito."})

Rayfield:LoadConfiguration()