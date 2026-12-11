--!strict
local DesktopLayout = {}

function DesktopLayout.apply(windowFrame, sidebar, content)
    sidebar.Size = UDim2.new(0, 166, 1, -58)
    sidebar.Position = UDim2.fromOffset(0, 58)
    content.Position = UDim2.new(0, 166, 0, 58)
    content.Size = UDim2.new(1, -166, 1, -58)
    windowFrame.AnchorPoint = Vector2.new(0.5, 0.5)
    windowFrame.Position = UDim2.fromScale(0.5, 0.5)
end

return DesktopLayout
