--!strict
local TweenManager = require(script.Parent.TweenManager)
local Transitions = {}

function Transitions.open(frame, scale)
    scale = scale or frame:FindFirstChildOfClass("UIScale")
    if not scale then
        scale = Instance.new("UIScale")
        scale.Parent = frame
    end
    frame.Visible = true
    scale.Scale = 0.94
    frame.BackgroundTransparency = 0.16
    TweenManager.play(scale, {Scale = 1}, "SpringLike")
    TweenManager.play(frame, {BackgroundTransparency = 0}, "Open")
end

function Transitions.close(frame, scale, callback)
    scale = scale or frame:FindFirstChildOfClass("UIScale")
    local tween
    if scale then
        tween = TweenManager.play(scale, {Scale = 0.96}, "Close")
    end
    local backgroundTween = TweenManager.play(frame, {BackgroundTransparency = 1}, "Close")
    if backgroundTween then
        backgroundTween.Completed:Once(function()
            frame.Visible = false
            if callback then callback() end
        end)
    else
        frame.Visible = false
        if callback then callback() end
    end
    return tween
end

return Transitions
