-- GameTurbo_PlayerManager.lua
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- 🔒 Anti Execute 2x
if playerGui:FindFirstChild("PlayerManager") then
    warn("[GameTurbo] UI sudah aktif, cegah eksekusi 2x.")
    return
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "PlayerManager"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Global
screenGui.Parent = playerGui

-- Main Frame
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 320, 0, 380)
mainFrame.Position = UDim2.new(0.5, 0, 1, 400)
mainFrame.AnchorPoint = Vector2.new(0.5, 1)
mainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
mainFrame.BackgroundTransparency = 0.1
mainFrame.Visible = true
mainFrame.Parent = screenGui

local uiCorner = Instance.new("UICorner")
uiCorner.CornerRadius = UDim.new(0, 10)
uiCorner.Parent = mainFrame

-- Search Bar
local searchBox = Instance.new("TextBox")
searchBox.PlaceholderText = "🔍 Cari player..."
searchBox.Text = "" -- pastikan kosong
searchBox.Size = UDim2.new(1, -20, 0, 30)
searchBox.Position = UDim2.new(0, 10, 0, 10)
searchBox.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
searchBox.TextColor3 = Color3.new(1, 1, 1)
searchBox.ClearTextOnFocus = false
searchBox.Font = Enum.Font.Gotham
searchBox.TextSize = 16
searchBox.Parent = mainFrame

local searchCorner = Instance.new("UICorner")
searchCorner.CornerRadius = UDim.new(0, 6)
searchCorner.Parent = searchBox

-- Scrolling Player List
local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, -20, 1, -60)
scroll.Position = UDim2.new(0, 10, 0, 50)
scroll.BackgroundTransparency = 1
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.ScrollBarThickness = 6
scroll.Parent = mainFrame

local listLayout = Instance.new("UIListLayout")
listLayout.Padding = UDim.new(0, 5)
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Parent = scroll

-- Camera default
local cam = workspace.CurrentCamera
local defaultSubject = cam.CameraSubject

-- Function to Create Player Card
local function createPlayerCard(plr)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, 0, 0, 60)
    card.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    card.Parent = scroll

    local cardCorner = Instance.new("UICorner")
    cardCorner.CornerRadius = UDim.new(0, 8)
    cardCorner.Parent = card

    -- Profile Pic
    local thumb = Instance.new("ImageLabel")
    thumb.Size = UDim2.new(0, 50, 0, 50)
    thumb.Position = UDim2.new(0, 5, 0.5, 0)
    thumb.AnchorPoint = Vector2.new(0, 0.5)
    thumb.BackgroundTransparency = 1
    thumb.Image = Players:GetUserThumbnailAsync(plr.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size60x60)
    thumb.Parent = card

    -- Name
    local nameLabel = Instance.new("TextLabel")
    nameLabel.Text = plr.DisplayName .. "\n@" .. plr.Name
    nameLabel.TextXAlignment = Enum.TextXAlignment.Left
    nameLabel.TextYAlignment = Enum.TextYAlignment.Center
    nameLabel.Size = UDim2.new(1, -130, 1, 0)
    nameLabel.Position = UDim2.new(0, 70, 0, 0)
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    nameLabel.TextScaled = true
    nameLabel.BackgroundTransparency = 1
    nameLabel.Parent = card

    -- TP Button
    local tpBtn = Instance.new("TextButton")
    tpBtn.Size = UDim2.new(0, 50, 0, 25)
    tpBtn.Position = UDim2.new(1, -110, 0.5, -12)
    tpBtn.Text = "TP"
    tpBtn.TextColor3 = Color3.new(1, 1, 1)
    tpBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    tpBtn.Parent = card

    local corner1 = Instance.new("UICorner")
    corner1.CornerRadius = UDim.new(0, 5)
    corner1.Parent = tpBtn

    tpBtn.MouseButton1Click:Connect(function()
        if plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") then
            player.Character:MoveTo(plr.Character.HumanoidRootPart.Position + Vector3.new(2,0,2))
        end
    end)

    -- Watch Button
    local watchBtn = Instance.new("TextButton")
    watchBtn.Size = UDim2.new(0, 50, 0, 25)
    watchBtn.Position = UDim2.new(1, -55, 0.5, -12)
    watchBtn.Text = "👀"
    watchBtn.TextColor3 = Color3.new(1, 1, 1)
    watchBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    watchBtn.Parent = card

    local corner2 = Instance.new("UICorner")
    corner2.CornerRadius = UDim.new(0, 5)
    corner2.Parent = watchBtn

    local watching = false
    watchBtn.MouseButton1Click:Connect(function()
        if not watching then
            if plr.Character then
                cam.CameraSubject = plr.Character:FindFirstChild("Humanoid")
                watchBtn.Text = "⛔"
                watching = true
            end
        else
            cam.CameraSubject = defaultSubject
            watchBtn.Text = "👀"
            watching = false
        end
    end)

    return card
end

-- Populate Player List
local function refreshList()
    for _, c in ipairs(scroll:GetChildren()) do
        if c:IsA("Frame") then c:Destroy() end
    end
    for _, plr in ipairs(Players:GetPlayers()) do
        if searchBox.Text == "" or string.find(plr.Name:lower(), searchBox.Text:lower()) or string.find(plr.DisplayName:lower(), searchBox.Text:lower()) then
            createPlayerCard(plr)
        end
    end
    scroll.CanvasSize = UDim2.new(0, 0, 0, listLayout.AbsoluteContentSize.Y)
end

searchBox:GetPropertyChangedSignal("Text"):Connect(refreshList)
Players.PlayerAdded:Connect(refreshList)
Players.PlayerRemoving:Connect(refreshList)

listLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    scroll.CanvasSize = UDim2.new(0, 0, 0, listLayout.AbsoluteContentSize.Y)
end)

refreshList()

-- Toggle Button (≡)
local toggleButton = Instance.new("TextButton")
toggleButton.Size = UDim2.new(0, 50, 0, 50)
toggleButton.Position = UDim2.new(1, -55, 0, -50) -- lebih rapet ke pojok atas
toggleButton.Text = "≡"
toggleButton.TextSize = 28
toggleButton.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
toggleButton.BackgroundTransparency = 0.2
toggleButton.TextColor3 = Color3.new(1, 1, 1)
toggleButton.Parent = screenGui

local toggleCorner = Instance.new("UICorner")
toggleCorner.CornerRadius = UDim.new(1, 0)
toggleCorner.Parent = toggleButton

local opened = false
toggleButton.MouseButton1Click:Connect(function()
    opened = not opened
    toggleButton.Text = opened and "X" or "≡"
    TweenService:Create(mainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Position = opened and UDim2.new(0.5, 0, 1, -5) or UDim2.new(0.5, 0, 1, 400)
    }):Play()
end)
