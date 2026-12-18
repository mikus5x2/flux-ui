local Host = {}

local function tryGethui()
    if type(gethui) == "function" then
        local ok, res = pcall(gethui)
        if ok and typeof(res) == "Instance" then
            return res, true
        end
    end
    return nil, false
end

local function tryProtectGui(gui)
    if syn and type(syn.protect_gui) == "function" then
        local ok = pcall(syn.protect_gui, gui)
        return ok
    end
    return false
end

function Host.resolveParent(gui)
    local hui, isContainer = tryGethui()
    if hui then
        if isContainer then
            return hui
        else
            gui.Parent = hui
            return nil
        end
    end

    tryProtectGui(gui)

    local coreGui = game:GetService("CoreGui")
    local ok = pcall(function()
        gui.Parent = coreGui
    end)
    if ok and gui.Parent == coreGui then
        return nil
    end

    return game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
end

function Host.mount(gui)
    local parent = Host.resolveParent(gui)
    if parent then
        gui.Parent = parent
    end
    return gui
end

return Host