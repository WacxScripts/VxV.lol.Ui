--!strict
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Theme = require(script.Parent.Parent.Visual.Theme)
local Factory = require(script.Parent.Parent.Visual.Factory)
local Janitor = require(script.Parent.Parent.Core.Janitor)
local TweenManager = require(script.Parent.Parent.Animation.TweenManager)
local Transitions = require(script.Parent.Parent.Animation.Transitions)
local DeviceDetection = require(script.Parent.Parent.Responsive.DeviceDetection)
local Scaling = require(script.Parent.Parent.Responsive.Scaling)
local DesktopLayout = require(script.Parent.Parent.Responsive.DesktopLayout)
local MobileLayout = require(script.Parent.Parent.Responsive.MobileLayout)
local Drag = require(script.Parent.Drag)
local TabFactory = require(script.Parent.Tabs)
local NotificationService = require(script.Parent.Parent.Notifications.NotificationService)

local Window = {}
Window.__index = Window

local function createGui()
    local player = Players.LocalPlayer
    local playerGui = player:WaitForChild("PlayerGui")
    local gui = Instance.new("ScreenGui")
    gui.Name = "VxV_UI"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = playerGui
    return gui
end

function Window.new(options)
    local self = setmetatable({}, Window)
    self.Options = options
    self.Mode = DeviceDetection.getMode(options.DeviceMode)
    self.Visible = true
    self.Minimized = false
    self.Janitor = Janitor.new()
    self.Tabs = {}

    self.Gui = createGui()
    self.Root = Factory.new("Frame", {
        Name = "Window",
        Size = options.Size or Scaling.getWindowSize(self.Mode),
        Position = UDim2.fromScale(0.5, 0.5),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = Theme.Background,
        BackgroundTransparency = 0.04,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, self.Gui)
    Factory.corner(self.Root, UDim.new(0, 16))
    self.Stroke = Factory.stroke(self.Root, Theme.BorderBright, 0.48, 1)
    self.Scale = Factory.new("UIScale", {Scale = 1}, self.Root)

    self.Topbar = Factory.new("Frame", {
        Name = "Topbar",
        Size = UDim2.new(1, 0, 0, 58),
        BackgroundColor3 = Theme.Surface,
        BorderSizePixel = 0,
    }, self.Root)
    Factory.new("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(28, 28, 32)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(12, 12, 14)),
        }),
        Rotation = 0,
    }, self.Topbar)

    self.Title = Factory.label(self.Topbar, options.Title or "VxV UI", 15, Theme.Text, Enum.Font.GothamBold)
    self.Title.Position = UDim2.fromOffset(18, 7)
    self.Title.Size = UDim2.new(1, -110, 0, 23)
    local subtitle = Factory.label(self.Topbar, options.Subtitle or "DARK INTERFACE FRAMEWORK", 9, Theme.TextSecondary)
    subtitle.Position = UDim2.fromOffset(19, 31)
    subtitle.Size = UDim2.new(1, -120, 0, 15)

    self.CloseButton = Factory.new("TextButton", {
        Name = "CloseButton",
        Text = "×",
        Font = Enum.Font.GothamBold,
        TextSize = 23,
        TextColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundColor3 = Color3.fromRGB(0, 0, 0),
        Size = UDim2.fromOffset(32, 32),
        Position = UDim2.new(1, -44, 0, 13),
        BorderSizePixel = 0,
        AutoButtonColor = true,
    }, self.Topbar)
    Factory.corner(self.CloseButton, UDim.new(0, 7))

    self.Sidebar = Factory.new("Frame", {
        Name = "Sidebar",
        BackgroundColor3 = Theme.Surface,
        BorderSizePixel = 0,
    }, self.Root)
    self.TabList = Factory.new("ScrollingFrame", {
        Name = "TabList",
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1),
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = Theme.Muted,
    }, self.Sidebar)
    Factory.padding(self.TabList, 8, 8, 12, 12)
    Factory.new("UIListLayout", {
        Padding = UDim.new(0, 7),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, self.TabList)

    self.Content = Factory.new("Frame", {
        Name = "Content",
        BackgroundColor3 = Theme.Background,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, self.Root)

    if self.Mode == "Mobile" then
        MobileLayout.apply(self.Root, self.Sidebar, self.Content)
    else
        DesktopLayout.apply(self.Root, self.Sidebar, self.Content)
    end

    self.MobileLauncher = Factory.new("TextButton", {
        Name = "VxVMenuButton",
        Text = "≡",
        Font = Enum.Font.GothamBold,
        TextSize = 25,
        TextColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundColor3 = Color3.fromRGB(0, 0, 0),
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(42, 42),
        Position = UDim2.new(1, -56, 0, 14),
        AnchorPoint = Vector2.new(0, 0),
        Visible = false,
        AutoButtonColor = true,
    }, self.Gui)
    Factory.corner(self.MobileLauncher, UDim.new(0, 9))
    Factory.stroke(self.MobileLauncher, Color3.fromRGB(55, 55, 55), 0.15, 1)

    Drag.attach(self.Topbar, self.Root)
    self.Janitor:Add(self.CloseButton.Activated:Connect(function()
        self:Close()
    end))
    self.Janitor:Add(self.MobileLauncher.Activated:Connect(function()
        self:Toggle()
    end))

    if self.Mode == "Desktop" then
        self.Janitor:Add(UserInputService.InputBegan:Connect(function(input, processed)
            if processed then return end
            if input.KeyCode == (options.ToggleKey or Enum.KeyCode.RightShift) then
                self:Toggle()
            end
        end))
    end

    self.Root.BackgroundTransparency = 1
    self.Scale.Scale = 0.94
    Transitions.open(self.Root, self.Scale)
    return self
end

function Window:CreateTab(options)
    local tab = TabFactory.new(self, options)
    table.insert(self.Tabs, tab)
    if #self.Tabs == 1 then tab:Select() end
    return tab
end

function Window:Toggle()
    if self.Visible then self:Close() else self:Open() end
end

function Window:Open()
    if self.Visible then return end
    self.Visible = true
    self.MobileLauncher.Visible = false
    self.Root.Visible = true
    Transitions.open(self.Root, self.Scale)
end

function Window:Close()
    if not self.Visible then return end
    self.Visible = false
    Transitions.close(self.Root, self.Scale)
    self.MobileLauncher.Visible = true
end

function Window:Minimize()
    if self.Minimized then
        self.Minimized = false
        self.Root.Size = self._expandedSize
        self.Content.Visible = true
        self.Sidebar.Visible = true
        self.MinimizeButton.Text = "—"
    else
        self.Minimized = true
        self._expandedSize = self.Root.Size
        self.Content.Visible = false
        self.Sidebar.Visible = false
        self.MinimizeButton.Text = "□"
    end
    TweenManager.play(self.Root, {
        Size = self.Minimized and UDim2.new(self._expandedSize.X.Scale, self._expandedSize.X.Offset, 0, 58)
            or self._expandedSize,
    }, "SpringLike")
end

function Window:Notify(options)
    return NotificationService.notify(options, self.Gui)
end

function Window:Destroy()
    self.Janitor:Cleanup()
    self.Gui:Destroy()
end

return Window
