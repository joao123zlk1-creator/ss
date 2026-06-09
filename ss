lua
-- TP Position + TP Base Adversário (All Gears)
-- Teclas:
--   P = salvar posição atual
--   L = teleportar para posição salva
--   V = teleportar para a base do adversário no Duel (sem rollback)
-- Movimento suave com Lerp para evitar rollback/detecção

local player = game.Players.LocalPlayer
local userInput = game:GetService("UserInputService")
local runService = game:GetService("RunService")

-- Variáveis
local savedPosition = nil          -- posição salva pelo P
local opponent = nil               -- adversário no Duel
local teleporting = false          -- evita múltiplos TPs ao mesmo tempo

-- ========== TELEPORTE SUAVE (SEM ROLLBACK) ==========
local function smoothTeleport(targetCFrame)
    if teleporting then return end
    local char = player.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    
    teleporting = true
    local startCF = hrp.CFrame
    local duration = 0.15  -- segundos (rápido, mas não instantâneo)
    local startTime = tick()
    
    -- Opcional: desliga colisão para não travar
    local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
    if torso then torso.CanCollide = false end
    
    local connection
    connection = runService.RenderStepped:Connect(function()
        local elapsed = tick() - startTime
        local alpha = math.min(1, elapsed / duration)
        local newCF = startCF:Lerp(targetCFrame, alpha)
        hrp.CFrame = newCF
        if alpha >= 1 then
            if torso then torso.CanCollide = true end
            connection:Disconnect()
            teleporting = false
        end
    end)
end

-- ========== FUNÇÃO PARA ENCONTRAR ADVERSÁRIO NO DUEL ==========
local function findDuelOpponent()
    local myChar = player.Character
    if not myChar then return nil end
    local myHrp = myChar:FindFirstChild("HumanoidRootPart")
    if not myHrp then return nil end
    
    local closest = nil
    local minDist = math.huge
    
    for _, plr in ipairs(game.Players:GetPlayers()) do
        if plr ~= player and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
            local pos = plr.Character.HumanoidRootPart.Position
            local dist = (pos - myHrp.Position).magnitude
            -- No Duel, a arena é pequena (distância < 200)
            if dist < 200 and dist < minDist then
                minDist = dist
                closest = plr
            end
        end
    end
    return closest
end

-- Atualiza o oponente a cada 1 segundo (apenas quando necessário)
task.spawn(function()
    while true do
        opponent = findDuelOpponent()
        task.wait(1)
    end
end)

-- ========== BINDS (TECLAS DE ATALHO) ==========
userInput.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end  -- evita ativar enquanto digita no chat
    
    -- Tecla P: Salvar posição atual
    if input.KeyCode == Enum.KeyCode.P then
        local char = player.Character
        if char and char:FindFirstChild("HumanoidRootPart") then
            savedPosition = char.HumanoidRootPart.CFrame
            print("[✓] Posição salva em:", savedPosition.Position)
            -- feedback visual rápido
            local notif = Instance.new("TextLabel")
            notif.Text = "📍 Posição salva!"
            notif.Parent = game.CoreGui
            notif.Position = UDim2.new(0.5, -100, 0.8, 0)
            notif.Size = UDim2.new(0, 200, 0, 30)
            notif.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
            notif.TextColor3 = Color3.new(1,1,1)
            game:GetService("Debris"):AddItem(notif, 1)
        else
            print("[!] Não foi possível salvar – personagem não encontrado")
        end
    end
    
    -- Tecla L: Teleportar para posição salva
    if input.KeyCode == Enum.KeyCode.L then
        if savedPosition then
            smoothTeleport(savedPosition)
            print("[✓] Teleportando para posição salva")
            local notif = Instance.new("TextLabel")
            notif.Text = "📍 Teleportado!"
            notif.Parent = game.CoreGui
            notif.Position = UDim2.new(0.5, -100, 0.8, 0)
            notif.Size = UDim2.new(0, 200, 0, 30)
            notif.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
            notif.TextColor3 = Color3.new(1,1,1)
            game:GetService("Debris"):AddItem(notif, 1)
        else
            print("[!] Nenhuma posição salva. Use P primeiro.")
            local notif = Instance.new("TextLabel")
            notif.Text = "⚠️ Nenhuma posição salva! Use P."
            notif.Parent = game.CoreGui
            notif.Position = UDim2.new(0.5, -150, 0.8, 0)
            notif.Size = UDim2.new(0, 300, 0, 30)
            notif.BackgroundColor3 = Color3.fromRGB(150, 0, 0)
            notif.TextColor3 = Color3.new(1,1,1)
            game:GetService("Debris"):AddItem(notif, 1.5)
        end
    end
    
    -- Tecla V: Teleportar para base do adversário no Duel
    if input.KeyCode == Enum.KeyCode.V then
        if opponent and opponent.Character and opponent.Character:FindFirstChild("HumanoidRootPart") then
            local targetCF = opponent.Character.HumanoidRootPart.CFrame
            smoothTeleport(targetCF)
            print("[✓] Teleportado para base de " .. opponent.Name)
            local notif = Instance.new("TextLabel")
            notif.Text = "⚔️ TP para " .. opponent.Name
            notif.Parent = game.CoreGui
            notif.Position = UDim2.new(0.5, -150, 0.8, 0)
            notif.Size = UDim2.new(0, 300, 0, 30)
            notif.BackgroundColor3 = Color3.fromRGB(0, 100, 200)
            notif.TextColor3 = Color3.new(1,1,1)
            game:GetService("Debris"):AddItem(notif, 1)
        else
            print("[!] Nenhum adversário encontrado (ou você não está no Duel?)")
            local notif = Instance.new("TextLabel")
            notif.Text = "⚠️ Nenhum oponente no Duel!"
            notif.Parent = game.CoreGui
            notif.Position = UDim2.new(0.5, -150, 0.8, 0)
            notif.Size = UDim2.new(0, 300, 0, 30)
            notif.BackgroundColor3 = Color3.fromRGB(150, 0, 0)
            notif.TextColor3 = Color3.new(1,1,1)
            game:GetService("Debris"):AddItem(notif, 1.5)
        end
    end
end)

print("✅ Script carregado!")
print("   P = salvar posição atual")
print("   L = teleportar para posição salva")
print("   V = teleportar para base do adversário (Duel)")
