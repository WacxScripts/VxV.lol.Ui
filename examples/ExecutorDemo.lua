-- VxV.lol UI - Executor Demo
-- This example is for the future single-file release.
-- It will work only after dist/VxV.lua has been generated and published.
-- The current src/ folder is modular and cannot be loaded directly with one HttpGet.

local LibraryUrl = "https://raw.githubusercontent.com/WacxScripts/VxV.lol.Ui/main/dist/VxV.lua"
local VxV = loadstring(game:HttpGet(LibraryUrl))()

local Window = VxV:CreateWindow({
    Title = "VxV.lol",
    Subtitle = "UI DEMONSTRATION",
    ToggleKey = Enum.KeyCode.RightShift,
    DeviceMode = "Auto",
})

local Main = Window:CreateTab({
    Name = "Main",
    Icon = "⌂",
})

Main:CreateSection("Interface test")

Main:CreateParagraph({
    Title = "Welcome",
    Content = "This demo tests the VxV menu controls and basic components.",
})

Main:CreateButton({
    Name = "Test notification",
    Description = "Shows a sample notification.",
    Callback = function()
        Window:Notify({
            Title = "VxV.lol",
            Content = "The demo button was clicked.",
            Duration = 3,
        })
    end,
})

Main:CreateToggle({
    Name = "Test toggle",
    Default = false,
    Callback = function(enabled)
        print("[VxV Demo] Toggle:", enabled)
    end,
})

Main:CreateSlider({
    Name = "Test slider",
    Min = 0,
    Max = 100,
    Default = 50,
    Callback = function(value)
        print("[VxV Demo] Slider:", value)
    end,
})

print("[VxV Demo] Loaded. RightShift toggles the desktop menu.")
