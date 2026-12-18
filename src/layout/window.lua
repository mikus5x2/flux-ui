local Create = require("../core/create")
local Host   = require("../core/host")
local Theme  = require("../theme")

local Window = {}
Window.__index = Window

function Window.new(opts)
    opts = opts or {}
    local self = setmetatable({}, Window)
    self._destroyed = false
    self._conns = {}
    self.title = opts.Title or "Flux"
    self.size  = opts.Size  or UDim2.fromOffset(480, 320)

    local gui = Instance.new("ScreenGui")
    gui.Name = "FluxUI"
    gui.IgnoreGuiInset = true
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 999
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    Host.mount(gui)
    self.gui = gui

    local root = Create("Frame", {
        Name = "Root",
        Size = self.size,
        Position = UDim2.fromOffset(120, 120),
        BackgroundColor3 = Theme.bg,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Parent = gui,
    })
    Create("UICorner", { CornerRadius = Theme.radius, Parent = root })
    Create("UIStroke", {
        Color = Theme.border,
        Thickness = Theme.stroke,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = root,
    })
    self.root = root

    self:_buildTitleBar()
    self:_makeDraggable(self.titleBar)

    table.insert(self._conns, function()
        gui:Destroy()
    end)
    return self
end

function Window:_buildTitleBar()
    local bar = Create("Frame", {
        Name = "TitleBar",
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundTransparency = 1,
        Parent = self.root,
    })
    self.titleBar = bar

    Create("TextLabel", {
        Name = "Title",
        Size = UDim2.new(1, -40, 1, 0),
        Position = UDim2.fromOffset(14, 0),
        BackgroundTransparency = 1,
        Text = self.title,
        TextColor3 = Theme.text,
        Font = Theme.fontBold,
        TextSize = Theme.textSize,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = bar,
    })

    local close = Create("TextButton", {
        Name = "Close",
        Size = UDim2.fromOffset(26, 26),
        Position = UDim2.new(1, -32, 0, 4),
        BackgroundColor3 = Theme.surface2,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        Text = "×",
        TextColor3 = Theme.textDim,
        Font = Theme.fontBold,
        TextSize = 16,
        Parent = bar,
    })
    Create("UICorner", { CornerRadius = Theme.radiusSm, Parent = close })

    table.insert(self._conns, close.MouseEnter:Connect(function()
        close.BackgroundColor3 = Theme.danger
        close.TextColor3 = Theme.text
    end))
    table.insert(self._conns, close.MouseLeave:Connect(function()
        close.BackgroundColor3 = Theme.surface2
        close.TextColor3 = Theme.textDim
    end))
    table.insert(self._conns, close.MouseButton1Click:Connect(function()
        self:Destroy()
    end))

    Create("Frame", {
        Name = "Separator",
        Size = UDim2.new(1, -24, 0, 1),
        Position = UDim2.new(0, 12, 0, 34),
        BackgroundColor3 = Theme.border,
        BorderSizePixel = 0,
        Parent = self.root,
    })
end

function Window:_makeDraggable(handle)
    local UIS = game:GetService("UserInputService")
    local dragging, dragStart, startPos

    table.insert(self._conns, handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = self.root.Position
        end
    end))

    table.insert(self._conns, UIS.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            self.root.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end))

    table.insert(self._conns, UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))
end

function Window:Destroy()
    if self._destroyed then return end
    self._destroyed = true
    for _, c in ipairs(self._conns) do
        if typeof(c) == "RBXScriptConnection" then
            pcall(function() c:Disconnect() end)
        elseif type(c) == "function" then
            pcall(c)
        end
    end
    table.clear(self._conns)
end

return Window