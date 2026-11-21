local CollisionUtil = require("livery.framework.internal.collision")
local Writer = require("livery.framework.internal.writer")
local eq = MiniTest.expect.equality

local w ---@type livery.Writer
T = MiniTest.new_set({
  hooks = { pre_case = function() w = Writer:New() end }
})

T["Writer patches field twise then find_collisions"] = function()
  w:patch("X", { A = 1 }) 
  w:patch("X", { A = 2 })

  local collisions = CollisionUtil.collect_field_collisions(w.mutations) 
  eq(collisions, {
    X = { A = {w.mutations.X[1], w.mutations.X[2]} }
  }) 
end

return T
