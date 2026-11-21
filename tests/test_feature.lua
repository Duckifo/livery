local Feature = require("livery.framework.internal.feature")
local constraints = require("livery.framework.internal.constraint")
local Writer = require("livery.framework.internal.writer")
local eq = MiniTest.expect.equality

local context = {
  name = "scheme",
  authors = { "me" },
  version = "0.0.0",
  background = "light",
  license = "None",
  website = "None.com",
} ---@type livery.Context

local T = MiniTest.new_set({
  hooks = { pre_case = function() vim.g.scheme_X = nil end } 
})

T["Default when global is unset"] = function()
  local f = Feature:New {
    id = "X",
    context = context,
    default = true,
    constraint = constraints.boolean(),
    applicant = function() end
  }
  eq(f:get_config_value(), true)
end

T["Global overrides default"] = function()
  vim.g.scheme_X = true
  local f = Feature:New {
    id = "X",
    context = context,
    default = false,
    constraint = constraints.boolean(),
    applicant = function() end
  }
  eq(f:get_config_value(), true)
end

T["Applicant applies to writer."] = function()
  local w = Writer:New()
  local f = Feature:New {
    id = "X",
    context = context,
    default = false,
    constraint = constraints.boolean(),
    applicant = function(w, v)
      w:set("Y", { Z = v }) 
    end
  }

  f:apply(w, true)
  eq(w:get("Y"), { Z = true })
end

return T
