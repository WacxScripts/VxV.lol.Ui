-- Place this LocalScript in StarterPlayerScripts after installing the VxV ModuleScript.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VxV = require(ReplicatedStorage:WaitForChild("VxV"))

local Window = VxV:CreateWindow({
    Title = "VxV.lol",
    Subtitle = "OPEN SOURCE UI FRAMEWORK",
    ToggleKey = Enum.KeyCode.RightControl,
    Responsive = true,
})

local Main = Window:CreateTab({Name = "Main", Icon = "⌂"})
Main:CreateSection("Welcome")
Main:CreateParagraph({
    Title = "VxV UI",
    Content = "A modular dark interface built with standard Roblox Luau APIs.",
})
Main:CreateButton({
    Name = "Show notification",
    Callback = function()
        Window:Notify({Title = "Hello", Content = "VxV is running.", Duration = 3})
    end,
})
Main:CreateToggle({
    Name = "Example toggle",
    Default = true,
    Callback = function(value) print("Toggle:", value) end,
})
Main:CreateSlider({
    Name = "Volume",
    Min = 0,
    Max = 100,
    Default = 50,
    Callback = function(value) print("Volume:", value) end,
})
Main:CreateDropdown({
    Name = "Quality",
    Options = {"Low", "Medium", "High"},
    Default = "Medium",
    Callback = function(value) print("Quality:", value) end,
})
Main:CreateInput({
    Name = "Username",
    Placeholder = "Enter a name",
    Callback = function(value) print("Name:", value) end,
})
