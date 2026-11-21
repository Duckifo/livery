local classModule = require("livery.framework.internal.class")

---@class livery.Constraint: livery.Class
--- Validates the passed value, returns true if value is
--- within the bounds of the constraint. Otherwise returns
--- false. 
---@field validate            fun(self: self, v): boolean
---
--- Describes what is within bounds of the constraint in a
--- human readable format. Used on the help features page.
--- Ex: `Number values between 1 - 10.`. Each string
--- returned represents a new line.
---@field describe_constraint fun(self: self): string[]
---paragraphs
---
--- Describes what is expected of the value in a short
--- format. The returned wording should fit at ... in this
--- sentence. `expected ... got something else`. Ex: `("foo"
--- | "bar" | "car")` for an enum constraint.
---@field describe_expected   fun(self: self): string

---@alias livery.EnumConstraint.enumMeta 
--- { desc: string, [1]: any }
---@class livery.EnumConstraint : livery.Constraint
---@field accepted_meta livery.EnumConstraint.enumMeta[]
---@field accepted_values any[]
local EnumConstraint = classModule.Define("Constraint:Enum")

function EnumConstraint:Init(opts)
  self.accepted_meta = vim.tbl_map(function(v)
    return type(v) == "table" and v or { v } -- map everything to enumMeta
  end, opts) 
  self.accepted_values = vim.tbl_map(function(v)
    return v[1] -- map everything to a flat table.
  end, self.accepted_meta)
end

function EnumConstraint:validate(v)
  return vim.list_contains(self.accepted_meta, v)
end

function EnumConstraint:describe_constraint()
    local out = {}
    for _, v in ipairs(self.accepted_meta) do
        table.insert(out, 
            vim.inspect(v[1]) .. (v.desc and " - " .. v.desc or "")
        )
    end
    return out
end

function EnumConstraint:describe_expected()
  return vim.inspect(self.accepted_values):gsub("{", "("):gsub("}", ")"):gsub(","," |")
end

---@class livery.TypeConstraint: livery.Constraint
---@field accepted string
local TypeConstraint = classModule.Define("TypeConstraint")
function TypeConstraint:Init(type) self.accepted = type end
function TypeConstraint:validate(v) return type(v) == self.accepted end
function TypeConstraint:describe_expected() return "typeof "..self.accepted end
function TypeConstraint:describe_constraint()
    return {"Any value with type of \""..self.accepted.."\""}
end

return {
  ---@param enum (livery.EnumConstraint.enumMeta|any)[]
  enum = function(enum)
    return EnumConstraint:New(enum)
  end,

  ---@param docs { [boolean]: string? }
  documentedBoolean = function(docs)
    return EnumConstraint:New({
      {true, docs = docs[true]},
      {false, docs = docs[false]}
    })
  end,

  boolean = function() return TypeConstraint:New("boolean") end,

  ---@param type std.type
  type = function(type) return TypeConstraint:New(type) end
}
