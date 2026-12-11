--[[
    VxV.lol UI Library
    Version: 2.0.0
    Runtime: Roblox client / executor environments exposing the Roblox UI API
    License: MIT
    Usage:
      local VxV = loadstring(game:HttpGet("https://raw.githubusercontent.com/WacxScripts/VxV.lol.Ui/main/dist/VxV.lua"))()
      local Window = VxV:CreateWindow({Title="VxV.lol", Subtitle="UI Library"})
      local Tab = Window:CreateTab({Name="Home", Icon="⌂"})
      Tab:CreateButton({Name="Test", Callback=function() print("Clicked") end})
]]

local VxV = {Version = "2.0.0", Name = "VxV.lol"}
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

local THEME = {
    Background = Color3.fromRGB(9, 9, 11),
    Surface = Color3.fromRGB(15, 15, 18),
    Surface2 = Color3.fromRGB(21, 21, 25),
    Surface3 = Color3.fromRGB(29, 29, 34),
    Stroke = Color3.fromRGB(43, 43, 49),
    Text = Color3.fromRGB(245, 245, 247),
    Muted = Color3.fromRGB(145, 145, 155),
    Dim = Color3.fromRGB(94, 94, 104),
    Accent = Color3.fromRGB(238, 238, 242),
    Good = Color3.fromRGB(105, 210, 145),
    Bad = Color3.fromRGB(235, 105, 105),
}

local function tween(object, duration, properties, style, direction)
    if not object or not object.Parent then return end
    local info = TweenInfo.new(duration or 0.2, style or Enum.EasingStyle.Quart, direction or Enum.EasingDirection.Out)
    local tw = TweenService:Create(object, info, properties)
    tw:Play()
    return tw
end

local function corner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 10)
    c.Parent = parent
    return c
end

local function stroke(parent, color, transparency, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color or THEME.Stroke
    s.Transparency = transparency or 0
    s.Thickness = thickness or 1
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = parent
    return s
end

local function padding(parent, left, right, top, bottom)
    local p = Instance.new("UIPadding")
    p.PaddingLeft = UDim.new(0, left or 0)
    p.PaddingRight = UDim.new(0, right or 0)
    p.PaddingTop = UDim.new(0, top or 0)
    p.PaddingBottom = UDim.new(0, bottom or 0)
    p.Parent = parent
    return p
end

local function label(parent, value, size, color, font)
    local t = Instance.new("TextLabel")
    t.BackgroundTransparency = 1
    t.Text = tostring(value or "")
    t.TextSize = size or 13
    t.TextColor3 = color or THEME.Text
    t.Font = font or Enum.Font.Gotham
    t.TextXAlignment = Enum.TextXAlignment.Left
    t.TextYAlignment = Enum.TextYAlignment.Center
    t.RichText = false
    t.Parent = parent
    return t
end

local function button(parent, name, size, position)
    local b = Instance.new("TextButton")
    b.Name = name or "Button"
    b.Size = size or UDim2.new(1, 0, 0, 38)
    b.Position = position or UDim2.new()
    b.BackgroundColor3 = THEME.Surface2
    b.BorderSizePixel = 0
    b.Text = ""
    b.AutoButtonColor = false
    b.Parent = parent
    corner(b, 9)
    return b
end

local function make(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props or {}) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local function safeDestroy(object)
    if object then pcall(function() object:Destroy() end) end
end

local function getParent()
    local ok, result = pcall(function() return gethui() end)
    if ok and result then return result end
    return CoreGui
end

local function isTouch()
    return UIS.TouchEnabled and not UIS.KeyboardEnabled
end

function VxV:CreateWindow(options)
    options = options or {}
    local old = getParent():FindFirstChild("VxV_UI")
    if old then safeDestroy(old) end

    local touch = isTouch()
    local width = touch and 570 or (options.Width or 680)
    local height = touch and 390 or (options.Height or 465)
    local connections, tabs = {}, {}
    local window = {Tabs = tabs, Visible = true, Destroyed = false, _connections = connections}
    local selectedTab
    local currentKey = options.ToggleKey or Enum.KeyCode.RightShift
    local dragging, dragStart, startPos = false, nil, nil
    local minimized = false
    local pageCounter = 0

    local gui = make("ScreenGui", {
        Name = "VxV_UI",
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
    }, getParent())
    window.Gui = gui

    local shade = make("Frame", {
        Name = "Backdrop",
        BackgroundColor3 = Color3.new(0,0,0),
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1,1),
        Visible = false,
        ZIndex = 1,
    }, gui)

    local shell = make("Frame", {
        Name = "Window",
        AnchorPoint = Vector2.new(0.5,0.5),
        Position = UDim2.fromScale(0.5,0.52),
        Size = UDim2.fromOffset(width,height),
        BackgroundColor3 = THEME.Background,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 2,
    }, gui)
    corner(shell, 16)
    stroke(shell, THEME.Stroke, 0.12, 1)
    window.Frame = shell

    local scale = make("UIScale", {Scale = 0.94}, shell)
    local top = make("Frame", {
        Name = "Header",
        Size = UDim2.new(1,0,0,66),
        BackgroundColor3 = THEME.Surface,
        BorderSizePixel = 0,
        ZIndex = 3,
        Active = true,
    }, shell)
    corner(top, 16)
    make("Frame", {
        Name = "HeaderSeam",
        Position = UDim2.new(0,0,1,-14),
        Size = UDim2.new(1,0,0,14),
        BackgroundColor3 = THEME.Surface,
        BorderSizePixel = 0,
        ZIndex = 3,
    }, top)
    local title = label(top, options.Title or "VxV.lol", 16, THEME.Text, Enum.Font.GothamBold)
    title.Position = UDim2.fromOffset(22,10)
    title.Size = UDim2.new(1,-150,0,24)
    title.ZIndex = 5
    local subtitle = label(top, options.Subtitle or "DARK INTERFACE", 9, THEME.Muted, Enum.Font.GothamMedium)
    subtitle.Position = UDim2.fromOffset(23,36)
    subtitle.Size = UDim2.new(1,-150,0,15)
    subtitle.ZIndex = 5

    local controls = make("Frame", {
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(1,0.5),
        Position = UDim2.new(1,-14,0.5,0),
        Size = UDim2.fromOffset(104,34),
        ZIndex = 10,
    }, top)
    local function windowControl(textValue, x, color)
        local b = button(controls, "WindowControl", UDim2.fromOffset(30,30), UDim2.fromOffset(x,2))
        b.BackgroundColor3 = THEME.Surface3
        b.ZIndex = 11
        local t = label(b,textValue,16,color or THEME.Muted,Enum.Font.GothamBold)
        t.Size = UDim2.fromScale(1,1)
        t.TextXAlignment = Enum.TextXAlignment.Center
        t.ZIndex = 12
        b.MouseEnter:Connect(function() tween(b,0.12,{BackgroundColor3=THEME.Stroke}) end)
        b.MouseLeave:Connect(function() tween(b,0.12,{BackgroundColor3=THEME.Surface3}) end)
        return b
    end
    local minimizeButton = windowControl("—",0)
    local closeButton = windowControl("×",38,THEME.Bad)

    local body = make("Frame", {
        Name = "Body",
        Position = UDim2.fromOffset(0,66),
        Size = UDim2.new(1,0,1,-66),
        BackgroundTransparency = 1,
        ZIndex = 3,
    }, shell)
    local sideWidth = touch and 158 or 176
    local sidebar = make("Frame", {
        Name = "Sidebar",
        Size = UDim2.new(0,sideWidth,1,0),
        BackgroundColor3 = THEME.Surface,
        BorderSizePixel = 0,
        ZIndex = 3,
    }, body)
    local navTitle = label(sidebar,"NAVIGATION",9,THEME.Dim,Enum.Font.GothamBold)
    navTitle.Position = UDim2.fromOffset(18,17)
    navTitle.Size = UDim2.new(1,-30,0,18)
    local nav = make("ScrollingFrame", {
        Name = "Navigation",
        Position = UDim2.fromOffset(10,44),
        Size = UDim2.new(1,-20,1,-56),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = THEME.Dim,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ZIndex = 4,
    }, sidebar)
    local navLayout = make("UIListLayout",{Padding=UDim.new(0,7),SortOrder=Enum.SortOrder.LayoutOrder},nav)

    local divider = make("Frame", {
        Position = UDim2.new(0,sideWidth,0,0),
        Size = UDim2.new(0,1,1,0),
        BackgroundColor3 = THEME.Stroke,
        BorderSizePixel = 0,
        ZIndex = 4,
    }, body)

    local content = make("Frame", {
        Name = "Content",
        Position = UDim2.fromOffset(sideWidth+1,0),
        Size = UDim2.new(1,-sideWidth-1,1,0),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        ZIndex = 3,
    }, body)

    local function notify(data)
        data = type(data)=="table" and data or {Content=tostring(data)}
        local toast = make("Frame",{
            AnchorPoint=Vector2.new(1,0),
            Position=UDim2.new(1,330,0,18),
            Size=UDim2.fromOffset(290,76),
            BackgroundColor3=THEME.Surface2,
            BorderSizePixel=0,
            ZIndex=100,
        },gui)
        corner(toast,12); stroke(toast,THEME.Stroke,0.05)
        local accent=make("Frame",{Size=UDim2.new(0,3,1,-22),Position=UDim2.fromOffset(0,11),BackgroundColor3=THEME.Accent,BorderSizePixel=0,ZIndex=101},toast)
        corner(accent,3)
        local h=label(toast,data.Title or "VxV.lol",12,THEME.Text,Enum.Font.GothamBold)
        h.Position=UDim2.fromOffset(16,10); h.Size=UDim2.new(1,-28,0,20); h.ZIndex=102
        local c=label(toast,data.Content or "",10,THEME.Muted,Enum.Font.Gotham)
        c.Position=UDim2.fromOffset(16,32); c.Size=UDim2.new(1,-28,0,32); c.TextWrapped=true; c.ZIndex=102
        tween(toast,0.32,{Position=UDim2.new(1,-18,0,18)},Enum.EasingStyle.Quart)
        task.delay(data.Duration or 3,function()
            if toast.Parent then
                tween(toast,0.22,{Position=UDim2.new(1,320,0,18)})
                task.delay(0.24,function() safeDestroy(toast) end)
            end
        end)
    end
    window.Notify = notify

    local function setSelected(tab)
        if selectedTab==tab then return end
        selectedTab=tab
        for _,item in ipairs(tabs) do
            local active=item==tab
            tween(item.Button,0.16,{BackgroundColor3=active and THEME.Surface3 or THEME.Surface})
            tween(item.Indicator,0.16,{BackgroundTransparency=active and 0 or 1})
            tween(item.Icon,0.16,{TextColor3=active and THEME.Text or THEME.Muted})
            tween(item.NameLabel,0.16,{TextColor3=active and THEME.Text or THEME.Muted})
            item.Page.Visible=active
            if active then
                item.Page.Position=UDim2.fromOffset(12,0)
                tween(item.Page,0.22,{Position=UDim2.fromOffset(0,0)},Enum.EasingStyle.Quart)
            end
        end
    end

    local function addControl(tab, config, kind)
        config=config or {}
        local card=make("Frame",{
            Name=kind,
            Size=UDim2.new(1,0,0,kind=="Paragraph" and 74 or 58),
            BackgroundColor3=THEME.Surface,
            BorderSizePixel=0,
            ZIndex=5,
        },tab.List)
        corner(card,10); stroke(card,THEME.Stroke,0.55)
        local name=label(card,config.Name or config.Title or kind,12,THEME.Text,Enum.Font.GothamSemibold)
        name.Position=UDim2.fromOffset(14,7); name.Size=UDim2.new(1,-28,0,21); name.ZIndex=6
        local descText=config.Description or (kind=="Paragraph" and config.Content) or ""
        if descText~="" then
            local desc=label(card,descText,10,THEME.Muted,Enum.Font.Gotham)
            desc.Position=UDim2.fromOffset(14,29); desc.Size=UDim2.new(1,-28,0,20); desc.ZIndex=6
            desc.TextTruncate=Enum.TextTruncate.AtEnd
        end
        return card,name
    end

    local function addTab(tabOptions)
        tabOptions=tabOptions or {}
        pageCounter=pageCounter+1
        local tab={Name=tabOptions.Name or ("Tab "..pageCounter),Options=tabOptions}
        tab.Button=button(nav,"Nav_"..pageCounter,UDim2.new(1,0,0,42))
        tab.Button.LayoutOrder=pageCounter
        local icon=label(tab.Button,tabOptions.Icon or "•",14,THEME.Muted,Enum.Font.GothamBold)
        icon.Position=UDim2.fromOffset(10,0); icon.Size=UDim2.fromOffset(26,42); icon.TextXAlignment=Enum.TextXAlignment.Center; icon.ZIndex=7
        tab.Icon=icon
        local n=label(tab.Button,tab.Name,11,THEME.Muted,Enum.Font.GothamSemibold)
        n.Position=UDim2.fromOffset(43,0); n.Size=UDim2.new(1,-51,1,0); n.ZIndex=7
        tab.NameLabel=n
        tab.Indicator=make("Frame",{Position=UDim2.new(0,0,0.2,0),Size=UDim2.new(0,3,0.6,0),BackgroundColor3=THEME.Accent,BackgroundTransparency=1,BorderSizePixel=0,ZIndex=8},tab.Button)
        corner(tab.Indicator,3)
        tab.Page=make("Frame",{Name="Page_"..pageCounter,Size=UDim2.fromScale(1,1),BackgroundTransparency=1,Visible=false,ZIndex=4},content)
        tab.List=make("ScrollingFrame",{
            Name="Controls",
            Position=UDim2.fromOffset(18,16),
            Size=UDim2.new(1,-36,1,-32),
            BackgroundTransparency=1,
            BorderSizePixel=0,
            ScrollBarThickness=3,
            ScrollBarImageColor3=THEME.Dim,
            CanvasSize=UDim2.new(),
            AutomaticCanvasSize=Enum.AutomaticSize.Y,
            ZIndex=5,
        },tab.Page)
        make("UIListLayout",{Padding=UDim.new(0,9),SortOrder=Enum.SortOrder.LayoutOrder},tab.List)
        tab.Button.MouseButton1Click:Connect(function() setSelected(tab) end)
        tab.Button.MouseEnter:Connect(function() if selectedTab~=tab then tween(tab.Button,0.12,{BackgroundColor3=THEME.Surface2}) end end)
        tab.Button.MouseLeave:Connect(function() if selectedTab~=tab then tween(tab.Button,0.12,{BackgroundColor3=THEME.Surface}) end end)

        function tab:CreateSection(textValue)
            local section=label(self.List,string.upper(textValue or "SECTION"),9,THEME.Dim,Enum.Font.GothamBold)
            section.Size=UDim2.new(1,0,0,24)
            section.LayoutOrder=#self.List:GetChildren()+1
            return section
        end
        function tab:CreateParagraph(cfg)
            local card=addControl(self,cfg,"Paragraph")
            return card
        end
        function tab:CreateButton(cfg)
            local card=addControl(self,cfg,"Button")
            local hit=button(card,"Action",UDim2.fromOffset(74,30),UDim2.new(1,-88,0.5,-15))
            hit.BackgroundColor3=THEME.Surface3
            local txt=label(hit,cfg.ButtonText or "Run",10,THEME.Text,Enum.Font.GothamBold)
            txt.Size=UDim2.fromScale(1,1); txt.TextXAlignment=Enum.TextXAlignment.Center; txt.ZIndex=8
            hit.MouseButton1Click:Connect(function()
                tween(hit,0.1,{BackgroundColor3=THEME.Stroke})
                task.delay(0.12,function() if hit.Parent then tween(hit,0.14,{BackgroundColor3=THEME.Surface3}) end end)
                if cfg.Callback then task.spawn(cfg.Callback) end
            end)
            return {Instance=card}
        end
        function tab:CreateToggle(cfg)
            cfg=cfg or {}; local value=cfg.Default==true
            local card=addControl(self,cfg,"Toggle")
            local track=make("Frame",{AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-15,0.5,0),Size=UDim2.fromOffset(39,22),BackgroundColor3=value and THEME.Accent or THEME.Surface3,BorderSizePixel=0,ZIndex=7},card)
            corner(track,20)
            local knob=make("Frame",{Position=value and UDim2.fromOffset(20,3) or UDim2.fromOffset(3,3),Size=UDim2.fromOffset(16,16),BackgroundColor3=value and THEME.Background or THEME.Text,BorderSizePixel=0,ZIndex=8},track)
            corner(knob,20)
            local hit=button(card,"ToggleHit",UDim2.new(1,0,1,0)); hit.BackgroundTransparency=1; hit.ZIndex=9
            local function set(v,callback)
                value=not not v
                tween(track,0.16,{BackgroundColor3=value and THEME.Accent or THEME.Surface3})
                tween(knob,0.16,{Position=value and UDim2.fromOffset(20,3) or UDim2.fromOffset(3,3),BackgroundColor3=value and THEME.Background or THEME.Text})
                if callback~=false and cfg.Callback then task.spawn(cfg.Callback,value) end
            end
            hit.MouseButton1Click:Connect(function() set(not value) end)
            return {Instance=card,SetValue=set,GetValue=function() return value end}
        end
        function tab:CreateSlider(cfg)
            cfg=cfg or {}; local min=cfg.Min or 0; local max=cfg.Max or 100; local value=math.clamp(cfg.Default or min,min,max)
            local card=addControl(self,cfg,"Slider")
            local valueLabel=label(card,tostring(value),10,THEME.Text,Enum.Font.GothamBold)
            valueLabel.Position=UDim2.new(1,-62,0,8); valueLabel.Size=UDim2.fromOffset(48,18); valueLabel.TextXAlignment=Enum.TextXAlignment.Right
            local rail=make("Frame",{Position=UDim2.new(0,14,1,-13),Size=UDim2.new(1,-28,0,4),BackgroundColor3=THEME.Surface3,BorderSizePixel=0,ZIndex=7},card); corner(rail,4)
            local ratio=(value-min)/math.max(max-min,0.0001)
            local fill=make("Frame",{Size=UDim2.new(ratio,0,1,0),BackgroundColor3=THEME.Accent,BorderSizePixel=0,ZIndex=8},rail); corner(fill,4)
            local knob=make("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.new(ratio,0,0.5,0),Size=UDim2.fromOffset(12,12),BackgroundColor3=THEME.Text,BorderSizePixel=0,ZIndex=9},rail); corner(knob,8)
            local active=false
            local function set(v,callback)
                value=math.clamp(v,min,max); local r=(value-min)/math.max(max-min,0.0001)
                fill.Size=UDim2.new(r,0,1,0); knob.Position=UDim2.new(r,0,0.5,0); valueLabel.Text=tostring(math.floor(value*100+0.5)/100)
                if callback~=false and cfg.Callback then task.spawn(cfg.Callback,value) end
            end
            rail.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then active=true; local r=math.clamp((i.Position.X-rail.AbsolutePosition.X)/rail.AbsoluteSize.X,0,1); set(min+(max-min)*r) end end)
            table.insert(connections,UIS.InputChanged:Connect(function(i) if active and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then local r=math.clamp((i.Position.X-rail.AbsolutePosition.X)/rail.AbsoluteSize.X,0,1); set(min+(max-min)*r) end end))
            table.insert(connections,UIS.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then active=false end end))
            return {Instance=card,SetValue=set,GetValue=function() return value end}
        end
        function tab:CreateInput(cfg)
            cfg=cfg or {}; local card=addControl(self,cfg,"Input")
            local box=make("TextBox",{AnchorPoint=Vector2.new(1,0.5),Position=UDim2.new(1,-12,0.5,0),Size=UDim2.new(0.48,0,0,31),BackgroundColor3=THEME.Surface3,BorderSizePixel=0,Text=cfg.Default or "",PlaceholderText=cfg.Placeholder or "Enter text...",TextColor3=THEME.Text,PlaceholderColor3=THEME.Dim,TextSize=10,Font=Enum.Font.Gotham,ClearTextOnFocus=false,ZIndex=7},card)
            corner(box,7); padding(box,8,8,0,0)
            box.FocusLost:Connect(function(enter) if cfg.Callback then task.spawn(cfg.Callback,box.Text,enter) end end)
            return {Instance=card,Input=box,GetValue=function() return box.Text end,SetValue=function(_,v) box.Text=tostring(v) end}
        end
        function tab:CreateDropdown(cfg)
            cfg=cfg or {}; local values=cfg.Options or {}; local selected=cfg.Default
            local card=addControl(self,cfg,"Dropdown")
            local choice=button(card,"Choice",UDim2.new(0.48,0,0,31),UDim2.new(1,-12,0.5,-15)); choice.AnchorPoint=Vector2.new(1,0)
            local choiceText=label(choice,tostring(selected or "Select"),10,THEME.Text,Enum.Font.Gotham); choiceText.Position=UDim2.fromOffset(9,0); choiceText.Size=UDim2.new(1,-26,1,0); choiceText.ZIndex=8
            local arrow=label(choice,"⌄",14,THEME.Muted,Enum.Font.GothamBold); arrow.Position=UDim2.new(1,-22,0,0); arrow.Size=UDim2.fromOffset(18,31); arrow.TextXAlignment=Enum.TextXAlignment.Center; arrow.ZIndex=8
            local popup=make("Frame",{Position=UDim2.new(0,0,1,5),Size=UDim2.new(1,0,0,0),BackgroundColor3=THEME.Surface2,BorderSizePixel=0,ClipsDescendants=true,Visible=false,ZIndex=30},choice); corner(popup,8); stroke(popup,THEME.Stroke)
            local list=make("ScrollingFrame",{Size=UDim2.fromScale(1,1),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=2,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,ZIndex=31},popup)
            make("UIListLayout",{Padding=UDim.new(0,3)},list); padding(list,5,5,5,5)
            local function choose(v) selected=v; choiceText.Text=tostring(v); popup.Visible=false; tween(popup,0.16,{Size=UDim2.new(1,0,0,0)}); if cfg.Callback then task.spawn(cfg.Callback,v) end end
            for _,v in ipairs(values) do
                local opt=button(list,"Option",UDim2.new(1,0,0,29)); opt.BackgroundColor3=THEME.Surface2
                local tx=label(opt,tostring(v),10,THEME.Text); tx.Position=UDim2.fromOffset(8,0); tx.Size=UDim2.fromScale(1,1); tx.ZIndex=33
                opt.MouseButton1Click:Connect(function() choose(v) end)
            end
            choice.MouseButton1Click:Connect(function()
                popup.Visible=not popup.Visible
                if popup.Visible then tween(popup,0.18,{Size=UDim2.new(1,0,0,math.min(#values*32+10,150))}) else tween(popup,0.14,{Size=UDim2.new(1,0,0,0)}) end
            end)
            return {Instance=card,GetValue=function() return selected end,SetValue=function(_,v) choose(v) end}
        end
        function tab:CreateKeybind(cfg)
            cfg=cfg or {}; local key=cfg.Default or Enum.KeyCode.Unknown; local listening=false
            local card=addControl(self,cfg,"Keybind")
            local keyButton=button(card,"Key",UDim2.fromOffset(100,30),UDim2.new(1,-112,0.5,-15)); keyButton.BackgroundColor3=THEME.Surface3
            local keyText=label(keyButton,key.Name,10,THEME.Text,Enum.Font.GothamBold); keyText.Size=UDim2.fromScale(1,1); keyText.TextXAlignment=Enum.TextXAlignment.Center; keyText.ZIndex=8
            keyButton.MouseButton1Click:Connect(function() listening=true; keyText.Text="Press key..." end)
            table.insert(connections,UIS.InputBegan:Connect(function(input,processed)
                if processed then return end
                if listening and input.UserInputType==Enum.UserInputType.Keyboard then
                    key=input.KeyCode; listening=false; keyText.Text=key.Name
                    if cfg.Callback then task.spawn(cfg.Callback,key) end
                elseif not listening and input.KeyCode==key and cfg.OnPressed then task.spawn(cfg.OnPressed) end
            end))
            return {Instance=card,GetValue=function() return key end,SetValue=function(_,v) key=v; keyText.Text=v.Name end}
        end
        table.insert(tabs,tab)
        return tab
    end

    function window:CreateTab(cfg) return addTab(cfg) end
    function window:Toggle()
        if self.Destroyed or minimized then return end
        self.Visible=not self.Visible
        if self.Visible then
            shell.Visible=true; tween(scale,0.22,{Scale=1},Enum.EasingStyle.Back); tween(shade,0.18,{BackgroundTransparency=1})
        else
            tween(scale,0.16,{Scale=0.94},Enum.EasingStyle.Quart,Enum.EasingDirection.In)
            task.delay(0.17,function() if not self.Visible and shell.Parent then shell.Visible=false end end)
        end
    end
    function window:Minimize()
        if self.Destroyed or minimized then return end
        minimized=true; self.Visible=false
        tween(body,0.22,{Size=UDim2.new(1,0,0,0)},Enum.EasingStyle.Quart,Enum.EasingDirection.In)
        tween(shell,0.24,{Size=UDim2.fromOffset(width,66)},Enum.EasingStyle.Quart,Enum.EasingDirection.In)
        task.delay(0.25,function()
            if self.Destroyed then return end
            shell.Visible=false
            compact.Visible=true
            local targetPosition = touch and UDim2.new(1,-126,0,14) or UDim2.new(0.5,0,0,14)
            compact.Position = touch and UDim2.new(1,-126,0,-55) or UDim2.new(0.5,0,0,-55)
            tween(compact,0.28,{Position=targetPosition},Enum.EasingStyle.Back)
        end)
    end
    function window:Restore()
        if self.Destroyed then return end
        minimized=false; compact.Visible=false; shell.Visible=true; shell.Size=UDim2.fromOffset(width,66)
        body.Size=UDim2.new(1,0,1,-66)
        tween(shell,0.26,{Size=UDim2.fromOffset(width,height)},Enum.EasingStyle.Quart)
        tween(scale,0.26,{Scale=1},Enum.EasingStyle.Back)
        self.Visible=true
    end
    function window:SetKeybind(key) currentKey=key end
    function window:Destroy()
        if self.Destroyed then return end
        self.Destroyed=true
        for _,c in ipairs(connections) do pcall(function() c:Disconnect() end) end
        safeDestroy(gui)
    end

    local compactStart = touch and UDim2.new(1,-126,0,-55) or UDim2.new(0.5,-56,0,-55)
    local compact=button(gui,"VxV_Compact",UDim2.fromOffset(112,38),compactStart)
    compact.Visible=false; compact.BackgroundColor3=THEME.Surface; compact.ZIndex=50
    stroke(compact,THEME.Stroke,0.05)
    local compactText=label(compact,"VxV.lol  +",11,THEME.Text,Enum.Font.GothamBold)
    compactText.Size=UDim2.fromScale(1,1); compactText.TextXAlignment=Enum.TextXAlignment.Center; compactText.ZIndex=51
    compact.MouseButton1Click:Connect(function() window:Restore() end)

    minimizeButton.MouseButton1Click:Connect(function() window:Minimize() end)
    closeButton.MouseButton1Click:Connect(function() window:Destroy() end)

    local dragArea=make("TextButton",{Name="DragArea",Position=UDim2.fromOffset(0,0),Size=UDim2.new(1,-116,1,0),BackgroundTransparency=1,Text="",AutoButtonColor=false,ZIndex=6},top)
    dragArea.InputBegan:Connect(function(input)
        if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
            dragging=true; dragStart=input.Position; startPos=shell.Position
        end
    end)
    dragArea.InputChanged:Connect(function(input)
        if input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch then dragStart=dragStart or input.Position end
    end)
    table.insert(connections,UIS.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch) then
            local delta=input.Position-dragStart
            shell.Position=UDim2.new(startPos.X.Scale,startPos.X.Offset+delta.X,startPos.Y.Scale,startPos.Y.Offset+delta.Y)
        end
    end))
    table.insert(connections,UIS.InputEnded:Connect(function(input)
        if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then dragging=false end
    end))
    table.insert(connections,UIS.InputBegan:Connect(function(input,processed)
        if not processed and input.UserInputType==Enum.UserInputType.Keyboard and input.KeyCode==currentKey then window:Toggle() end
    end))

    window:CreateTab({Name="Home",Icon="⌂"})
    setSelected(tabs[1])
    shell.Visible=true
    tween(scale,0.28,{Scale=1},Enum.EasingStyle.Back)
    notify({Title=options.Title or "VxV.lol",Content="Interface loaded successfully.",Duration=2.5})
    return window
end

return VxV
