--!strict
local Players = game:GetService("Players")
local Theme = require(script.Parent.Parent.Visual.Theme)
local Factory = require(script.Parent.Parent.Visual.Factory)
local TweenManager = require(script.Parent.Parent.Animation.TweenManager)

local Service = {}
local active = {}

function Service.notify(options, parentGui)
    options = options or {}
    local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
    local host = parentGui or playerGui:FindFirstChild("VxV_Notifications")
    if not host then
        host = Factory.new("ScreenGui", {
            Name = "VxV_Notifications",
            ResetOnSpawn = false,
            ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        }, playerGui)
    end

    local frame = Factory.new("Frame", {
        BackgroundColor3 = Theme.SurfaceElevated,
        BackgroundTransparency = 0.04,
        BorderSizePixel = 0,
        Size = UDim2.fromOffset(290, 76),
        Position = UDim2.new(1, 320, 0, 24 + (#active * 84)),
    }, host)
    Factory.corner(frame, Theme.Radius)
    Factory.stroke(frame, Theme.BorderBright, 0.28, 1)
    Factory.padding(frame, 14, 14, 10, 10)
    local title = Factory.label(frame, options.Title or "VxV Notification", 13, Theme.Text, Enum.Font.GothamBold)
    title.Size = UDim2.new(1, 0, 0, 22)
    local body = Factory.label(frame, options.Content or "", 11, Theme.TextSecondary)
    body.Position = UDim2.fromOffset(0, 25)
    body.Size = UDim2.new(1, 0, 0, 34)

    table.insert(active, frame)
    TweenManager.play(frame, {Position = UDim2.new(1, -310, 0, 24 + ((#active - 1) * 84))}, "SpringLike")

    task.delay(options.Duration or 3, function()
        if frame.Parent then
            local tween = TweenManager.play(frame, {Position = frame.Position + UDim2.fromOffset(330, 0), BackgroundTransparency = 1}, "Close")
            if tween then tween.Completed:Wait() end
            frame:Destroy()
            for index, item in ipairs(active) do
                if item == frame then table.remove(active, index) break end
            end
        end
    end)
    return frame
end

return Service
