--!strict
local Theme = require(script.Parent.Parent.Visual.Theme)
local Factory = require(script.Parent.Parent.Visual.Factory)
local Callback = require(script.Parent.Parent.Core.Callback)
local Animator = require(script.Parent.Parent.Animation.Animator)
local TweenManager = require(script.Parent.Parent.Animation.TweenManager)

local Components = {}

local function card(parent, height)
    local frame = Factory.new("Frame", {
        BackgroundColor3 = Theme.Surface,
        BackgroundTransparency = 0.08,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, height or 54),
        AutomaticSize = height and Enum.AutomaticSize.None or Enum.AutomaticSize.Y,
    }, parent)
    Factory.corner(frame, Theme.SmallRadius)
    local stroke = Factory.stroke(frame, Theme.Border, 0.45, 1)
    return frame, stroke
end

function Components.section(parent, title)
    local label = Factory.label(parent, string.upper(title or "SECTION"), 10, Theme.TextSecondary, Enum.Font.GothamBold)
    label.Size = UDim2.new(1, 0, 0, 22)
    return label
end

function Components.paragraph(parent, options)
    options = options or {}
    local frame = card(parent)
    Factory.padding(frame, 14, 14, 11, 11)
    local title = Factory.label(frame, options.Title or "Information", 13, Theme.Text, Enum.Font.GothamBold)
    title.Size = UDim2.new(1, 0, 0, 20)
    title.Parent = frame
    local body = Factory.label(frame, options.Content or "", 11, Theme.TextSecondary)
    body.Position = UDim2.fromOffset(0, 23)
    body.Size = UDim2.new(1, 0, 0, 0)
    body.AutomaticSize = Enum.AutomaticSize.Y
    return frame
end

function Components.button(parent, options)
    options = options or {}
    local frame, stroke = card(parent, 58)
    local button = Factory.new("TextButton", {
        BackgroundTransparency = 1,
        Text = "",
        Size = UDim2.fromScale(1, 1),
        AutoButtonColor = false,
    }, frame)
    Factory.padding(button, 14, 14, 0, 0)
    local title = Factory.label(button, options.Name or "Button", 12, Theme.Text, Enum.Font.GothamMedium)
    title.Size = UDim2.new(1, -24, 0, 22)
    title.Position = UDim2.fromOffset(0, options.Description and 7 or 17)
    if options.Description then
        local description = Factory.label(button, options.Description, 10, Theme.TextSecondary)
        description.Position = UDim2.fromOffset(0, 30)
        description.Size = UDim2.new(1, -20, 0, 16)
    end
    local arrow = Factory.label(button, "›", 23, Theme.TextSecondary)
    arrow.Size = UDim2.fromOffset(18, 30)
    arrow.Position = UDim2.new(1, -18, 0.5, -15)
    button.Activated:Connect(function()
        Animator.press(button)
        Callback.run(options.Callback)
    end)
    button.MouseEnter:Connect(function() Animator.hover(stroke, true) end)
    button.MouseLeave:Connect(function() Animator.hover(stroke, false) end)
    return {Instance = frame, Button = button}
end

function Components.toggle(parent, options)
    options = options or {}
    local frame = card(parent, 54)
    local title = Factory.label(frame, options.Name or "Toggle", 12, Theme.Text)
    title.Position = UDim2.fromOffset(14, 0)
    title.Size = UDim2.new(1, -90, 1, 0)
    local track = Factory.new("TextButton", {
        Text = "",
        AutoButtonColor = false,
        BackgroundColor3 = options.Default and Theme.White or Theme.SurfaceHover,
        Size = UDim2.fromOffset(42, 23),
        Position = UDim2.new(1, -57, 0.5, -11),
        BorderSizePixel = 0,
    }, frame)
    Factory.corner(track, UDim.new(1, 0))
    local knob = Factory.new("Frame", {
        BackgroundColor3 = options.Default and Theme.Black or Theme.TextSecondary,
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(17, 17),
        Position = options.Default and UDim2.new(1, -20, 0.5, -8) or UDim2.fromOffset(3, 3),
    }, track)
    Factory.corner(knob, UDim.new(1, 0))
    local value = options.Default == true
    local function set(nextValue, fire)
        value = nextValue == true
        TweenManager.play(track, {BackgroundColor3 = value and Theme.White or Theme.SurfaceHover}, "Soft")
        TweenManager.play(knob, {
            Position = value and UDim2.new(1, -20, 0.5, -8) or UDim2.fromOffset(3, 3),
            BackgroundColor3 = value and Theme.Black or Theme.TextSecondary,
        }, "SpringLike")
        if fire then Callback.run(options.Callback, value) end
    end
    track.Activated:Connect(function() set(not value, true) end)
    return {Instance = frame, Get = function() return value end, Set = function(v) set(v, true) end}
end

function Components.slider(parent, options)
    options = options or {}
    local minimum = options.Min or 0
    local maximum = options.Max or 100
    local value = math.clamp(options.Default or minimum, minimum, maximum)
    local frame = card(parent, 72)
    local title = Factory.label(frame, options.Name or "Slider", 12, Theme.Text)
    title.Position = UDim2.fromOffset(14, 6)
    title.Size = UDim2.new(1, -75, 0, 20)
    local valueLabel = Factory.label(frame, tostring(value), 11, Theme.TextSecondary)
    valueLabel.TextXAlignment = Enum.TextXAlignment.Right
    valueLabel.Position = UDim2.new(1, -62, 0, 6)
    valueLabel.Size = UDim2.fromOffset(48, 20)
    local bar = Factory.new("TextButton", {
        Text = "",
        AutoButtonColor = false,
        BackgroundColor3 = Theme.SurfaceHover,
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(14, 43),
        Size = UDim2.new(1, -28, 0, 7),
    }, frame)
    Factory.corner(bar, UDim.new(1, 0))
    local fill = Factory.new("Frame", {
        BackgroundColor3 = Theme.White,
        BorderSizePixel = 0,
        Size = UDim2.new((value - minimum) / math.max(1, maximum - minimum), 0, 1, 0),
    }, bar)
    Factory.corner(fill, UDim.new(1, 0))
    local knob = Factory.new("Frame", {
        BackgroundColor3 = Theme.White,
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(13, 13),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(fill.Size.X.Scale, 0, 0.5, 0),
    }, bar)
    Factory.corner(knob, UDim.new(1, 0))
    local dragging = false
    local function update(x)
        local alpha = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        value = math.floor((minimum + (maximum - minimum) * alpha) + 0.5)
        fill.Size = UDim2.new(alpha, 0, 1, 0)
        knob.Position = UDim2.new(alpha, 0, 0.5, 0)
        valueLabel.Text = tostring(value)
        Callback.run(options.Callback, value)
    end
    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            update(input.Position.X)
        end
    end)
    bar.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
    game:GetService("UserInputService").InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            update(input.Position.X)
        end
    end)
    return {Instance = frame, Get = function() return value end}
end

function Components.dropdown(parent, options)
    options = options or {}
    local values = options.Options or {}
    local selected = options.Default or values[1] or "Select"
    local frame = card(parent, 54)
    local title = Factory.label(frame, options.Name or "Dropdown", 12, Theme.Text)
    title.Position = UDim2.fromOffset(14, 0)
    title.Size = UDim2.new(0.48, 0, 1, 0)
    local button = Factory.new("TextButton", {
        Text = tostring(selected) .. "  ▾",
        TextColor3 = Theme.TextSecondary,
        TextSize = 11,
        Font = Enum.Font.Gotham,
        BackgroundColor3 = Theme.SurfaceElevated,
        BorderSizePixel = 0,
        Size = UDim2.new(0.46, -8, 0, 32),
        Position = UDim2.new(0.54, 0, 0.5, -16),
        AutoButtonColor = false,
    }, frame)
    Factory.corner(button, Theme.SmallRadius)
    local expanded = false
    local list = Factory.new("Frame", {
        BackgroundColor3 = Theme.SurfaceElevated,
        BorderSizePixel = 0,
        Position = UDim2.new(0, 0, 1, 5),
        Size = UDim2.new(1, 0, 0, 0),
        Visible = false,
        ZIndex = 5,
    }, frame)
    Factory.corner(list, Theme.SmallRadius)
    Factory.stroke(list, Theme.Border, 0.2)
    local layout = Factory.new("UIListLayout", {Padding = UDim.new(0, 3)}, list)
    for _, option in ipairs(values) do
        local item = Factory.new("TextButton", {
            Text = tostring(option),
            TextColor3 = Theme.Text,
            TextSize = 11,
            Font = Enum.Font.Gotham,
            BackgroundColor3 = Theme.SurfaceElevated,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 29),
            AutoButtonColor = false,
            ZIndex = 6,
        }, list)
        item.Activated:Connect(function()
            selected = option
            button.Text = tostring(selected) .. "  ▾"
            expanded = false
            TweenManager.play(list, {Size = UDim2.new(1, 0, 0, 0)}, "Soft")
            task.delay(0.2, function() if list.Parent then list.Visible = false end end)
            Callback.run(options.Callback, selected)
        end)
    end
    button.Activated:Connect(function()
        expanded = not expanded
        list.Visible = true
        local targetHeight = expanded and math.min(#values, 5) * 32 + 6 or 0
        TweenManager.play(list, {Size = UDim2.new(1, 0, 0, targetHeight)}, "Soft")
        if not expanded then task.delay(0.2, function() if list.Parent then list.Visible = false end end) end
    end)
    return {Instance = frame, Get = function() return selected end}
end

function Components.input(parent, options)
    options = options or {}
    local frame = card(parent, 58)
    local title = Factory.label(frame, options.Name or "Input", 12, Theme.Text)
    title.Position = UDim2.fromOffset(14, 0)
    title.Size = UDim2.new(0.4, 0, 1, 0)
    local input = Factory.new("TextBox", {
        Text = options.Default or "",
        PlaceholderText = options.Placeholder or "Enter text...",
        ClearTextOnFocus = false,
        TextColor3 = Theme.Text,
        PlaceholderColor3 = Theme.Muted,
        TextSize = 11,
        Font = Enum.Font.Gotham,
        BackgroundColor3 = Theme.SurfaceElevated,
        BorderSizePixel = 0,
        Size = UDim2.new(0.53, -8, 0, 34),
        Position = UDim2.new(0.47, 0, 0.5, -17),
    }, frame)
    Factory.corner(input, Theme.SmallRadius)
    Factory.padding(input, 9, 9, 0, 0)
    input.FocusLost:Connect(function(enterPressed)
        if not options.OnlyOnEnter or enterPressed then Callback.run(options.Callback, input.Text) end
    end)
    return {Instance = frame, Input = input, Get = function() return input.Text end}
end

return Components
