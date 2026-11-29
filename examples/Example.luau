--[=[
    Darkcore UI Library - Showcase Example Script
    Execute this script in your Luau executor (Wave, Synapse, Solara, Boarware, etc.)
]=]

local Darkcore = loadstring(game:HttpGet("https://raw.githubusercontent.com/Unwalker1337/DarkcoreUI/main/src/Darkcore.luau?v=" .. tostring(tick())))()

-- 1. Initialize Window
local Window = Darkcore:CreateWindow({
    Title = "Darkcore UI",
    SubTitle = "v1.0.0 | High-End Suite",
    Size = UDim2.new(0, 680, 0, 460),
    Accent = Color3.fromRGB(108, 92, 239), -- Sleek Violet Accent
    ToggleKey = Enum.KeyCode.RightControl,  -- Toggle Menu Key
    Watermark = true,                      -- Enable Top-Left Watermark (FPS, Ping, User)
    KeybindList = true,                    -- Enable Active Keybinds HUD
})

-- Welcome Notification
Darkcore:Notify({
    Title = "Darkcore Loaded",
    Content = "Darkcore UI successfully initialized. Press RightControl to toggle visibility.",
    Duration = 5,
    Type = "Success",
})

-- =========================================================================
-- TAB 1: COMBAT
-- =========================================================================
local CombatTab = Window:CreateTab({ Name = "Combat", Icon = "crosshair" })

-- Left Column: Aimbot
local AimbotSection = CombatTab:CreateSection({ Name = "Aimbot Settings", Side = "Left" })

AimbotSection:CreateToggle({
    Name = "Enable Aimbot",
    Default = false,
    Flag = "Aimbot_Enabled",
    Callback = function(val)
        print("[Darkcore] Aimbot Enabled:", val)
    end,
})

AimbotSection:CreateSlider({
    Name = "FOV Radius",
    Min = 10,
    Max = 600,
    Default = 120,
    Suffix = " px",
    Flag = "Aimbot_FOV",
    Callback = function(val)
        print("[Darkcore] FOV updated:", val)
    end,
})

AimbotSection:CreateDropdown({
    Name = "Target Hitbox",
    Options = { "Head", "UpperTorso", "HumanoidRootPart", "Random" },
    Default = "Head",
    Flag = "Aimbot_Hitbox",
    Callback = function(selected)
        print("[Darkcore] Target Hitbox:", selected)
    end,
})

AimbotSection:CreateSlider({
    Name = "Smoothness",
    Min = 1,
    Max = 20,
    Default = 5,
    Suffix = "x",
    Flag = "Aimbot_Smoothing",
    Callback = function(val)
        print("[Darkcore] Smoothing:", val)
    end,
})

AimbotSection:CreateKeybind({
    Name = "Aim Key",
    Default = Enum.KeyCode.E,
    Mode = "Hold",
    Flag = "Aimbot_Key",
    Callback = function(active)
        print("[Darkcore] Aim key active:", active)
    end,
})

-- Right Column: Triggerbot
local TriggerSection = CombatTab:CreateSection({ Name = "Triggerbot & Assists", Side = "Right" })

TriggerSection:CreateToggle({
    Name = "Auto Triggerbot",
    Default = false,
    Flag = "Trigger_Enabled",
    Callback = function(val)
        print("[Darkcore] Triggerbot:", val)
    end,
})

TriggerSection:CreateSlider({
    Name = "Reaction Delay",
    Min = 0,
    Max = 250,
    Default = 30,
    Suffix = " ms",
    Flag = "Trigger_Delay",
    Callback = function(val)
        print("[Darkcore] Delay:", val)
    end,
})

TriggerSection:CreateDropdown({
    Name = "Allowed Hitgroups",
    Options = { "Head", "Neck", "Torso", "Arms", "Legs" },
    Default = { "Head", "Torso" },
    Multi = true,
    Flag = "Trigger_Hitgroups",
    Callback = function(selectedTable)
        print("[Darkcore] Hitgroups updated")
    end,
})

TriggerSection:CreateToggle({
    Name = "Team Check",
    Default = true,
    Flag = "Combat_TeamCheck",
    Callback = function(val)
        print("[Darkcore] TeamCheck:", val)
    end,
})

-- =========================================================================
-- TAB 2: VISUALS
-- =========================================================================
local VisualsTab = Window:CreateTab({ Name = "Visuals", Icon = "eye" })

local EspSection = VisualsTab:CreateSection({ Name = "Player ESP", Side = "Left" })

EspSection:CreateToggle({
    Name = "Bounding Boxes",
    Default = false,
    Flag = "ESP_Box",
    Callback = function(val)
        print("[Darkcore] Box ESP:", val)
    end,
})

EspSection:CreateColorPicker({
    Name = "Box Color",
    Default = Color3.fromRGB(108, 92, 239),
    Flag = "ESP_BoxColor",
    Callback = function(col)
        print("[Darkcore] Box Color updated:", col)
    end,
})

EspSection:CreateToggle({
    Name = "Draw Tracers",
    Default = false,
    Flag = "ESP_Tracers",
    Callback = function(val)
        print("[Darkcore] Tracers:", val)
    end,
})

EspSection:CreateToggle({
    Name = "Display Names & Distance",
    Default = true,
    Flag = "ESP_Names",
    Callback = function(val)
        print("[Darkcore] Name ESP:", val)
    end,
})

-- Right Column: World & Chams
local WorldSection = VisualsTab:CreateSection({ Name = "World & Atmosphere", Side = "Right" })

WorldSection:CreateToggle({
    Name = "Chams Glow",
    Default = false,
    Flag = "World_Chams",
    Callback = function(val)
        print("[Darkcore] Chams:", val)
    end,
})

WorldSection:CreateColorPicker({
    Name = "Chams Accent",
    Default = Color3.fromRGB(0, 190, 255),
    Flag = "World_ChamsColor",
    Callback = function(col)
        print("[Darkcore] Chams Color:", col)
    end,
})

WorldSection:CreateSlider({
    Name = "World Clock Time",
    Min = 0,
    Max = 24,
    Default = 14,
    Decimals = 1,
    Suffix = " h",
    Flag = "World_Time",
    Callback = function(val)
        game:GetService("Lighting").ClockTime = val
    end,
})

WorldSection:CreateButton({
    Name = "Fullbright Boost",
    Description = "Maximizes ambient lighting and clears fog",
    Callback = function()
        game:GetService("Lighting").Brightness = 2
        game:GetService("Lighting").ClockTime = 14
        game:GetService("Lighting").GlobalShadows = false
        Darkcore:Notify({
            Title = "Lighting",
            Content = "Fullbright applied successfully.",
            Type = "Info",
        })
    end,
})

-- =========================================================================
-- TAB 3: MOVEMENT
-- =========================================================================
local MoveTab = Window:CreateTab({ Name = "Movement", Icon = "wind" })

local SpeedSection = MoveTab:CreateSection({ Name = "Speed & Jump", Side = "Left" })

SpeedSection:CreateToggle({
    Name = "Speed Modifier",
    Default = false,
    Flag = "Move_SpeedToggle",
    Callback = function(val)
        print("[Darkcore] Speed mod:", val)
    end,
})

SpeedSection:CreateSlider({
    Name = "WalkSpeed Value",
    Min = 16,
    Max = 250,
    Default = 32,
    Suffix = " studs/s",
    Flag = "Move_SpeedVal",
    Callback = function(val)
        local hum = game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChild("Humanoid")
        if hum then hum.WalkSpeed = val end
    end,
})

SpeedSection:CreateToggle({
    Name = "Infinite Jump",
    Default = false,
    Flag = "Move_InfJump",
    Callback = function(val)
        print("[Darkcore] Inf Jump:", val)
    end,
})

local FlySection = MoveTab:CreateSection({ Name = "Fly & Utility", Side = "Right" })

FlySection:CreateToggle({
    Name = "Noclip Fly",
    Default = false,
    Flag = "Move_Fly",
    Callback = function(val)
        print("[Darkcore] Fly:", val)
    end,
})

FlySection:CreateKeybind({
    Name = "Fly Keybind",
    Default = Enum.KeyCode.F,
    Mode = "Toggle",
    Flag = "Move_FlyKey",
    Callback = function(active)
        Darkcore:Notify({
            Title = "Flight",
            Content = active and "Fly Mode: ACTIVE" or "Fly Mode: DISABLED",
            Duration = 2,
            Type = active and "Success" or "Warning",
        })
    end,
})

FlySection:CreateInput({
    Name = "Teleport Coordinates",
    Placeholder = "X, Y, Z (e.g. 0, 50, 0)",
    Flag = "Move_TeleportCoords",
    Callback = function(text)
        print("[Darkcore] Input coordinates:", text)
    end,
})

FlySection:CreateButton({
    Name = "Reset Character",
    Callback = function()
        local char = game.Players.LocalPlayer.Character
        if char and char:FindFirstChild("Humanoid") then
            char.Humanoid.Health = 0
        end
    end,
})

-- =========================================================================
-- TAB 4: SETTINGS & CONFIGS
-- =========================================================================
local SettingsTab = Window:CreateTab({ Name = "Settings", Icon = "sliders" })

local InfoSection = SettingsTab:CreateSection({ Name = "System Information", Side = "Left" })

InfoSection:CreateParagraph({
    Title = "Darkcore UI Framework",
    Content = "High-performance Luau UI framework engineered with modern acrylic design, isolated state management, and full component ecosystem.",
})

InfoSection:CreateDivider()

InfoSection:CreateButton({
    Name = "Trigger Notification",
    Description = "Test the notification system",
    Callback = function()
        Darkcore:Notify({
            Title = "Notification Test",
            Content = "Toast notification system functioning properly.",
            Duration = 3,
            Type = "Success",
        })
    end,
})

local ConfigSection = SettingsTab:CreateSection({ Name = "Configuration Manager", Side = "Right" })

local configInput = "DefaultConfig"
ConfigSection:CreateInput({
    Name = "Config File Name",
    Default = "DefaultConfig",
    Placeholder = "Config name...",
    Callback = function(name)
        configInput = name
    end,
})

ConfigSection:CreateButton({
    Name = "Save Config",
    Description = "Writes current flags to JSON",
    Callback = function()
        local success = Darkcore:SaveConfig(configInput)
        Darkcore:Notify({
            Title = "Config Manager",
            Content = success and ("Config '" .. configInput .. "' saved.") or "Failed to write config file.",
            Type = success and "Success" or "Error",
        })
    end,
})

ConfigSection:CreateButton({
    Name = "Load Config",
    Description = "Restores all UI element states",
    Callback = function()
        local success = Darkcore:LoadConfig(configInput)
        Darkcore:Notify({
            Title = "Config Manager",
            Content = success and ("Config '" .. configInput .. "' loaded.") or "Config file not found.",
            Type = success and "Success" or "Warning",
        })
    end,
})

ConfigSection:CreateDivider()

ConfigSection:CreateButton({
    Name = "Unload Darkcore UI",
    Description = "Destroys all UI instances and cleans connections",
    Callback = function()
        Darkcore:Destroy()
    end,
})

print("[Darkcore] Full initialization completed.")
