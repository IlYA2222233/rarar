-- RNS - Working AIM & ESP
-- Controls: Q (AIM) | B (ESP)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

-- Remove old GUI if exists
if player.PlayerGui:FindFirstChild("RNS_GUI") then
    player.PlayerGui.RNS_GUI:Destroy()
end

-- Create compact GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "RNS_GUI"
ScreenGui.ResetOnSpawn = false

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 140, 0, 70)
MainFrame.Position = UDim2.new(0, 10, 0, 10)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
MainFrame.BorderSizePixel = 0

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 6)
UICorner.Parent = MainFrame

-- Title
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 20)
Title.Position = UDim2.new(0, 0, 0, 0)
Title.BackgroundTransparency = 1
Title.TextColor3 = Color3.fromRGB(0, 255, 255)
Title.Text = "RNS V1"
Title.Font = Enum.Font.GothamBold
Title.TextSize = 14
Title.Parent = MainFrame

-- Status labels
local AimStatus = Instance.new("TextLabel")
AimStatus.Size = UDim2.new(0.45, -5, 0, 16)
AimStatus.Position = UDim2.new(0, 5, 0, 22)
AimStatus.BackgroundTransparency = 1
AimStatus.TextColor3 = Color3.fromRGB(255, 50, 50)
AimStatus.Text = "AIM: OFF"
AimStatus.Font = Enum.Font.Gotham
AimStatus.TextSize = 10
AimStatus.TextXAlignment = Enum.TextXAlignment.Left
AimStatus.Parent = MainFrame

local EspStatus = Instance.new("TextLabel")
EspStatus.Size = UDim2.new(0.45, -5, 0, 16)
EspStatus.Position = UDim2.new(0.55, 0, 0, 22)
EspStatus.BackgroundTransparency = 1
EspStatus.TextColor3 = Color3.fromRGB(255, 50, 50)
EspStatus.Text = "ESP: OFF"
EspStatus.Font = Enum.Font.Gotham
EspStatus.TextSize = 10
EspStatus.TextXAlignment = Enum.TextXAlignment.Left
EspStatus.Parent = MainFrame

-- Info text
local InfoText = Instance.new("TextLabel")
InfoText.Size = UDim2.new(1, -10, 0, 28)
InfoText.Position = UDim2.new(0, 5, 0, 40)
InfoText.BackgroundTransparency = 1
InfoText.TextColor3 = Color3.fromRGB(200, 200, 200)
InfoText.Text = "Q - AIM | B - ESP"
InfoText.Font = Enum.Font.Gotham
InfoText.TextSize = 10
InfoText.TextXAlignment = Enum.TextXAlignment.Left
InfoText.Parent = MainFrame

MainFrame.Parent = ScreenGui
ScreenGui.Parent = player.PlayerGui

-- Variables
local aimEnabled = false
local espEnabled = false
local aimConnection = nil
local espConnection = nil
local highlightedPlayers = {}

-- Find nearest player function
local function findNearestPlayer()
    local localCharacter = player.Character
    if not localCharacter then return nil end
    
    local localRoot = localCharacter:FindFirstChild("HumanoidRootPart")
    if not localRoot then return nil end
    
    local nearestPlayer = nil
    local shortestDistance = math.huge
    
    for _, otherPlayer in pairs(Players:GetPlayers()) do
        if otherPlayer ~= player and otherPlayer.Character then
            local targetCharacter = otherPlayer.Character
            local humanoid = targetCharacter:FindFirstChildOfClass("Humanoid")
            local targetRoot = targetCharacter:FindFirstChild("HumanoidRootPart")
            
            if humanoid and humanoid.Health > 0 and targetRoot then
                local distance = (localRoot.Position - targetRoot.Position).Magnitude
                if distance < shortestDistance and distance < 100 then
                    shortestDistance = distance
                    nearestPlayer = otherPlayer
                end
            end
        end
    end
    
    return nearestPlayer
end

-- AIM function
local function autoAim()
    if not aimEnabled then return end
    
    local nearestPlayer = findNearestPlayer()
    if nearestPlayer and nearestPlayer.Character then
        local targetHead = nearestPlayer.Character:FindFirstChild("Head")
        if targetHead then
            local currentCFrame = camera.CFrame
            local targetPosition = targetHead.Position
            
            -- Smooth aiming
            local direction = (targetPosition - currentCFrame.Position).Unit
            local smoothLookVector = currentCFrame.LookVector:Lerp(direction, 0.4)
            local newCFrame = CFrame.lookAt(currentCFrame.Position, currentCFrame.Position + smoothLookVector)
            
            camera.CFrame = newCFrame
        end
    end
end

-- ESP functions
local function createHighlight(targetPlayer)
    if highlightedPlayers[targetPlayer] then return end
    
    local character = targetPlayer.Character
    if not character then return end
    
    -- Wait for character to load
    if not character:FindFirstChild("HumanoidRootPart") then
        character:WaitForChild("HumanoidRootPart")
    end
    
    local highlight = Instance.new("Highlight")
    highlight.Name = "RNS_ESP"
    highlight.Adornee = character
    highlight.FillColor = Color3.fromRGB(255, 0, 0)
    highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
    highlight.FillTransparency = 0.6
    highlight.OutlineTransparency = 0
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Parent = character
    
    highlightedPlayers[targetPlayer] = highlight
end

local function removeHighlight(targetPlayer)
    if highlightedPlayers[targetPlayer] then
        highlightedPlayers[targetPlayer]:Destroy()
        highlightedPlayers[targetPlayer] = nil
    end
end

local function updateESP()
    if not espEnabled then return end
    
    local localCharacter = player.Character
    if not localCharacter then return end
    
    local localRoot = localCharacter:FindFirstChild("HumanoidRootPart")
    if not localRoot then return end
    
    for _, targetPlayer in pairs(Players:GetPlayers()) do
        if targetPlayer ~= player and targetPlayer.Character then
            local targetCharacter = targetPlayer.Character
            local humanoid = targetCharacter:FindFirstChildOfClass("Humanoid")
            local targetRoot = targetCharacter:FindFirstChild("HumanoidRootPart")
            
            if humanoid and humanoid.Health > 0 and targetRoot then
                local distance = (localRoot.Position - targetRoot.Position).Magnitude
                
                if distance <= 150 then
                    if not highlightedPlayers[targetPlayer] then
                        createHighlight(targetPlayer)
                    end
                else
                    removeHighlight(targetPlayer)
                end
            else
                removeHighlight(targetPlayer)
            end
        end
    end
end

-- Input handling
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    
    -- Q key for AIM
    if input.KeyCode == Enum.KeyCode.Q then
        aimEnabled = not aimEnabled
        
        if aimEnabled then
            AimStatus.Text = "AIM: ON"
            AimStatus.TextColor3 = Color3.fromRGB(50, 255, 50)
            
            -- Start aim loop
            if aimConnection then
                aimConnection:Disconnect()
            end
            aimConnection = RunService.RenderStepped:Connect(autoAim)
        else
            AimStatus.Text = "AIM: OFF"
            AimStatus.TextColor3 = Color3.fromRGB(255, 50, 50)
            
            -- Stop aim loop
            if aimConnection then
                aimConnection:Disconnect()
                aimConnection = nil
            end
        end
    end
    
    -- B key for ESP
    if input.KeyCode == Enum.KeyCode.B then
        espEnabled = not espEnabled
        
        if espEnabled then
            EspStatus.Text = "ESP: ON"
            EspStatus.TextColor3 = Color3.fromRGB(50, 255, 50)
            
            -- Start ESP loop
            if espConnection then
                espConnection:Disconnect()
            end
            espConnection = RunService.Heartbeat:Connect(updateESP)
            
            -- Initial ESP update
            updateESP()
        else
            EspStatus.Text = "ESP: OFF"
            EspStatus.TextColor3 = Color3.fromRGB(255, 50, 50)
            
            -- Stop ESP loop
            if espConnection then
                espConnection:Disconnect()
                espConnection = nil
            end
            
            -- Remove all highlights
            for targetPlayer, _ in pairs(highlightedPlayers) do
                removeHighlight(targetPlayer)
            end
            highlightedPlayers = {}
        end
    end
end)

-- Auto cleanup when player dies
local function onCharacterAdded(character)
    local humanoid = character:WaitForChild("Humanoid")
    humanoid.Died:Connect(function()
        -- Disable AIM
        if aimEnabled then
            aimEnabled = false
            AimStatus.Text = "AIM: OFF"
            AimStatus.TextColor3 = Color3.fromRGB(255, 50, 50)
            if aimConnection then
                aimConnection:Disconnect()
                aimConnection = nil
            end
        end
        
        -- Disable ESP
        if espEnabled then
            espEnabled = false
            EspStatus.Text = "ESP: OFF"
            EspStatus.TextColor3 = Color3.fromRGB(255, 50, 50)
            if espConnection then
                espConnection:Disconnect()
                espConnection = nil
            end
            
            for targetPlayer, _ in pairs(highlightedPlayers) do
                removeHighlight(targetPlayer)
            end
            highlightedPlayers = {}
        end
    end)
end

-- Setup character events
if player.Character then
    onCharacterAdded(player.Character)
end

player.CharacterAdded:Connect(onCharacterAdded)

-- Cleanup when GUI is destroyed
ScreenGui.Destroying:Connect(function()
    if aimConnection then
        aimConnection:Disconnect()
    end
    if espConnection then
        espConnection:Disconnect()
    end
    for targetPlayer, _ in pairs(highlightedPlayers) do
        removeHighlight(targetPlayer)
    end
end)

-- Success message
warn("RNS V1 Loaded Successfully!")
warn("Press Q to toggle AIM")
warn("Press B to toggle ESP")
