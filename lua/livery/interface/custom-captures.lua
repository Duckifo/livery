---@class (exact) livery.Identity

-- Creates an unique table identity that can be used to
-- reference an item in a table.
---@return livery.Identity
local function create_identity(name)
  return setmetatable({},{ 
    __tostring = function() return string.format("<identity: %s>",name) end 
  })
end

local custom_captures = {
  terminal = {
    TERM0 = create_identity("TERM0"),
    TERM1 = create_identity("TERM1"),
    TERM2 = create_identity("TERM2"),
    TERM3 = create_identity("TERM3"),
    TERM4 = create_identity("TERM4"),
    TERM5 = create_identity("TERM5"),
    TERM6 = create_identity("TERM6"),
    TERM7 = create_identity("TERM7"),
    TERM8 = create_identity("TERM8"),
    TERM9 = create_identity("TERM9"),
    TERM10 = create_identity("TERM10"),
    TERM11 = create_identity("TERM11"),
    TERM12 = create_identity("TERM12"),
    TERM13 = create_identity("TERM13"),
    TERM14 = create_identity("TERM14"),
    TERM15 = create_identity("TERM15"),
  }
}

return custom_captures
