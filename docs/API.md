# API Reference

## Window

```lua
local Window = VxV:CreateWindow(options)
```

| Option | Type | Default |
|---|---|---|
| Title | string | `VxV UI` |
| Subtitle | string | `DARK INTERFACE FRAMEWORK` |
| ToggleKey | Enum.KeyCode | `RightControl` |
| Responsive | boolean | `true` |
| DeviceMode | string | `Auto` |
| Size | UDim2 | responsive size |

Methods: `CreateTab`, `Notify`, `Toggle`, `Open`, `Close`, `Minimize`, `Destroy`.

## Tab

```lua
local Tab = Window:CreateTab({Name = "Main", Icon = "⌂"})
```

Methods: `CreateSection`, `CreateButton`, `CreateToggle`, `CreateSlider`, `CreateDropdown`, `CreateInput`, `CreateParagraph`.

## Components

All components accept a `Callback` where appropriate. The callback runs asynchronously and errors are caught and printed.

### Button

`{Name, Description, Callback}`

### Toggle

`{Name, Default, Callback}`

### Slider

`{Name, Min, Max, Default, Callback}`

### Dropdown

`{Name, Options, Default, Callback}`

### Input

`{Name, Placeholder, Default, OnlyOnEnter, Callback}`

### Paragraph

`{Title, Content}`
