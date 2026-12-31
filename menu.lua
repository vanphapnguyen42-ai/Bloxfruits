-- P Glass Menu (LocalScript)
-- Đặt trong StarterPlayer > StarterPlayerScripts. Phím RightShift hoặc nút P để mở/đóng.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")

local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
local WHITE, BLACK = Color3.new(1, 1, 1), Color3.new(0, 0, 0)

local function new(class, props)
	local obj = Instance.new(class)
	for k, v in pairs(props) do obj[k] = v end
	return obj
end

local function corner(parent, r)
	new("UICorner", { CornerRadius = UDim.new(0, r), Parent = parent })
end

local function press(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch
end

local function tween(obj, time, goal)
	TweenService:Create(obj, TweenInfo.new(time), goal):Play()
end

-- Viền đen trắng chạy liên tục
local borders = {}
local function runningBorder(target, thickness)
	local stroke = new("UIStroke", {
		Color = WHITE, Thickness = thickness,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = target,
	})
	local keys = {}
	for i = 0, 4 do
		table.insert(keys, ColorSequenceKeypoint.new(i / 4, i % 2 == 0 and WHITE or BLACK))
	end
	table.insert(borders, new("UIGradient", { Color = ColorSequence.new(keys), Parent = stroke }))
end

RunService.RenderStepped:Connect(function()
	local angle = (os.clock() * 130) % 360
	for _, g in ipairs(borders) do g.Rotation = angle end
end)

-- Vệt bóng loáng quét ngang
local function shine(target, radius)
	local sheen = new("Frame", {
		Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE,
		BorderSizePixel = 0, ZIndex = 10, Parent = target,
	})
	corner(sheen, radius)
	local grad = new("UIGradient", {
		Rotation = 20, Offset = Vector2.new(-1, 0),
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.4, 1),
			NumberSequenceKeypoint.new(0.5, 0.75), NumberSequenceKeypoint.new(0.6, 1),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Parent = sheen,
	})
	TweenService:Create(grad,
		TweenInfo.new(1.3, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, false, 1.8),
		{ Offset = Vector2.new(1, 0) }):Play()
end

local function glass(frame, radius, transparency)
	frame.BackgroundColor3 = WHITE
	frame.BackgroundTransparency = transparency
	frame.BorderSizePixel = 0
	corner(frame, radius)
	new("UIGradient", {
		Rotation = 60,
		Color = ColorSequence.new(Color3.fromRGB(85, 85, 95), Color3.fromRGB(10, 10, 14)),
		Parent = frame,
	})
end

local function label(parent, props)
	props.BackgroundTransparency = 1
	props.TextColor3 = WHITE
	props.Font = props.Font or Enum.Font.GothamMedium
	props.TextSize = props.TextSize or 14
	props.Parent = parent
	return new("TextLabel", props)
end

local function logo(parent, size, pos)
	local holder = new("Frame", {
		Size = UDim2.fromOffset(size, size), Position = pos,
		BackgroundTransparency = 1, Parent = parent,
	})
	local shadow = new("Frame", {
		Size = UDim2.fromScale(1, 1), Position = UDim2.fromOffset(3, 4),
		BackgroundColor3 = BLACK, BackgroundTransparency = 0.4,
		BorderSizePixel = 0, Parent = holder,
	})
	corner(shadow, size)
	local btn = new("TextButton", {
		Size = UDim2.fromScale(1, 1), Text = "", AutoButtonColor = false,
		BackgroundColor3 = WHITE, BorderSizePixel = 0, ZIndex = 2, Parent = holder,
	})
	corner(btn, size)
	new("UIGradient", {
		Rotation = 90,
		Color = ColorSequence.new(WHITE, Color3.fromRGB(190, 192, 204)),
		Parent = btn,
	})
	runningBorder(btn, 3)
	local letter = label(btn, {
		Size = UDim2.fromScale(1, 1), Text = "P",
		Font = Enum.Font.GothamBlack, TextSize = math.floor(size * 0.65),
	})
	letter.TextColor3 = Color3.fromRGB(8, 8, 12)
	shine(btn, size)
	return btn, holder
end

local function draggable(handle, target)
	local active, start, origin
	local moved = false
	handle.InputBegan:Connect(function(input)
		if press(input) then
			active, start, origin, moved = input, input.Position, target.Position, false
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if active and (input == active or input.UserInputType == Enum.UserInputType.MouseMovement) then
			local d = input.Position - start
			if d.Magnitude > 6 then moved = true end
			target.Position = UDim2.new(origin.X.Scale, origin.X.Offset + d.X,
				origin.Y.Scale, origin.Y.Offset + d.Y)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if press(input) then active = nil end
	end)
	return function() return moved end
end

-- Khung chính
for _, old in ipairs({ playerGui:FindFirstChild("PGlassMenu"), Lighting:FindFirstChild("PGlassBlur") }) do
	old:Destroy()
end
local gui = new("ScreenGui", {
	Name = "PGlassMenu", ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = playerGui,
})
local blur = new("BlurEffect", { Name = "PGlassBlur", Size = 12, Parent = Lighting })
local blurWanted = true

local window = new("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(460, 300), Parent = gui,
})
glass(window, 18, 0.22)
runningBorder(window, 2.5)
shine(window, 18)

local view = workspace.CurrentCamera.ViewportSize
local baseScale = math.min(1, view.X / 500, view.Y / 340)
local scale = new("UIScale", { Scale = baseScale, Parent = window })

local header = new("Frame", {
	Size = UDim2.new(1, 0, 0, 58), BackgroundTransparency = 1, Active = true, Parent = window,
})
logo(header, 40, UDim2.fromOffset(12, 9))
label(header, {
	Position = UDim2.fromOffset(64, 0), Size = UDim2.new(1, -70, 1, 0),
	Text = "P Hub", Font = Enum.Font.GothamBlack, TextSize = 22,
	TextXAlignment = Enum.TextXAlignment.Left,
})
draggable(header, window)

local sidebar = new("Frame", {
	Position = UDim2.fromOffset(12, 62), Size = UDim2.new(0, 112, 1, -74),
	BackgroundTransparency = 1, Parent = window,
})
new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8), Parent = sidebar })

local tabs = {}
local function addTab(name)
	local button = new("TextButton", {
		Size = UDim2.new(1, 0, 0, 34), Text = name, Font = Enum.Font.GothamBold,
		TextSize = 13, BackgroundColor3 = WHITE, AutoButtonColor = false, Parent = sidebar,
	})
	corner(button, 10)
	local page = new("ScrollingFrame", {
		Position = UDim2.fromOffset(134, 60), Size = UDim2.new(1, -146, 1, -70),
		BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2,
		AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Parent = window,
	})
	new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8), Parent = page })
	new("UIPadding", {
		PaddingTop = UDim.new(0, 2), PaddingLeft = UDim.new(0, 2),
		PaddingRight = UDim.new(0, 6), Parent = page,
	})

	local function select()
		for _, t in ipairs(tabs) do
			local on = t.page == page
			t.page.Visible = on
			t.button.BackgroundTransparency = on and 0 or 0.9
			t.button.TextColor3 = on and BLACK or WHITE
		end
	end
	table.insert(tabs, { button = button, page = page })
	button.Activated:Connect(select)
	if #tabs == 1 then select() else page.Visible = false; button.BackgroundTransparency = 0.9; button.TextColor3 = WHITE end

	local function row(text, height)
		local r = new("TextButton", {
			Size = UDim2.new(1, 0, 0, height), Text = "", AutoButtonColor = false,
			BackgroundColor3 = WHITE, BackgroundTransparency = 0.9, Parent = page,
		})
		corner(r, 10)
		new("UIStroke", {
			Color = WHITE, Transparency = 0.75,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = r,
		})
		local l = label(r, {
			Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -70, 0, 38),
			Text = text, TextXAlignment = Enum.TextXAlignment.Left,
		})
		return r, l
	end

	local api = {}

	function api.button(text, callback)
		local r = row(text, 38)
		r.Activated:Connect(function()
			r.BackgroundTransparency = 0.6
			tween(r, 0.3, { BackgroundTransparency = 0.9 })
			callback()
		end)
	end

	function api.toggle(text, default, callback)
		local r = row(text, 38)
		local pill = new("Frame", {
			Position = UDim2.new(1, -52, 0.5, -10), Size = UDim2.fromOffset(40, 20),
			BorderSizePixel = 0, Parent = r,
		})
		corner(pill, 10)
		local knob = new("Frame", { Size = UDim2.fromOffset(16, 16), BorderSizePixel = 0, Parent = pill })
		corner(knob, 8)
		local state = default
		local function draw()
			tween(pill, 0.2, { BackgroundColor3 = state and WHITE or Color3.fromRGB(55, 55, 62) })
			tween(knob, 0.2, {
				BackgroundColor3 = state and BLACK or WHITE,
				Position = UDim2.fromOffset(state and 22 or 2, 2),
			})
		end
		draw()
		r.Activated:Connect(function()
			state = not state
			draw()
			callback(state)
		end)
	end

	function api.slider(text, min, max, default, callback)
		local r, l = row(text .. ": " .. default, 54)
		local bar = new("Frame", {
			Position = UDim2.new(0, 12, 1, -14), Size = UDim2.new(1, -24, 0, 5),
			BackgroundColor3 = BLACK, BorderSizePixel = 0, Parent = r,
		})
		corner(bar, 3)
		local fill = new("Frame", {
			Size = UDim2.fromScale((default - min) / (max - min), 1),
			BackgroundColor3 = WHITE, BorderSizePixel = 0, Parent = bar,
		})
		corner(fill, 3)
		local active
		local function set(x)
			local a = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
			local value = math.floor(min + (max - min) * a + 0.5)
			fill.Size = UDim2.fromScale(a, 1)
			l.Text = text .. ": " .. value
			callback(value)
		end
		r.InputBegan:Connect(function(input)
			if press(input) then
				active = input
				page.ScrollingEnabled = false
				set(input.Position.X)
			end
		end)
		UserInputService.InputChanged:Connect(function(input)
			if active and (input == active or input.UserInputType == Enum.UserInputType.MouseMovement) then
				set(input.Position.X)
			end
		end)
		UserInputService.InputEnded:Connect(function(input)
			if active and press(input) then
				active = nil
				page.ScrollingEnabled = true
			end
		end)
	end

	return api
end

-- Nút P nổi để mở/đóng
local floating, floatingHolder = logo(gui, 60, UDim2.new(0, 16, 0.35, 0))
local wasDragged = draggable(floating, floatingHolder)

local function setOpen(open)
	window.Visible = open
	blur.Enabled = open and blurWanted
	if open then
		scale.Scale = baseScale * 0.85
		TweenService:Create(scale, TweenInfo.new(0.3, Enum.EasingStyle.Back), { Scale = baseScale }):Play()
	end
end

floating.Activated:Connect(function()
	if not wasDragged() then setOpen(not window.Visible) end
end)
UserInputService.InputBegan:Connect(function(input, typing)
	if not typing and input.KeyCode == Enum.KeyCode.RightShift then
		setOpen(not window.Visible)
	end
end)

---------------- CHỨC NĂNG CỦA BẠN (sửa/thêm ở đây) ----------------
local main = addTab("Chính")
main.button("In lời chào", function() print("Xin chào từ P Hub!") end)
main.toggle("Chế độ ban đêm", false, function(on)
	Lighting.ClockTime = on and 0 or 14
end)

local settings = addTab("Cài đặt")
settings.slider("Góc nhìn", 50, 100, 70, function(v)
	workspace.CurrentCamera.FieldOfView = v
end)
settings.toggle("Làm mờ nền", true, function(on)
	blurWanted = on
	blur.Enabled = on and window.Visible
end)

setOpen(true)
