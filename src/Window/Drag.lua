--!strict
local UserInputService = game:GetService("UserInputService")
local Drag = {}

function Drag.attach(handle, target)
    local dragging = false
    local dragInput
    local startPosition
    local startFramePosition

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragInput = input
            startPosition = input.Position
            startFramePosition = target.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - startPosition
            target.Position = UDim2.new(
                startFramePosition.X.Scale, startFramePosition.X.Offset + delta.X,
                startFramePosition.Y.Scale, startFramePosition.Y.Offset + delta.Y
            )
        end
    end)
end

return Drag
