local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local pg = Players.LocalPlayer:WaitForChild("PlayerGui")
local old = pg:FindFirstChild("PGlass")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "PGlass"
gui.ResetOnSpawn = false
gui.Parent = pg

local function new(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    o.Parent = parent
    return o
end

local white, black = Color3.new(1, 1, 1), Color3.new(0, 0, 0)
local borders = {}

local function glass(obj, radius)
    new("UICorner", {CornerRadius = radius}, obj)
    local s = new("UIStroke", {Thickness = 3, Color = white,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, obj)
    local g = new("UIGradient", {Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, white),
        ColorSequenceKeypoint.new(0.5, black),
        ColorSequenceKeypoint.new(1, white)})}, s)
    table.insert(borders, g)
end

local logo = new("TextButton", {Size = UDim2.fromOffset(52, 52),
    Position = UDim2.new(0, 16, 0.4, 0), BackgroundColor3 = Color3.fromRGB(16, 16, 22),
    Text = "P", TextColor3 = white, TextSize = 30, Font = Enum.Font.GothamBlack}, gui)
glass(logo, UDim.new(1, 0))

local main = new("Frame", {Size = UDim2.fromOffset(300, 190),
    AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
    BackgroundColor3 = Color3.fromRGB(16, 16, 22), BackgroundTransparency = 0.2}, gui)
glass(main, UDim.new(0, 14))

new("TextLabel", {Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1,
    Text = "P Menu", TextColor3 = white, TextSize = 20, Font = Enum.Font.GothamBold}, main)

local shine = new("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = white,
    BorderSizePixel = 0}, main)
new("UICorner", {CornerRadius = UDim.new(0, 14)}, shine)
local sg = new("UIGradient", {Rotation = 20, Offset = Vector2.new(-1, 0),
    Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.5, 0.82),
        NumberSequenceKeypoint.new(1, 1)})}, shine)
TweenService:Create(sg, TweenInfo.new(2.2, Enum.EasingStyle.Sine,
    Enum.EasingDirection.InOut, -1, false, 1), {Offset = Vector2.new(1, 0)}):Play()

logo.Activated:Connect(function()
    main.Visible = not main.Visible
end)

local conn = RunService.RenderStepped:Connect(function(dt)
    for _, g in ipairs(borders) do
        g.Rotation = (g.Rotation + dt * 120) % 360
    end
end)

gui.Destroying:Connect(function()
    conn:Disconnect()
end)
