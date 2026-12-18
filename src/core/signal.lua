local Signal = {}
Signal.__index = Signal

function Signal.new(name)
    local self = setmetatable({}, Signal)
    self.name = name or "Signal"
    self._connections = {}
    self._destroyed = false
    return self
end

function Signal:Connect(fn)
    assert(type(fn) == "function", "Connect expects a function")
    if self._destroyed then
        return { Disconnect = function() end }
    end
    local conn = { fn = fn, connected = true }
    table.insert(self._connections, conn)
    local signal = self
    return {
        Disconnect = function()
            if not conn.connected then return end
            conn.connected = false
            for i, c in ipairs(signal._connections) do
                if c == conn then
                    table.remove(signal._connections, i)
                    break
                end
            end
        end,
        Connected = function()
            return conn.connected
        end,
    }
end

function Signal:Once(fn)
    local conn
    conn = self:Connect(function(...)
        conn.Disconnect()
        fn(...)
    end)
    return conn
end

function Signal:Fire(...)
    if self._destroyed then return end
    for _, conn in ipairs(self._connections) do
        if conn.connected then
            local ok, err = pcall(conn.fn, ...)
            if not ok then
                warn("[Flux] Signal '" .. self.name .. "' handler error: " .. tostring(err))
            end
        end
    end
end

function Signal:Destroy()
    self._destroyed = true
    for _, conn in ipairs(self._connections) do
        conn.connected = false
    end
    table.clear(self._connections)
end

function Signal:ConnectionCount()
    return #self._connections
end

return Signal