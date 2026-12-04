local Writer = require("livery.internal.writer")
local eq = MiniTest.expect.equality

local T = MiniTest.new_set()

do
  local w ---@type livery.Writer
  T["mut"] = MiniTest.new_set({
    hooks = {
      pre_case = function() w = Writer:New() end
    }
  })

  T["mut"]["Sets then gets"] = function()
    w:set("X", {A = true})
    eq(w:get("X"), {A = true})
  end

  T["mut"]["Patch on empty capture"] = function()
    w:patch("X", {A = false})
    eq(w:get("X"), {A = false})
  end

  T["mut"]["Overrides highlight with set"] = function()
    w:set("X", {A = true, B = true})
    w:set("X", {A = false})
    eq(w:get("X"), { A = false})
  end

  T["mut"]["Set with empty highlight clears the capture"] = function()
    w:set("X", {A = true})
    w:set("X", {})
    eq(w:get("X"), {})
  end

  T["mut"]["Merge fields with patch"] = function()
    w:set("X", {A = true })
    w:patch("X", {B = true})
    eq(w:get("X"), {A = true, B = true })
  end

  T["mut"]["Override fields with patch"] = function()
    w:set("X", {A = true })
    w:patch("X", {A = false })
    eq(w:get("X"), {A = false})
  end

  T["mut"]["patches link field makes mutation of 'set'"] = function()
    w:set("X", {A = true })
    w:patch("X", { link = "Normal" })

    eq(w.mutations.X[2].operation, "set")
  end

  T["mut"]["debug information is captured when enabled"] = function()
    w.track_debug_info = true
    w:set("X", { italic = true })

    eq(type(w.mutations.X[1].debug_info),"table")
  end

  T["mut"]["debug information is not captured when disabled"] = function()
    w.track_debug_info = false 
    w:set("X", { italic = true })

    eq(type(w.mutations.X[1].debug_info),"nil")
  end

  T["mut"]["Mapping more then one capture"] = function()
    local mapping = {
      X = { A = true },
      Y = { A = false, B = true },
    }

    w:map(mapping)
    eq(w:build(), mapping)
  end
end

do 
  local wA ---@type livery.Writer
  local wB ---@type livery.Writer
  T["extend"] = MiniTest.new_set({
    hooks = { pre_case = function() wA, wB = Writer:New(), Writer:New() end}
  })

  T["extend"]["Patch different fields from two writers then merged"] = function()
    wA:patch("X", { A = true })
    wB:patch("X", { B = false })
    Writer.merge_writer(wA,wB)
    eq(wA:get("X"), { A = true, B = false }) 
  end

  T["extend"]["Patch same field from two writers then merged"] = function()
    wA:patch("X", { A = true })
    wB:patch("X", { A = false })
    Writer.merge_writer(wA,wB)
    eq(wA:get("X"), { A = false }) 
  end

  T["extend"]["wA patch, wB patch then wA patch on same field merged into one writer"] = function()
    wA:patch("X", { A = 1 })
    wB:patch("X", { A = 2 })
    wA:patch("X", { A = 3 })

    Writer.merge_writer(wA,wB)
    eq(wA:get("X"), { A = 3 }) 
  end
end

return T
