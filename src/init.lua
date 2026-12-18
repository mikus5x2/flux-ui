local Window = require("./layout/window")

local Flux = {}
Flux.Window = Window

function Flux.CreateWindow(opts)
    return Window.new(opts)
end

return Flux