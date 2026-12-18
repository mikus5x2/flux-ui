local Util = {}

function Util.deepCopy(t)
    if type(t) ~= "table" then return t end
    local copy = {}
    for k, v in pairs(t) do
        copy[k] = Util.deepCopy(v)
    end
    return copy
end

function Util.merge(base, override)
    local result = Util.deepCopy(base)
    for k, v in pairs(override or {}) do
        if type(v) == "table" and type(result[k]) == "table" then
            result[k] = Util.merge(result[k], v)
        else
            result[k] = v
        end
    end
    return result
end

function Util.cleanup(tbl)
    if not tbl then return end
    for _, item in ipairs(tbl) do
        if type(item) == "function" then
            pcall(item)
        elseif typeof(item) == "RBXScriptConnection" then
            pcall(function() item:Disconnect() end)
        elseif typeof(item) == "Instance" then
            pcall(function() item:Destroy() end)
        elseif type(item) == "table" and typeof(item.Destroy) == "function" then
            pcall(function() item:Destroy() end)
        end
    end
    table.clear(tbl)
end

function Util.clamp(v, min, max)
    return math.max(min, math.min(max, v))
end

function Util.round(v)
    return math.floor(v + 0.5)
end

function Util.tweenColor(colorA, colorB, alpha)
    return Color3.new(
        colorA.R + (colorB.R - colorA.R) * alpha,
        colorA.G + (colorB.G - colorA.G) * alpha,
        colorA.B + (colorB.B - colorA.B) * alpha
    )
end

return Util