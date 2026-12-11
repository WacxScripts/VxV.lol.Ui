# VxV UI Framework

A modular, dark-only, responsive Roblox Luau UI framework with a monochrome glass-inspired visual language.

> **Status:** Initial development release. The framework is designed for Roblox Studio and standard Roblox Luau APIs. It does not depend on executor-only APIs.

## Features

- Dark-only monochrome design system
- Responsive desktop and touch layouts
- Desktop keyboard toggle (`RightControl` by default)
- Floating mobile launcher button
- Modular windows, tabs, sections and controls
- Buttons, toggles, sliders, dropdowns, text inputs and paragraphs
- Notifications
- Tween-based open, close, minimize and tab transitions
- Cleanup utilities and configuration export/import
- Rojo project configuration

## Requirements

- Roblox Studio
- Luau
- Optional: [Rojo](https://rojo.space/) for syncing the source tree into Studio

## Install with Rojo

1. Install Rojo.
2. Clone or download this repository.
3. Open a terminal in the repository folder.
4. Run `rojo build -o VxV-UI.rbxm`.
5. In Roblox Studio, use **Asset Manager → Bulk Import** or drag the generated model into the place.
6. Move the `VxV` ModuleScript into `ReplicatedStorage`.
7. Require it from a LocalScript.

The included `default.project.json` maps `src/init.lua` to a ModuleScript named `VxV`.

## Quick start

```lua
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VxV = require(ReplicatedStorage:WaitForChild("VxV"))

local Window = VxV:CreateWindow({
    Title = "VxV.lol",
    Subtitle = "Premium UI Framework",
    ToggleKey = Enum.KeyCode.RightControl,
    Responsive = true,
})

local Main = Window:CreateTab({
    Name = "Main",
    Icon = "⌂",
})

Main:CreateSection("Getting started")

Main:CreateParagraph({
    Title = "Welcome",
    Content = "Your VxV interface is ready.",
})

Main:CreateButton({
    Name = "Test notification",
    Description = "Displays a notification.",
    Callback = function()
        VxV:Notify({
            Title = "VxV UI",
            Content = "Everything is working.",
            Duration = 3,
        })
    end,
})

Main:CreateToggle({
    Name = "Example toggle",
    Default = false,
    Callback = function(value)
        print("Toggle:", value)
    end,
})

Main:CreateSlider({
    Name = "Example slider",
    Min = 0,
    Max = 100,
    Default = 35,
    Callback = function(value)
        print("Slider:", value)
    end,
})

Main:CreateDropdown({
    Name = "Choose an option",
    Options = {"Alpha", "Beta", "Gamma"},
    Default = "Alpha",
    Callback = function(value)
        print("Selected:", value)
    end,
})

Main:CreateInput({
    Name = "Text input",
    Placeholder = "Type something...",
    Callback = function(value)
        print("Input:", value)
    end,
})
```

## Mobile and desktop behavior

VxV checks `UserInputService.TouchEnabled` and `KeyboardEnabled`. Touch-first devices get a compact layout and a floating launcher near the top-right corner. Desktop users get the wider sidebar layout and can toggle the window with the configured key.

Device capabilities can overlap (for example, a touchscreen laptop). The framework uses a touch-first decision for the compact layout. You can override this with `DeviceMode = "Desktop"` or `"Mobile"` in `CreateWindow`.

## API overview

### `VxV:CreateWindow(options)`

Options:
- `Title` (string)
- `Subtitle` (string)
- `ToggleKey` (`Enum.KeyCode`, default `RightControl`)
- `Responsive` (boolean, default `true`)
- `DeviceMode` (`"Auto"`, `"Desktop"` or `"Mobile"`)
- `Size` (`UDim2`, optional)
- `OnClose` (function, optional)

Returns a window object.

### Window methods

- `Window:CreateTab({Name, Icon})`
- `Window:Notify({Title, Content, Duration})`
- `Window:Toggle()`
- `Window:Open()`
- `Window:Close()`
- `Window:Minimize()`
- `Window:Destroy()`

### Tab methods

- `Tab:CreateSection(title)`
- `Tab:CreateButton(options)`
- `Tab:CreateToggle(options)`
- `Tab:CreateSlider(options)`
- `Tab:CreateDropdown(options)`
- `Tab:CreateInput(options)`
- `Tab:CreateParagraph(options)`

All interactive components accept a `Callback` function. Callbacks are protected with `pcall` so one user callback error does not break the UI event loop.

## Customization

VxV intentionally ships with one dark theme. You can adjust monochrome tokens in `src/Visual/Theme.lua`. Keep the palette black, charcoal, white and neutral gray to preserve the VxV visual identity.

## Project structure

```text
src/
  init.lua
  Core/
  Window/
  Components/
  Animation/
  Visual/
  Responsive/
  Notifications/
  Utilities/
examples/
docs/
```

Each major subsystem is a separate ModuleScript. `dist/` is reserved for generated release artifacts; do not edit generated bundles by hand.

## Build and release workflow

1. Make changes in `src/`.
2. Test in Roblox Studio.
3. Update `CHANGELOG.md`.
4. Build with Rojo: `rojo build -o dist/VxV-UI.rbxm`.
5. Commit source and release artifact together when publishing a tagged release.

## Security and compatibility

- This project uses documented Roblox services and UI APIs.
- It does not download or execute remote code.
- It does not include executor-specific functions or bypasses.
- Never run code from an unknown URL without reviewing the source.
- For production experiences, validate gameplay actions on the server. UI callbacks are client-side and are not a security boundary.

## License

MIT. See [LICENSE](LICENSE).
