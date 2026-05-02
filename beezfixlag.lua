-- ULTRA FIX LAG + LOADING UI
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- ===== LOADING UI =====
local loadGui = Instance.new("ScreenGui", playerGui)
loadGui.Name = "BeeZLoading"
loadGui.ResetOnSpawn = false

local frame = Instance.new("Frame", loadGui)
frame.Size = UDim2.new(0, 300, 0, 120)
frame.Position = UDim2.new(0.5, -150, 0.5, -60)
frame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
frame.BackgroundTransparency = 0.3
frame.BorderSizePixel = 0
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 12)

local stroke = Instance.new("UIStroke", frame)
stroke.Color = Color3.fromRGB(255, 215, 0)
stroke.Thickness = 2

local gradient = Instance.new("UIGradient", stroke)
gradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 215, 0)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 215, 0)),
})

local titleLabel = Instance.new("TextLabel", frame)
titleLabel.Size = UDim2.new(1, 0, 0, 35)
titleLabel.Position = UDim2.new(0, 0, 0, 5)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "⚡ BeeZ Fix Lag"
titleLabel.TextColor3 = Color3.fromRGB(255, 215, 0)
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize = 20

local statusLabel = Instance.new("TextLabel", frame)
statusLabel.Size = UDim2.new(1, 0, 0, 20)
statusLabel.Position = UDim2.new(0, 0, 0, 40)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = "Đang khởi động..."
statusLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
statusLabel.Font = Enum.Font.Gotham
statusLabel.TextSize = 13

-- Thanh progress
local barBg = Instance.new("Frame", frame)
barBg.Size = UDim2.new(0.85, 0, 0, 10)
barBg.Position = UDim2.new(0.075, 0, 0, 68)
barBg.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
barBg.BorderSizePixel = 0
Instance.new("UICorner", barBg).CornerRadius = UDim.new(1, 0)

local barFill = Instance.new("Frame", barBg)
barFill.Size = UDim2.new(0, 0, 1, 0)
barFill.BackgroundColor3 = Color3.fromRGB(255, 215, 0)
barFill.BorderSizePixel = 0
Instance.new("UICorner", barFill).CornerRadius = UDim.new(1, 0)

local pctLabel = Instance.new("TextLabel", frame)
pctLabel.Size = UDim2.new(1, 0, 0, 20)
pctLabel.Position = UDim2.new(0, 0, 0, 90)
pctLabel.BackgroundTransparency = 1
pctLabel.Text = "0%"
pctLabel.TextColor3 = Color3.fromRGB(255, 215, 0)
pctLabel.Font = Enum.Font.GothamBold
pctLabel.TextSize = 13

-- Animate gradient
task.spawn(function()
    local r = 0
    while loadGui.Parent do
        r = (r + 3) % 360
        gradient.Rotation = r
        task.wait(0.01)
    end
end)

-- ===== FIX LAG =====
local function doFixLag()
    statusLabel.Text = "Đang xử lý Lighting..."
    task.wait(0.1)

    Lighting.GlobalShadows = false
    Lighting.FogEnd = 100000
    Lighting.FogStart = 100000
    Lighting.Brightness = 2
    Lighting.Ambient = Color3.fromRGB(178, 178, 178)
    Lighting.OutdoorAmbient = Color3.fromRGB(178, 178, 178)
    Lighting.ShadowSoftness = 0

    for _, v in ipairs(Lighting:GetChildren()) do
        if v:IsA("PostEffect") or v:IsA("Sky") or v:IsA("Atmosphere")
        or v:IsA("BloomEffect") or v:IsA("BlurEffect")
        or v:IsA("ColorCorrectionEffect") or v:IsA("SunRaysEffect")
        or v:IsA("DepthOfFieldEffect") then
            v:Destroy()
        end
    end

    statusLabel.Text = "Đang xóa Texture & Effect..."
    task.wait(0.1)

    local function ultraClean(obj)
        if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam")
        or obj:IsA("Smoke") or obj:IsA("Fire") or obj:IsA("Sparkles")
        or obj:IsA("SelectionBox") or obj:IsA("SelectionSphere")
        or obj:IsA("SurfaceAppearance") then
            pcall(function() obj:Destroy() end)
            return
        end
        if obj:IsA("Texture") or obj:IsA("Decal") then
            pcall(function() obj:Destroy() end)
            return
        end
        if obj:IsA("BasePart") then
            pcall(function()
                obj.CastShadow = false
                obj.Material = Enum.Material.SmoothPlastic
                obj.Reflectance = 0
            end)
            return
        end
        if obj:IsA("SpecialMesh") then
            pcall(function() obj.TextureId = "" end)
            return
        end
    end

    local descendants = workspace:GetDescendants()
    local total = #descendants

    -- Xử lý 500 object mỗi batch, không yield nhiều
    for i, obj in ipairs(descendants) do
        ultraClean(obj)
        if i % 500 == 0 then
            local pct = math.floor(i / total * 100)
            barFill.Size = UDim2.new(pct / 100, 0, 1, 0)
            pctLabel.Text = pct .. "%"
            task.wait()
        end
    end

    barFill.Size = UDim2.new(1, 0, 1, 0)
    pctLabel.Text = "100%"

    workspace.DescendantAdded:Connect(function(obj)
        task.defer(function() ultraClean(obj) end)
    end)

    statusLabel.Text = "✅ Hoàn tất!"
    task.wait(0.5)

    -- Fade out
    local tween = TweenService:Create(frame, TweenInfo.new(0.4), {
        BackgroundTransparency = 1,
        Size = UDim2.new(0, 300, 0, 0)
    })
    TweenService:Create(titleLabel, TweenInfo.new(0.4), {TextTransparency = 1}):Play()
    TweenService:Create(statusLabel, TweenInfo.new(0.4), {TextTransparency = 1}):Play()
    TweenService:Create(pctLabel, TweenInfo.new(0.4), {TextTransparency = 1}):Play()
    TweenService:Create(stroke, TweenInfo.new(0.4), {Transparency = 1}):Play()
    tween:Play()
    tween.Completed:Wait()
    loadGui:Destroy()

    -- ===== FPS UI =====
    local screenGui = Instance.new("ScreenGui", playerGui)
    screenGui.Name = "FPS_UI"
    screenGui.ResetOnSpawn = false

    local fpsFrame = Instance.new("Frame", screenGui)
    fpsFrame.Size = UDim2.new(0, 90, 0, 28)
    fpsFrame.Position = UDim2.new(0, 10, 0, 10)
    fpsFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    fpsFrame.BackgroundTransparency = 0.3
    fpsFrame.Active = true
    fpsFrame.Draggable = true
    Instance.new("UICorner", fpsFrame).CornerRadius = UDim.new(0, 6)
    local fpsStroke = Instance.new("UIStroke", fpsFrame)
    fpsStroke.Color = Color3.fromRGB(255, 215, 0)
    fpsStroke.Thickness = 1.5

    local fpsLabel = Instance.new("TextLabel", fpsFrame)
    fpsLabel.Size = UDim2.new(1, 0, 1, 0)
    fpsLabel.BackgroundTransparency = 1
    fpsLabel.Font = Enum.Font.GothamBold
    fpsLabel.TextSize = 13

    local frameList = {}
    RunService.RenderStepped:Connect(function(dt)
        table.insert(frameList, dt)
        if #frameList > 30 then table.remove(frameList, 1) end
    end)

    task.spawn(function()
        while true do
            local sum = 0
            for _, v in ipairs(frameList) do sum += v end
            local fps = #frameList > 0 and math.floor(1 / (sum / #frameList)) or 0
            local color
            if fps >= 50 then
                color = Color3.fromRGB(0, 255, 100)
            elseif fps >= 30 then
                color = Color3.fromRGB(255, 165, 0)
            else
                color = Color3.fromRGB(255, 60, 60)
            end
            fpsLabel.TextColor3 = color
            fpsLabel.Text = "FPS: " .. fps
            task.wait(0.5)
        end
    end)
end

task.spawn(doFixLag)
