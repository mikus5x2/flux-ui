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
    -- Black outline
    Create("UIStroke", {
        Color = Theme.outline,
        Thickness = Theme.outline + 1,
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
        Size = UDim2.new(1, 0, 0, 46), -- Taller header, no X button, no line
        BackgroundTransparency = 1,
        Parent = self.root,
    })
    self.titleBar = bar

    Create("TextLabel", {
        Name = "Title",
        Size = UDim2.new(1, -28, 1, 0),
        Position = UDim2.fromOffset(14, 0),
        BackgroundTransparency = 1,
        Text = self.title,
        TextColor3 = Theme.text,
        Font = Theme.fontBold,
        TextSize = Theme.textLg,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextStrokeTransparency = 0,
        TextStrokeColor3 = Theme.outline,
        Parent = bar,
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