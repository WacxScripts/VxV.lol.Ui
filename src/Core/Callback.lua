--!strict
local Callback = {}

function Callback.run(callback, ...)
    if type(callback) ~= "function" then return end
    local arguments = table.pack(...)
    task.spawn(function()
        local ok, err = pcall(function()
            callback(table.unpack(arguments, 1, arguments.n))
        end)
        if not ok then
            warn("[VxV UI] Callback error:", err)
        end
    end)
end

return Callback
