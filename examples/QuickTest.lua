-- VxV.lol quick UI test
-- Run only after dist/VxV.lua is published to the repository.
local url = "https://raw.githubusercontent.com/WacxScripts/VxV.lol.Ui/main/dist/VxV.lua"
local source = game:HttpGet(url)
local VxV = loadstring(source)()

local Window = VxV:CreateWindow({
    Title = "VxV.lol",
    ToggleKey = Enum.KeyCode.RightShift,
})

local Main = Window:CreateTab({Name = "Main"})
Main:CreateSection("UI test")
Main:CreateParagraph({
    Title = "It works?",
    Content = "Try the close button, mobile menu button, or RightShift on PC.",
})
Main:CreateButton({
    Name = "Test button",
    Callback = function()
        print("[VxV] Button clicked")
    end,
})
Main:CreateToggle({
    Name = "Test toggle",
    Default = false,
    Callback = function(value)
        print("[VxV] Toggle:", value)
    end,
})
Main:CreateSlider({
    Name = "Test slider",
    Min = 0,
    Max = 100,
    Default = 50,
    Callback = function(value)
        print("[VxV] Slider:", value)
    end,
})

print("[VxV] UI demo loaded")
