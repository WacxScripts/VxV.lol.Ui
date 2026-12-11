--!strict
-- VxV UI Framework entry point.
local WindowFactory = require(script.Window.Window)
local NotificationService = require(script.Notifications.NotificationService)

local VxV = {}
VxV.__index = VxV
VxV.Version = "0.1.0"

function VxV:CreateWindow(options)
    options = options or {}
    local window = WindowFactory.new(options)
    self._window = window
    return window
end

function VxV:Notify(options)
    if self._window then
        return self._window:Notify(options)
    end
    return NotificationService.notify(options)
end

function VxV:GetVersion()
    return self.Version
end

return setmetatable({}, VxV)
