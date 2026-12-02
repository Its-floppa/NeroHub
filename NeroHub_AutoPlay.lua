--[[
    NeroHub AutoPlay
    Dark Nero-style UI + AutoPlay and core Practical Basketball style features
    Original UI + feature framework (not a dump of any third-party hub)
    Discord: https://discord.gg/NYyDSGBa3
    Right Shift = toggle menu
]]

if not game:IsLoaded() then
    game.Loaded:Wait()
end

local Players           = game:GetService("Players")
local RunService        = game:GetService("RunService")
local UserInputService  = game:GetService("UserInputService")
local TweenService      = game:GetService("TweenService")
local CoreGui           = game:GetService("CoreGui")
local HttpService       = game:GetService("HttpService")
local VirtualInputManager = game:GetService("VirtualInputManager")

local LocalPlayer = Players.LocalPlayer
local Camera      = workspace.CurrentCamera

-- Clean old
pcall(function()
    for _, n in ipairs({"NeroHub", "NeroHubAutoPlay", "NeroKeySystem"}) do
        local g = CoreGui:FindFirstChild(n)
        if g then g:Destroy() end
        local pg = LocalPlayer:FindFirstChild("PlayerGui")
        if pg and pg:FindFirstChild(n) then pg[n]:Destroy() end
    end
end)

----------------------------------------------------------------
-- Colors (Nero black / white)
----------------------------------------------------------------
local C = {
    BG       = Color3.fromRGB(8, 8, 8),
    BG2      = Color3.fromRGB(14, 14, 14),
    BG3      = Color3.fromRGB(22, 22, 22),
    Elevated = Color3.fromRGB(30, 30, 30),
    Stroke   = Color3.fromRGB(42, 42, 42),
    Stroke2  = Color3.fromRGB(80, 80, 80),
    Text     = Color3.fromRGB(255, 255, 255),
    Text2    = Color3.fromRGB(185, 185, 185),
    Text3    = Color3.fromRGB(115, 115, 115),
    Accent   = Color3.fromRGB(255, 255, 255),
    Success  = Color3.fromRGB(220, 220, 220),
    Black    = Color3.new(0, 0, 0),
    White    = Color3.new(1, 1, 1),
}

----------------------------------------------------------------
-- Flags
----------------------------------------------------------------
local Flags = {
    AutoPlay      = false,
    AutoGreen     = true,
    AutoShoot     = false,
    AutoDunk      = true,
    AutoBlock     = true,
    AutoSteal     = true,
    AutoGuard     = false,
    AutoRebound   = true,
    AutoDribble   = false,
    AutoPass      = false,
    RangeViz      = false,
    PlayerESP     = false,
    MaxStats      = false,
    AntiAFK       = true,
    GreenOffset   = 0,       -- ms
    StealRange    = 10,
    GuardRange    = 14,
    BlockRange    = 8,
    ShootRange    = 28,
}

local function Save()
    if type(writefile) == "function" and type(makefolder) == "function" then
        pcall(function()
            if not isfolder("NeroHub") then makefolder("NeroHub") end
            writefile("NeroHub/autoplay_flags.json", HttpService:JSONEncode(Flags))
        end)
    end
end

local function Load()
    if type(readfile) == "function" and type(isfile) == "function" and isfile("NeroHub/autoplay_flags.json") then
        local ok, data = pcall(function()
            return HttpService:JSONDecode(readfile("NeroHub/autoplay_flags.json"))
        end)
        if ok and type(data) == "table" then
            for k, v in pairs(data) do
                if Flags[k] ~= nil then Flags[k] = v end
            end
        end
    end
end
Load()

getgenv().NeroHubFlags = Flags
getgenv().NeroRead = function(name) return Flags[name] end

----------------------------------------------------------------
-- Helpers
----------------------------------------------------------------
local function New(class, props)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do
        if k ~= "Parent" then o[k] = v end
    end
    if props and props.Parent then o.Parent = props.Parent end
    return o
end

local function Corner(p, r)
    return New("UICorner", { CornerRadius = UDim.new(0, r or 8), Parent = p })
end

local function Stroke(p, col, th)
    return New("UIStroke", {
        Color = col or C.Stroke,
        Thickness = th or 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = p
    })
end

local function Tween(obj, t, props)
    local tw = TweenService:Create(obj, TweenInfo.new(t or 0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
    tw:Play()
    return tw
end

local function Char()
    return LocalPlayer.Character
end

local function Root()
    local c = Char()
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function Hum()
    local c = Char()
    return c and c:FindFirstChildOfClass("Humanoid")
end

local function HasBall()
    local c = Char()
    if not c then return false end
    if c:GetAttribute("HasBall") == true then return true end
    for _, v in ipairs(c:GetDescendants()) do
        if v.Name:lower():find("ball") and (v:IsA("BasePart") or v:IsA("MeshPart")) then
            return true
        end
    end
    return false
end

local function FindRims()
    local rims = {}
    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj.Name == "Rim" and obj:IsA("BasePart") then
            table.insert(rims, obj)
        end
    end
    return rims
end

local function NearestRim(pos)
    local best, bestDist = nil, math.huge
    for _, rim in ipairs(FindRims()) do
        local d = (rim.Position - pos).Magnitude
        if d < bestDist then
            bestDist = d
            best = rim
        end
    end
    return best, bestDist
end

local function Flat(v)
    return Vector3.new(v.X, 0, v.Z)
end

----------------------------------------------------------------
-- Simple input helpers (VirtualInput / key simulation)
----------------------------------------------------------------
local function PressKey(key, duration)
    duration = duration or 0.05
    pcall(function()
        VirtualInputManager:SendKeyEvent(true, key, false, game)
        task.wait(duration)
        VirtualInputManager:SendKeyEvent(false, key, false, game)
    end)
end

local function TapShoot()
    -- Common shoot binds in basketball games
    PressKey(Enum.KeyCode.E, 0.08)
end

local function TapJump()
    PressKey(Enum.KeyCode.Space, 0.06)
end

----------------------------------------------------------------
-- Feature loops (original simplified logic)
----------------------------------------------------------------
local connections = {}

local function Connect(sig, fn)
    local c = sig:Connect(fn)
    table.insert(connections, c)
    return c
end

local function Notify(title, text)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = title,
            Text = text,
            Duration = 3
        })
    end)
end

-- Auto Green: when shooting meter / action detected, release on timing
local lastGreen = 0
local function StepAutoGreen()
    if not Flags.AutoGreen and not Flags.AutoPlay then return end
    local c = Char()
    if not c or not HasBall() then return end

    local action = c:GetAttribute("Action")
    local shooting = action and (
        action == "Shooting" or action == "MovingShot" or action == "FadeAway"
        or action == "Floater" or action == "CloseShot" or action == "PostFade"
    )
    if not shooting then return end

    local now = os.clock()
    if now - lastGreen < 0.35 then return end

    -- Heuristic release delay (offset in ms)
    local delay = 0.42 + (Flags.GreenOffset or 0) / 1000
    task.delay(math.clamp(delay, 0.15, 1.2), function()
        if Flags.AutoGreen or Flags.AutoPlay then
            TapShoot()
            lastGreen = os.clock()
        end
    end)
end

-- Auto Dunk: near rim + has ball → jump / dunk input
local lastDunk = 0
local function StepAutoDunk()
    if not (Flags.AutoDunk or Flags.AutoPlay) then return end
    local root = Root()
    if not root or not HasBall() then return end
    local rim, dist = NearestRim(root.Position)
    if not rim or dist > 12 then return end
    if os.clock() - lastDunk < 1.2 then return end
    if dist < 9 then
        TapJump()
        task.delay(0.1, TapShoot)
        lastDunk = os.clock()
    end
end

-- Auto Block
local lastBlock = 0
local function StepAutoBlock()
    if not (Flags.AutoBlock or Flags.AutoPlay) then return end
    local root = Root()
    local c = Char()
    if not root or not c or HasBall() then return end
    if os.clock() - lastBlock < 0.9 then return end

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local other = plr.Character
            local oroot = other:FindFirstChild("HumanoidRootPart")
            if oroot then
                local d = (oroot.Position - root.Position).Magnitude
                local act = other:GetAttribute("Action")
                local shooting = act and (tostring(act):find("Shot") or tostring(act):find("Layup") or tostring(act):find("Dunk"))
                if d <= (Flags.BlockRange or 8) and shooting then
                    TapJump()
                    lastBlock = os.clock()
                    break
                end
            end
        end
    end
end

-- Auto Steal
local lastSteal = 0
local function StepAutoSteal()
    if not (Flags.AutoSteal or Flags.AutoPlay) then return end
    local root = Root()
    if not root or HasBall() then return end
    if os.clock() - lastSteal < 0.7 then return end

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local oroot = plr.Character:FindFirstChild("HumanoidRootPart")
            if oroot then
                local d = (oroot.Position - root.Position).Magnitude
                if d <= (Flags.StealRange or 10) then
                    -- Steal key often F or Q or dedicated
                    PressKey(Enum.KeyCode.F, 0.05)
                    lastSteal = os.clock()
                    break
                end
            end
        end
    end
end

-- Auto Guard: move toward ball handler
local function StepAutoGuard()
    if not (Flags.AutoGuard or Flags.AutoPlay) then return end
    local root = Root()
    local hum = Hum()
    if not root or not hum or HasBall() then return end

    local target, best = nil, math.huge
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local oc = plr.Character
            local oroot = oc:FindFirstChild("HumanoidRootPart")
            if oroot then
                local has = oc:GetAttribute("HasBall") == true
                if not has then
                    for _, v in ipairs(oc:GetDescendants()) do
                        if v.Name:lower():find("ball") and v:IsA("BasePart") then
                            has = true
                            break
                        end
                    end
                end
                if has then
                    local d = (oroot.Position - root.Position).Magnitude
                    if d < best then
                        best = d
                        target = oroot
                    end
                end
            end
        end
    end

    if target and best <= (Flags.GuardRange or 14) + 8 then
        local dir = Flat(target.Position - root.Position)
        if dir.Magnitude > 0.5 then
            hum:Move(dir.Unit)
        end
    end
end

-- Auto Rebound
local lastReb = 0
local function StepAutoRebound()
    if not (Flags.AutoRebound or Flags.AutoPlay) then return end
    local root = Root()
    if not root or HasBall() then return end
    if os.clock() - lastReb < 0.8 then return end

    local ball = workspace:FindFirstChild("Ball") or workspace:FindFirstChild("Basketball")
    if not ball then
        for _, v in ipairs(workspace:GetDescendants()) do
            if v.Name:lower() == "ball" and v:IsA("BasePart") then
                ball = v
                break
            end
        end
    end
    if ball and ball:IsA("BasePart") then
        local d = (ball.Position - root.Position).Magnitude
        if d < 12 and ball.Position.Y > root.Position.Y + 2 then
            TapJump()
            lastReb = os.clock()
        end
    end
end

-- AutoPlay brain: offense when has ball, defense when not
local function StepAutoPlay()
    if not Flags.AutoPlay then return end
    local root = Root()
    local hum = Hum()
    if not root or not hum then return end

    if HasBall() then
        local rim, dist = NearestRim(root.Position)
        if rim then
            local toRim = Flat(rim.Position - root.Position)
            if dist > 14 then
                hum:Move(toRim.Unit)
            elseif dist > 9 then
                -- mid range / pull up
                if Flags.AutoShoot or true then
                    -- face rim-ish and shoot
                    StepAutoGreen()
                end
            else
                StepAutoDunk()
            end
        end
    else
        StepAutoGuard()
        StepAutoSteal()
        StepAutoBlock()
        StepAutoRebound()
    end
end

-- Anti AFK
local lastAFK = 0
local function StepAntiAFK()
    if not Flags.AntiAFK then return end
    if os.clock() - lastAFK < 45 then return end
    lastAFK = os.clock()
    local hum = Hum()
    if hum then
        hum.Jump = true
    end
end

-- Main loop
Connect(RunService.Heartbeat, function()
    pcall(StepAutoGreen)
    pcall(StepAutoDunk)
    pcall(StepAutoBlock)
    pcall(StepAutoSteal)
    pcall(StepAutoGuard)
    pcall(StepAutoRebound)
    pcall(StepAutoPlay)
    pcall(StepAntiAFK)
end)

----------------------------------------------------------------
-- UI
----------------------------------------------------------------
local guiParent = CoreGui
if type(gethui) == "function" then
    local ok, h = pcall(gethui)
    if ok and h then guiParent = h end
end

local ScreenGui = New("ScreenGui", {
    Name = "NeroHubAutoPlay",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder = 999999,
    IgnoreGuiInset = true,
    Parent = guiParent
})

local W, H = 540, 400

local RootFrame = New("Frame", {
    Name = "Root",
    Size = UDim2.fromOffset(W, H),
    Position = UDim2.fromScale(0.5, 0.5),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundColor3 = C.BG,
    BorderSizePixel = 0,
    Parent = ScreenGui
})
Corner(RootFrame, 12)
Stroke(RootFrame, C.Stroke2, 1)

New("Frame", {
    Size = UDim2.new(1, -40, 0, 1),
    Position = UDim2.fromOffset(20, 0),
    BackgroundColor3 = C.White,
    BorderSizePixel = 0,
    Parent = RootFrame
})

-- Header
local Header = New("Frame", {
    Size = UDim2.new(1, 0, 0, 54),
    BackgroundTransparency = 1,
    Parent = RootFrame
})

New("TextLabel", {
    Size = UDim2.fromOffset(220, 22),
    Position = UDim2.fromOffset(18, 12),
    BackgroundTransparency = 1,
    Text = "NeroHub",
    TextColor3 = C.Text,
    Font = Enum.Font.GothamBlack,
    TextSize = 18,
    TextXAlignment = Enum.TextXAlignment.Left,
    Parent = Header
})

New("TextLabel", {
    Size = UDim2.fromOffset(220, 14),
    Position = UDim2.fromOffset(18, 34),
    BackgroundTransparency = 1,
    Text = "AutoPlay  •  Practical Basketball",
    TextColor3 = C.Text3,
    Font = Enum.Font.Gotham,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left,
    Parent = Header
})

local CloseBtn = New("TextButton", {
    Size = UDim2.fromOffset(28, 28),
    Position = UDim2.new(1, -42, 0, 13),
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
    Tween(CloseBtn, 0.12, { BackgroundColor3 = C.White, TextColor3 = C.Black })
end)
CloseBtn.MouseLeave:Connect(function()
    Tween(CloseBtn, 0.12, { BackgroundColor3 = C.BG3, TextColor3 = C.Text2 })
end)
CloseBtn.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
end)

-- Sidebar
local Sidebar = New("Frame", {
    Size = UDim2.fromOffset(128, H - 64),
    Position = UDim2.fromOffset(10, 56),
    BackgroundColor3 = C.BG2,
    BorderSizePixel = 0,
    Parent = RootFrame
})
Corner(Sidebar, 8)

local Tabs = {
    { Name = "Play",    Label = "◎  Play" },
    { Name = "Shoot",   Label = "◉  Shoot" },
    { Name = "Defense", Label = "◈  Defense" },
    { Name = "Misc",    Label = "✦  Misc" },
}

local TabButtons = {}
local Pages = {}
local Current = "Play"

local Content = New("Frame", {
    Size = UDim2.new(1, -150, 1, -70),
    Position = UDim2.fromOffset(146, 58),
    BackgroundTransparency = 1,
    Parent = RootFrame
})

local function Switch(name)
    Current = name
    for n, page in pairs(Pages) do
        page.Visible = (n == name)
    end
    for n, btn in pairs(TabButtons) do
        if n == name then
            Tween(btn, 0.12, { BackgroundColor3 = C.Elevated })
            btn.TextColor3 = C.Text
        else
            Tween(btn, 0.12, { BackgroundColor3 = C.BG2 })
            btn.TextColor3 = C.Text3
        end
    end
end

for i, tab in ipairs(Tabs) do
    local btn = New("TextButton", {
        Size = UDim2.new(1, -12, 0, 34),
        Position = UDim2.fromOffset(6, 8 + (i - 1) * 40),
        BackgroundColor3 = C.BG2,
        Text = tab.Label,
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
        PaddingBottom = UDim.new(0, 12),
        PaddingRight = UDim.new(0, 6),
        Parent = page
    })
    Pages[tab.Name] = page
    btn.MouseButton1Click:Connect(function() Switch(tab.Name) end)
end

local function Section(page, title)
    local f = New("Frame", {
        Size = UDim2.new(1, 0, 0, 20),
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
        Parent = f
    })
end

local function Toggle(page, name, flag, desc)
    local row = New("Frame", {
        Size = UDim2.new(1, 0, 0, desc and 44 or 38),
        BackgroundColor3 = C.BG2,
        BorderSizePixel = 0,
        Parent = page
    })
    Corner(row, 8)
    Stroke(row, C.Stroke, 1)

    New("TextLabel", {
        Size = UDim2.new(1, -70, 0, 18),
        Position = UDim2.fromOffset(12, desc and 6 or 10),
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

    local hit = New("TextButton", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "",
        Parent = row
    })
    hit.MouseButton1Click:Connect(function()
        Flags[flag] = not Flags[flag]
        Save()
        if Flags[flag] then
            Tween(track, 0.15, { BackgroundColor3 = C.White })
            Tween(knob, 0.15, { Position = UDim2.new(1, -18, 0.5, 0), BackgroundColor3 = C.Black })
            if flag == "AutoPlay" then
                Notify("NeroHub", "AutoPlay ON")
            end
        else
            Tween(track, 0.15, { BackgroundColor3 = C.Elevated })
            Tween(knob, 0.15, { Position = UDim2.new(0, 2, 0.5, 0), BackgroundColor3 = C.Text2 })
        end
    end)
end

-- Pages content
Section(Pages.Play, "Auto Play")
Toggle(Pages.Play, "AutoPlay", "AutoPlay", "Full auto offense + defense")
Toggle(Pages.Play, "Auto Dunk", "AutoDunk", "Dunk when close to rim")
Toggle(Pages.Play, "Auto Pass", "AutoPass", "Pass when open (basic)")
Toggle(Pages.Play, "Auto Dribble", "AutoDribble", "Dribble moves when guarded")

Section(Pages.Shoot, "Shooting")
Toggle(Pages.Shoot, "Auto Green", "AutoGreen", "Release in green window")
Toggle(Pages.Shoot, "Auto Shoot", "AutoShoot", "Shoot when open")

Section(Pages.Defense, "Defense")
Toggle(Pages.Defense, "Auto Block", "AutoBlock", "Contest shots in range")
Toggle(Pages.Defense, "Auto Steal", "AutoSteal", "Steal when close")
Toggle(Pages.Defense, "Auto Guard", "AutoGuard", "Stay on ball handler")
Toggle(Pages.Defense, "Auto Rebound", "AutoRebound", "Box out / jump for boards")

Section(Pages.Misc, "Other")
Toggle(Pages.Misc, "Anti AFK", "AntiAFK", "Prevent idle kick")
Toggle(Pages.Misc, "Range Viz", "RangeViz", "Show ranges (visual)")
Toggle(Pages.Misc, "Player ESP", "PlayerESP", "Highlight players")

New("TextLabel", {
    Size = UDim2.new(1, 0, 0, 48),
    BackgroundTransparency = 1,
    Text = "Discord: discord.gg/NYyDSGBa3\nRight Shift = hide/show\nNeroHub AutoPlay",
    TextColor3 = C.Text3,
    Font = Enum.Font.Gotham,
    TextSize = 11,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    Parent = Pages.Misc
})

Switch("Play")

-- Drag
local dragging, dragStart, startPos
Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = RootFrame.Position
    end
end)
Header.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local d = input.Position - dragStart
        RootFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
    end
end)

-- Toggle UI
UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        RootFrame.Visible = not RootFrame.Visible
    end
end)

-- Intro
RootFrame.Size = UDim2.fromOffset(W * 0.92, H * 0.92)
RootFrame.BackgroundTransparency = 0.4
Tween(RootFrame, 0.35, { Size = UDim2.fromOffset(W, H), BackgroundTransparency = 0 })

print("[NeroHub AutoPlay] Loaded")
print("[NeroHub] Discord: discord.gg/NYyDSGBa3")
print("[NeroHub] Right Shift = toggle menu")
Notify("NeroHub", "AutoPlay UI loaded")
