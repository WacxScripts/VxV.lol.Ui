--!nocheck
-- VxV.lol UI | polished standalone runtime
-- Dark monochrome interface, animated transitions, touch + desktop support.
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")

local VxV = {}
VxV.__index = VxV

local C = {
    bg = Color3.fromRGB(9, 9, 11),
    panel = Color3.fromRGB(14, 14, 17),
    panel2 = Color3.fromRGB(20, 20, 24),
    panel3 = Color3.fromRGB(27, 27, 32),
    line = Color3.fromRGB(42, 42, 49),
    muted = Color3.fromRGB(135, 135, 146),
    text = Color3.fromRGB(245, 245, 248),
    white = Color3.fromRGB(255, 255, 255),
    black = Color3.fromRGB(0, 0, 0),
}

local function make(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props or {}) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local function round(parent, radius)
    make("UICorner", {CornerRadius = UDim.new(0, radius or 9)}, parent)
end

local function outline(parent, color, transparency, thickness)
    return make("UIStroke", {
        Color = color or C.line,
        Transparency = transparency == nil and 0 or transparency,
        Thickness = thickness or 1,
    }, parent)
end

local function play(obj, props, duration, style, direction)
    local t = TweenService:Create(obj, TweenInfo.new(
        duration or 0.2,
        style or Enum.EasingStyle.Quart,
        direction or Enum.EasingDirection.Out
    ), props)
    t:Play()
    return t
end

local function safeCallback(callback, ...)
    if type(callback) == "function" then
        local args = table.pack(...)
        task.spawn(function()
            local ok, err = pcall(callback, table.unpack(args, 1, args.n))
            if not ok then warn("[VxV.lol] Callback error:", err) end
        end)
    end
end

local function text(parent, value, size, color, font)
    return make("TextLabel", {
        BackgroundTransparency = 1,
        Text = tostring(value or ""),
        TextColor3 = color or C.text,
        Font = font or Enum.Font.Gotham,
        TextSize = size or 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd,
    }, parent)
end

function VxV:CreateWindow(options)
    options = options or {}
    local player = Players.LocalPlayer
    local touchMode = options.DeviceMode == "Mobile" or
        (options.DeviceMode ~= "Desktop" and UIS.TouchEnabled)
    local gui = make("ScreenGui", {
        Name = "VxV_lol_UI",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = true,
        DisplayOrder = 999,
    })
    local parented = pcall(function() gui.Parent = CoreGui end)
    if not parented then gui.Parent = player:WaitForChild("PlayerGui") end

    local window = {
        Gui = gui,
        Tabs = {},
        Visible = true,
        IsMobile = touchMode,
        _connections = {},
        _destroyed = false,
    }

    local shadow = make("Frame", {
        Name = "Shadow",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = touchMode and UDim2.new(0.92, 0, 0, 440) or (options.Size or UDim2.fromOffset(650, 440)),
        BackgroundColor3 = C.black,
        BackgroundTransparency = 0.35,
        BorderSizePixel = 0,
    }, gui)
    round(shadow, 16)

    local root = make("Frame", {
        Name = "Window",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = C.bg,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, shadow)
    round(root, 14)
    outline(root, C.line, 0.05, 1)
    local scale = make("UIScale", {Scale = 1}, root)
    make("UISizeConstraint", {
        MinSize = Vector2.new(300, 62),
        MaxSize = Vector2.new(850, 650),
    }, shadow)

    local top = make("Frame", {
        Name = "Topbar",
        Active = true,
        Size = UDim2.new(1, 0, 0, 62),
        BackgroundColor3 = C.panel,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, root)
    round(top, 14)
    make("Frame", {
        Name = "TopbarBottomFill",
        Position = UDim2.new(0, 0, 1, -15),
        Size = UDim2.new(1, 0, 0, 15),
        BackgroundColor3 = C.panel,
        BorderSizePixel = 0,
    }, top)
    make("Frame", {
        Position = UDim2.new(0, 0, 1, -1),
        Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = C.line,
        BorderSizePixel = 0,
    }, top)

    local dragArea = make("TextButton", {
        Name = "DragArea",
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(1, -100, 1, 0),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 1,
    }, top)

    local logo = make("Frame", {
        Position = UDim2.fromOffset(16, 14),
        Size = UDim2.fromOffset(34, 34),
        BackgroundColor3 = C.white,
        BorderSizePixel = 0,
    }, top)
    round(logo, 10)
    local logoText = text(logo, "V", 19, C.black, Enum.Font.GothamBlack)
    logoText.Size = UDim2.fromScale(1, 1)
    logoText.TextXAlignment = Enum.TextXAlignment.Center

    local title = text(top, options.Title or "VxV.lol", 15, C.text, Enum.Font.GothamBold)
    title.Position = UDim2.fromOffset(60, 11)
    title.Size = UDim2.new(1, -150, 0, 21)
    local subtitle = text(top, options.Subtitle or "UI FRAMEWORK", 9, C.muted, Enum.Font.GothamMedium)
    subtitle.Position = UDim2.fromOffset(61, 32)
    subtitle.Size = UDim2.new(1, -150, 0, 14)

    local close = make("TextButton", {
        Name = "Close",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -15, 0.5, 0),
        Size = UDim2.fromOffset(32, 32),
        BackgroundColor3 = C.panel3,
        BorderSizePixel = 0,
        Text = "×",
        TextColor3 = C.text,
        Font = Enum.Font.GothamMedium,
        TextSize = 23,
        AutoButtonColor = false,
    }, top)
    round(close, 9)
    close.MouseEnter:Connect(function() play(close, {BackgroundColor3 = Color3.fromRGB(75, 32, 36)}, 0.15) end)
    close.MouseLeave:Connect(function() play(close, {BackgroundColor3 = C.panel3}, 0.15) end)

    local minimize = make("TextButton", {
        Name = "Minimize",
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -55, 0.5, 0),
        Size = UDim2.fromOffset(32, 32),
        BackgroundColor3 = C.panel3,
        BorderSizePixel = 0,
        Text = "—",
        TextColor3 = C.text,
        Font = Enum.Font.GothamBold,
        TextSize = 17,
        AutoButtonColor = false,
    }, top)
    round(minimize, 9)

    local compact = make("TextButton", {
        Name = "VxVCompactBar",
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, -58),
        Size = UDim2.new(0, 220, 0, 38),
        BackgroundColor3 = C.panel,
        BorderSizePixel = 0,
        Text = "◆   VxV.lol     •     TAP TO RESTORE",
        TextColor3 = C.text,
        Font = Enum.Font.GothamSemibold,
        TextSize = 10,
        AutoButtonColor = false,
        Visible = false,
    }, gui)
    round(compact, 11)
    outline(compact, C.line, 0.05, 1)

    local body = make("Frame", {
        Position = UDim2.fromOffset(0, 63),
        Size = UDim2.new(1, 0, 1, -63),
        BackgroundTransparency = 1,
    }, root)

    local sidebarWidth = touchMode and 118 or 166
    local sidebar = make("Frame", {
        Size = UDim2.new(0, sidebarWidth, 1, 0),
        BackgroundColor3 = C.panel,
        BorderSizePixel = 0,
    }, body)
    make("Frame", {
        Position = UDim2.new(1, -1, 0, 0),
        Size = UDim2.new(0, 1, 1, 0),
        BackgroundColor3 = C.line,
        BorderSizePixel = 0,
    }, sidebar)
    local navCaption = text(sidebar, "NAVIGATION", 9, C.muted, Enum.Font.GothamBold)
    navCaption.Position = UDim2.fromOffset(13, 14)
    navCaption.Size = UDim2.new(1, -22, 0, 18)
    local tabList = make("ScrollingFrame", {
        Position = UDim2.fromOffset(8, 40),
        Size = UDim2.new(1, -16, 1, -50),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = C.muted,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(),
    }, sidebar)
    make("UIListLayout", {
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, tabList)

    local pages = make("Frame", {
        Position = UDim2.new(0, sidebarWidth, 0, 0),
        Size = UDim2.new(1, -sidebarWidth, 1, 0),
        BackgroundColor3 = C.bg,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, body)

    local launcher = make("TextButton", {
        Name = "VxVMenuButton",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -16, 0, 16),
        Size = UDim2.fromOffset(46, 46),
        BackgroundColor3 = C.panel,
        BorderSizePixel = 0,
        Text = "≡",
        TextColor3 = C.text,
        Font = Enum.Font.GothamBold,
        TextSize = 25,
        Visible = false,
        AutoButtonColor = false,
    }, gui)
    round(launcher, 13)
    outline(launcher, Color3.fromRGB(80, 80, 90), 0.05, 1)
    launcher.MouseEnter:Connect(function() play(launcher, {BackgroundColor3 = C.panel3}, 0.15) end)
    launcher.MouseLeave:Connect(function() play(launcher, {BackgroundColor3 = C.panel}, 0.15) end)

    local function setVisible(value)
        if window._destroyed or window.Visible == value then return end
        window.Visible = value
        if value then
            shadow.Visible = true
            launcher.Visible = false
            scale.Scale = 0.94
            root.BackgroundTransparency = 0.15
            play(scale, {Scale = 1}, 0.24, Enum.EasingStyle.Back)
            play(root, {BackgroundTransparency = 0}, 0.18)
        else
            play(scale, {Scale = 0.94}, 0.16, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
            play(root, {BackgroundTransparency = 1}, 0.14)
            task.delay(0.16, function()
                if not window.Visible and not window._destroyed then
                    shadow.Visible = false
                    launcher.Visible = touchMode
                end
            end)
        end
    end
    window.Toggle = function() setVisible(not window.Visible) end
    window.Open = function() setVisible(true) end
    window.Close = function()
        setVisible(false)
        safeCallback(options.OnClose)
    end
    local minimized = false
    window.Minimize = function()
        if window._destroyed or not window.Visible or minimized then return end
        minimized = true
        window.Visible = false
        -- Shrink the content from the bottom toward the header.
        play(body, {Size = UDim2.new(1, 0, 0, 0)}, 0.24, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
        play(shadow, {Size = UDim2.new(shadow.Size.X.Scale, shadow.Size.X.Offset, 0, 62)}, 0.24, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
        task.delay(0.25, function()
            if window._destroyed or not minimized then return end
            shadow.Visible = false
            compact.Visible = true
            compact.Position = UDim2.new(0.5, 0, 0, -58)
            play(compact, {Position = UDim2.new(0.5, 0, 0, 12)}, 0.25, Enum.EasingStyle.Quart)
        end)
    end
    local function restoreFromCompact()
        if window._destroyed then return end
        minimized = false
        play(compact, {Position = UDim2.new(0.5, 0, 0, -58)}, 0.16)
        task.delay(0.16, function()
            if compact.Parent then compact.Visible = false end
            shadow.Visible = true
            shadow.Size = touchMode and UDim2.new(0.92, 0, 0, 440) or (options.Size or UDim2.fromOffset(650, 440))
            body.Size = UDim2.new(1, 0, 1, -63)
            shadow.Position = UDim2.fromScale(0.5, 0.5)
            scale.Scale = 0.94
            play(scale, {Scale = 1}, 0.24, Enum.EasingStyle.Back)
        end)
    end
    compact.Activated:Connect(restoreFromCompact)
    minimize.Activated:Connect(window.Minimize)
    window.Destroy = function()
        if window._destroyed then return end
        window._destroyed = true
        for _, connection in ipairs(window._connections) do
            pcall(function() connection:Disconnect() end)
        end
        gui:Destroy()
    end
    close.Activated:Connect(window.Close)
    launcher.Activated:Connect(window.Open)

    -- Drag the window from its header.
    local dragging, dragInput, dragStart, startPos
    dragArea.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = shadow.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    dragArea.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    table.insert(window._connections, UIS.InputChanged:Connect(function(input)
        if dragging and (input == dragInput or input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
            local delta = input.Position - dragStart
            shadow.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end))
    if not touchMode then
        table.insert(window._connections, UIS.InputBegan:Connect(function(input, processed)
            if not processed and input.KeyCode == (options.ToggleKey or Enum.KeyCode.RightShift) then
                window.Toggle()
            end
        end))
    end

    local activeTab = nil
    local function makePage()
        local scroll = make("ScrollingFrame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = C.muted,
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            CanvasSize = UDim2.new(),
            Visible = false,
        }, pages)
        make("UIPadding", {
            PaddingTop = UDim.new(0, 18),
            PaddingBottom = UDim.new(0, 18),
            PaddingLeft = UDim.new(0, 18),
            PaddingRight = UDim.new(0, 18),
        }, scroll)
        make("UIListLayout", {
            Padding = UDim.new(0, 10),
            SortOrder = Enum.SortOrder.LayoutOrder,
        }, scroll)
        return scroll
    end

    local function selectTab(tab)
        if activeTab == tab then return end
        local old = activeTab
        activeTab = tab
        for _, item in ipairs(window.Tabs) do
            local selected = item == tab
            play(item.Button, {
                BackgroundColor3 = selected and C.panel3 or C.panel,
            }, 0.16)
            if item.IconLabel then
                play(item.IconLabel, {TextColor3 = selected and C.white or C.muted}, 0.16)
            end
            if item.NameLabel then
                play(item.NameLabel, {TextColor3 = selected and C.white or C.muted}, 0.16)
            end
            if item.Indicator then
                play(item.Indicator, {BackgroundTransparency = selected and 0 or 1}, 0.16)
            end
        end
        tab.Page.Visible = true
        tab.Page.Position = UDim2.fromOffset(old and 14 or 0, 0)
        tab.Page.CanvasPosition = Vector2.new(0, 0)
        play(tab.Page, {Position = UDim2.fromOffset(0, 0)}, 0.22, Enum.EasingStyle.Quart)
        if old then
            old.Page.Visible = false
        end
    end

    local function row(parent, height)
        local frame = make("Frame", {
            Size = UDim2.new(1, 0, 0, height),
            BackgroundColor3 = C.panel2,
            BorderSizePixel = 0,
        }, parent)
        round(frame, 10)
        outline(frame, C.line, 0.45, 1)
        return frame
    end

    local function addLabel(parent, name, description)
        local label = text(parent, name or "Item", 12, C.text, Enum.Font.GothamSemibold)
        label.Position = UDim2.fromOffset(13, description and 7 or 0)
        label.Size = UDim2.new(1, -26, 0, description and 19 or 40)
        if description then
            local desc = text(parent, description, 10, C.muted)
            desc.Position = UDim2.fromOffset(13, 27)
            desc.Size = UDim2.new(1, -26, 0, 16)
        end
        return label
    end

    function window:CreateTab(tabOptions)
        tabOptions = tabOptions or {}
        local tab = {Name = tabOptions.Name or "Tab"}
        tab.Page = makePage()
        tab.Button = make("TextButton", {
            Size = UDim2.new(1, 0, 0, 40),
            BackgroundColor3 = C.panel,
            BorderSizePixel = 0,
            Text = "",
            TextColor3 = C.muted,
            Font = Enum.Font.GothamSemibold,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            AutoButtonColor = false,
            ClipsDescendants = true,
        }, tabList)
        round(tab.Button, 9)
        local iconLabel = text(tab.Button, tabOptions.Icon or "•", 13, C.muted, Enum.Font.GothamBold)
        iconLabel.Position = UDim2.fromOffset(11, 0)
        iconLabel.Size = UDim2.fromOffset(18, 40)
        iconLabel.TextXAlignment = Enum.TextXAlignment.Center
        tab.IconLabel = iconLabel
        local nameLabel = text(tab.Button, tab.Name, 11, C.muted, Enum.Font.GothamSemibold)
        nameLabel.Position = UDim2.fromOffset(36, 0)
        nameLabel.Size = UDim2.new(1, -42, 1, 0)
        tab.NameLabel = nameLabel
        tab.Indicator = make("Frame", {
            Position = UDim2.new(0, 0, 0.22, 0),
            Size = UDim2.new(0, 3, 0.56, 0),
            BackgroundColor3 = C.white,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
        }, tab.Button)
        round(tab.Indicator, 3)
        tab.Button.Activated:Connect(function() selectTab(tab) end)

        function tab:CreateSection(name)
            local holder = make("Frame", {Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1}, self.Page)
            local label = text(holder, string.upper(name or "SECTION"), 9, C.muted, Enum.Font.GothamBold)
            label.Size = UDim2.fromScale(1, 1)
            local line = make("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, math.min(150, #tostring(name or "SECTION") * 7 + 18), 0.5, 0),
                Size = UDim2.new(1, -160, 0, 1),
                BackgroundColor3 = C.line,
                BorderSizePixel = 0,
            }, holder)
        end

        function tab:CreateParagraph(o)
            o = o or {}
            local height = o.Height or (o.Title and 82 or 66)
            local card = row(self.Page, height)
            local accent = make("Frame", {
                Position = UDim2.fromOffset(0, 13),
                Size = UDim2.new(0, 3, 1, -26),
                BackgroundColor3 = C.white,
                BorderSizePixel = 0,
            }, card)
            round(accent, 2)
            local heading = text(card, o.Title or "", 12, C.text, Enum.Font.GothamBold)
            heading.Position = UDim2.fromOffset(15, 10)
            heading.Size = UDim2.new(1, -28, 0, 20)
            local content = text(card, o.Content or "", 11, C.muted)
            content.Position = UDim2.fromOffset(15, o.Title and 32 or 10)
            content.Size = UDim2.new(1, -28, 1, o.Title and -40 or -20)
            content.TextWrapped = true
            content.TextYAlignment = Enum.TextYAlignment.Top
            content.TextTruncate = Enum.TextTruncate.None
        end

        function tab:CreateButton(o)
            o = o or {}
            local card = row(self.Page, o.Description and 62 or 48)
            addLabel(card, o.Name or "Button", o.Description)
            local action = make("TextButton", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -11, 0.5, 0),
                Size = UDim2.fromOffset(32, 30),
                BackgroundColor3 = C.panel3,
                BorderSizePixel = 0,
                Text = "›",
                TextColor3 = C.text,
                Font = Enum.Font.GothamBold,
                TextSize = 20,
                AutoButtonColor = false,
            }, card)
            round(action, 8)
            local function click()
                play(action, {BackgroundColor3 = C.white}, 0.08)
                task.delay(0.09, function()
                    if action.Parent then play(action, {BackgroundColor3 = C.panel3}, 0.18) end
                end)
                safeCallback(o.Callback)
            end
            action.Activated:Connect(click)
            card.MouseEnter:Connect(function() play(card, {BackgroundColor3 = C.panel3}, 0.12) end)
            card.MouseLeave:Connect(function() play(card, {BackgroundColor3 = C.panel2}, 0.12) end)
        end

        function tab:CreateToggle(o)
            o = o or {}
            local state = o.Default == true
            local card = row(self.Page, o.Description and 62 or 48)
            addLabel(card, o.Name or "Toggle", o.Description)
            local track = make("TextButton", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -12, 0.5, 0),
                Size = UDim2.fromOffset(42, 23),
                BackgroundColor3 = state and C.white or C.panel3,
                BorderSizePixel = 0,
                Text = "",
                AutoButtonColor = false,
            }, card)
            round(track, 12)
            local knob = make("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = state and UDim2.new(1, -20, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
                Size = UDim2.fromOffset(17, 17),
                BackgroundColor3 = state and C.black or C.muted,
                BorderSizePixel = 0,
            }, track)
            round(knob, 9)
            local function update(call)
                state = not state
                play(track, {BackgroundColor3 = state and C.white or C.panel3}, 0.16)
                play(knob, {
                    Position = state and UDim2.new(1, -20, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
                    BackgroundColor3 = state and C.black or C.muted,
                }, 0.16, Enum.EasingStyle.Back)
                if call ~= false then safeCallback(o.Callback, state) end
            end
            track.Activated:Connect(function() update(true) end)
        end

        function tab:CreateSlider(o)
            o = o or {}
            local min, max = tonumber(o.Min) or 0, tonumber(o.Max) or 100
            if max <= min then max = min + 1 end
            local value = math.clamp(tonumber(o.Default) or min, min, max)
            local card = row(self.Page, 68)
            local label = text(card, (o.Name or "Slider") .. "  " .. tostring(value), 11, C.text, Enum.Font.GothamSemibold)
            label.Position = UDim2.fromOffset(13, 7)
            label.Size = UDim2.new(1, -26, 0, 20)
            local bar = make("TextButton", {
                Position = UDim2.new(0, 13, 0, 43),
                Size = UDim2.new(1, -26, 0, 6),
                BackgroundColor3 = C.panel3,
                BorderSizePixel = 0,
                Text = "",
                AutoButtonColor = false,
            }, card)
            round(bar, 4)
            local fill = make("Frame", {
                Size = UDim2.new((value - min) / (max - min), 0, 1, 0),
                BackgroundColor3 = C.white,
                BorderSizePixel = 0,
            }, bar)
            round(fill, 4)
            local knob = make("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new((value - min) / (max - min), 0, 0.5, 0),
                Size = UDim2.fromOffset(14, 14),
                BackgroundColor3 = C.white,
                BorderSizePixel = 0,
            }, bar)
            round(knob, 8)
            local dragging = false
            local function setFromX(x)
                local alpha = math.clamp((x - bar.AbsolutePosition.X) / math.max(1, bar.AbsoluteSize.X), 0, 1)
                local raw = min + (max - min) * alpha
                value = o.WholeNumbers == false and raw or math.floor(raw + 0.5)
                local ratio = (value - min) / (max - min)
                fill.Size = UDim2.new(ratio, 0, 1, 0)
                knob.Position = UDim2.new(ratio, 0, 0.5, 0)
                label.Text = (o.Name or "Slider") .. "  " .. tostring(value)
                safeCallback(o.Callback, value)
            end
            bar.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    dragging = true
                    setFromX(input.Position.X)
                end
            end)
            table.insert(window._connections, UIS.InputChanged:Connect(function(input)
                if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                    setFromX(input.Position.X)
                end
            end))
            table.insert(window._connections, UIS.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    dragging = false
                end
            end))
        end

        function tab:CreateDropdown(o)
            o = o or {}
            local optionsList = o.Options or {}
            local selected = o.Default or optionsList[1] or "Select"
            local expanded = false
            local card = row(self.Page, 50)
            addLabel(card, o.Name or "Dropdown")
            local chosen = make("TextButton", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -10, 0.5, 0),
                Size = UDim2.new(0.48, 0, 0, 30),
                BackgroundColor3 = C.panel3,
                BorderSizePixel = 0,
                Text = tostring(selected) .. "  ▾",
                TextColor3 = C.text,
                Font = Enum.Font.Gotham,
                TextSize = 10,
                AutoButtonColor = false,
            }, card)
            round(chosen, 7)
            local list = make("Frame", {
                Position = UDim2.new(0, 0, 1, 5),
                Size = UDim2.new(1, 0, 0, 0),
                BackgroundColor3 = C.panel,
                BorderSizePixel = 0,
                ClipsDescendants = true,
                Visible = false,
                ZIndex = 10,
            }, card)
            round(list, 8)
            outline(list, C.line, 0, 1)
            local layout = make("UIListLayout", {Padding = UDim.new(0, 3)}, list)
            local function collapse()
                expanded = false
                play(list, {Size = UDim2.new(1, 0, 0, 0)}, 0.14)
                task.delay(0.15, function() if list.Parent then list.Visible = false end end)
            end
            chosen.Activated:Connect(function()
                expanded = not expanded
                if expanded then
                    list.Visible = true
                    play(list, {Size = UDim2.new(1, 0, 0, math.min(#optionsList, 5) * 29 + 8)}, 0.18)
                else collapse() end
            end)
            for index, option in ipairs(optionsList) do
                local choice = make("TextButton", {
                    LayoutOrder = index,
                    Size = UDim2.new(1, -8, 0, 26),
                    Position = UDim2.fromOffset(4, 0),
                    BackgroundColor3 = C.panel,
                    BorderSizePixel = 0,
                    Text = tostring(option),
                    TextColor3 = C.text,
                    Font = Enum.Font.Gotham,
                    TextSize = 10,
                    AutoButtonColor = false,
                    ZIndex = 11,
                }, list)
                choice.Activated:Connect(function()
                    selected = option
                    chosen.Text = tostring(selected) .. "  ▾"
                    collapse()
                    safeCallback(o.Callback, selected)
                end)
                choice.MouseEnter:Connect(function() play(choice, {BackgroundColor3 = C.panel3}, 0.1) end)
                choice.MouseLeave:Connect(function() play(choice, {BackgroundColor3 = C.panel}, 0.1) end)
            end
        end

        function tab:CreateKeybind(o)
            o = o or {}
            local current = o.Default or options.ToggleKey or Enum.KeyCode.RightShift
            local waiting = false
            local card = row(self.Page, 52)
            addLabel(card, o.Name or "Menu key", "Click the key field, then press any keyboard key.")
            local keyButton = make("TextButton", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -10, 0.5, 0),
                Size = UDim2.fromOffset(112, 30),
                BackgroundColor3 = C.panel3,
                BorderSizePixel = 0,
                Text = current.Name,
                TextColor3 = C.white,
                Font = Enum.Font.GothamSemibold,
                TextSize = 10,
                AutoButtonColor = false,
            }, card)
            round(keyButton, 7)
            keyButton.Activated:Connect(function()
                waiting = true
                keyButton.Text = "PRESS A KEY..."
            end)
            local connection
            connection = UIS.InputBegan:Connect(function(input, processed)
                if waiting and input.UserInputType == Enum.UserInputType.Keyboard then
                    current = input.KeyCode
                    waiting = false
                    keyButton.Text = current.Name
                    options.ToggleKey = current
                    safeCallback(o.Callback, current)
                end
            end)
            table.insert(window._connections, connection)
        end

        function tab:CreateInput(o)
            o = o or {}
            local card = row(self.Page, 54)
            addLabel(card, o.Name or "Input", o.Description)
            local box = make("TextBox", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -10, 0.5, 0),
                Size = UDim2.new(0.5, 0, 0, 32),
                BackgroundColor3 = C.panel3,
                BorderSizePixel = 0,
                Text = o.Default or "",
                PlaceholderText = o.Placeholder or "Enter text...",
                PlaceholderColor3 = C.muted,
                TextColor3 = C.text,
                Font = Enum.Font.Gotham,
                TextSize = 10,
                ClearTextOnFocus = false,
            }, card)
            round(box, 7)
            box.FocusLost:Connect(function(enterPressed)
                safeCallback(o.Callback, box.Text, enterPressed)
            end)
        end

        table.insert(window.Tabs, tab)
        if #window.Tabs == 1 then selectTab(tab) end
        return tab
    end

    function window:Notify(o)
        o = o or {}
        local notice = make("Frame", {
            AnchorPoint = Vector2.new(1, 1),
            Position = UDim2.new(1, -18, 1, 80),
            Size = UDim2.fromOffset(touchMode and 250 or 290, 76),
            BackgroundColor3 = C.panel,
            BorderSizePixel = 0,
            ZIndex = 30,
        }, gui)
        round(notice, 11)
        outline(notice, C.line, 0, 1)
        local heading = text(notice, o.Title or "VxV.lol", 12, C.text, Enum.Font.GothamBold)
        heading.Position = UDim2.fromOffset(13, 10)
        heading.Size = UDim2.new(1, -26, 0, 20)
        local message = text(notice, o.Content or "", 10, C.muted)
        message.Position = UDim2.fromOffset(13, 33)
        message.Size = UDim2.new(1, -26, 0, 30)
        message.TextWrapped = true
        play(notice, {Position = UDim2.new(1, -18, 1, -18)}, 0.25, Enum.EasingStyle.Back)
        task.delay(tonumber(o.Duration) or 3, function()
            if notice.Parent then
                play(notice, {Position = UDim2.new(1, -18, 1, 90)}, 0.18)
                task.delay(0.2, function() if notice.Parent then notice:Destroy() end end)
            end
        end)
    end

    return window
end

return setmetatable({}, VxV)
