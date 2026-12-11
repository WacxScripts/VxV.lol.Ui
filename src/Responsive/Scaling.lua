--!strict
local Scaling = {}

function Scaling.getViewport()
    local camera = workspace.CurrentCamera
    return camera and camera.ViewportSize or Vector2.new(1280, 720)
end

function Scaling.getWindowSize(mode)
    local viewport = Scaling.getViewport()
    if mode == "Mobile" then
        local width = math.clamp(viewport.X - 28, 280, 440)
        local height = math.clamp(viewport.Y - 110, 300, 620)
        return UDim2.fromOffset(width, height)
    end
    local width = math.clamp(viewport.X * 0.58, 560, 820)
    local height = math.clamp(viewport.Y * 0.66, 390, 620)
    return UDim2.fromOffset(width, height)
end

return Scaling
