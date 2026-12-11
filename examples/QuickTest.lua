-- VxV.lol UI - full visible demo
-- IMPORTANT: loading the library alone does not create a window.
local url = "https://raw.githubusercontent.com/WacxScripts/VxV.lol.Ui/main/dist/VxV.lua"
local source = game:HttpGet(url)
local VxV = loadstring(source)()

local Window = VxV:CreateWindow({
    Title = "VxV.lol",
    Subtitle = "DARK UI • DEMO",
    ToggleKey = Enum.KeyCode.RightShift,
})

local Home = Window:CreateTab({Name = "Home", Icon = "◆"})
Home:CreateSection("Welcome")
Home:CreateParagraph({
    Title = "VxV.lol interface",
    Content = "Animated dark interface demo. Use the top dash to minimize into a compact bar. Tap the bar to restore.",
})
Home:CreateButton({
    Name = "Test notification",
    Description = "Plays the notification entrance animation.",
    Callback = function()
        Window:Notify({
            Title = "VxV.lol",
            Content = "The interface is alive.",
            Duration = 3,
        })
    end,
})
Home:CreateToggle({
    Name = "Example toggle",
    Description = "A visual toggle test.",
    Default = true,
    Callback = function(value)
        print("[VxV] Toggle:", value)
    end,
})
Home:CreateSlider({
    Name = "Example slider",
    Min = 0,
    Max = 100,
    Default = 42,
    Callback = function(value)
        print("[VxV] Slider:", value)
    end,
})

local Settings = Window:CreateTab({Name = "Settings", Icon = "⚙"})
Settings:CreateSection("Controls")
Settings:CreateKeybind({
    Name = "Menu key",
    Default = Enum.KeyCode.RightShift,
    Callback = function(key)
        print("[VxV] Menu key changed to:", key.Name)
    end,
})
Settings:CreateParagraph({
    Title = "Window controls",
    Content = "Top dash = minimize to compact bar. X = close. The compact bar at the top restores the window.",
})

Window:Notify({
    Title = "VxV.lol",
    Content = "Demo loaded successfully.",
    Duration = 4,
})

print("[VxV] Demo window created")
