-- VxV.lol animated UI demo
local url = "https://raw.githubusercontent.com/WacxScripts/VxV.lol.Ui/main/dist/VxV.lua"
local VxV = loadstring(game:HttpGet(url))()

local Window = VxV:CreateWindow({
    Title = "VxV.lol",
    Subtitle = "ANIMATED UI FRAMEWORK",
    ToggleKey = Enum.KeyCode.RightShift,
})

local Main = Window:CreateTab({Name = "Main", Icon = "⌂"})
Main:CreateSection("Welcome")
Main:CreateParagraph({
    Title = "VxV.lol UI",
    Content = "Smooth transitions, draggable window, animated controls and a clean dark interface.",
})
Main:CreateButton({
    Name = "Show notification",
    Description = "Test the notification animation.",
    Callback = function()
        Window:Notify({
            Title = "VxV.lol",
            Content = "Your interface is running smoothly.",
            Duration = 3,
        })
    end,
})
Main:CreateToggle({
    Name = "Animated toggle",
    Description = "Switch this setting on or off.",
    Default = true,
    Callback = function(value)
        print("[VxV] Toggle:", value)
    end,
})
Main:CreateSlider({
    Name = "Slider",
    Min = 0,
    Max = 100,
    Default = 45,
    Callback = function(value)
        print("[VxV] Slider:", value)
    end,
})

local Settings = Window:CreateTab({Name = "Settings", Icon = "⚙"})
Settings:CreateSection("Controls")
Settings:CreateDropdown({
    Name = "Choose mode",
    Options = {"Default", "Performance", "Minimal"},
    Default = "Default",
    Callback = function(value)
        print("[VxV] Mode:", value)
    end,
})
Settings:CreateInput({
    Name = "Nickname",
    Placeholder = "Enter a nickname...",
    Callback = function(value)
        print("[VxV] Nickname:", value)
    end,
})

print("[VxV] Animated demo loaded")
