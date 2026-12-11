--!strict
local Theme = require(script.Parent.Parent.Visual.Theme)
local Factory = require(script.Parent.Parent.Visual.Factory)
local TweenManager = require(script.Parent.Parent.Animation.TweenManager)
local ComponentFactory = require(script.Parent.Parent.Components.ComponentFactory)

local Tab = {}
Tab.__index = Tab

function Tab.new(window, options)
    local self = setmetatable({}, Tab)
    self.Window = window
    self.Options = options or {}
    self.Selected = false

    self.Button = Factory.new("TextButton", {
        Name = "Tab_" .. (options.Name or "Tab"),
        Text = (options.Icon and (options.Icon .. "  ") or "") .. (options.Name or "Tab"),
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextColor3 = Theme.TextSecondary,
        TextXAlignment = Enum.TextXAlignment.Left,
        BackgroundColor3 = Theme.Surface,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = UDim2.new(1, 0, 0, 38),
        AutoButtonColor = false,
    }, window.TabList)
    Factory.padding(self.Button, 10, 6, 0, 0)
    Factory.corner(self.Button, Theme.SmallRadius)

    self.Page = Factory.new("ScrollingFrame", {
        Name = "Page_" .. (options.Name or "Tab"),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1),
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Theme.Muted,
        Visible = false,
    }, window.Content)
    Factory.padding(self.Page, 18, 18, 18, 20)
    Factory.new("UIListLayout", {
        Padding = UDim.new(0, 10),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, self.Page)

    self.Button.Activated:Connect(function() self:Select() end)
    return self
end

function Tab:Select()
    for _, tab in ipairs(self.Window.Tabs) do
        tab.Selected = false
        tab.Page.Visible = false
        TweenManager.play(tab.Button, {
            BackgroundTransparency = 1,
            TextColor3 = Theme.TextSecondary,
        }, "Tab")
    end
    self.Selected = true
    self.Page.Visible = true
    TweenManager.play(self.Button, {
        BackgroundTransparency = 0,
        BackgroundColor3 = Theme.SurfaceHover,
        TextColor3 = Theme.Text,
    }, "Tab")
    self.Page.CanvasPosition = Vector2.new(0, 0)
end

function Tab:CreateSection(title)
    return ComponentFactory.section(self.Page, title)
end

function Tab:CreateButton(options)
    return ComponentFactory.button(self.Page, options)
end

function Tab:CreateToggle(options)
    return ComponentFactory.toggle(self.Page, options)
end

function Tab:CreateSlider(options)
    return ComponentFactory.slider(self.Page, options)
end

function Tab:CreateDropdown(options)
    return ComponentFactory.dropdown(self.Page, options)
end

function Tab:CreateInput(options)
    return ComponentFactory.input(self.Page, options)
end

function Tab:CreateParagraph(options)
    return ComponentFactory.paragraph(self.Page, options)
end

return Tab
