--!strict
local UserInputService = game:GetService("UserInputService")
local DeviceDetection = {}

function DeviceDetection.getMode(override)
    if override == "Desktop" or override == "Mobile" then
        return override
    end
    if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
        return "Mobile"
    end
    if UserInputService.TouchEnabled and UserInputService:GetLastInputType() == Enum.UserInputType.Touch then
        return "Mobile"
    end
    return "Desktop"
end

function DeviceDetection.isTouch()
    return UserInputService.TouchEnabled
end

return DeviceDetection
