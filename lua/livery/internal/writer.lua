local Class = require("livery.internal.class")

-- TODO?: implement correct highlight input. Substitute for 
-- set_hl_info.
---@alias livery.Highlight vim.api.keyset.highlight

-- The index that determines the track_id of HistoryEntry
-- instances.
local history_track_index = 0

---@class livery.CaptureMutation : livery.Class
  --- An id that is used to track in what order captures
  --- where assigned to. Assigned by the current state of
  --- history_track_index.
  ---@field track_id int
  ---
  --- The writer instance identifier to track if the
  --- overwrite was internal (made inside of the same
  --- writer).
  ---@field owner table (often livery.Writer)
  ---
  --- The fields that were reassigned for the capture group
  --- and the respective value.
  ---@field fields Partial<livery.Highlight>
  ---
  --- What operation that is performed. Set assigns the
  --- whole table, while patch patches the existing table.
  ---@field operation "set"|"patch"
  ---
  ---
  ---
  ---
  ---
  ---@field New fun(s:self, fields: Partial<livery.Highlight>, table, op, debug_info): self
local CaptureMutation = Class.Define("CaptureMutation")
function CaptureMutation:Init(fields, owner, op, debug_info)
  self.fields = fields
  self.owner = owner
  self.operation = op
  self.track_id = history_track_index
  self.debug_info = debug_info
  history_track_index = history_track_index + 1
end

-- A writer represents a mapping of captures and highlight
-- values. Tracks captures through mutations.
---@class livery.Writer : livery.Class
  --- Each change gets an CaptureMutation at the modified captures
  --- id in this table. The complete field of a capture
  --- represents it's history. On a merge the mutations of
  --- each capture gets sorted by their track_id.
  ---@field mutations table<any, livery.CaptureMutation[]>
  ---
  --- Whether the writer should include debug information
  --- about the write calls in the mutations.
  ---@field track_debug_info boolean
  ---
  ---@field New fun(s: self): self
local Writer = Class.Define("Writer")

function Writer:Init()
  self.mutations = {}
  self.registry = {}
end

-- Flattens a list of mutations into a single highlight.
---@param muts livery.CaptureMutation[]
---@return livery.Highlight
local function flatten_mutations(muts)
  local highlight = {}
  for _, mut in ipairs(muts) do
    if mut.operation == "set" then highlight = mut.fields
    else highlight = vim.tbl_extend("force",highlight,mut.fields) end
  end
  return highlight
end


---@param capture string
---@return livery.Highlight?
function Writer:get(capture)
  if self.mutations[capture] == nil then return end
  return flatten_mutations(self.mutations[capture])
end

---@return table<any,livery.Highlight>
function Writer:build()
  local build = {}
  for capture, _ in pairs(self.mutations) do
    build[capture] = self:get(capture)
  end
  return build
end


-- Internal set function, that accepts debug function id.
---@private
function Writer:_set(capture, hl, debug_fnid)
  self.mutations[capture] = self.mutations[capture] or {}
  table.insert(self.mutations[capture],CaptureMutation:New(
    hl,
    self,
    "set",
    debug_fnid and debug.getinfo(debug_fnid, "Sl") or nil
  ))
end

-- Internal patch function, that accepts debug function id.
---@private
function Writer:_patch(capture, hl, debug_fnid)
  self.mutations[capture] = self.mutations[capture] or {}

  -- A link operation is considered a 'set'
  if hl.link ~= nil
    then self:_set(capture,hl,debug_fnid and debug_fnid+1 or nil)
    else table.insert(
      self.mutations[capture],
      CaptureMutation:New(hl,self,"patch",
        debug_fnid and debug.getinfo(debug_fnid, "Sl") or nil
      )
    )
  end
end

--- Sets a single capture to an highlight.
---@param capture string|livery.Identity|any
---@param hl livery.Highlight
---@overload fun(capture: string|any, hl: livery.Highlight)
---@overload fun(capture: livery.Identity, hl: {fg: string})
function Writer:set(capture, hl)
  if self.track_debug_info 
    then self:_set(capture, hl, 3)
    else self:_set(capture, hl)
  end
end


--- Extends a single capture with highlight fields. Is a merge
--- with the existing highlight.
---@param capture string|livery.Identity|any
---@param hl livery.Highlight
---@overload fun(capture: string|any, hl: livery.Highlight)
---@overload fun(capture: livery.Identity, hl: {fg: string})
function Writer:patch(capture, hl)
  if self.track_debug_info
    then self:_patch(capture, hl, 3)
    else self:_patch(capture, hl)
  end
end

-- Merge sorts two lists of sorted mutations, outputs the
-- sorted combination.
local function merge_sorted_mutations(a, b)
  local out, i, j = {}, 1, 1
  local na, nb = #a, #b
  while i <= na and j <= nb do
    if a[i].track_id <= b[j].track_id then
      out[#out + 1] = a[i]; i = i + 1
    else
      out[#out + 1] = b[j]; j = j + 1
    end
  end
  while i <= na do out[#out + 1] = a[i]; i = i + 1 end
  while j <= nb do out[#out + 1] = b[j]; j = j + 1 end
  return out
end



-- Merges right writer into left writer. Mutations are
-- adopted from right writer by left writer.
---@param left livery.Writer
---@param right livery.Writer
function Writer.merge_writer(left, right)

  for capture, rmuts in pairs(right.mutations) do
    if left.mutations[capture] == nil then 
      left.mutations[capture] = rmuts -- adopt the mutation.
      goto continue
    end

    local effective_mutations = rmuts
    left.mutations[capture] = merge_sorted_mutations(left.mutations[capture], effective_mutations)

    ::continue::
  end
end

-- Sums the passed writers into a new writer. Mutations from
-- the passed writers are adopted.
---@param ... livery.Writer
function Writer.sum_writers(...)
  local sum = Writer:New()
  for _, writer in ipairs({...}) do
    sum:merge_writer(writer)
  end
  return sum
end

-- Maps the captures to respective highlight definition
-- according to passed table.
---@param m table<string|livery.Identity|any, livery.Highlight>
---@overload fun(m: table<string|any,livery.Highlight>)
---@overload fun(m: table<livery.Identity,{fg:string}>)
function Writer:map(m)
  for capture, highlight in pairs(m) do
    self:_set(capture, highlight, 3)
  end
end

-- Works like :map but instead extends the existing
-- highlight fields.
---@param m table<string|livery.Identity|any, livery.Highlight>
---@overload fun(m: table<string|any,livery.Highlight>)
---@overload fun(m: table<livery.Identity,{fg:string}>)
function Writer:overlay(m)
  for capture, highlight in pairs(m) do
    self:_patch(capture, highlight, 3)
  end
end

return Writer
