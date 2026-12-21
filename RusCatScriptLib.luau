-- RusCatScriptLib.luau
-- Переделанная библиотека для RusCatScript Editor 1.1 Beta
-- Версия: 1.2
-- Исправлено: IsMobile, позиционирование окна, обратная совместимость.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")

local LP = Players.LocalPlayer
local IsMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

local Lib = {}
Lib._version = "1.2"
Lib._name = "RusCatScriptLib"

-- ================= ПАЛИТРА GUI =================
Lib.PAL = {
    bg      = Color3.fromRGB(27, 30, 41),
    top     = Color3.fromRGB(22, 25, 35),
    btn     = Color3.fromRGB(54, 54, 54),
    tab     = Color3.fromRGB(55, 55, 55),
    accent  = Color3.fromRGB(38, 115, 72),
    text    = Color3.fromRGB(225, 225, 235),
    textDim = Color3.fromRGB(130, 138, 160),
    red     = Color3.fromRGB(170, 55, 65)
}

-- ================= УТИЛИТЫ =================
function Lib.corner(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 6)
    c.Parent = obj
    return c
end

function Lib.makeDraggable(win, dragBar)
    local dragging = false
    local dragStart, startPos

    dragBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = win.Position

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            win.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)
end

-- ================= ОКНО =================
function Lib.makeWindow(parent, size, pos, title, subtitle)
    local win = Instance.new("Frame")
    win.Size = size or UDim2.new(0, 400, 0, 200)
    win.BackgroundColor3 = Lib.PAL.bg
    win.BorderSizePixel = 0
    win.Active = true
    win.ClipsDescendants = true
    Lib.corner(win, 8)
    win.Parent = parent

    -- Позиция с учётом телефона
    if pos then
        win.Position = pos
    elseif IsMobile then
        win.Position = UDim2.new(0, 10, 0, 60)
    else
        win.Position = UDim2.new(0.5, -200, 0.5, -100)
    end

    local top = Instance.new("Frame")
    top.Size = UDim2.new(1, 0, 0, 28)
    top.BackgroundColor3 = Lib.PAL.top
    top.BorderSizePixel = 0
    top.Active = true
    Lib.corner(top, 8)
    top.Parent = win

    local t = Instance.new("TextLabel")
    t.Size = UDim2.new(1, -36, 1, 0)
    t.Position = UDim2.new(0, 10, 0, 0)
    t.BackgroundTransparency = 1
    t.Text = title or "RusCatScript"
    t.TextColor3 = Lib.PAL.text
    t.Font = Enum.Font.GothamBold
    t.TextSize = 13
    t.TextXAlignment = Enum.TextXAlignment.Left
    t.Parent = top

    Lib.makeDraggable(win, top)

    if subtitle then
        local sub = Instance.new("TextLabel")
        sub.Name = "LibSubtitle"
        sub.Size = UDim2.new(1, -12, 0, 12)
        sub.Position = UDim2.new(0, 6, 1, -14)
        sub.BackgroundTransparency = 1
        sub.Text = subtitle
        sub.TextColor3 = Lib.PAL.textDim
        sub.Font = Enum.Font.Gotham
        sub.TextSize = 8
        sub.TextXAlignment = Enum.TextXAlignment.Left
        sub.Parent = win
    end

    return win, top
end

-- ================= ВКЛАДКИ =================
function Lib.makeTabsFrame(parent, pos, size)
    local f = Instance.new("ScrollingFrame")
    f.Name = "TabsFrame"
    f.Size = size or UDim2.new(0, 84, 1, -46)
    f.Position = pos or UDim2.new(0, 4, 0, 32)
    f.BackgroundColor3 = Color3.fromRGB(20, 22, 30)
    f.BorderSizePixel = 0
    f.ClipsDescendants = true
    f.ScrollBarThickness = 3
    f.ScrollBarImageColor3 = Color3.fromRGB(70, 75, 95)
    f.AutomaticCanvasSize = Enum.AutomaticSize.Y
    f.CanvasSize = UDim2.new(0, 0, 0, 0)
    Lib.corner(f, 6)
    f.Parent = parent

    local l = Instance.new("UIListLayout")
    l.Padding = UDim.new(0, 2)
    l.SortOrder = Enum.SortOrder.LayoutOrder
    l.Parent = f

    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0, 2)
    pad.PaddingBottom = UDim.new(0, 2)
    pad.PaddingLeft = UDim.new(0, 2)
    pad.PaddingRight = UDim.new(0, 2)
    pad.Parent = f

    return f
end

-- ================= КОНТЕНТ =================
function Lib.makeContentFrame(parent, pos, size)
    local f = Instance.new("ScrollingFrame")
    f.Name = "ContentFrame"
    f.Size = size or UDim2.new(1, -94, 1, -46)
    f.Position = pos or UDim2.new(0, 92, 0, 32)
    f.BackgroundTransparency = 1
    f.BorderSizePixel = 0
    f.ClipsDescendants = true
    f.ScrollBarThickness = 3
    f.ScrollBarImageColor3 = Color3.fromRGB(70, 75, 95)
    f.AutomaticCanvasSize = Enum.AutomaticSize.Y
    f.CanvasSize = UDim2.new(0, 0, 0, 0)
    f.Parent = parent

    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0, 2)
    pad.PaddingBottom = UDim.new(0, 2)
    pad.PaddingLeft = UDim.new(0, 2)
    pad.PaddingRight = UDim.new(0, 2)
    pad.Parent = f

    return f
end

-- ================= КНОПКИ =================
function Lib.makeButton(parent, text, size, pos, bg, textColor)
    local b = Instance.new("TextButton")
    b.Size = size
    b.Position = pos or UDim2.new()
    b.Text = text
    b.BackgroundColor3 = bg or Lib.PAL.btn
    b.TextColor3 = textColor or Lib.PAL.text
    b.Font = Enum.Font.Gotham
    b.TextSize = 11
    b.TextScaled = false
    b.BorderSizePixel = 0
    b.AutoButtonColor = true
    Lib.corner(b, 4)
    b.Parent = parent
    return b
end

function Lib.makeTab(parent, name, onClick)
    local b = Lib.makeButton(parent, name, UDim2.new(1, -4, 0, 22), UDim2.new(0, 2, 0, 0), Lib.PAL.tab)
    b.TextSize = 10
    if onClick then
        b.MouseButton1Click:Connect(onClick)
    end
    return b
end

function Lib.selectTab(tabButtons, groups, idx)
    for i, g in ipairs(groups) do
        g.Visible = (i == idx)
    end
    for i, tb in ipairs(tabButtons) do
        tb.BackgroundColor3 = (i == idx) and Lib.PAL.accent or Lib.PAL.tab
    end
end

-- ================= ФУНКЦИИ ЧИТА =================
function Lib.ESP(enabled)
    enabled = enabled ~= false
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character then
            for _, part in ipairs(p.Character:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.Material = enabled and Enum.Material.Neon or Enum.Material.Plastic
                    if enabled then part.Color = Color3.fromRGB(255, 0, 0) end
                end
            end
        end
    end
end

function Lib.Speed(v)
    local hum = LP.Character and LP.Character:FindFirstChild("Humanoid")
    if hum then hum.WalkSpeed = tonumber(v) or 16 end
end

function Lib.Jump(v)
    local hum = LP.Character and LP.Character:FindFirstChild("Humanoid")
    if hum then hum.JumpPower = tonumber(v) or 50 end
end

local spinning, spinConn, spinSpeed = false, nil, 2

function Lib.Spin(v)
    spinSpeed = tonumber(v) or 2
    if spinning then return end
    spinning = true
    spinConn = RunService.RenderStepped:Connect(function(dt)
        if not spinning then return end
        local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        hrp.CFrame = hrp.CFrame * CFrame.Angles(0, math.rad(spinSpeed * 60) * dt, 0)
    end)
end

function Lib.Stop()
    spinning = false
    if spinConn then spinConn:Disconnect(); spinConn = nil end
end

-- ================= ГЛОБАЛЬНО =================
_G.RusCatScriptLib = Lib
return Lib
