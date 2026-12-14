-- Work.ink Loader
-- Place in: game.StarterPlayer.StarterPlayerScripts

local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local GuiService = game:GetService("GuiService")

local WORKINK_LINK = "https://work.ink/3eX1/key-system"
local PLACE_ID = game.PlaceId

-- Map PlaceIds to your raw GitHub cheat URLs. Add more games as needed.
local CHEAT_URLS = {
    [110350077482444] = "https://raw.githubusercontent.com/YOUR_USERNAME/YOUR_REPO/main/clans_versus_cheat.lua", -- REPLACE THIS
}

local function getSafeGui()
    local success, core = pcall(function() return game:GetService("CoreGui") end)
    if success then return core end
    return game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
end

local function notify(msg, color)
    local screen = getSafeGui():FindFirstChild("WorkInkNotify") or Instance.new("ScreenGui")
    screen.Name = "WorkInkNotify"
    screen.ResetOnSpawn = false
    screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    screen.Parent = getSafeGui()

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 300, 0, 50)
    frame.Position = UDim2.new(0.5, -150, 0, 10)
    frame.BackgroundColor3 = Color3.fromRGB(25, 25, 28)
    frame.BorderSizePixel = 0
    frame.Parent = screen

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = frame

    local text = Instance.new("TextLabel")
    text.Size = UDim2.new(1, -20, 1, 0)
    text.Position = UDim2.new(0, 10, 0, 0)
    text.BackgroundTransparency = 1
    text.Text = msg
    text.TextColor3 = color or Color3.fromRGB(255, 255, 255)
    text.Font = Enum.Font.GothamBold
    text.TextSize = 14
    text.TextXAlignment = Enum.TextXAlignment.Left
    text.Parent = frame

    task.delay(3, function()
        if frame.Parent then frame:Destroy() end
    end)
end

-- Build Key UI in CoreGui
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "WorkInkAuth"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = getSafeGui()

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 320, 0, 180)
mainFrame.Position = UDim2.new(0.5, -160, 0.5, -90)
mainFrame.BackgroundColor3 = Color3.fromRGB(22, 22, 26)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui

local corner = Instance.new("UICorner"); corner.CornerRadius = UDim.new(0, 8); corner.Parent = mainFrame
local stroke = Instance.new("UIStroke"); stroke.Color = Color3.fromRGB(80, 80, 120); stroke.Thickness = 1; stroke.Parent = mainFrame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 40)
title.BackgroundTransparency = 1
title.Text = "Authentication Required"
title.TextColor3 = Color3.fromRGB(230, 230, 255)
title.Font = Enum.Font.GothamBold
title.TextSize = 16
title.Parent = mainFrame

local textBox = Instance.new("TextBox")
textBox.Size = UDim2.new(1, -40, 0, 36)
textBox.Position = UDim2.new(0, 20, 0, 50)
textBox.BackgroundColor3 = Color3.fromRGB(36, 36, 44)
textBox.TextColor3 = Color3.fromRGB(255, 255, 255)
textBox.Font = Enum.Font.GothamMedium
textBox.TextSize = 14
textBox.PlaceholderText = "Enter your Work.ink token..."
textBox.ClearTextOnFocus = false
textBox.Parent = mainFrame
local tCorner = Instance.new("UICorner"); tCorner.CornerRadius = UDim.new(0, 6); tCorner.Parent = textBox

local submitBtn = Instance.new("TextButton")
submitBtn.Size = UDim2.new(1, -40, 0, 36)
submitBtn.Position = UDim2.new(0, 20, 0, 100)
submitBtn.BackgroundColor3 = Color3.fromRGB(80, 220, 130)
submitBtn.Text = "Validate & Load"
submitBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
submitBtn.Font = Enum.Font.GothamBold
submitBtn.TextSize = 14
submitBtn.Parent = mainFrame
local sCorner = Instance.new("UICorner"); sCorner.CornerRadius = UDim.new(0, 6); sCorner.Parent = submitBtn

local getLinkBtn = Instance.new("TextButton")
getLinkBtn.Size = UDim2.new(1, -40, 0, 36)
getLinkBtn.Position = UDim2.new(0, 20, 0, 144)
getLinkBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
getLinkBtn.Text = "Get Token"
getLinkBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
getLinkBtn.Font = Enum.Font.GothamMedium
getLinkBtn.TextSize = 14
getLinkBtn.Parent = mainFrame
local gCorner = Instance.new("UICorner"); gCorner.CornerRadius = UDim.new(0, 6); gCorner.Parent = getLinkBtn

getLinkBtn.MouseButton1Click:Connect(function()
    if not RunService:IsStudio() then
        GuiService:OpenBrowserWindow(WORKINK_LINK)
    else
        notify("Studio mode: Link printed to output", Color3.fromRGB(150, 200, 255))
        print("Work.ink Link: " .. WORKINK_LINK)
    end
end)

local function validateToken(token)
    notify("Validating token...", Color3.fromRGB(255, 200, 80))
    -- ?deleteToken=1 makes it one-time use. Remove if you want reusable tokens.
    local url = "https://work.ink/_api/v2/token/isValid/" .. HttpService:UrlEncode(token) .. "?deleteToken=1"
    
    local success, response = pcall(function()
        return HttpService:GetAsync(url)
    end)
    
    if not success then
        notify("Network error during validation.", Color3.fromRGB(255, 90, 90))
        return false
    end
    
    local data
    success, data = pcall(function() return HttpService:JSONDecode(response) end)
    
    if not success or not data then
        notify("Invalid response from server.", Color3.fromRGB(255, 90, 90))
        return false
    end
    
    if data.valid then
        return true
    else
        notify("Token is invalid or already used.", Color3.fromRGB(255, 90, 90))
        return false
    end
end

submitBtn.MouseButton1Click:Connect(function()
    local token = textBox.Text
    if not token or token == "" then
        notify("Please enter a token.", Color3.fromRGB(255, 200, 80))
        return
    end
    
    if validateToken(token) then
        notify("Token valid! Loading cheat...", Color3.fromRGB(90, 255, 130))
        mainFrame:Destroy()
        
        local cheatUrl = CHEAT_URLS[PLACE_ID]
        if cheatUrl then
            local success, result = pcall(function()
                return loadstring(game:HttpGet(cheatUrl))()
            end)
            if not success then
                notify("Failed to load cheat: " .. tostring(result), Color3.fromRGB(255, 90, 90))
            end
        else
            notify("No cheat configured for PlaceId: " .. PLACE_ID, Color3.fromRGB(255, 90, 90))
        end
    end
end)

textBox.FocusLost:Connect(function(enterPressed)
    if enterPressed then submitBtn:Fire() end
end)

notify("Enter your Work.ink token to continue.", Color3.fromRGB(150, 200, 255))
