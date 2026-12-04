local Class = require("livery.internal.class")
local Feature = require("livery.internal.feature")
local Writer = require("livery.internal.writer")

---@class livery.FeatureCollection.add.opts
---@field id          string
---@field description string?
---@field default     any
---@field constraint  livery.Constraint
---@field applicant   livery.Feature.applicant

---@class livery.FeatureCollection : livery.Class
--- A list of registered features.
---@field features livery.Feature[]
---@field New fun(s: self, context: livery.Context)
local FeatureCollection = Class.Define("FeatureCollection")
function FeatureCollection:Init(context) 
  self.context = context
  self.features = {}
end

-- Add a new feature to the feature collection. Features are
-- evaluated at the building stage.
---@param opts livery.FeatureCollection.add.opts
function FeatureCollection:add(opts)
  opts.context = self.context -- inject context.
  table.insert(self.features, Feature:New(opts))
end

-- Gets a registered feature based of it's id.
---@param id string
---@return livery.Feature?
function FeatureCollection:get(id)
  for _, feature in ipairs(self.features) do
    if feature.id == id then return feature end
  end
end

---@param track_debug_info boolean
function FeatureCollection:apply_feature_writers(track_debug_info)
  -- Sums all the feature writers into one single writer.
  -- And return that.
  local sum = Writer:New()

  for _, feature in ipairs(self.features) do
    -- Need to build the feature first.
    local feature_writer = Writer:New()
    feature_writer.track_debug_info = track_debug_info
    feature:apply(feature_writer)

    sum:merge_writer(feature_writer)  
  end

  return sum
end

return FeatureCollection
