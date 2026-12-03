local CollisionModule = {}

--- Filter a dictionary like vim.tbl_filter but keeps keys
--- as well.
local function filter_dict(pred,t)
  local out = {}
  for k, v in pairs(t) do
    if pred(v, k) then out[k] = v end
  end
  return out
end

--- Takes an dictionary of captures: mutations. If a capture
--- has a field that is written to more then once, that
--- capture will be included in the final output. Each
--- included field includes a dictionary of all the modified
--- fields have a collision on them. Each field holds every
--- mutation that effected that field. Bellow is an
--- representation of this structure:
--- 
--- ~~~
--- X (capture):
---    - A (field):
---        - CaptureMutation (e.g. fields = { A = true })
---        - CaptureMutation
---    - B (field):
---        - CaptureMutation
---        - CaptureMutation
---        - CaptureMutation
--- Y (capture):
---    ...
---@param collection table<string,livery.CaptureMutation[]>
---@return table<string,table<string,livery.CaptureMutation[]>>
function CollisionModule.collect_field_collisions(collection)
  local formatted = {}
  for capture, muts in pairs(collection) do
    formatted[capture] = {}

    for _, mut in ipairs(muts) do
      -- Set will append it's mutation to all registered
      -- field entries within that capture. It also appends
      -- it's own modification.

      -- The fields that the mutation will be applied to.
      -- Starts with mut.fields, copies and transforms into
      -- set.
      local fields_to_apply = vim.tbl_map(function()
        return true
      end, vim.tbl_extend("keep", mut.fields, {}))

      if mut.operation == "set" then 
        -- Insert the mutation into all the already existing
        -- fields excluding the fields that are assigned to
        -- by this mutation.
        for field, _ in pairs(formatted[capture]) do
          fields_to_apply[field] = true
        end
      end

      for field, _ in pairs(fields_to_apply) do
        formatted[capture][field] = formatted[capture][field] or {}
        table.insert(formatted[capture][field], mut)
      end
    end

    -- Remove captures with less then 2 mutations (no
    -- collision occurred).
    formatted[capture] = filter_dict(function(v)
      return #v > 1
    end, formatted[capture])
  end

  -- remove empty captures.
  return filter_dict(function(v)
    return vim.tbl_count(v) > 0
  end, formatted)
end

return CollisionModule
