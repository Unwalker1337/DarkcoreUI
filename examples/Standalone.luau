--[=[
    Darkcore UI - Self-Contained Standalone Executable
    Zero external HTTP dependencies - Embedded library engine with Lucide icons, 2D HSV Colorpicker & High-Contrast Sliders
]=]

local Darkcore = (function()
--[=[
    Darkcore UI Library v1.0.0
    High-Performance, Low-Level Luau UI Library for Roblox
    Engineered with acrylic dark aesthetics, smooth TweenService animations, 
    isolated state management, and full component ecosystem.
]=]

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local Stats = game:GetService("Stats")

local LocalPlayer = Players.LocalPlayer

-- UI Root Detection (Executor Environment Safe)
local function GetGuiParent(): Instance
    local success, result = pcall(function()
        if typeof(gethui) == "function" then
            return gethui()
        end
        local coreGui = game:GetService("CoreGui")
        if coreGui then
            return coreGui
        end
        return LocalPlayer:WaitForChild("PlayerGui")
    end)
    if success and result then
        return result
    end
    return LocalPlayer:WaitForChild("PlayerGui")
end

-- Library State
local Darkcore = {
    Version = "1.0.0",
    Flags = {},
    Elements = {},
    Signals = {},
    Windows = {},
    Open = true,
    Theme = {
        Background = Color3.fromRGB(13, 14, 18),
        Sidebar = Color3.fromRGB(18, 20, 26),
        Container = Color3.fromRGB(20, 22, 28),
        Element = Color3.fromRGB(24, 27, 35),
        ElementHover = Color3.fromRGB(30, 34, 44),
        ElementActive = Color3.fromRGB(36, 40, 52),
        Border = Color3.fromRGB(42, 47, 60),
        BorderLight = Color3.fromRGB(60, 68, 86),
        Accent = Color3.fromRGB(108, 92, 239),
        AccentGlow = Color3.fromRGB(168, 145, 255),
        Text = Color3.fromRGB(242, 244, 250),
        TextMuted = Color3.fromRGB(138, 144, 160),
        TextDark = Color3.fromRGB(85, 90, 105),
        Success = Color3.fromRGB(66, 211, 146),
        Warning = Color3.fromRGB(255, 184, 76),
        Error = Color3.fromRGB(255, 95, 95),
        FontRegular = Enum.Font.GothamMedium,
        FontBold = Enum.Font.GothamBold,
        FontMono = Enum.Font.RobotoMono,
    },
    ActiveKeybinds = {},
    Watermark = nil,
    KeybindList = nil,
    NotificationsGui = nil,
    ToastContainer = nil,

    Lucide = {
        ["crosshair"] = "rbxassetid://7733765307",
        ["target"] = "rbxassetid://7734068321",
        ["sword"] = "rbxassetid://10734975486",
        ["swords"] = "rbxassetid://10734975486",
        ["shield"] = "rbxassetid://10734951847",
        ["shield-alert"] = "rbxassetid://10734950309",
        ["skull"] = "rbxassetid://10734962068",
        ["flame"] = "rbxassetid://7733789088",
        ["zap"] = "rbxassetid://7743878496",
        ["eye"] = "rbxassetid://7733774602",
        ["eye-off"] = "rbxassetid://7733774495",
        ["sun"] = "rbxassetid://7743875879",
        ["moon"] = "rbxassetid://7733993147",
        ["sparkles"] = "rbxassetid://7734064506",
        ["palette"] = "rbxassetid://7734020822",
        ["wind"] = "rbxassetid://10747382750",
        ["move"] = "rbxassetid://7733993369",
        ["activity"] = "rbxassetid://7733658504",
        ["settings"] = "rbxassetid://7734053495",
        ["sliders"] = "rbxassetid://10734963400",
        ["terminal"] = "rbxassetid://10734981850",
        ["code"] = "rbxassetid://7733749837",
        ["cpu"] = "rbxassetid://7733765045",
        ["folder"] = "rbxassetid://7733799901",
        ["save"] = "rbxassetid://7734052335",
        ["box"] = "rbxassetid://7733674079",
        ["home"] = "rbxassetid://7733960981",
        ["user"] = "rbxassetid://7743876054",
        ["users"] = "rbxassetid://7743876054",
        ["bell"] = "rbxassetid://7733658504",
        ["info"] = "rbxassetid://7733964719",
        ["check"] = "rbxassetid://7733715400",
        ["x"] = "rbxassetid://7743878857",
        ["alert-triangle"] = "rbxassetid://7733658271",
        ["chevron-down"] = "rbxassetid://7733717447",
        ["chevron-up"] = "rbxassetid://7733717651",
        ["key"] = "rbxassetid://7733965118",
        ["mouse-pointer"] = "rbxassetid://7733993211",
        ["lock"] = "rbxassetid://7733970878",
    },
}


function Darkcore:GetIcon(icon: string?): string
    if not icon or icon == "" then return "" end
    if icon:find("^rbxassetid://") then return icon end
    if tonumber(icon) then return "rbxassetid://" .. icon end
    local key = icon:lower():gsub("_", "-")
    return self.Lucide[key] or self.Lucide["box"] or ""
end

-- Tween Helper
local function Tween(instance: Instance, duration: number, properties: {[string]: any}, style: Enum.EasingStyle?, direction: Enum.EasingDirection?): Tween
    local tweenInfo = TweenInfo.new(
        duration or 0.2,
        style or Enum.EasingStyle.Quad,
        direction or Enum.EasingDirection.Out
    )
    local tw = TweenService:Create(instance, tweenInfo, properties)
    tw:Play()
    return tw
end

-- Marquee Ping-Pong Animation for Overflowing Text
function Darkcore:MakeMarquee(label: TextLabel, container: GuiObject, speed: number?)
    speed = speed or 30
    label.TextTruncate = Enum.TextTruncate.None
    label.AutomaticSize = Enum.AutomaticSize.X
    label.Size = UDim2.new(0, 0, 1, 0)
    label.Position = UDim2.new(0, 0, 0, 0)
    container.ClipsDescendants = true

    local animThread = nil
    local function evaluate()
        if animThread then
            task.cancel(animThread)
            animThread = nil
        end

        task.defer(function()
            if not label.Parent or not container.Parent then return end
            task.wait(0.08)
            local textW = label.TextBounds.X
            local contW = container.AbsoluteSize.X
            local overflow = textW - contW

            if overflow > 4 then
                animThread = task.spawn(function()
                    while label.Parent and container.Parent do
                        label.Position = UDim2.new(0, 0, 0, 0)
                        task.wait(1.5)
                        local dur = math.max(0.8, overflow / speed)
                        local tw1 = TweenService:Create(label, TweenInfo.new(dur, Enum.EasingStyle.Linear), {
                            Position = UDim2.new(0, -overflow - 6, 0, 0)
                        })
                        tw1:Play()
                        tw1.Completed:Wait()
                        task.wait(1.2)
                        local tw2 = TweenService:Create(label, TweenInfo.new(dur, Enum.EasingStyle.Linear), {
                            Position = UDim2.new(0, 0, 0, 0)
                        })
                        tw2:Play()
                        tw2.Completed:Wait()
                    end
                end)
            else
                label.Position = UDim2.new(0, 0, 0, 0)
            end
        end)
    end

    label:GetPropertyChangedSignal("Text"):Connect(evaluate)
    container:GetPropertyChangedSignal("AbsoluteSize"):Connect(evaluate)
    task.delay(0.2, evaluate)
end

-- Connect Signal Helper with Automatic Garbage Tracking
function Darkcore:Connect(signal: RBXScriptSignal, callback: (...any) -> ()): RBXScriptConnection
    local conn = signal:Connect(callback)
    table.insert(self.Signals, conn)
    return conn
end

-- Clean UI Creation Helpers
local function Create(className: string, properties: {[string]: any}, children: {Instance}?): Instance
    local inst = Instance.new(className)
    for prop, val in pairs(properties or {}) do
        inst[prop] = val
    end
    for _, child in ipairs(children or {}) do
        child.Parent = inst
    end
    return inst
end

-- Smooth Lerp Draggable Frame
local function MakeDraggable(dragHandle: GuiObject, mainFrame: GuiObject)
    local dragging = false
    local dragInput
    local dragStart
    local startPos

    local targetPos = mainFrame.Position
    local lerpConnection = nil

    dragHandle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = mainFrame.Position

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    dragHandle.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            targetPos = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end)

    lerpConnection = RunService.RenderStepped:Connect(function()
        if mainFrame.Parent then
            mainFrame.Position = mainFrame.Position:Lerp(targetPos, 0.28)
        else
            if lerpConnection then
                lerpConnection:Disconnect()
            end
        end
    end)
    table.insert(Darkcore.Signals, lerpConnection)
end

-- Notification System
function Darkcore:InitNotifications()
    if self.NotificationsGui then return end

    local guiParent = GetGuiParent()
    local notifyGui = Create("ScreenGui", {
        Name = "DarkcoreNotifications",
        Parent = guiParent,
        ResetOnSpawn = false,
        DisplayOrder = 9999,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    })

    local toastContainer = Create("Frame", {
        Name = "ToastContainer",
        Parent = notifyGui,
        BackgroundTransparency = 1,
        Position = UDim2.new(1, -20, 1, -20),
        AnchorPoint = Vector2.new(1, 1),
        Size = UDim2.new(0, 320, 1, -40),
    }, {
        Create("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            VerticalAlignment = Enum.VerticalAlignment.Bottom,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            Padding = UDim.new(0, 10),
        })
    })

    self.NotificationsGui = notifyGui
    self.ToastContainer = toastContainer
end

function Darkcore:Notify(options: {Title: string, Content: string, Duration: number?, Type: string?, Icon: string?})
    self:InitNotifications()

    local title = options.Title or "Notification"
    local content = options.Content or ""
    local duration = options.Duration or 4
    local notifyType = options.Type or "Info"

    local typeColor = self.Theme.Accent
    local defaultIcon = "info"
    if notifyType == "Success" then
        typeColor = self.Theme.Success
        defaultIcon = "check"
    elseif notifyType == "Warning" then
        typeColor = self.Theme.Warning
        defaultIcon = "alert-triangle"
    elseif notifyType == "Error" then
        typeColor = self.Theme.Error
        defaultIcon = "x"
    end
    local iconAsset = self:GetIcon(options.Icon or defaultIcon)

    local toast = Create("Frame", {
        Name = "Toast",
        Parent = self.ToastContainer,
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = self.Theme.Container,
        BackgroundTransparency = 0.05,
        ClipsDescendants = true,
    }, {
        Create("UICorner", { CornerRadius = UDim.new(0, 8) }),
        Create("UIStroke", {
            Color = self.Theme.Border,
            Thickness = 1,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        }),
        Create("UIPadding", {
            PaddingLeft = UDim.new(0, 14),
            PaddingRight = UDim.new(0, 14),
            PaddingTop = UDim.new(0, 12),
            PaddingBottom = UDim.new(0, 12),
        }),
        Create("ImageLabel", {
            Name = "TypeIcon",
            Size = UDim2.new(0, 18, 0, 18),
            Position = UDim2.new(0, 0, 0, 0),
            BackgroundTransparency = 1,
            Image = iconAsset,
            ImageColor3 = typeColor,
        }),
        Create("TextLabel", {
            Name = "TitleLabel",
            Text = title,
            Size = UDim2.new(1, -26, 0, 18),
            Position = UDim2.new(0, 26, 0, 0),
            BackgroundTransparency = 1,
            TextColor3 = self.Theme.Text,
            Font = self.Theme.FontBold,
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
        }),
        Create("TextLabel", {
            Name = "ContentLabel",
            Text = content,
            Size = UDim2.new(1, -26, 0, 0),
            Position = UDim2.new(0, 26, 0, 22),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            TextColor3 = self.Theme.TextMuted,
            Font = self.Theme.FontRegular,
            TextSize = 12,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
        }),
        Create("Frame", {
            Name = "ProgressBar",
            Size = UDim2.new(1, 16, 0, 2),
            Position = UDim2.new(0, -8, 1, 10),
            BackgroundColor3 = typeColor,
            BackgroundTransparency = 0.3,
        }, {
            Create("UICorner", { CornerRadius = UDim.new(0, 1) })
        })
    })

    toast.Position = UDim2.new(1, 60, 0, 0)
    toast.BackgroundTransparency = 1

    -- Animate In
    Tween(toast, 0.3, { BackgroundTransparency = 0.05 })
    local progress = toast:FindFirstChild("ProgressBar")
    if progress then
        Tween(progress, duration, { Size = UDim2.new(0, 0, 0, 2) }, Enum.EasingStyle.Linear)
    end

    task.delay(duration, function()
        if toast and toast.Parent then
            local tw = Tween(toast, 0.25, { BackgroundTransparency = 1 })
            for _, child in ipairs(toast:GetDescendants()) do
                if child:IsA("TextLabel") then
                    Tween(child, 0.2, { TextTransparency = 1 })
                elseif child:IsA("ImageLabel") then
                    Tween(child, 0.2, { ImageTransparency = 1 })
                elseif child:IsA("UIStroke") then
                    Tween(child, 0.2, { Transparency = 1 })
                elseif child:IsA("Frame") then
                    Tween(child, 0.2, { BackgroundTransparency = 1 })
                end
            end
            tw.Completed:Connect(function()
                toast:Destroy()
            end)
        end
    end)
end

-- Watermark HUD
function Darkcore:SetWatermark(options: {Title: string?, ShowFps: boolean?, ShowPing: boolean?})
    local title = options.Title or "Darkcore"
    local showFps = options.ShowFps ~= false
    local showPing = options.ShowPing ~= false

    if self.Watermark then
        self.Watermark.Gui:Destroy()
        self.Watermark = nil
    end

    local gui = Create("ScreenGui", {
        Name = "DarkcoreWatermark",
        Parent = GetGuiParent(),
        ResetOnSpawn = false,
        DisplayOrder = 9998,
    })

    local frame = Create("Frame", {
        Name = "WatermarkFrame",
        Parent = gui,
        Position = UDim2.new(0, 18, 0, 18),
        Size = UDim2.new(0, 0, 0, 28),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundColor3 = self.Theme.Background,
        BackgroundTransparency = 0.15,
    }, {
        Create("UICorner", { CornerRadius = UDim.new(0, 6) }),
        Create("UIStroke", {
            Color = self.Theme.Border,
            Thickness = 1,
        }),
        Create("UIPadding", {
            PaddingLeft = UDim.new(0, 10),
            PaddingRight = UDim.new(0, 10),
            PaddingTop = UDim.new(0, 6),
            PaddingBottom = UDim.new(0, 6),
        }),
        Create("TextLabel", {
            Name = "Label",
            Size = UDim2.new(0, 0, 1, 0),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            Font = self.Theme.FontBold,
            Text = title,
            TextColor3 = self.Theme.Text,
            TextSize = 12,
        }),
        Create("Frame", {
            Name = "GlowLine",
            Size = UDim2.new(1, 0, 0, 2),
            Position = UDim2.new(0, 0, 0, -6),
            BackgroundColor3 = self.Theme.Accent,
        }, {
            Create("UICorner", { CornerRadius = UDim.new(0, 1) }),
            Create("UIGradient", {
                Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, self.Theme.Accent),
                    ColorSequenceKeypoint.new(0.5, self.Theme.AccentGlow),
                    ColorSequenceKeypoint.new(1, self.Theme.Accent)
                })
            })
        })
    })

    local label = frame:FindFirstChild("Label")

    local frameCount = 0
    local lastTime = tick()
    local fps = 60

    local updater = RunService.RenderStepped:Connect(function()
        frameCount += 1
        local now = tick()
        if now - lastTime >= 0.5 then
            fps = math.floor(frameCount / (now - lastTime))
            frameCount = 0
            lastTime = now

            local ping = 0
            pcall(function()
                ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())
            end)

            local timeStr = os.date("%H:%M:%S")
            local str = string.format("%s | %s", title, LocalPlayer.Name)
            if showFps then
                str = str .. string.format(" | %d fps", fps)
            end
            if showPing then
                str = str .. string.format(" | %d ms", ping)
            end
            str = str .. " | " .. timeStr
            label.Text = str
        end
    end)
    table.insert(self.Signals, updater)

    self.Watermark = {
        Gui = gui,
        SetVisible = function(_, visible: boolean)
            gui.Enabled = visible
        end,
    }
    return self.Watermark
end

-- Keybind List HUD
function Darkcore:CreateKeybindList(options: {Title: string?}): any
    if self.KeybindList then return self.KeybindList end

    local title = options and options.Title or "Keybinds"
    local gui = Create("ScreenGui", {
        Name = "DarkcoreKeybindList",
        Parent = GetGuiParent(),
        ResetOnSpawn = false,
        DisplayOrder = 9997,
    })

    local frame = Create("Frame", {
        Name = "KeybindFrame",
        Parent = gui,
        Position = UDim2.new(0, 18, 0, 60),
        Size = UDim2.new(0, 190, 0, 32),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = self.Theme.Background,
        BackgroundTransparency = 0.1,
    }, {
        Create("UICorner", { CornerRadius = UDim.new(0, 6) }),
        Create("UIStroke", { Color = self.Theme.Border, Thickness = 1 }),
        Create("UIPadding", {
            PaddingLeft = UDim.new(0, 10),
            PaddingRight = UDim.new(0, 10),
            PaddingTop = UDim.new(0, 8),
            PaddingBottom = UDim.new(0, 8),
        }),
        Create("TextLabel", {
            Name = "Header",
            Text = title,
            Size = UDim2.new(1, 0, 0, 16),
            BackgroundTransparency = 1,
            Font = self.Theme.FontBold,
            TextColor3 = self.Theme.Text,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
        }),
        Create("Frame", {
            Name = "List",
            Size = UDim2.new(1, 0, 0, 0),
            Position = UDim2.new(0, 0, 0, 22),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
        }, {
            Create("UIListLayout", {
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, 4),
            })
        })
    })

    MakeDraggable(frame, frame)

    local list = frame:FindFirstChild("List")

    local function refresh()
        for _, c in ipairs(list:GetChildren()) do
            if c:IsA("Frame") then c:Destroy() end
        end
        for name, data in pairs(Darkcore.ActiveKeybinds) do
            if data.Active then
                Create("Frame", {
                    Name = name,
                    Parent = list,
                    Size = UDim2.new(1, 0, 0, 18),
                    BackgroundTransparency = 1,
                }, {
                    Create("TextLabel", {
                        Text = name,
                        Size = UDim2.new(0.65, 0, 1, 0),
                        BackgroundTransparency = 1,
                        Font = Darkcore.Theme.FontRegular,
                        TextColor3 = Darkcore.Theme.TextMuted,
                        TextSize = 11,
                        TextXAlignment = Enum.TextXAlignment.Left,
                    }),
                    Create("TextLabel", {
                        Text = string.format("[%s]", data.Key),
                        Size = UDim2.new(0.35, 0, 1, 0),
                        Position = UDim2.new(0.65, 0, 0, 0),
                        BackgroundTransparency = 1,
                        Font = Darkcore.Theme.FontBold,
                        TextColor3 = Darkcore.Theme.Accent,
                        TextSize = 11,
                        TextXAlignment = Enum.TextXAlignment.Right,
                    })
                })
            end
        end
    end

    self.KeybindList = {
        Gui = gui,
        Refresh = refresh,
        SetVisible = function(_, visible: boolean)
            gui.Enabled = visible
        end,
    }
    return self.KeybindList
end

-- Primary Window Constructor
function Darkcore:CreateWindow(config: {
    Title: string,
    SubTitle: string?,
    Size: UDim2?,
    Accent: Color3?,
    ToggleKey: Enum.KeyCode?,
    Watermark: boolean?,
    KeybindList: boolean?,
})
    config = config or {}
    local title = config.Title or "Darkcore"
    local subTitle = config.SubTitle or "v1.0.0"
    local windowSize = config.Size or UDim2.new(0, 680, 0, 440)
    local toggleKey = config.ToggleKey or Enum.KeyCode.RightControl

    if config.Accent then
        self.Theme.Accent = config.Accent
        self.Theme.AccentGlow = Color3.fromRGB(
            math.min(255, config.Accent.R * 255 + 25),
            math.min(255, config.Accent.G * 255 + 25),
            math.min(255, config.Accent.B * 255 + 25)
        )
    end

    if config.Watermark then
        self:SetWatermark({ Title = title })
    end

    if config.KeybindList then
        self:CreateKeybindList()
    end

    local gui = Create("ScreenGui", {
        Name = "Darkcore_" .. title,
        Parent = GetGuiParent(),
        ResetOnSpawn = false,
        DisplayOrder = 999,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    })

    -- Overlay Container for Dropdown and Popovers (ensures top z-index rendering)
    local overlayContainer = Create("Frame", {
        Name = "OverlayContainer",
        Parent = gui,
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        ZIndex = 50,
    })

    -- Main Shell Frame
    local mainFrame = Create("Frame", {
        Name = "MainFrame",
        Parent = gui,
        Size = windowSize,
        Position = UDim2.new(0.5, -windowSize.X.Offset / 2, 0.5, -windowSize.Y.Offset / 2),
        BackgroundColor3 = self.Theme.Background,
        ClipsDescendants = false,
    }, {
        Create("UICorner", { CornerRadius = UDim.new(0, 10) }),
        Create("UIStroke", {
            Color = self.Theme.Border,
            Thickness = 1.2,
        }),
        -- Top Subtle Gradient Accent Line
        Create("Frame", {
            Name = "TopAccentLine",
            Size = UDim2.new(1, -20, 0, 2),
            Position = UDim2.new(0, 10, 0, 0),
            BackgroundColor3 = self.Theme.Accent,
            BorderSizePixel = 0,
        }, {
            Create("UICorner", { CornerRadius = UDim.new(0, 1) }),
            Create("UIGradient", {
                Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, self.Theme.Background),
                    ColorSequenceKeypoint.new(0.3, self.Theme.Accent),
                    ColorSequenceKeypoint.new(0.7, self.Theme.AccentGlow),
                    ColorSequenceKeypoint.new(1, self.Theme.Background),
                })
            })
        })
    })

    -- Header Bar
    local header = Create("Frame", {
        Name = "Header",
        Parent = mainFrame,
        Size = UDim2.new(1, 0, 0, 52),
        BackgroundTransparency = 1,
    }, {
        Create("TextLabel", {
            Name = "Title",
            Text = title,
            Size = UDim2.new(0, 0, 0, 20),
            Position = UDim2.new(0, 20, 0, 14),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            Font = self.Theme.FontBold,
            TextColor3 = self.Theme.Text,
            TextSize = 16,
            TextXAlignment = Enum.TextXAlignment.Left,
        }),
        Create("TextLabel", {
            Name = "SubTitle",
            Text = subTitle,
            Size = UDim2.new(0, 0, 0, 16),
            Position = UDim2.new(0, 20, 0, 32),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            Font = self.Theme.FontRegular,
            TextColor3 = self.Theme.Accent,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
        }),
        -- Window Control Buttons (Minimize / Close)
        Create("Frame", {
            Name = "Controls",
            Size = UDim2.new(0, 60, 0, 24),
            Position = UDim2.new(1, -76, 0, 14),
            BackgroundTransparency = 1,
        }, {
            Create("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment.Right,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Padding = UDim.new(0, 8),
            }),
            Create("TextButton", {
                Name = "MinimizeBtn",
                Size = UDim2.new(0, 24, 0, 24),
                BackgroundColor3 = self.Theme.Sidebar,
                Text = "–",
                TextColor3 = self.Theme.TextMuted,
                Font = self.Theme.FontBold,
                TextSize = 14,
                AutoButtonColor = false,
            }, {
                Create("UICorner", { CornerRadius = UDim.new(0, 6) }),
                Create("UIStroke", { Color = self.Theme.Border, Thickness = 1 })
            }),
            Create("TextButton", {
                Name = "CloseBtn",
                Size = UDim2.new(0, 24, 0, 24),
                BackgroundColor3 = self.Theme.Sidebar,
                Text = "×",
                TextColor3 = self.Theme.TextMuted,
                Font = self.Theme.FontBold,
                TextSize = 15,
                AutoButtonColor = false,
            }, {
                Create("UICorner", { CornerRadius = UDim.new(0, 6) }),
                Create("UIStroke", { Color = self.Theme.Border, Thickness = 1 })
            })
        })
    })

    MakeDraggable(header, mainFrame)

    -- Window Controls Behavior
    local minimizeBtn = header.Controls.MinimizeBtn
    local closeBtn = header.Controls.CloseBtn
    local isMinimized = false

    minimizeBtn.MouseEnter:Connect(function()
        Tween(minimizeBtn, 0.15, { BackgroundColor3 = self.Theme.ElementHover, TextColor3 = self.Theme.Text })
    end)
    minimizeBtn.MouseLeave:Connect(function()
        Tween(minimizeBtn, 0.15, { BackgroundColor3 = self.Theme.Sidebar, TextColor3 = self.Theme.TextMuted })
    end)

    closeBtn.MouseEnter:Connect(function()
        Tween(closeBtn, 0.15, { BackgroundColor3 = Color3.fromRGB(180, 45, 55), TextColor3 = Color3.fromRGB(255, 255, 255) })
    end)
    closeBtn.MouseLeave:Connect(function()
        Tween(closeBtn, 0.15, { BackgroundColor3 = self.Theme.Sidebar, TextColor3 = self.Theme.TextMuted })
    end)

    -- Window Body
    local body = Create("Frame", {
        Name = "Body",
        Parent = mainFrame,
        Size = UDim2.new(1, 0, 1, -54),
        Position = UDim2.new(0, 0, 0, 54),
        BackgroundTransparency = 1,
    })

    minimizeBtn.MouseButton1Click:Connect(function()
        isMinimized = not isMinimized
        if isMinimized then
            body.Visible = false
            Tween(mainFrame, 0.25, { Size = UDim2.new(windowSize.X.Scale, windowSize.X.Offset, 0, 54) })
        else
            local tw = Tween(mainFrame, 0.25, { Size = windowSize })
            tw.Completed:Connect(function()
                if not isMinimized then
                    body.Visible = true
                end
            end)
        end
    end)

    closeBtn.MouseButton1Click:Connect(function()
        self:SetOpen(false)
    end)

    -- Toggle Hotkey
    self:Connect(UserInputService.InputBegan, function(input, gpe)
        if not gpe and input.KeyCode == toggleKey then
            self:Toggle()
        end
    end)

    -- Sidebar for Tabs
    local sidebar = Create("Frame", {
        Name = "Sidebar",
        Parent = body,
        Size = UDim2.new(0, 180, 1, -12),
        Position = UDim2.new(0, 12, 0, 0),
        BackgroundColor3 = self.Theme.Sidebar,
    }, {
        Create("UICorner", { CornerRadius = UDim.new(0, 8) }),
        Create("UIStroke", { Color = self.Theme.Border, Thickness = 1 }),
        Create("UIPadding", {
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 8),
            PaddingBottom = UDim.new(0, 8),
        }),
        Create("ScrollingFrame", {
            Name = "TabsContainer",
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            ScrollBarThickness = 2,
            ScrollBarImageColor3 = self.Theme.BorderLight,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            BorderSizePixel = 0,
        }, {
            Create("UIListLayout", {
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, 6),
            })
        })
    })

    -- Container for Tab Content Pages
    local contentArea = Create("Frame", {
        Name = "ContentArea",
        Parent = body,
        Size = UDim2.new(1, -216, 1, -12),
        Position = UDim2.new(0, 204, 0, 0),
        BackgroundColor3 = self.Theme.Container,
        ClipsDescendants = true,
    }, {
        Create("UICorner", { CornerRadius = UDim.new(0, 8) }),
        Create("UIStroke", { Color = self.Theme.Border, Thickness = 1 }),
    })

    local Window = {
        Gui = gui,
        MainFrame = mainFrame,
        Tabs = {},
        ActiveTab = nil,
        Overlay = overlayContainer,
        Size = windowSize,
    }

    table.insert(self.Windows, Window)

    -- Tab Builder
    function Window:CreateTab(tabConfig: {Name: string, Icon: string?}): any
        local tabName = tabConfig.Name or "Tab"
        local iconAsset = Darkcore:GetIcon(tabConfig.Icon)
        local hasIcon = iconAsset ~= ""

        -- Tab Button in Sidebar
        local tabButton = Create("TextButton", {
            Name = "Tab_" .. tabName,
            Parent = sidebar.TabsContainer,
            Size = UDim2.new(1, 0, 0, 36),
            BackgroundColor3 = Darkcore.Theme.Sidebar,
            Text = "",
            AutoButtonColor = false,
        }, {
            Create("UICorner", { CornerRadius = UDim.new(0, 6) }),
            Create("UIPadding", {
                PaddingLeft = UDim.new(0, 10),
                PaddingRight = UDim.new(0, 10),
            }),
            -- Lucide Icon
            Create("ImageLabel", {
                Name = "Icon",
                Size = UDim2.new(0, 18, 0, 18),
                Position = UDim2.new(0, 0, 0.5, 0),
                AnchorPoint = Vector2.new(0, 0.5),
                BackgroundTransparency = 1,
                Image = iconAsset,
                ImageColor3 = Darkcore.Theme.TextMuted,
                Visible = hasIcon,
            }),
            Create("TextLabel", {
                Name = "Title",
                Text = tabName,
                Size = UDim2.new(1, hasIcon and -28 or 0, 1, 0),
                Position = UDim2.new(0, hasIcon and 26 or 4, 0, 0),
                BackgroundTransparency = 1,
                Font = Darkcore.Theme.FontRegular,
                TextColor3 = Darkcore.Theme.TextMuted,
                TextSize = 13,
                TextXAlignment = Enum.TextXAlignment.Left,
            })
        })

        -- Content Page for this Tab (Two-column layout by default)
        local page = Create("ScrollingFrame", {
            Name = "Page_" .. tabName,
            Parent = contentArea,
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = Darkcore.Theme.BorderLight,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            Visible = false,
            BorderSizePixel = 0,
        }, {
            Create("UIPadding", {
                PaddingLeft = UDim.new(0, 12),
                PaddingRight = UDim.new(0, 12),
                PaddingTop = UDim.new(0, 12),
                PaddingBottom = UDim.new(0, 12),
            }),
            Create("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, 12),
            }),
            -- Left Column
            Create("Frame", {
                Name = "LeftColumn",
                Size = UDim2.new(0.5, -6, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
            }, {
                Create("UIListLayout", {
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Padding = UDim.new(0, 12),
                })
            }),
            -- Right Column
            Create("Frame", {
                Name = "RightColumn",
                Size = UDim2.new(0.5, -6, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
            }, {
                Create("UIListLayout", {
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Padding = UDim.new(0, 12),
                })
            })
        })

        local Tab = {
            Name = tabName,
            Button = tabButton,
            Page = page,
            Window = Window,
        }

        local titleLabel = tabButton:FindFirstChild("Title")
        local iconLabel = tabButton:FindFirstChild("Icon")

        -- Select Tab Animation
        local function activate()
            for _, t in ipairs(Window.Tabs) do
                t.Page.Visible = false
                local otherTitle = t.Button:FindFirstChild("Title")
                local otherIcon = t.Button:FindFirstChild("Icon")
                Tween(t.Button, 0.2, { BackgroundColor3 = Darkcore.Theme.Sidebar })
                if otherTitle then
                    Tween(otherTitle, 0.2, { TextColor3 = Darkcore.Theme.TextMuted })
                end
                if otherIcon and otherIcon.Visible then
                    Tween(otherIcon, 0.2, { ImageColor3 = Darkcore.Theme.TextMuted })
                end
            end

            Window.ActiveTab = Tab
            page.Visible = true
            Tween(tabButton, 0.2, { BackgroundColor3 = Darkcore.Theme.Element })
            if titleLabel then
                Tween(titleLabel, 0.2, { TextColor3 = Darkcore.Theme.Text })
            end
            if iconLabel and iconLabel.Visible then
                Tween(iconLabel, 0.2, { ImageColor3 = Darkcore.Theme.Accent })
            end
        end

        tabButton.MouseButton1Click:Connect(activate)

        tabButton.MouseEnter:Connect(function()
            if Window.ActiveTab ~= Tab then
                Tween(tabButton, 0.15, { BackgroundColor3 = Darkcore.Theme.ElementHover })
                if titleLabel then
                    Tween(titleLabel, 0.15, { TextColor3 = Darkcore.Theme.Text })
                end
                if iconLabel and iconLabel.Visible then
                    Tween(iconLabel, 0.15, { ImageColor3 = Darkcore.Theme.Text })
                end
            end
        end)

        tabButton.MouseLeave:Connect(function()
            if Window.ActiveTab ~= Tab then
                Tween(tabButton, 0.15, { BackgroundColor3 = Darkcore.Theme.Sidebar })
                if titleLabel then
                    Tween(titleLabel, 0.15, { TextColor3 = Darkcore.Theme.TextMuted })
                end
                if iconLabel and iconLabel.Visible then
                    Tween(iconLabel, 0.15, { ImageColor3 = Darkcore.Theme.TextMuted })
                end
            end
        end)

        table.insert(Window.Tabs, Tab)

        -- If first tab, auto activate
        if #Window.Tabs == 1 then
            activate()
        end

        -- Section (GroupBox) Builder
        function Tab:CreateSection(secConfig: {Name: string, Side: string?} | string): any
            local secName = typeof(secConfig) == "table" and secConfig.Name or secConfig
            local side = (typeof(secConfig) == "table" and secConfig.Side) or "Left"

            local column = (side:lower() == "right") and page.RightColumn or page.LeftColumn

            local sectionBox = Create("Frame", {
                Name = "Section_" .. secName,
                Parent = column,
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundColor3 = Darkcore.Theme.Container,
            }, {
                Create("UICorner", { CornerRadius = UDim.new(0, 8) }),
                Create("UIStroke", { Color = Darkcore.Theme.Border, Thickness = 1 }),
                Create("UIPadding", {
                    PaddingLeft = UDim.new(0, 10),
                    PaddingRight = UDim.new(0, 10),
                    PaddingTop = UDim.new(0, 10),
                    PaddingBottom = UDim.new(0, 10),
                }),
                -- Header Title
                Create("Frame", {
                    Name = "Header",
                    Size = UDim2.new(1, 0, 0, 20),
                    BackgroundTransparency = 1,
                }, {
                    Create("TextLabel", {
                        Name = "Title",
                        Text = secName,
                        Size = UDim2.new(1, 0, 1, 0),
                        Position = UDim2.new(0, 0, 0, 0),
                        BackgroundTransparency = 1,
                        Font = Darkcore.Theme.FontBold,
                        TextColor3 = Darkcore.Theme.Text,
                        TextSize = 13,
                        TextXAlignment = Enum.TextXAlignment.Left,
                    }),
                    Create("Frame", {
                        Name = "Line",
                        Size = UDim2.new(1, 0, 0, 1),
                        Position = UDim2.new(0, 0, 1, 4),
                        BackgroundColor3 = Darkcore.Theme.Border,
                        BorderSizePixel = 0,
                    })
                }),
                -- Elements Layout Container
                Create("Frame", {
                    Name = "Elements",
                    Size = UDim2.new(1, 0, 0, 0),
                    Position = UDim2.new(0, 0, 0, 28),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                }, {
                    Create("UIListLayout", {
                        SortOrder = Enum.SortOrder.LayoutOrder,
                        Padding = UDim.new(0, 8),
                    })
                })
            })

            local elementsContainer = sectionBox:FindFirstChild("Elements")
            local Section = {
                Name = secName,
                Box = sectionBox,
                Container = elementsContainer,
            }

            -- ==============================================================
            -- ELEMENT: BUTTON
            -- ==============================================================
            function Section:CreateButton(btnConfig: {Name: string, Description: string?, Callback: () -> ()}): any
                local btnName = btnConfig.Name or "Button"
                local desc = btnConfig.Description
                local callback = btnConfig.Callback or function() end

                local btnFrame = Create("TextButton", {
                    Name = "Button_" .. btnName,
                    Parent = elementsContainer,
                    Size = UDim2.new(1, 0, 0, desc and 42 or 32),
                    BackgroundColor3 = Darkcore.Theme.Element,
                    AutoButtonColor = false,
                    Text = "",
                }, {
                    Create("UICorner", { CornerRadius = UDim.new(0, 6) }),
                    Create("UIStroke", { Color = Darkcore.Theme.Border, Thickness = 1 }),
                    Create("UIPadding", {
                        PaddingLeft = UDim.new(0, 10),
                        PaddingRight = UDim.new(0, 10),
                    }),
                    Create("Frame", {
                        Name = "LabelContainer",
                        Size = UDim2.new(1, 0, 0, desc and 20 or 32),
                        Position = UDim2.new(0, 0, 0, desc and 4 or 0),
                        BackgroundTransparency = 1,
                        ClipsDescendants = true,
                    }, {
                        Create("TextLabel", {
                            Name = "Label",
                            Text = btnName,
                            Size = UDim2.new(0, 0, 1, 0),
                            AutomaticSize = Enum.AutomaticSize.X,
                            BackgroundTransparency = 1,
                            Font = Darkcore.Theme.FontRegular,
                            TextColor3 = Darkcore.Theme.Text,
                            TextSize = 12,
                            TextXAlignment = Enum.TextXAlignment.Left,
                        })
                    })
                })

                local btnLabelCont = btnFrame:FindFirstChild("LabelContainer")
                if btnLabelCont and btnLabelCont:FindFirstChild("Label") then
                    Darkcore:MakeMarquee(btnLabelCont.Label, btnLabelCont)
                end

                if desc then
                    local descCont = Create("Frame", {
                        Name = "DescContainer",
                        Parent = btnFrame,
                        Size = UDim2.new(1, 0, 0, 14),
                        Position = UDim2.new(0, 0, 0, 22),
                        BackgroundTransparency = 1,
                        ClipsDescendants = true,
                    }, {
                        Create("TextLabel", {
                            Name = "Desc",
                            Text = desc,
                            Size = UDim2.new(0, 0, 1, 0),
                            AutomaticSize = Enum.AutomaticSize.X,
                            BackgroundTransparency = 1,
                            Font = Darkcore.Theme.FontRegular,
                            TextColor3 = Darkcore.Theme.TextDark,
                            TextSize = 10,
                            TextXAlignment = Enum.TextXAlignment.Left,
                        })
                    })
                    Darkcore:MakeMarquee(descCont.Desc, descCont)
                end

                btnFrame.MouseEnter:Connect(function()
                    Tween(btnFrame, 0.15, { BackgroundColor3 = Darkcore.Theme.ElementHover })
                end)
                btnFrame.MouseLeave:Connect(function()
                    Tween(btnFrame, 0.15, { BackgroundColor3 = Darkcore.Theme.Element })
                end)
                btnFrame.MouseButton1Down:Connect(function()
                    Tween(btnFrame, 0.1, { BackgroundColor3 = Darkcore.Theme.ElementActive })
                end)
                btnFrame.MouseButton1Up:Connect(function()
                    Tween(btnFrame, 0.15, { BackgroundColor3 = Darkcore.Theme.ElementHover })
                end)
                btnFrame.MouseButton1Click:Connect(function()
                    pcall(callback)
                end)

                return {
                    Frame = btnFrame,
                    SetText = function(_, newText: string)
                        if btnFrame:FindFirstChild("LabelContainer") and btnFrame.LabelContainer:FindFirstChild("Label") then btnFrame.LabelContainer.Label.Text = newText end
                    end,
                }
            end

            -- ==============================================================
            -- ELEMENT: TOGGLE
            -- ==============================================================
            function Section:CreateToggle(toggleConfig: {
                Name: string,
                Default: boolean?,
                Flag: string?,
                Callback: (boolean) -> (),
            }): any
                local toggleName = toggleConfig.Name or "Toggle"
                local state = toggleConfig.Default == true
                local flag = toggleConfig.Flag or toggleName
                local callback = toggleConfig.Callback or function() end

                local toggleFrame = Create("Frame", {
                    Name = "Toggle_" .. toggleName,
                    Parent = elementsContainer,
                    Size = UDim2.new(1, 0, 0, 32),
                    BackgroundColor3 = Darkcore.Theme.Element,
                }, {
                    Create("UICorner", { CornerRadius = UDim.new(0, 6) }),
                    Create("UIStroke", { Color = Darkcore.Theme.Border, Thickness = 1 }),
                    Create("UIPadding", {
                        PaddingLeft = UDim.new(0, 10),
                        PaddingRight = UDim.new(0, 10),
                    }),
                    Create("Frame", {
                        Name = "LabelContainer",
                        Size = UDim2.new(1, -50, 1, 0),
                        Position = UDim2.new(0, 0, 0, 0),
                        BackgroundTransparency = 1,
                        ClipsDescendants = true,
                    }, {
                        Create("TextLabel", {
                            Name = "Label",
                            Text = toggleName,
                            Size = UDim2.new(0, 0, 1, 0),
                            AutomaticSize = Enum.AutomaticSize.X,
                            BackgroundTransparency = 1,
                            Font = Darkcore.Theme.FontRegular,
                            TextColor3 = Darkcore.Theme.Text,
                            TextSize = 12,
                            TextXAlignment = Enum.TextXAlignment.Left,
                        })
                    }),
                    -- Switch Container
                    Create("Frame", {
                        Name = "Switch",
                        Size = UDim2.new(0, 36, 0, 18),
                        Position = UDim2.new(1, -36, 0.5, 0),
                        AnchorPoint = Vector2.new(0, 0.5),
                        BackgroundColor3 = state and Darkcore.Theme.Accent or Darkcore.Theme.Sidebar,
                    }, {
                        Create("UICorner", { CornerRadius = UDim.new(0, 9) }),
                        Create("UIStroke", { Color = Darkcore.Theme.Border, Thickness = 1 }),
                        Create("Frame", {
                            Name = "Knob",
                            Size = UDim2.new(0, 12, 0, 12),
                            Position = state and UDim2.new(1, -15, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
                            AnchorPoint = Vector2.new(0, 0.5),
                            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                        }, {
                            Create("UICorner", { CornerRadius = UDim.new(0, 6) })
                        })
                    }),
                    Create("TextButton", {
                        Name = "ClickArea",
                        Size = UDim2.new(1, 0, 1, 0),
                        BackgroundTransparency = 1,
                        Text = "",
                    })
                })

                local labelContainer = toggleFrame:FindFirstChild("LabelContainer")
                local labelObj = labelContainer and labelContainer:FindFirstChild("Label")
                if labelObj and labelContainer then
                    Darkcore:MakeMarquee(labelObj, labelContainer)
                end
                local sw = toggleFrame:FindFirstChild("Switch")
                local knob = sw:FindFirstChild("Knob")
                local click = toggleFrame:FindFirstChild("ClickArea")

                local function updateVisuals(animate: boolean)
                    local targetBg = state and Darkcore.Theme.Accent or Darkcore.Theme.Sidebar
                    local targetKnobPos = state and UDim2.new(1, -15, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
                    if animate then
                        Tween(sw, 0.2, { BackgroundColor3 = targetBg })
                        Tween(knob, 0.2, { Position = targetKnobPos })
                    else
                        sw.BackgroundColor3 = targetBg
                        knob.Position = targetKnobPos
                    end
                end

                local function setVal(newVal: boolean)
                    state = newVal
                    Darkcore.Flags[flag] = state
                    updateVisuals(true)
                    pcall(callback, state)
                end

                click.MouseButton1Click:Connect(function()
                    setVal(not state)
                end)

                click.MouseEnter:Connect(function()
                    Tween(toggleFrame, 0.15, { BackgroundColor3 = Darkcore.Theme.ElementHover })
                end)
                click.MouseLeave:Connect(function()
                    Tween(toggleFrame, 0.15, { BackgroundColor3 = Darkcore.Theme.Element })
                end)

                -- Save flag & initial state
                Darkcore.Flags[flag] = state
                pcall(callback, state)

                local item = {
                    Type = "Toggle",
                    Frame = toggleFrame,
                    Set = setVal,
                    Get = function() return state end,
                }
                Darkcore.Elements[flag] = item
                return item
            end

            -- ==============================================================
            -- ELEMENT: SLIDER
            -- ==============================================================
            function Section:CreateSlider(sliderConfig: {
                Name: string,
                Min: number,
                Max: number,
                Default: number?,
                Decimals: number?,
                Suffix: string?,
                Flag: string?,
                Callback: (number) -> (),
            }): any
                local sliderName = sliderConfig.Name or "Slider"
                local minVal = sliderConfig.Min or 0
                local maxVal = sliderConfig.Max or 100
                local decimals = sliderConfig.Decimals or 0
                local suffix = sliderConfig.Suffix or ""
                local val = math.clamp(sliderConfig.Default or minVal, minVal, maxVal)
                local flag = sliderConfig.Flag or sliderName
                local callback = sliderConfig.Callback or function() end

                local sliderFrame = Create("Frame", {
                    Name = "Slider_" .. sliderName,
                    Parent = elementsContainer,
                    Size = UDim2.new(1, 0, 0, 46),
                    BackgroundColor3 = Darkcore.Theme.Element,
                }, {
                    Create("UICorner", { CornerRadius = UDim.new(0, 6) }),
                    Create("UIStroke", { Color = Darkcore.Theme.Border, Thickness = 1 }),
                    Create("UIPadding", {
                        PaddingLeft = UDim.new(0, 10),
                        PaddingRight = UDim.new(0, 10),
                        PaddingTop = UDim.new(0, 6),
                    }),
                    Create("Frame", {
                        Name = "LabelContainer",
                        Size = UDim2.new(1, -60, 0, 16),
                        Position = UDim2.new(0, 0, 0, 0),
                        BackgroundTransparency = 1,
                        ClipsDescendants = true,
                    }, {
                        Create("TextLabel", {
                            Name = "Label",
                            Text = sliderName,
                            Size = UDim2.new(0, 0, 1, 0),
                            AutomaticSize = Enum.AutomaticSize.X,
                            BackgroundTransparency = 1,
                            Font = Darkcore.Theme.FontRegular,
                            TextColor3 = Darkcore.Theme.Text,
                            TextSize = 12,
                            TextXAlignment = Enum.TextXAlignment.Left,
                        })
                    }),
                    Create("TextLabel", {
                        Name = "ValueLabel",
                        Text = tostring(val) .. suffix,
                        Size = UDim2.new(0, 50, 0, 16),
                        Position = UDim2.new(1, -50, 0, 0),
                        BackgroundTransparency = 1,
                        Font = Darkcore.Theme.FontBold,
                        TextColor3 = Color3.fromRGB(0, 235, 255),
                        TextSize = 12,
                        TextXAlignment = Enum.TextXAlignment.Right,
                    }),
                    -- Slider Track
                    Create("Frame", {
                        Name = "Track",
                        Size = UDim2.new(1, 0, 0, 6),
                        Position = UDim2.new(0, 0, 0, 26),
                        BackgroundColor3 = Darkcore.Theme.Sidebar,
                    }, {
                        Create("UICorner", { CornerRadius = UDim.new(0, 3) }),
                        Create("Frame", {
                            Name = "Fill",
                            Size = UDim2.new(0, 0, 1, 0),
                            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                        }, {
                            Create("UICorner", { CornerRadius = UDim.new(0, 3) }),
                            Create("UIGradient", {
                                Name = "FillGradient",
                                Color = ColorSequence.new({
                                    ColorSequenceKeypoint.new(0.00, Color3.fromRGB(115, 60, 255)),  -- Deep Electric Purple
                                    ColorSequenceKeypoint.new(0.45, Color3.fromRGB(180, 75, 255)),  -- Vibrant Magenta/Violet
                                    ColorSequenceKeypoint.new(1.00, Color3.fromRGB(0, 235, 255)),   -- Glowing Neon Cyan
                                }),
                            }),
                            Create("Frame", {
                                Name = "Thumb",
                                Size = UDim2.new(0, 12, 0, 12),
                                Position = UDim2.new(1, 0, 0.5, 0),
                                AnchorPoint = Vector2.new(0.5, 0.5),
                                BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                            }, {
                                Create("UICorner", { CornerRadius = UDim.new(0, 6) }),
                                Create("UIStroke", {
                                    Color = Color3.fromRGB(0, 235, 255),
                                    Thickness = 1.4,
                                })
                            })
                        })
                    })
                })

                local sliderLabelCont = sliderFrame:FindFirstChild("LabelContainer")
                if sliderLabelCont and sliderLabelCont:FindFirstChild("Label") then
                    Darkcore:MakeMarquee(sliderLabelCont.Label, sliderLabelCont)
                end
                local track = sliderFrame:FindFirstChild("Track")
                local fill = track:FindFirstChild("Fill")
                local valLabel = sliderFrame:FindFirstChild("ValueLabel")

                local function round(n: number, d: number): number
                    if d <= 0 then return math.floor(n + 0.5) end
                    local mult = 10 ^ d
                    return math.floor(n * mult + 0.5) / mult
                end

                local function updateFromValue(newVal: number, triggerCallback: boolean)
                    val = math.clamp(newVal, minVal, maxVal)
                    val = round(val, decimals)
                    Darkcore.Flags[flag] = val

                    local alpha = (val - minVal) / (maxVal - minVal)
                    Tween(fill, 0.08, { Size = UDim2.new(alpha, 0, 1, 0) })
                    valLabel.Text = string.format("%." .. tostring(decimals) .. "f%s", val, suffix)

                    if triggerCallback then
                        pcall(callback, val)
                    end
                end

                local dragging = false
                local function handleInput(input: InputObject)
                    local trackAbsPos = track.AbsolutePosition.X
                    local trackAbsSize = track.AbsoluteSize.X
                    local mouseX = input.Position.X
                    local alpha = math.clamp((mouseX - trackAbsPos) / trackAbsSize, 0, 1)
                    local rawVal = minVal + (maxVal - minVal) * alpha
                    updateFromValue(rawVal, true)
                end

                track.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        dragging = true
                        handleInput(input)
                    end
                end)

                Darkcore:Connect(UserInputService.InputChanged, function(input)
                    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                        handleInput(input)
                    end
                end)

                Darkcore:Connect(UserInputService.InputEnded, function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        dragging = false
                    end
                end)

                updateFromValue(val, false)

                local item = {
                    Type = "Slider",
                    Frame = sliderFrame,
                    Set = function(_, v: number)
                        updateFromValue(v, true)
                    end,
                    Get = function() return val end,
                }
                Darkcore.Elements[flag] = item
                return item
            end

            -- ==============================================================
            -- ELEMENT: DROPDOWN
            -- ==============================================================
            function Section:CreateDropdown(dropConfig: {
                Name: string,
                Options: {string},
                Default: (string | {string})?,
                Multi: boolean?,
                Flag: string?,
                Callback: (any) -> (),
            }): any
                local dropName = dropConfig.Name or "Dropdown"
                local options = dropConfig.Options or {}
                local isMulti = dropConfig.Multi == true
                local flag = dropConfig.Flag or dropName
                local callback = dropConfig.Callback or function() end

                local selected = isMulti and {} or (dropConfig.Default or options[1] or "")
                if isMulti and typeof(dropConfig.Default) == "table" then
                    for _, opt in ipairs(dropConfig.Default) do
                        selected[opt] = true
                    end
                end

                local dropFrame = Create("Frame", {
                    Name = "Dropdown_" .. dropName,
                    Parent = elementsContainer,
                    Size = UDim2.new(1, 0, 0, 56),
                    BackgroundColor3 = Darkcore.Theme.Element,
                    ClipsDescendants = false,
                }, {
                    Create("UICorner", { CornerRadius = UDim.new(0, 6) }),
                    Create("UIStroke", { Color = Darkcore.Theme.Border, Thickness = 1 }),
                    Create("UIPadding", {
                        PaddingLeft = UDim.new(0, 10),
                        PaddingRight = UDim.new(0, 10),
                        PaddingTop = UDim.new(0, 7),
                        PaddingBottom = UDim.new(0, 7),
                    }),
                    Create("TextLabel", {
                        Name = "Label",
                        Text = dropName,
                        Size = UDim2.new(1, 0, 0, 16),
                        Position = UDim2.new(0, 0, 0, 0),
                        BackgroundTransparency = 1,
                        Font = Darkcore.Theme.FontRegular,
                        TextColor3 = Darkcore.Theme.Text,
                        TextSize = 12,
                        TextXAlignment = Enum.TextXAlignment.Left,
                    }),
                    -- Header Bar / Selected Box
                    Create("TextButton", {
                        Name = "Selector",
                        Size = UDim2.new(1, 0, 0, 24),
                        Position = UDim2.new(0, 0, 0, 20),
                        BackgroundColor3 = Darkcore.Theme.Sidebar,
                        Text = "",
                        AutoButtonColor = false,
                    }, {
                        Create("UICorner", { CornerRadius = UDim.new(0, 5) }),
                        Create("UIStroke", { Color = Darkcore.Theme.Border, Thickness = 1 }),
                        Create("UIPadding", {
                            PaddingLeft = UDim.new(0, 8),
                            PaddingRight = UDim.new(0, 8),
                        }),
                        Create("TextLabel", {
                            Name = "SelectedText",
                            Text = "",
                            Size = UDim2.new(1, -22, 1, 0),
                            Position = UDim2.new(0, 0, 0, 0),
                            BackgroundTransparency = 1,
                            Font = Darkcore.Theme.FontRegular,
                            TextColor3 = Darkcore.Theme.Text,
                            TextSize = 11,
                            TextXAlignment = Enum.TextXAlignment.Left,
                            TextYAlignment = Enum.TextYAlignment.Center,
                            TextTruncate = Enum.TextTruncate.AtEnd,
                        }),
                        Create("ImageLabel", {
                            Name = "Chevron",
                            Size = UDim2.new(0, 14, 0, 14),
                            Position = UDim2.new(1, -14, 0.5, 0),
                            AnchorPoint = Vector2.new(0, 0.5),
                            BackgroundTransparency = 1,
                            Image = Darkcore:GetIcon("chevron-down"),
                            ImageColor3 = Darkcore.Theme.TextMuted,
                        })
                    })
                })

                local selector = dropFrame:FindFirstChild("Selector")
                local selectedText = selector:FindFirstChild("SelectedText")
                local chevron = selector:FindFirstChild("Chevron")

                -- Dropdown List in Window Overlay (Prevents parent clipping)
                local listFrame = Create("Frame", {
                    Name = "DropdownList_" .. dropName,
                    Parent = Window.Overlay,
                    Size = UDim2.new(0, 200, 0, 0),
                    BackgroundColor3 = Darkcore.Theme.Container,
                    Visible = false,
                    ClipsDescendants = true,
                }, {
                    Create("UICorner", { CornerRadius = UDim.new(0, 6) }),
                    Create("UIStroke", { Color = Darkcore.Theme.Border, Thickness = 1.2 }),
                    Create("ScrollingFrame", {
                        Name = "Container",
                        Size = UDim2.new(1, 0, 1, 0),
                        BackgroundTransparency = 1,
                        ScrollBarThickness = 2,
                        ScrollBarImageColor3 = Darkcore.Theme.BorderLight,
                        CanvasSize = UDim2.new(0, 0, 0, 0),
                        AutomaticCanvasSize = Enum.AutomaticSize.Y,
                        BorderSizePixel = 0,
                    }, {
                        Create("UIPadding", {
                            PaddingLeft = UDim.new(0, 4),
                            PaddingRight = UDim.new(0, 4),
                            PaddingTop = UDim.new(0, 4),
                            PaddingBottom = UDim.new(0, 4),
                        }),
                        Create("UIListLayout", {
                            SortOrder = Enum.SortOrder.LayoutOrder,
                            Padding = UDim.new(0, 3),
                        })
                    })
                })

                local scrollList = listFrame:FindFirstChild("Container")
                local isOpen = false

                local function getDisplayText(): string
                    if isMulti then
                        local list = {}
                        for opt, val in pairs(selected) do
                            if val then table.insert(list, opt) end
                        end
                        if #list == 0 then return "None" end
                        return table.concat(list, ", ")
                    else
                        return tostring(selected)
                    end
                end

                local function updateSelectionDisplay()
                    selectedText.Text = getDisplayText()
                    Darkcore.Flags[flag] = isMulti and selected or selected
                end

                local function refreshOptions(newOptions: {string})
                    options = newOptions
                    for _, child in ipairs(scrollList:GetChildren()) do
                        if child:IsA("TextButton") then child:Destroy() end
                    end

                    for _, opt in ipairs(options) do
                        local isOptActive = isMulti and (selected[opt] == true) or (selected == opt)
                        local optBtn = Create("TextButton", {
                            Name = "Opt_" .. opt,
                            Parent = scrollList,
                            Size = UDim2.new(1, 0, 0, 24),
                            BackgroundColor3 = isOptActive and Darkcore.Theme.ElementActive or Darkcore.Theme.Container,
                            Text = "",
                            AutoButtonColor = false,
                        }, {
                            Create("UICorner", { CornerRadius = UDim.new(0, 4) }),
                            Create("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }),
                            Create("TextLabel", {
                                Name = "Label",
                                Text = opt,
                                Size = UDim2.new(1, 0, 1, 0),
                                BackgroundTransparency = 1,
                                Font = isOptActive and Darkcore.Theme.FontBold or Darkcore.Theme.FontRegular,
                                TextColor3 = isOptActive and Darkcore.Theme.Accent or Darkcore.Theme.TextMuted,
                                TextSize = 11,
                                TextXAlignment = Enum.TextXAlignment.Left,
                            })
                        })

                        optBtn.MouseEnter:Connect(function()
                            if not (isMulti and selected[opt] or selected == opt) then
                                Tween(optBtn, 0.1, { BackgroundColor3 = Darkcore.Theme.ElementHover })
                            end
                        end)

                        optBtn.MouseLeave:Connect(function()
                            if not (isMulti and selected[opt] or selected == opt) then
                                Tween(optBtn, 0.1, { BackgroundColor3 = Darkcore.Theme.Container })
                            end
                        end)

                        optBtn.MouseButton1Click:Connect(function()
                            if isMulti then
                                selected[opt] = not selected[opt]
                                updateSelectionDisplay()
                                refreshOptions(options)
                                pcall(callback, selected)
                            else
                                selected = opt
                                updateSelectionDisplay()
                                setDropdownOpen(false)
                                pcall(callback, selected)
                            end
                        end)
                    end
                end

                                local animTween = nil
                local function setDropdownOpen(open: boolean)
                    isOpen = open
                    local absPos = selector.AbsolutePosition
                    local absSize = selector.AbsoluteSize
                    local guiPos = gui.AbsolutePosition
                    local targetHeight = math.min(#options * 26 + 8, 160)

                    if animTween then animTween:Cancel() end

                    if isOpen then
                        listFrame.Position = UDim2.new(0, absPos.X - guiPos.X, 0, absPos.Y - guiPos.Y + absSize.Y + 4)
                        listFrame.Size = UDim2.new(0, absSize.X, 0, 0)
                        listFrame.ClipsDescendants = true
                        listFrame.Visible = true
                        Tween(chevron, 0.2, { Rotation = 180, ImageColor3 = Darkcore.Theme.Text })
                        refreshOptions(options)
                        animTween = Tween(listFrame, 0.22, { Size = UDim2.new(0, absSize.X, 0, targetHeight) }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
                    else
                        Tween(chevron, 0.16, { Rotation = 0, ImageColor3 = Darkcore.Theme.TextMuted })
                        animTween = Tween(listFrame, 0.16, { Size = UDim2.new(0, absSize.X, 0, 0) }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                        animTween.Completed:Connect(function()
                            if not isOpen then
                                listFrame.Visible = false
                            end
                        end)
                    end
                end

                selector.MouseButton1Click:Connect(function()
                    setDropdownOpen(not isOpen)
                end)

                updateSelectionDisplay()
                refreshOptions(options)
                if selector and selectedText then
                    Darkcore:MakeMarquee(selectedText, selector)
                end

                local item = {
                    Type = "Dropdown",
                    Frame = dropFrame,
                    Set = function(_, val: any)
                        selected = val
                        updateSelectionDisplay()
                        refreshOptions(options)
                        pcall(callback, selected)
                    end,
                    Refresh = refreshOptions,
                    Get = function() return selected end,
                }
                Darkcore.Elements[flag] = item
                return item
            end

            -- ==============================================================
            -- ELEMENT: KEYBIND
            -- ==============================================================
            function Section:CreateKeybind(keyConfig: {
                Name: string,
                Default: Enum.KeyCode?,
                Mode: string?,
                Flag: string?,
                Callback: (boolean, Enum.KeyCode) -> (),
            }): any
                local bindName = keyConfig.Name or "Keybind"
                local key = keyConfig.Default or Enum.KeyCode.Unknown
                local mode = keyConfig.Mode or "Toggle" -- "Toggle" | "Hold" | "Always"
                local flag = keyConfig.Flag or bindName
                local callback = keyConfig.Callback or function() end

                local listening = false
                local active = false

                local bindFrame = Create("Frame", {
                    Name = "Keybind_" .. bindName,
                    Parent = elementsContainer,
                    Size = UDim2.new(1, 0, 0, 32),
                    BackgroundColor3 = Darkcore.Theme.Element,
                }, {
                    Create("UICorner", { CornerRadius = UDim.new(0, 6) }),
                    Create("UIStroke", { Color = Darkcore.Theme.Border, Thickness = 1 }),
                    Create("UIPadding", {
                        PaddingLeft = UDim.new(0, 10),
                        PaddingRight = UDim.new(0, 10),
                    }),
                    Create("TextLabel", {
                        Name = "Label",
                        Text = bindName,
                        Size = UDim2.new(1, -70, 1, 0),
                        BackgroundTransparency = 1,
                        Font = Darkcore.Theme.FontRegular,
                        TextColor3 = Darkcore.Theme.Text,
                        TextSize = 12,
                        TextXAlignment = Enum.TextXAlignment.Left,
                    }),
                    Create("TextButton", {
                        Name = "KeyButton",
                        Size = UDim2.new(0, 60, 0, 20),
                        Position = UDim2.new(1, -60, 0.5, 0),
                        AnchorPoint = Vector2.new(0, 0.5),
                        BackgroundColor3 = Darkcore.Theme.Sidebar,
                        Text = key.Name ~= "Unknown" and key.Name or "[None]",
                        TextColor3 = Darkcore.Theme.Accent,
                        Font = Darkcore.Theme.FontBold,
                        TextSize = 11,
                        AutoButtonColor = false,
                    }, {
                        Create("UICorner", { CornerRadius = UDim.new(0, 4) }),
                        Create("UIStroke", { Color = Darkcore.Theme.Border, Thickness = 1 })
                    })
                })

                local keyBtn = bindFrame:FindFirstChild("KeyButton")

                local function updateActiveState(newActive: boolean)
                    active = newActive
                    Darkcore.ActiveKeybinds[bindName] = {
                        Active = active,
                        Key = key.Name,
                    }
                    if Darkcore.KeybindList then
                        Darkcore.KeybindList:Refresh()
                    end
                    pcall(callback, active, key)
                end

                keyBtn.MouseButton1Click:Connect(function()
                    listening = true
                    keyBtn.Text = "..."
                    keyBtn.TextColor3 = Darkcore.Theme.Warning
                end)

                Darkcore:Connect(UserInputService.InputBegan, function(input, gpe)
                    if listening then
                        if input.UserInputType == Enum.UserInputType.Keyboard then
                            key = input.KeyCode
                            listening = false
                            keyBtn.Text = key.Name
                            keyBtn.TextColor3 = Darkcore.Theme.Accent
                            Darkcore.Flags[flag] = key
                        end
                        return
                    end

                    if not gpe and input.KeyCode == key and key ~= Enum.KeyCode.Unknown then
                        if mode == "Toggle" then
                            updateActiveState(not active)
                        elseif mode == "Hold" then
                            updateActiveState(true)
                        end
                    end
                end)

                Darkcore:Connect(UserInputService.InputEnded, function(input)
                    if input.KeyCode == key and key ~= Enum.KeyCode.Unknown and mode == "Hold" then
                        updateActiveState(false)
                    end
                end)

                Darkcore.Flags[flag] = key
                local item = {
                    Type = "Keybind",
                    Frame = bindFrame,
                    Set = function(_, k: Enum.KeyCode)
                        key = k
                        keyBtn.Text = key.Name
                        Darkcore.Flags[flag] = key
                    end,
                    Get = function() return key end,
                }
                Darkcore.Elements[flag] = item
                return item
            end

            -- ==============================================================
            -- ELEMENT: COLORPICKER
            -- ==============================================================
            function Section:CreateColorPicker(colorConfig: {
                Name: string,
                Default: Color3?,
                Flag: string?,
                Callback: (Color3) -> (),
            }): any
                local colName = colorConfig.Name or "ColorPicker"
                local curColor = colorConfig.Default or Color3.fromRGB(108, 92, 239)
                local flag = colorConfig.Flag or colName
                local callback = colorConfig.Callback or function() end

                local h, s, v = Color3.toHSV(curColor)

                local colFrame = Create("Frame", {
                    Name = "ColorPicker_" .. colName,
                    Parent = elementsContainer,
                    Size = UDim2.new(1, 0, 0, 32),
                    BackgroundColor3 = Darkcore.Theme.Element,
                }, {
                    Create("UICorner", { CornerRadius = UDim.new(0, 6) }),
                    Create("UIStroke", { Color = Darkcore.Theme.Border, Thickness = 1 }),
                    Create("UIPadding", {
                        PaddingLeft = UDim.new(0, 10),
                        PaddingRight = UDim.new(0, 10),
                    }),
                    Create("TextLabel", {
                        Name = "Label",
                        Text = colName,
                        Size = UDim2.new(1, -40, 1, 0),
                        BackgroundTransparency = 1,
                        Font = Darkcore.Theme.FontRegular,
                        TextColor3 = Darkcore.Theme.Text,
                        TextSize = 12,
                        TextXAlignment = Enum.TextXAlignment.Left,
                    }),
                    -- Color Preview Swatch Button
                    Create("TextButton", {
                        Name = "Swatch",
                        Size = UDim2.new(0, 26, 0, 18),
                        Position = UDim2.new(1, -26, 0.5, 0),
                        AnchorPoint = Vector2.new(0, 0.5),
                        BackgroundColor3 = curColor,
                        Text = "",
                        AutoButtonColor = false,
                    }, {
                        Create("UICorner", { CornerRadius = UDim.new(0, 4) }),
                        Create("UIStroke", { Color = Darkcore.Theme.Border, Thickness = 1 })
                    })
                })

                local swatch = colFrame:FindFirstChild("Swatch")

                -- Popup Color Picker Menu (2D HSV Canvas & Hue Slider)
                local pickerPopup = Create("Frame", {
                    Name = "PickerPopup_" .. colName,
                    Parent = Window.Overlay,
                    Size = UDim2.new(0, 196, 0, 172),
                    BackgroundColor3 = Darkcore.Theme.Container,
                    Visible = false,
                    ClipsDescendants = false,
                }, {
                    Create("UICorner", { CornerRadius = UDim.new(0, 6) }),
                    Create("UIStroke", { Color = Darkcore.Theme.Border, Thickness = 1.2 }),
                    Create("UIPadding", {
                        PaddingLeft = UDim.new(0, 8),
                        PaddingRight = UDim.new(0, 8),
                        PaddingTop = UDim.new(0, 8),
                        PaddingBottom = UDim.new(0, 8),
                    }),
                    -- 1. Saturation / Value 2D Canvas Box
                    Create("Frame", {
                        Name = "SatValBox",
                        Size = UDim2.new(1, 0, 0, 96),
                        Position = UDim2.new(0, 0, 0, 0),
                        BackgroundColor3 = Color3.fromHSV(h, 1, 1),
                        BorderSizePixel = 0,
                        ClipsDescendants = true,
                    }, {
                        Create("UICorner", { CornerRadius = UDim.new(0, 4) }),
                        -- White to Transparent Horizontal Gradient
                        Create("Frame", {
                            Name = "SatOverlay",
                            Size = UDim2.new(1, 0, 1, 0),
                            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                            BorderSizePixel = 0,
                        }, {
                            Create("UIGradient", {
                                Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(255, 255, 255)),
                                Transparency = NumberSequence.new({
                                    NumberSequenceKeypoint.new(0, 0),
                                    NumberSequenceKeypoint.new(1, 1),
                                }),
                                Rotation = 0,
                            })
                        }),
                        -- Transparent to Black Vertical Gradient
                        Create("Frame", {
                            Name = "ValOverlay",
                            Size = UDim2.new(1, 0, 1, 0),
                            BackgroundColor3 = Color3.fromRGB(0, 0, 0),
                            BorderSizePixel = 0,
                        }, {
                            Create("UIGradient", {
                                Color = ColorSequence.new(Color3.fromRGB(0, 0, 0), Color3.fromRGB(0, 0, 0)),
                                Transparency = NumberSequence.new({
                                    NumberSequenceKeypoint.new(0, 1),
                                    NumberSequenceKeypoint.new(1, 0),
                                }),
                                Rotation = 90,
                            })
                        }),
                        -- Cursor Thumb
                        Create("Frame", {
                            Name = "Cursor",
                            Size = UDim2.new(0, 8, 0, 8),
                            AnchorPoint = Vector2.new(0.5, 0.5),
                            Position = UDim2.new(s, 0, 1 - v, 0),
                            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                        }, {
                            Create("UICorner", { CornerRadius = UDim.new(0, 4) }),
                            Create("UIStroke", { Color = Color3.fromRGB(0, 0, 0), Thickness = 1.2 })
                        })
                    }),
                    -- 2. Hue Slider Bar
                    Create("Frame", {
                        Name = "HueBar",
                        Size = UDim2.new(1, 0, 0, 12),
                        Position = UDim2.new(0, 0, 0, 104),
                        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                        BorderSizePixel = 0,
                    }, {
                        Create("UICorner", { CornerRadius = UDim.new(0, 3) }),
                        Create("UIStroke", { Color = Darkcore.Theme.Border, Thickness = 1 }),
                        Create("UIGradient", {
                            Color = ColorSequence.new({
                                ColorSequenceKeypoint.new(0.00, Color3.fromHSV(0.00, 1, 1)),
                                ColorSequenceKeypoint.new(0.17, Color3.fromHSV(0.17, 1, 1)),
                                ColorSequenceKeypoint.new(0.33, Color3.fromHSV(0.33, 1, 1)),
                                ColorSequenceKeypoint.new(0.50, Color3.fromHSV(0.50, 1, 1)),
                                ColorSequenceKeypoint.new(0.67, Color3.fromHSV(0.67, 1, 1)),
                                ColorSequenceKeypoint.new(0.83, Color3.fromHSV(0.83, 1, 1)),
                                ColorSequenceKeypoint.new(1.00, Color3.fromHSV(1.00, 1, 1)),
                            })
                        }),
                        -- Hue Cursor Thumb
                        Create("Frame", {
                            Name = "HueCursor",
                            Size = UDim2.new(0, 6, 1, 2),
                            AnchorPoint = Vector2.new(0.5, 0.5),
                            Position = UDim2.new(h, 0, 0.5, 0),
                            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                        }, {
                            Create("UICorner", { CornerRadius = UDim.new(0, 2) }),
                            Create("UIStroke", { Color = Color3.fromRGB(0, 0, 0), Thickness = 1 })
                        })
                    }),
                    -- 3. Bottom Row: Color Preview & Hex Input
                    Create("Frame", {
                        Name = "BottomRow",
                        Size = UDim2.new(1, 0, 0, 22),
                        Position = UDim2.new(0, 0, 0, 124),
                        BackgroundTransparency = 1,
                    }, {
                        Create("Frame", {
                            Name = "Preview",
                            Size = UDim2.new(0, 22, 0, 22),
                            BackgroundColor3 = curColor,
                        }, {
                            Create("UICorner", { CornerRadius = UDim.new(0, 4) }),
                            Create("UIStroke", { Color = Darkcore.Theme.Border, Thickness = 1 })
                        }),
                        Create("TextBox", {
                            Name = "HexInput",
                            Size = UDim2.new(1, -30, 0, 22),
                            Position = UDim2.new(0, 30, 0, 0),
                            BackgroundColor3 = Darkcore.Theme.Sidebar,
                            Text = "#" .. curColor:ToHex():upper(),
                            TextColor3 = Darkcore.Theme.Text,
                            Font = Darkcore.Theme.FontMono,
                            TextSize = 11,
                            ClearTextOnFocus = false,
                        }, {
                            Create("UICorner", { CornerRadius = UDim.new(0, 4) }),
                            Create("UIStroke", { Color = Darkcore.Theme.Border, Thickness = 1 }),
                            Create("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) })
                        })
                    })
                })

                local satValBox = pickerPopup:FindFirstChild("SatValBox")
                local satValCursor = satValBox:FindFirstChild("Cursor")
                local hueBar = pickerPopup:FindFirstChild("HueBar")
                local hueCursor = hueBar:FindFirstChild("HueCursor")
                local bottomRow = pickerPopup:FindFirstChild("BottomRow")
                local previewBox = bottomRow:FindFirstChild("Preview")
                local hexInput = bottomRow:FindFirstChild("HexInput")

                local function updateColor(newH: number, newS: number, newV: number, fromHex: boolean?)
                    h = math.clamp(newH, 0, 1)
                    s = math.clamp(newS, 0, 1)
                    v = math.clamp(newV, 0, 1)

                    curColor = Color3.fromHSV(h, s, v)

                    satValBox.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
                    satValCursor.Position = UDim2.new(s, 0, 1 - v, 0)
                    hueCursor.Position = UDim2.new(h, 0, 0.5, 0)

                    swatch.BackgroundColor3 = curColor
                    previewBox.BackgroundColor3 = curColor

                    if not fromHex then
                        hexInput.Text = "#" .. curColor:ToHex():upper()
                    end

                    Darkcore.Flags[flag] = curColor
                    pcall(callback, curColor)
                end

                local draggingSatVal = false
                local draggingHue = false

                satValBox.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        draggingSatVal = true
                        local absPos = satValBox.AbsolutePosition
                        local absSize = satValBox.AbsoluteSize
                        local newS = math.clamp((input.Position.X - absPos.X) / absSize.X, 0, 1)
                        local newV = 1 - math.clamp((input.Position.Y - absPos.Y) / absSize.Y, 0, 1)
                        updateColor(h, newS, newV)
                    end
                end)

                hueBar.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        draggingHue = true
                        local absPos = hueBar.AbsolutePosition
                        local absSize = hueBar.AbsoluteSize
                        local newH = math.clamp((input.Position.X - absPos.X) / absSize.X, 0, 1)
                        updateColor(newH, s, v)
                    end
                end)

                Darkcore:Connect(UserInputService.InputChanged, function(input)
                    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
                        if draggingSatVal then
                            local absPos = satValBox.AbsolutePosition
                            local absSize = satValBox.AbsoluteSize
                            local newS = math.clamp((input.Position.X - absPos.X) / absSize.X, 0, 1)
                            local newV = 1 - math.clamp((input.Position.Y - absPos.Y) / absSize.Y, 0, 1)
                            updateColor(h, newS, newV)
                        elseif draggingHue then
                            local absPos = hueBar.AbsolutePosition
                            local absSize = hueBar.AbsoluteSize
                            local newH = math.clamp((input.Position.X - absPos.X) / absSize.X, 0, 1)
                            updateColor(newH, s, v)
                        end
                    end
                end)

                Darkcore:Connect(UserInputService.InputEnded, function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        draggingSatVal = false
                        draggingHue = false
                    end
                end)

                hexInput.FocusLost:Connect(function()
                    local clean = hexInput.Text:gsub("#", "")
                    local success, parsed = pcall(function()
                        return Color3.fromHex(clean)
                    end)
                    if success and parsed then
                        local newH, newS, newV = Color3.toHSV(parsed)
                        updateColor(newH, newS, newV, true)
                    else
                        hexInput.Text = "#" .. curColor:ToHex():upper()
                    end
                end)

                local isOpen = false
                local popupTween = nil
                local function setPickerOpen(open: boolean)
                    isOpen = open
                    local absPos = swatch.AbsolutePosition
                    local guiPos = gui.AbsolutePosition
                    local targetX = absPos.X - guiPos.X - 196 + swatch.AbsoluteSize.X
                    local targetY = absPos.Y - guiPos.Y + swatch.AbsoluteSize.Y + 6

                    if popupTween then popupTween:Cancel() end

                    if isOpen then
                        pickerPopup.Position = UDim2.new(0, targetX, 0, targetY - 6)
                        pickerPopup.Size = UDim2.new(0, 196, 0, 0)
                        pickerPopup.ClipsDescendants = true
                        pickerPopup.Visible = true
                        updateColor(h, s, v)

                        popupTween = Tween(pickerPopup, 0.22, {
                            Position = UDim2.new(0, targetX, 0, targetY),
                            Size = UDim2.new(0, 196, 0, 172)
                        }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
                    else
                        popupTween = Tween(pickerPopup, 0.16, {
                            Position = UDim2.new(0, targetX, 0, targetY - 6),
                            Size = UDim2.new(0, 196, 0, 0)
                        }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

                        popupTween.Completed:Connect(function()
                            if not isOpen then
                                pickerPopup.Visible = false
                            end
                        end)
                    end
                end

                swatch.MouseButton1Click:Connect(function()
                    setPickerOpen(not isOpen)
                end)

                Darkcore.Flags[flag] = curColor
                local item = {
                    Type = "ColorPicker",
                    Frame = colFrame,
                    Set = function(_, col: Color3)
                        local newH, newS, newV = Color3.toHSV(col)
                        updateColor(newH, newS, newV)
                    end,
                    Get = function() return curColor end,
                }
                Darkcore.Elements[flag] = item
                return item
            end

            -- ==============================================================
            -- ELEMENT: TEXTBOX / INPUT
            -- ==============================================================
            function Section:CreateInput(inputConfig: {
                Name: string,
                Placeholder: string?,
                Default: string?,
                Numeric: boolean?,
                Flag: string?,
                Callback: (string) -> (),
            }): any
                local inputName = inputConfig.Name or "Input"
                local placeholder = inputConfig.Placeholder or "Type here..."
                local defaultVal = inputConfig.Default or ""
                local isNumeric = inputConfig.Numeric == true
                local flag = inputConfig.Flag or inputName
                local callback = inputConfig.Callback or function() end

                local inputFrame = Create("Frame", {
                    Name = "Input_" .. inputName,
                    Parent = elementsContainer,
                    Size = UDim2.new(1, 0, 0, 52),
                    BackgroundColor3 = Darkcore.Theme.Element,
                }, {
                    Create("UICorner", { CornerRadius = UDim.new(0, 6) }),
                    Create("UIStroke", { Color = Darkcore.Theme.Border, Thickness = 1 }),
                    Create("UIPadding", {
                        PaddingLeft = UDim.new(0, 10),
                        PaddingRight = UDim.new(0, 10),
                        PaddingTop = UDim.new(0, 6),
                    }),
                    Create("TextLabel", {
                        Name = "Label",
                        Text = inputName,
                        Size = UDim2.new(1, 0, 0, 16),
                        BackgroundTransparency = 1,
                        Font = Darkcore.Theme.FontRegular,
                        TextColor3 = Darkcore.Theme.Text,
                        TextSize = 12,
                        TextXAlignment = Enum.TextXAlignment.Left,
                    }),
                    Create("TextBox", {
                        Name = "Box",
                        Text = defaultVal,
                        PlaceholderText = placeholder,
                        Size = UDim2.new(1, 0, 0, 22),
                        Position = UDim2.new(0, 0, 0, 22),
                        BackgroundColor3 = Darkcore.Theme.Sidebar,
                        TextColor3 = Darkcore.Theme.Text,
                        PlaceholderColor3 = Darkcore.Theme.TextDark,
                        Font = Darkcore.Theme.FontRegular,
                        TextSize = 11,
                        ClearTextOnFocus = false,
                    }, {
                        Create("UICorner", { CornerRadius = UDim.new(0, 4) }),
                        Create("UIStroke", { Color = Darkcore.Theme.Border, Thickness = 1 }),
                        Create("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) })
                    })
                })

                local box = inputFrame:FindFirstChild("Box")

                box.FocusLost:Connect(function()
                    if isNumeric and not tonumber(box.Text) and box.Text ~= "" then
                        box.Text = defaultVal
                    end
                    Darkcore.Flags[flag] = box.Text
                    pcall(callback, box.Text)
                end)

                Darkcore.Flags[flag] = defaultVal
                local item = {
                    Type = "Input",
                    Frame = inputFrame,
                    Set = function(_, str: string)
                        box.Text = tostring(str)
                        Darkcore.Flags[flag] = box.Text
                        pcall(callback, box.Text)
                    end,
                    Get = function() return box.Text end,
                }
                Darkcore.Elements[flag] = item
                return item
            end

            -- ==============================================================
            -- ELEMENT: PARAGRAPH
            -- ==============================================================
            function Section:CreateParagraph(paraConfig: {Title: string, Content: string}): any
                local paraTitle = paraConfig.Title or "Notice"
                local paraContent = paraConfig.Content or ""

                local paraFrame = Create("Frame", {
                    Name = "Paragraph",
                    Parent = elementsContainer,
                    Size = UDim2.new(1, 0, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundColor3 = Darkcore.Theme.Element,
                }, {
                    Create("UICorner", { CornerRadius = UDim.new(0, 6) }),
                    Create("UIStroke", { Color = Darkcore.Theme.Border, Thickness = 1 }),
                    Create("UIPadding", {
                        PaddingLeft = UDim.new(0, 10),
                        PaddingRight = UDim.new(0, 10),
                        PaddingTop = UDim.new(0, 8),
                        PaddingBottom = UDim.new(0, 8),
                    }),
                    Create("TextLabel", {
                        Name = "Title",
                        Text = paraTitle,
                        Size = UDim2.new(1, 0, 0, 16),
                        BackgroundTransparency = 1,
                        Font = Darkcore.Theme.FontBold,
                        TextColor3 = Darkcore.Theme.Text,
                        TextSize = 12,
                        TextXAlignment = Enum.TextXAlignment.Left,
                    }),
                    Create("TextLabel", {
                        Name = "Content",
                        Text = paraContent,
                        Size = UDim2.new(1, 0, 0, 0),
                        Position = UDim2.new(0, 0, 0, 18),
                        AutomaticSize = Enum.AutomaticSize.Y,
                        BackgroundTransparency = 1,
                        Font = Darkcore.Theme.FontRegular,
                        TextColor3 = Darkcore.Theme.TextMuted,
                        TextSize = 11,
                        TextWrapped = true,
                        TextXAlignment = Enum.TextXAlignment.Left,
                    })
                })

                return {
                    Frame = paraFrame,
                    Set = function(_, title: string, text: string)
                        paraFrame.Title.Text = title
                        paraFrame.Content.Text = text
                    end,
                }
            end

            -- ==============================================================
            -- ELEMENT: DIVIDER
            -- ==============================================================
            function Section:CreateDivider(): Instance
                return Create("Frame", {
                    Name = "Divider",
                    Parent = elementsContainer,
                    Size = UDim2.new(1, 0, 0, 1),
                    BackgroundColor3 = Darkcore.Theme.Border,
                    BorderSizePixel = 0,
                })
            end

            return Section
        end

        return Tab
    end

    return Window
end

-- Toggle Window Visibility
function Darkcore:SetOpen(state: boolean)
    self.Open = state
    for _, win in ipairs(self.Windows) do
        if win.Gui then
            win.Gui.Enabled = self.Open
        end
    end
end

function Darkcore:Toggle()
    self:SetOpen(not self.Open)
end

-- Configuration Save/Load Manager
function Darkcore:SaveConfig(configName: string): boolean
    local success, result = pcall(function()
        local data = {}
        for flag, val in pairs(self.Flags) do
            if typeof(val) == "Color3" then
                data[flag] = { __type = "Color3", r = val.R, g = val.G, b = val.B }
            elseif typeof(val) == "EnumItem" then
                data[flag] = { __type = "EnumItem", name = val.Name }
            else
                data[flag] = val
            end
        end
        local encoded = HttpService:JSONEncode(data)
        if typeof(writefile) == "function" then
            writefile(configName .. ".json", encoded)
            return true
        end
        return false
    end)
    return success and result
end

function Darkcore:LoadConfig(configName: string): boolean
    local success, result = pcall(function()
        if typeof(readfile) ~= "function" then return false end
        local raw = readfile(configName .. ".json")
        local data = HttpService:JSONDecode(raw)
        for flag, val in pairs(data) do
            local element = self.Elements[flag]
            if element then
                if typeof(val) == "table" and val.__type == "Color3" then
                    element:Set(Color3.new(val.r, val.g, val.b))
                elseif typeof(val) == "table" and val.__type == "EnumItem" then
                    element:Set(Enum.KeyCode[val.name] or Enum.KeyCode.Unknown)
                else
                    element:Set(val)
                end
            end
        end
        return true
    end)
    return success and result
end

-- Global Destruction Cleanup
function Darkcore:Destroy()
    for _, conn in ipairs(self.Signals) do
        pcall(function() conn:Disconnect() end)
    end
    table.clear(self.Signals)

    for _, win in ipairs(self.Windows) do
        pcall(function() win.Gui:Destroy() end)
    end
    table.clear(self.Windows)

    if self.NotificationsGui then
        pcall(function() self.NotificationsGui:Destroy() end)
    end
    if self.Watermark then
        pcall(function() self.Watermark.Gui:Destroy() end)
    end
    if self.KeybindList then
        pcall(function() self.KeybindList.Gui:Destroy() end)
    end
end

return Darkcore

end)()

--[=[
    Darkcore UI Library - Showcase Example Script
    Execute this script in your Luau executor (Wave, Synapse, Solara, Boarware, etc.)
]=]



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

