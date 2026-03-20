--// Services
local RunService = cloneref(game:GetService("RunService"))
local Workspace = cloneref(game:GetService("Workspace"))
local Players = cloneref(game:GetService("Players"))
local ReplicatedStorage = cloneref(game:GetService("ReplicatedStorage"))

--// Player
local LocalPlayer = Players.LocalPlayer

--// UI refs
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local PowerScreenGui = PlayerGui:WaitForChild("Power")
local BarFrame = PowerScreenGui:WaitForChild("BarFrame")
local TopFrame = BarFrame:WaitForChild("TopFrame")
local PowerTextFrame = TopFrame:WaitForChild("PowerTextFrame")
local PowerText = PowerTextFrame:WaitForChild("PowerText")

local ArrowsFolder = Workspace:WaitForChild("ArrowsFolder")

--// Predictor Parts
local predictor = Instance.new("Part")
predictor.Size = Vector3.new(2, 0.5, 1)
predictor.Color = Color3.fromRGB(9, 190, 39)
predictor.Anchored = true
predictor.Transparency = 1
predictor.Name = "Predictor"
predictor.Parent = Workspace

local line = Instance.new("Part")
line.Size = Vector3.new(0.5, 0.5, 0.5)
line.Color = Color3.fromRGB(255, 0, 0)
line.Anchored = true
line.Transparency = 1
line.Name = "Line"
line.Parent = Workspace

--// Power Data
local data = {
    ["Power 1"] = 0.846,
    ["Power 2"] = 1.2449,
    ["Power 3"] = 1.628,
    ["Power 4"] = 2.04,
    ["Power 5"] = 2.403,
    ["Power 6"] = 2.77,
    ["Power 7"] = 3.152,
    ["Power 8"] = 3.534,
    ["Power 9"] = 3.916,
    ["Power 10"] = 4.298,
}

--// States
local Enabled = false
local Multiplier = 1
local MessageToSend = ""

--// Rayfield UI
local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()

local Window = Rayfield:CreateWindow({
    Name = "Tarun's Script 🔥",
    LoadingTitle = "Tarun's Script",
    LoadingSubtitle = "by Tarun",
    ConfigurationSaving = {
        Enabled = false
    }
})

local Tab = Window:CreateTab("Main", 4483362458)

--// Toggle
Tab:CreateToggle({
    Name = "Enable Predictor",
    CurrentValue = false,
    Callback = function(Value)
        Enabled = Value
        predictor.Transparency = Value and 0 or 1
        line.Transparency = Value and 0 or 1
    end,
})

--// Multiplier Slider
Tab:CreateSlider({
    Name = "Power Multiplier",
    Range = {0.5, 2},
    Increment = 0.01,
    CurrentValue = 1,
    Callback = function(Value)
        Multiplier = Value
    end,
})

--// Global Message Input
Tab:CreateInput({
    Name = "Global Message",
    PlaceholderText = "Type message...",
    RemoveTextAfterFocusLost = false,
    Callback = function(Text)
        MessageToSend = Text
    end,
})

--// Send Button
Tab:CreateButton({
    Name = "Send Global Message",
    Callback = function()
        if MessageToSend == "" then return end

        local ChatEvents = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
        if ChatEvents then
            local Remote = ChatEvents:FindFirstChild("SayMessageRequest")
            if Remote then
                Remote:FireServer(MessageToSend, "All")
            else
                warn("SayMessageRequest not found")
            end
        else
            warn("Chat system not found")
        end
    end,
})

--// Main Loop
RunService.RenderStepped:Connect(function()
    if not Enabled then return end

    local LocalAimArrow = ArrowsFolder:FindFirstChild("LocalAimArrow")
    if not LocalAimArrow then return end

    local predictionValue = data[PowerText.Text]
    if not predictionValue then return end

    local character = LocalPlayer.Character
    if not character then return end

    local root = character:FindFirstChild("HumanoidRootPart")
    if not root then return end

    -- Hide in lobby
    if LocalPlayer.Team and LocalPlayer.Team.Name == "Lobby" then
        predictor.Transparency = 1
        line.Transparency = 1
        return
    else
        predictor.Transparency = 0
        line.Transparency = 0
    end

    -- Apply multiplier
    predictionValue *= Multiplier

    -- Predictor position
    local length = LocalAimArrow.Size.X
    predictor.CFrame = LocalAimArrow.CFrame * CFrame.new(-length * predictionValue, 0, 0)

    -- Line
    local distance = (root.Position - predictor.Position).Magnitude
    local midpoint = (root.Position + predictor.Position) / 2

    line.CFrame = CFrame.lookAt(midpoint, predictor.Position)
    line.Size = Vector3.new(0.5, 0.5, distance)
end)
