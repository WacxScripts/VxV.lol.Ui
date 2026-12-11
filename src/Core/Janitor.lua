--!strict
local Janitor = {}
Janitor.__index = Janitor

function Janitor.new()
    return setmetatable({_tasks = {}, _cleaned = false}, Janitor)
end

function Janitor:Add(taskObject, methodName)
    if self._cleaned then
        if typeof(taskObject) == "RBXScriptConnection" then
            taskObject:Disconnect()
        elseif typeof(taskObject) == "Instance" then
            taskObject:Destroy()
        elseif type(taskObject) == "function" then
            taskObject()
        end
        return taskObject
    end
    table.insert(self._tasks, {Object = taskObject, Method = methodName})
    return taskObject
end

function Janitor:Cleanup()
    if self._cleaned then return end
    self._cleaned = true
    for index = #self._tasks, 1, -1 do
        local item = self._tasks[index]
        local object = item.Object
        local method = item.Method
        pcall(function()
            if method then
                object[method](object)
            elseif typeof(object) == "RBXScriptConnection" then
                object:Disconnect()
            elseif typeof(object) == "Instance" then
                object:Destroy()
            elseif type(object) == "function" then
                object()
            end
        end)
    end
    table.clear(self._tasks)
end

Janitor.Destroy = Janitor.Cleanup
return Janitor
