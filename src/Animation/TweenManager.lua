--!strict
local TweenService = game:GetService("TweenService")
local TweenManager = {}

TweenManager.Presets = {
    Open = TweenInfo.new(0.34, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
    Close = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.In),
    Soft = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    SpringLike = TweenInfo.new(0.42, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
    Tab = TweenInfo.new(0.24, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
}

function TweenManager.play(instance, properties, preset, overrideInfo)
    if not instance or not instance.Parent then return nil end
    local info = overrideInfo or TweenManager.Presets[preset or "Soft"]
    local tween = TweenService:Create(instance, info, properties)
    tween:Play()
    return tween
end

function TweenManager.cancel(tween)
    if tween then pcall(function() tween:Cancel() end) end
end

return TweenManager
