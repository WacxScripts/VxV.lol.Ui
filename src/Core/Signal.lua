--!strict
local Signal = {}
Signal.__index = Signal

function Signal.new()
    return setmetatable({_listeners = {}, _destroyed = false}, Signal)
end

function Signal:Connect(callback)
    assert(type(callback) == "function", "Signal callback must be a function")
    assert(not self._destroyed, "Cannot connect to a destroyed Signal")
    local listener = {Callback = callback, Connected = true}
    table.insert(self._listeners, listener)
    local connection = {}
    function connection:Disconnect()
        listener.Connected = false
    end
    return connection
end

function Signal:Fire(...)
    if self._destroyed then return end
    for _, listener in ipairs(self._listeners) do
        if listener.Connected then
            task.spawn(function()
                local ok, err = pcall(listener.Callback, ...)
                if not ok then warn("[VxV Signal]", err) end
            end)
        end
    end
end

function Signal:Destroy()
    self._destroyed = true
    table.clear(self._listeners)
end

return Signal
