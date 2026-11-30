--[[
    NeroHub - Custom UI
    Style: First Nero script (dark / black & white)
    Features: Auto Green, Auto Block, Auto Steal, Auto Guard, Auto Dunk, etc.
]]

if not game:IsLoaded() then
    game.Loaded:Wait()
end

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer

-- Destroy old
pcall(function()
    for _, name in ipairs({"NeroHub", "NeroKeySystem", "VantaKeySystem"}) do
        local g = CoreGui:FindFirstChild(name) or (LocalPlayer:FindFirstChild("PlayerGui") and LocalPlayer.PlayerGui:FindFirstChild(name))
        if g then g:Destroy() end
    end
end)

----------------------------------------------------------------
-- Colors (Black & White Nero style)
----------------------------------------------------------------
local C = {
    BG        = Color3.fromRGB(8, 8, 8),
    BG2       = Color3.fromRGB(14, 14, 14),
    BG3       = Color3.fromRGB(20, 20, 20),
    Elevated  = Color3.fromRGB(28, 28, 28),
    Stroke    = Color3.fromRGB(40, 40, 40),
    Stroke2   = Color3.fromRGB(70, 70, 70),
    Text      = Color3.fromRGB(255, 255, 255),
    Text2     = Color3.fromRGB(180, 180, 180),
    Text3     = Color3.fromRGB(110, 110, 110),
    Accent    = Color3.fromRGB(255, 255, 255),
    Success   = Color3.fromRGB(230, 230, 230),
    White     = Color3.new(1, 1, 1),
    Black     = Color3.new(0, 0, 0),
}

----------------------------------------------------------------
-- Config / Flags
----------------------------------------------------------------
local Flags = {
    AutoGreen     = false,
    TapShoot      = false,
    AutoBlock     = false,
    AutoSteal     = false,
    AutoGuard     = false,
    AutoDunk      = false,
    AutoRebound   = false,
    AutoDribble   = false,
    AutoPass      = false,
    RangeViz      = false,
    ShotRangeViz  = false,
    PlayerESP     = false,
    MaxStats      = false,
}

local function SaveFlags()
    if type(writefile) == "function" then
        pcall(writefile, "NeroHub/flags.json", HttpService:JSONEncode(Flags))
    end
end

local function LoadFlags()
    if type(readfile) == "function" and type(isfile) == "function" and isfile("NeroHub/flags.json") then
        local ok, data = pcall(function()
            return HttpService:JSONDecode(readfile("NeroHub/flags.json"))
        end)
        if ok and type(data) == "table" then
            for k, v in pairs(data) do
                if Flags[k] ~= nil then
                    Flags[k] = v
                end
            end
        end
    end
end

pcall(function()
    if type(makefolder) == "function" and not isfolder("NeroHub") then
        makefolder("NeroHub")
    end
end)
LoadFlags()

-- Global read for features
getgenv().NeroFlags = Flags
getgenv().NeroRead = function(name)
    return Flags[name]
end

----------------------------------------------------------------
-- Helpers
----------------------------------------------------------------
local function New(class, props)
    local obj = Instance.new(class)
    for k, v in pairs(props or {}) do
        if k ~= "Parent" then
            obj[k] = v
        end
    end
    if props and props.Parent then
        obj.Parent = props.Parent
    end
    return obj
end

local function Corner(parent, r)
    return New("UICorner", { CornerRadius = UDim.new(0, r or 8), Parent = parent })
end

local function Stroke(parent, color, thickness)
    return New("UIStroke", {
        Color = color or C.Stroke,
        Thickness = thickness or 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = parent
    })
end

local function Tween(obj, time, props)
    local t = TweenService:Create(obj, TweenInfo.new(time or 0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
    t:Play()
    return t
end

----------------------------------------------------------------
-- ScreenGui
----------------------------------------------------------------
local guiParent = CoreGui
if type(gethui) == "function" then
    local ok, h = pcall(gethui)
    if ok and h then guiParent = h end
end

local ScreenGui = New("ScreenGui", {
    Name = "NeroHub",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder = 999999,
    IgnoreGuiInset = true,
    Parent = guiParent
})

----------------------------------------------------------------
-- Main Window
----------------------------------------------------------------
local W, H = 520, 380

local Root = New("Frame", {
    Name = "Root",
    Size = UDim2.fromOffset(W, H),
    Position = UDim2.fromScale(0.5, 0.5),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundColor3 = C.BG,
    BorderSizePixel = 0,
    Parent = ScreenGui
})
Corner(Root, 12)
Stroke(Root, C.Stroke2, 1)

-- Top accent line
New("Frame", {
    Size = UDim2.new(1, -40, 0, 1),
    Position = UDim2.fromOffset(20, 0),
    BackgroundColor3 = C.White,
    BorderSizePixel = 0,
    Parent = Root
})

----------------------------------------------------------------
-- Header
----------------------------------------------------------------
local Header = New("Frame", {
    Size = UDim2.new(1, 0, 0, 52),
    BackgroundTransparency = 1,
    Parent = Root
})

New("TextLabel", {
    Size = UDim2.fromOffset(200, 22),
    Position = UDim2.fromOffset(18, 14),
    BackgroundTransparency = 1,
    Text = "NeroHub",
    TextColor3 = C.Text,
    Font = Enum.Font.GothamBlack,
    TextSize = 18,
    TextXAlignment = Enum.TextXAlignment.Left,
    Parent = Header
})

New("TextLabel", {
    Size = UDim2.fromOffset(200, 14),
    Position = UDim2.fromOffset(18, 34),
    BackgroundTransparency = 1,
    Text = "Practical Basketball",
    TextColor3 = C.Text3,
    Font = Enum.Font.Gotham,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left,
    Parent = Header
})

-- Close button
local CloseBtn = New("TextButton", {
    Size = UDim2.fromOffset(28, 28),
    Position = UDim2.new(1, -40, 0, 12),
    BackgroundColor3 = C.BG3,
    Text = "×",
    TextColor3 = C.Text2,
    Font = Enum.Font.GothamBold,
    TextSize = 16,
    AutoButtonColor = false,
    Parent = Header
})
Corner(CloseBtn, 6)
Stroke(CloseBtn, C.Stroke, 1)

CloseBtn.MouseEnter:Connect(function()
    Tween(CloseBtn, 0.15, { BackgroundColor3 = C.White, TextColor3 = C.Black })
end)
CloseBtn.MouseLeave:Connect(function()
    Tween(CloseBtn, 0.15, { BackgroundColor3 = C.BG3, TextColor3 = C.Text2 })
end)
CloseBtn.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
end)

----------------------------------------------------------------
-- Sidebar
----------------------------------------------------------------
local Sidebar = New("Frame", {
    Size = UDim2.fromOffset(130, H - 60),
    Position = UDim2.fromOffset(10, 52),
    BackgroundColor3 = C.BG2,
    BorderSizePixel = 0,
    Parent = Root
})
Corner(Sidebar, 8)

local Tabs = {
    { Name = "Shoot",   Icon = "◎" },
    { Name = "Defense", Icon = "◈" },
    { Name = "Move",    Icon = "▷" },
    { Name = "Visuals", Icon = "◉" },
    { Name = "Misc",    Icon = "✦" },
}

local TabButtons = {}
local Pages = {}
local CurrentTab = "Shoot"

local Content = New("Frame", {
    Size = UDim2.new(1, -155, 1, -70),
    Position = UDim2.fromOffset(148, 56),
    BackgroundTransparency = 1,
    Parent = Root
})

local function SwitchTab(name)
    CurrentTab = name
    for tabName, page in pairs(Pages) do
        page.Visible = (tabName == name)
    end
    for tabName, btn in pairs(TabButtons) do
        if tabName == name then
            Tween(btn, 0.15, { BackgroundColor3 = C.Elevated })
            btn.TextColor3 = C.Text
        else
            Tween(btn, 0.15, { BackgroundColor3 = C.BG2 })
            btn.TextColor3 = C.Text3
        end
    end
end

for i, tab in ipairs(Tabs) do
    local btn = New("TextButton", {
        Size = UDim2.new(1, -12, 0, 34),
        Position = UDim2.fromOffset(6, 8 + (i - 1) * 40),
        BackgroundColor3 = C.BG2,
        Text = "  " .. tab.Icon .. "  " .. tab.Name,
        TextColor3 = C.Text3,
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        AutoButtonColor = false,
        Parent = Sidebar
    })
    Corner(btn, 6)
    TabButtons[tab.Name] = btn

    local page = New("ScrollingFrame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = C.Stroke2,
        CanvasSize = UDim2.fromOffset(0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
        Parent = Content
    })
    New("UIListLayout", {
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = page
    })
    New("UIPadding", {
        PaddingTop = UDim.new(0, 4),
        PaddingBottom = UDim.new(0, 10),
        PaddingRight = UDim.new(0, 6),
        Parent = page
    })
    Pages[tab.Name] = page

    btn.MouseButton1Click:Connect(function()
        SwitchTab(tab.Name)
    end)
end

----------------------------------------------------------------
-- UI Builders
----------------------------------------------------------------
local function Section(page, title)
    local frame = New("Frame", {
        Size = UDim2.new(1, 0, 0, 22),
        BackgroundTransparency = 1,
        Parent = page
    })
    New("TextLabel", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = string.upper(title),
        TextColor3 = C.Text3,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = frame
    })
    return frame
end

local function Toggle(page, name, flag, desc)
    local row = New("Frame", {
        Size = UDim2.new(1, 0, 0, 42),
        BackgroundColor3 = C.BG2,
        BorderSizePixel = 0,
        Parent = page
    })
    Corner(row, 8)
    Stroke(row, C.Stroke, 1)

    New("TextLabel", {
        Size = UDim2.new(1, -70, 0, 18),
        Position = UDim2.fromOffset(12, 6),
        BackgroundTransparency = 1,
        Text = name,
        TextColor3 = C.Text,
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = row
    })

    if desc then
        New("TextLabel", {
            Size = UDim2.new(1, -70, 0, 14),
            Position = UDim2.fromOffset(12, 24),
            BackgroundTransparency = 1,
            Text = desc,
            TextColor3 = C.Text3,
            Font = Enum.Font.Gotham,
            TextSize = 10,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = row
        })
    end

    local track = New("Frame", {
        Size = UDim2.fromOffset(36, 20),
        Position = UDim2.new(1, -48, 0.5, 0),
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundColor3 = Flags[flag] and C.White or C.Elevated,
        BorderSizePixel = 0,
        Parent = row
    })
    Corner(track, 10)

    local knob = New("Frame", {
        Size = UDim2.fromOffset(16, 16),
        Position = Flags[flag] and UDim2.new(1, -18, 0.5, 0) or UDim2.new(0, 2, 0.5, 0),
        AnchorPoint = Vector2.new(0, 0.5),
        BackgroundColor3 = Flags[flag] and C.Black or C.Text2,
        BorderSizePixel = 0,
        Parent = track
    })
    Corner(knob, 8)

    local btn = New("TextButton", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "",
        Parent = row
    })

    btn.MouseButton1Click:Connect(function()
        Flags[flag] = not Flags[flag]
        SaveFlags()
        if Flags[flag] then
            Tween(track, 0.15, { BackgroundColor3 = C.White })
            Tween(knob, 0.15, { Position = UDim2.new(1, -18, 0.5, 0), BackgroundColor3 = C.Black })
        else
            Tween(track, 0.15, { BackgroundColor3 = C.Elevated })
            Tween(knob, 0.15, { Position = UDim2.new(0, 2, 0.5, 0), BackgroundColor3 = C.Text2 })
        end
    end)

    return row
end

----------------------------------------------------------------
-- Build Pages
----------------------------------------------------------------

-- Shoot
Section(Pages.Shoot, "Shooting")
Toggle(Pages.Shoot, "Auto Green", "AutoGreen", "Auto timing for perfect release")
Toggle(Pages.Shoot, "Tap To Shoot", "TapShoot", "Convert tap into timed shot")
Toggle(Pages.Shoot, "Auto Dunk", "AutoDunk", "Automatic dunk when open")

-- Defense
Section(Pages.Defense, "Defense")
Toggle(Pages.Defense, "Auto Block", "AutoBlock", "Jump contest on shots")
Toggle(Pages.Defense, "Auto Steal", "AutoSteal", "Auto steal when in range")
Toggle(Pages.Defense, "Auto Guard", "AutoGuard", "Stay in front of ball handler")
Toggle(Pages.Defense, "Auto Rebound", "AutoRebound", "Box out and grab boards")

-- Move
Section(Pages.Move, "Movement")
Toggle(Pages.Move, "Auto Dribble", "AutoDribble", "Auto combo moves")
Toggle(Pages.Move, "Auto Pass", "AutoPass", "Smart pass to open teammates")
Toggle(Pages.Move, "Max Stats", "MaxStats", "Force max movement attributes")

-- Visuals
Section(Pages.Visuals, "Visuals")
Toggle(Pages.Visuals, "Range Rings", "RangeViz", "Show steal / guard / block range")
Toggle(Pages.Visuals, "Shot Range", "ShotRangeViz", "Show optimal shot distance")
Toggle(Pages.Visuals, "Player ESP", "PlayerESP", "Highlight players")

-- Misc
Section(Pages.Misc, "Other")
New("TextLabel", {
    Size = UDim2.new(1, 0, 0, 40),
    BackgroundTransparency = 1,
    Text = "Discord: discord.gg/NYyDSGBa3\nNeroHub • Black & White UI",
    TextColor3 = C.Text3,
    Font = Enum.Font.Gotham,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    Parent = Pages.Misc
})

SwitchTab("Shoot")

----------------------------------------------------------------
-- Drag
----------------------------------------------------------------
local dragging, dragStart, startPos
Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = Root.Position
    end
end)
Header.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        Root.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

----------------------------------------------------------------
-- Toggle UI key (Right Shift)
----------------------------------------------------------------
UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        Root.Visible = not Root.Visible
    end
end)

----------------------------------------------------------------
-- Intro animation
----------------------------------------------------------------
Root.Size = UDim2.fromOffset(W * 0.9, H * 0.9)
Root.BackgroundTransparency = 0.5
Tween(Root, 0.4, { Size = UDim2.fromOffset(W, H), BackgroundTransparency = 0 })

print("[NeroHub] Custom UI loaded | Right Shift to toggle")
print("[NeroHub] Discord: discord.gg/NYyDSGBa3")
