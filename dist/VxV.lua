--!nocheck
-- VxV.lol UI - standalone minimal runtime
-- UI-only library. Uses standard Roblox client UI/input APIs.
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")

local VxV = {}
VxV.__index = VxV

local function make(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props or {}) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local function corner(parent, radius)
    make("UICorner", {CornerRadius = UDim.new(0, radius or 8)}, parent)
end

local function stroke(parent, color, transparency)
    make("UIStroke", {Color = color or Color3.fromRGB(70,70,70), Transparency = transparency or 0.2, Thickness = 1}, parent)
end

local function tween(obj, props, duration)
    TweenService:Create(obj, TweenInfo.new(duration or 0.18, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), props):Play()
end

function VxV:CreateWindow(options)
    options = options or {}
    local player = Players.LocalPlayer
    local gui = make("ScreenGui", {
        Name = "VxV_UI",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = false,
    })
    local ok = pcall(function() gui.Parent = CoreGui end)
    if not ok then gui.Parent = player:WaitForChild("PlayerGui") end

    local touchMode = UIS.TouchEnabled and not UIS.KeyboardEnabled
    local window = {
        Gui = gui,
        Tabs = {},
        Visible = true,
        IsMobile = touchMode,
        _connections = {},
    }

    local root = make("Frame", {
        Name = "Main",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = touchMode and UDim2.new(0.88, 0, 0, 390) or UDim2.fromOffset(560, 390),
        BackgroundColor3 = Color3.fromRGB(12,12,12),
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, gui)
    corner(root, 10); stroke(root, Color3.fromRGB(65,65,65), 0.15)
    local sizeLimit = make("UISizeConstraint", {MinSize = Vector2.new(280, 260), MaxSize = Vector2.new(700, 520)}, root)

    local top = make("Frame", {Size = UDim2.new(1,0,0,48), BackgroundColor3 = Color3.fromRGB(5,5,5), BorderSizePixel = 0}, root)
    local title = make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(14,0), Size = UDim2.new(1,-65,1,0),
        Font = Enum.Font.GothamBold, Text = options.Title or "VxV.lol", TextSize = 16,
        TextColor3 = Color3.new(1,1,1), TextXAlignment = Enum.TextXAlignment.Left,
    }, top)
    local close = make("TextButton", {
        Name = "Close", AnchorPoint = Vector2.new(1,0.5), Position = UDim2.new(1,-9,0.5,0),
        Size = UDim2.fromOffset(30,30), BackgroundColor3 = Color3.fromRGB(0,0,0),
        BorderSizePixel = 0, Text = "×", TextColor3 = Color3.new(1,1,1),
        Font = Enum.Font.GothamBold, TextSize = 22, AutoButtonColor = true,
    }, top)
    corner(close, 7)

    local sidebar = make("Frame", {Position = UDim2.fromOffset(0,48), Size = UDim2.new(0,132,1,-48), BackgroundColor3 = Color3.fromRGB(17,17,17), BorderSizePixel = 0}, root)
    local tabList = make("Frame", {BackgroundTransparency = 1, Position = UDim2.fromOffset(8,8), Size = UDim2.new(1,-16,1,-16)}, sidebar)
    make("UIListLayout", {Padding = UDim.new(0,6), SortOrder = Enum.SortOrder.LayoutOrder}, tabList)
    local content = make("ScrollingFrame", {
        Position = UDim2.new(0,132,0,48), Size = UDim2.new(1,-132,1,-48),
        BackgroundColor3 = Color3.fromRGB(12,12,12), BorderSizePixel = 0,
        ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
    }, root)
    make("UIPadding", {PaddingTop=UDim.new(0,12), PaddingLeft=UDim.new(0,12), PaddingRight=UDim.new(0,12), PaddingBottom=UDim.new(0,12)}, content)
    local layout = make("UIListLayout", {Padding=UDim.new(0,8), SortOrder=Enum.SortOrder.LayoutOrder}, content)

    local launcher = make("TextButton", {
        Name = "VxVMenuButton", AnchorPoint = Vector2.new(1,0),
        Position = UDim2.new(1,-14,0,14), Size = UDim2.fromOffset(42,42),
        BackgroundColor3 = Color3.fromRGB(0,0,0), BorderSizePixel = 0,
        Text = "≡", TextColor3 = Color3.new(1,1,1), Font = Enum.Font.GothamBold,
        TextSize = 24, Visible = false, AutoButtonColor = true,
    }, gui)
    corner(launcher, 9); stroke(launcher, Color3.fromRGB(70,70,70), 0.1)

    local function setVisible(value)
        if window.Visible == value then return end
        window.Visible = value
        if value then
            root.Visible = true
            root.Size = UDim2.new(root.Size.X.Scale, root.Size.X.Offset, root.Size.Y.Scale, root.Size.Y.Offset)
            root.BackgroundTransparency = 1
            tween(root, {BackgroundTransparency = 0}, 0.16)
            launcher.Visible = false
        else
            tween(root, {BackgroundTransparency = 1}, 0.13)
            task.delay(0.14, function()
                if not window.Visible then root.Visible = false; launcher.Visible = true end
            end)
        end
    end
    window.Toggle = function() setVisible(not window.Visible) end
    window.Open = function() setVisible(true) end
    window.Close = function() setVisible(false) end
    window.Destroy = function()
        for _, c in ipairs(window._connections) do pcall(function() c:Disconnect() end) end
        gui:Destroy()
    end

    close.Activated:Connect(window.Close)
    launcher.Activated:Connect(window.Open)
    if not touchMode then
        table.insert(window._connections, UIS.InputBegan:Connect(function(input, processed)
            if not processed and input.KeyCode == (options.ToggleKey or Enum.KeyCode.RightShift) then window.Toggle() end
        end))
    end

    local function addRow(text, height)
        return make("Frame", {Size=UDim2.new(1,-2,0,height or 42), BackgroundColor3=Color3.fromRGB(23,23,23), BorderSizePixel=0}, content)
    end
    local function addText(parent, text, x)
        return make("TextLabel", {BackgroundTransparency=1, Position=UDim2.fromOffset(x or 12,0), Size=UDim2.new(1,-(x or 12)-8,1,0), Font=Enum.Font.Gotham, Text=text, TextSize=13, TextColor3=Color3.fromRGB(240,240,240), TextXAlignment=Enum.TextXAlignment.Left}, parent)
    end

    function window:CreateTab(tabOptions)
        tabOptions = tabOptions or {}
        local page = {}
        local tabButton = make("TextButton", {Size=UDim2.new(1,0,0,34), BackgroundColor3=Color3.fromRGB(28,28,28), BorderSizePixel=0, Text=tabOptions.Name or "Tab", TextColor3=Color3.new(1,1,1), Font=Enum.Font.GothamSemibold, TextSize=12}, tabList)
        corner(tabButton, 6)
        tabButton.Activated:Connect(function()
            for _, child in ipairs(content:GetChildren()) do if child:IsA("Frame") then child.Visible = false end end
            for _, child in ipairs(content:GetChildren()) do if child:IsA("Frame") and child:GetAttribute("VxVPage") then child.Visible = false end end
            content.Visible = true
        end)

        function page:CreateSection(name)
            local row = addRow(name or "Section", 28)
            row.BackgroundColor3 = Color3.fromRGB(8,8,8)
            addText(row, string.upper(name or "SECTION"), 8).TextColor3 = Color3.fromRGB(175,175,175)
        end
        function page:CreateParagraph(o)
            o = o or {}
            local row = addRow("", 58)
            local label = addText(row, (o.Title and (o.Title .. "\n") or "") .. (o.Content or ""), 10)
            label.TextWrapped = true; label.TextYAlignment = Enum.TextYAlignment.Center
        end
        function page:CreateButton(o)
            o = o or {}
            local row = addRow("", 40)
            local button = make("TextButton", {Position=UDim2.fromOffset(0,0), Size=UDim2.fromScale(1,1), BackgroundTransparency=1, Text=o.Name or "Button", TextColor3=Color3.new(1,1,1), Font=Enum.Font.Gotham, TextSize=13}, row)
            button.Activated:Connect(function() if o.Callback then task.spawn(o.Callback) end end)
        end
        function page:CreateToggle(o)
            o = o or {}
            local state = o.Default == true
            local row = addRow("", 40); addText(row, o.Name or "Toggle", 10)
            local button = make("TextButton", {AnchorPoint=Vector2.new(1,0.5), Position=UDim2.new(1,-9,0.5,0), Size=UDim2.fromOffset(42,23), BackgroundColor3=state and Color3.fromRGB(235,235,235) or Color3.fromRGB(55,55,55), BorderSizePixel=0, Text=state and "ON" or "OFF", TextColor3=state and Color3.new(0,0,0) or Color3.new(1,1,1), Font=Enum.Font.GothamBold, TextSize=10}, row)
            corner(button, 6)
            button.Activated:Connect(function()
                state = not state
                button.Text = state and "ON" or "OFF"
                button.BackgroundColor3 = state and Color3.fromRGB(235,235,235) or Color3.fromRGB(55,55,55)
                button.TextColor3 = state and Color3.new(0,0,0) or Color3.new(1,1,1)
                if o.Callback then task.spawn(o.Callback, state) end
            end)
        end
        function page:CreateSlider(o)
            o = o or {}
            local min, max = o.Min or 0, o.Max or 100
            local value = math.clamp(o.Default or min, min, max)
            local row = addRow("", 54); addText(row, (o.Name or "Slider") .. ": " .. tostring(value), 10)
            local bar = make("TextButton", {Position=UDim2.new(0,10,1,-14), Size=UDim2.new(1,-20,0,5), BackgroundColor3=Color3.fromRGB(65,65,65), BorderSizePixel=0, Text=""}, row)
            corner(bar, 4)
            local fill = make("Frame", {Size=UDim2.new((value-min)/math.max(1,max-min),0,1,0), BackgroundColor3=Color3.new(1,1,1), BorderSizePixel=0}, bar); corner(fill,4)
            local function set(v)
                value = math.clamp(v,min,max); fill.Size = UDim2.new((value-min)/math.max(1,max-min),0,1,0)
                row:FindFirstChildOfClass("TextLabel").Text = (o.Name or "Slider") .. ": " .. tostring(math.floor(value))
                if o.Callback then task.spawn(o.Callback,value) end
            end
            bar.Activated:Connect(function() set(min + (max-min)*math.random()) end)
        end
        table.insert(window.Tabs, page)
        if #window.Tabs == 1 then tabButton:Activate() end
        return page
    end

    return window
end

return setmetatable({}, VxV)
