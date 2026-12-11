# Getting Started

## 1. Install

Build the project with Rojo and import the resulting model into Roblox Studio. The project maps `src` to a ModuleScript named `VxV` under ReplicatedStorage.

## 2. Create a LocalScript

Create a LocalScript in `StarterPlayer > StarterPlayerScripts`.

## 3. Require the library

```lua
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VxV = require(ReplicatedStorage:WaitForChild("VxV"))
```

## 4. Create a window

```lua
local Window = VxV:CreateWindow({
    Title = "My Project",
    Subtitle = "Powered by VxV",
    ToggleKey = Enum.KeyCode.RightControl,
})
```

## 5. Add tabs and elements

```lua
local Tab = Window:CreateTab({Name = "Home", Icon = "⌂"})
Tab:CreateSection("Controls")

Tab:CreateButton({
    Name = "Click me",
    Callback = function()
        print("Clicked")
    end,
})
```

## 6. Mobile layout

The framework detects touch-first devices and switches to a compact layout with a floating launcher button. To force a layout for testing, set `DeviceMode = "Mobile"` or `DeviceMode = "Desktop"` in the window options.

## 7. Troubleshooting

- **Infinite yield on VxV:** Confirm the ModuleScript is named `VxV` and is a child of ReplicatedStorage.
- **No UI appears:** Create the window from a LocalScript, not a server Script.
- **Mobile layout not selected:** Use `DeviceMode = "Mobile"` to test manually.
- **Callback error:** Check the Output window. Callback errors are reported with the `[VxV UI]` prefix.
