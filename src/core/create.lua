local Util = require("./util")

local Create = {}

local function applyProps(inst, props)
    for k, v in pairs(props) do
        if k == "Parent" or k == "Children" then
            -- handled after
        elseif type(k) == "string" and k:sub(1, 2) == "On" and type(v) == "function" then
            inst[k:sub(3)]:Connect(v)
        else
            inst[k] = v
        end
    end
end

function Create(className, props)
    local inst = Instance.new(className)
    local parent, children
    if props then
        parent = props.Parent
        children = props.Children
        applyProps(inst, props)
    end
    if children then
        for _, child in ipairs(children) do
            child.Parent = inst
        end
    end
    if parent then
        inst.Parent = parent
    end
    return inst
end

return Create