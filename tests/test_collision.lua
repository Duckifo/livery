local CollisionUtil = require("livery.internal.collision")
local Writer = require("livery.internal.writer")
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

T["Writer sets twise and all previous fields are collected as collision points"] = function()
  w:set("X", { A1 = 1, A2 = 3 }) 
  w:set("X", { B = 2 })

  local collisions = CollisionUtil.collect_field_collisions(w.mutations) 
  vim.print(w.mutations.X)
  eq(collisions, {
    X = { 
      A1 = { 
        w.mutations.X[1], 
        w.mutations.X[2] -- Thougt about it as 3 mutations before, but its only two mutation calls 
      }, 
      A2 = { 
        w.mutations.X[1], 
        w.mutations.X[2] 
      },
    }
  }) 
end

return T
