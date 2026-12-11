--!strict
local TweenManager = require(script.Parent.TweenManager)
local Animator = {}

function Animator.press(button)
    local scale = button:FindFirstChildOfClass("UIScale")
    if not scale then
        scale = Instance.new("UIScale")
        scale.Parent = button
    end
    TweenManager.play(scale, {Scale = 0.97}, "Soft")
    task.delay(0.08, function()
        if scale.Parent then TweenManager.play(scale, {Scale = 1}, "SpringLike") end
    end)
end

function Animator.hover(stroke, active)
    if stroke then
        TweenManager.play(stroke, {
            Transparency = active and 0.12 or 0.55,
            Color = active and Color3.fromRGB(225, 225, 230) or Color3.fromRGB(75, 75, 82),
        }, "Soft")
    end
end

return Animator
