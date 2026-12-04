local Class = require("livery.internal.class")
local Writer = require("livery.internal.writer")
local FeatureCollection = require("livery.interface.feature-collection")
local customCaptures = require("livery.interface.custom-captures")

---@alias livery.Scheme.build.opts
---{
  --- track_debug_info: boolean,
  --- apply_features: boolean,
---}

---@alias livery.Scheme.opts 
---{
  --- context: livery.Context.user,
---}


-- Scheme is an framework interface that implements
-- implements the behavior between user and internals.
---@class livery.Scheme : livery.Class
---@field context livery.Context
---
--- A normal writer used to write static highlights in the
--- global scope. Static does always track debug data, as it
--- couldn't be retrieved at build later if not collected
--- first.
---@field static livery.Writer
---
--- The final build of the scheme. Is either built from
--- writers or resolved from cache.
---@field final livery.Writer
---
--- Final raw mapping of colorscheme, from final:build()
---@field final_build table<any, livery.Highlight>
---
--- Another framework interface that collects users
--- features.
---@field features livery.FeatureCollection
---
---@field new fun(s: self, opts: livery.Scheme.opts): self
local Scheme = Class.Define("Scheme")
function Scheme:Init(opts)
  self.context = opts.context

  self.static = Writer:New()
  self.static.track_debug_info = true

  self.features = FeatureCollection:New(self.context)
end


function Scheme:is_appliable()
  -- Checks if the final raw mappings are built.
  return (self.final_build ~= nil)
end


function Scheme:apply(ns)
  ns = ns or 0
  assert(self:is_appliable(), "Cannot call apply colorscheme without a final build (call scheme:build() to compile one).")

  -- Apply to neovim:
  for capture, highlight in pairs(self.final_build) do
    -- Custom captures like terminal captures are applied
    -- separately.
    if vim.tbl_contains(customCaptures.terminal, capture) then
      for i, TERM in ipairs(customCaptures.terminal) do
        if capture == TERM then
          vim.g["terminal_color_"..i-1] = highlight.fg
        end
      end
    else
      vim.api.nvim_set_hl(ns,capture,highlight)
    end
  end
end


-- Build the finals from the static writer and the feature
-- writers.
---@param opts livery.Scheme.build.opts
---@return livery.Writer
function Scheme:build(opts)
  local final = opts.apply_features
    and self.static
    or  Writer.sum_writers(self.static, self.features:apply_feature_writers(opts.track_debug_info))

  self.final = final
  self.final_build = final:build()

  return self.final
end

-- Load the colorscheme into neovim.
---@param opts livery.Scheme.build.opts
function Scheme:load(opts)
  self:build(opts)
  self:apply()
end

return Scheme
