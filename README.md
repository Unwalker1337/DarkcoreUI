# Darkcore UI Library for Roblox

High-performance, low-level Luau UI Library engineered for Roblox executors. Built with modern acrylic dark aesthetics, smooth `TweenService` animations, isolated state management, dual-column responsiveness, and a complete component ecosystem.

---

## ⚡ Quick Start / Installation

Load Darkcore directly into your executor script:

```lua
local Darkcore = loadstring(game:HttpGet("https://raw.githubusercontent.com/Unwalker1337/DarkcoreUI/main/src/Darkcore.luau"))()

local Window = Darkcore:CreateWindow({
    Title = "Darkcore UI",
    SubTitle = "v1.0.0 | High-End Suite",
    Accent = Color3.fromRGB(108, 92, 239),
    ToggleKey = Enum.KeyCode.RightControl,
    Watermark = true,
    KeybindList = true,
})

local MainTab = Window:CreateTab({ Name = "General" })
local MainSection = MainTab:CreateSection({ Name = "Core", Side = "Left" })

MainSection:CreateToggle({
    Name = "Enabled",
    Default = true,
    Flag = "Core_Enabled",
    Callback = function(val)
        print("Toggled:", val)
    end,
})
```

---

## 🎯 Architecture & Visual Features

- **Acrylic Dark Aesthetic**: Sleek charcoal/onyx backgrounds with subtle glowing gradient accent line and crisp 1px strokes.
- **Universal Executor Compatibility**: Seamlessly attaches to `gethui()`, `CoreGui`, or `PlayerGui` with protected calls (`pcall`).
- **Smooth Lerp Dragging**: Physics-based smooth drag interpolation running on `RenderStepped`.
- **Top-Level Overlay Container**: Dropdown menus and ColorPicker popups render in an elevated overlay plane to prevent parent clipping.
- **Dual-Column Layout**: Left and right columns per tab with automatic vertical resizing (`AutomaticSize = Enum.AutomaticSize.Y`).
- **Keybind HUD & Watermark**: Floating, real-time FPS/Ping counter and active keybind status monitor.
- **Zero Asset Dependencies**: Completely rendered using native Roblox Gui objects (`UICorner`, `UIStroke`, `UIGradient`) for 100% offline reliability.
- **Config Serialization**: Integrated JSON configuration system with `writefile` / `readfile` support.

---

## 🛠️ API Reference

### Window
```lua
local Window = Darkcore:CreateWindow({
    Title = string,
    SubTitle = string?,
    Size = UDim2?,
    Accent = Color3?,
    ToggleKey = Enum.KeyCode?,
    Watermark = boolean?,
    KeybindList = boolean?,
})
```

### Tabs & Sections
```lua
local Tab = Window:CreateTab({ Name = string, Icon = string? })
local Section = Tab:CreateSection({ Name = string, Side = "Left" | "Right" })
```

### Components

| Method | Parameters | Return Methods |
|---|---|---|
| `Section:CreateButton` | `{ Name, Description, Callback }` | `:SetText(string)` |
| `Section:CreateToggle` | `{ Name, Default, Flag, Callback }` | `:Set(boolean)`, `:Get()` |
| `Section:CreateSlider` | `{ Name, Min, Max, Default, Suffix, Decimals, Flag, Callback }` | `:Set(number)`, `:Get()` |
| `Section:CreateDropdown` | `{ Name, Options, Default, Multi, Flag, Callback }` | `:Set(value)`, `:Refresh(table)`, `:Get()` |
| `Section:CreateKeybind` | `{ Name, Default, Mode, Flag, Callback }` | `:Set(KeyCode)`, `:Get()` |
| `Section:CreateColorPicker` | `{ Name, Default, Flag, Callback }` | `:Set(Color3)`, `:Get()` |
| `Section:CreateInput` | `{ Name, Placeholder, Default, Numeric, Flag, Callback }` | `:Set(string)`, `:Get()` |
| `Section:CreateParagraph` | `{ Title, Content }` | `:Set(title, content)` |
| `Section:CreateDivider` | none | `Instance` |

### Notifications & HUD
```lua
Darkcore:Notify({
    Title = "Notification Title",
    Content = "Your message here...",
    Duration = 4,
    Type = "Info" | "Success" | "Warning" | "Error"
})

Darkcore:SetWatermark({ Title = "Darkcore", ShowFps = true, ShowPing = true })
Darkcore:CreateKeybindList({ Title = "Active Binds" })
```

### Config Manager & Cleanup
```lua
-- Save current flags to <name>.json
Darkcore:SaveConfig("MyConfig")

-- Restore flags from <name>.json
Darkcore:LoadConfig("MyConfig")

-- Clean up and destroy all instances & connections
Darkcore:Destroy()
```

---

## 📜 License
MIT License. Created for high-end low-level research and custom Lua development.
