# VxV.lol UI

A dark-only, monochrome Lua UI library with animated windows, draggable headers, responsive sizing, tabs and interactive controls.

> **Release:** 2.0.0  
> **Runtime:** Roblox client APIs. This bundle is intended for environments that expose the Roblox client UI APIs. Executor compatibility varies by executor and is not guaranteed.

## Quick start

```lua
local VxV = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/WacxScripts/VxV.lol.Ui/main/dist/VxV.lua"
))()

local Window = VxV:CreateWindow({
    Title = "VxV.lol",
    Subtitle = "DARK UI",
    ToggleKey = Enum.KeyCode.RightShift,
})

local Home = Window:CreateTab({Name = "Home", Icon = "⌂"})
Home:CreateSection("Welcome")
Home:CreateParagraph({
    Title = "VxV interface",
    Content = "Your dark interface is ready.",
})
Home:CreateButton({
    Name = "Test notification",
    Description = "Show an animated notification.",
    Callback = function()
        Window:Notify({
            Title = "VxV.lol",
            Content = "The interface is working.",
            Duration = 3,
        })
    end,
})
Home:CreateToggle({
    Name = "Example toggle",
    Default = false,
    Callback = function(value)
        print("Toggle:", value)
    end,
})
Home:CreateSlider({
    Name = "Example slider",
    Min = 0,
    Max = 100,
    Default = 40,
    Callback = function(value)
        print("Slider:", value)
    end,
})
```

## Features

- Dark monochrome palette: black, charcoal, white and neutral gray.
- Rounded window shell, panels and controls.
- Draggable title area for mouse and touch.
- Animated open/close scale transition.
- Minimize into a compact VxV restore pill; restore with one click/tap.
- Desktop visibility toggle (RightShift by default).
- Sidebar tabs with active-state transitions.
- Scrollable pages and notifications.
- Button, toggle, slider, dropdown, input, keybind, paragraph and section controls.
- Existing VxV window and tab method naming retained for a simple migration.

## Window API

`VxV:CreateWindow(options)`

| Option | Description |
| --- | --- |
| `Title` | Header title; defaults to VxV.lol |
| `Subtitle` | Small header caption |
| `ToggleKey` | Keyboard key for visibility; defaults to RightShift |
| `Width` | Desktop window width |
| `Height` | Desktop window height |

The window object provides:

- `Window:CreateTab({Name, Icon})`
- `Window:Notify({Title, Content, Duration})`
- `Window:Toggle()`
- `Window:Minimize()`
- `Window:Restore()`
- `Window:SetKeybind(Enum.KeyCode.RightShift)`
- `Window:Destroy()`

## Tab controls

`Tab:CreateSection("SECTION NAME")`

`Tab:CreateParagraph({Title, Content})`

`Tab:CreateButton({Name, Description, ButtonText, Callback})`

`Tab:CreateToggle({Name, Description, Default, Callback})`

`Tab:CreateSlider({Name, Description, Min, Max, Default, Callback})`

`Tab:CreateInput({Name, Description, Placeholder, Default, Callback})`

`Tab:CreateDropdown({Name, Description, Options, Default, Callback})`

`Tab:CreateKeybind({Name, Description, Default, Callback, OnPressed})`

Callbacks receive the updated value where applicable. The keybind control's `Callback` receives the newly selected key; `OnPressed` runs when that key is pressed.

## Project structure

- `src/` — modular source files
- `dist/VxV.lua` — standalone release bundle
- `examples/QuickTest.lua` — visible feature demo
- `docs/` — usage documentation

The standalone distribution is the current release entry point. The source modules are being aligned with this release API; do not assume every source module has already been regenerated from the bundle.

## Compatibility and safety

- Uses Roblox client services and UI instances.
- Executor environments differ; support for `gethui`, `CoreGui`, remote HTTP and `loadstring` depends on the host.
- No executor can be guaranteed compatible without testing on that exact version.
- Do not use this library to bypass game rules or interfere with other players.
- UI callbacks run client-side. They are not a security boundary for game logic.

## License

MIT. See [LICENSE](LICENSE).
