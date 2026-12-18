local Host = {}

function Host.resolveParent(gui)
    if type(gethui) == "function" then
        local ok, hui = pcall(gethui)
        if ok and typeof(hui) == "Instance" then
            if hui:IsA("Folder") or hui:IsA("CoreGui") then
                return hui
            end
            local ok2 = pcall(function() gui.Parent = hui end)
            if ok2 and gui.Parent == hui then
                return nil
            end
        end
    end

    if syn and type(syn.protect_gui) == "function" then
        pcall(syn.protect_gui, gui)
    end

    local coreGui = game:GetService("CoreGui")
    local ok3 = pcall(function() gui.Parent = coreGui end)
    if ok3 and gui.Parent == coreGui then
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