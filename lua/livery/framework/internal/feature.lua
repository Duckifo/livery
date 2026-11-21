local classModule = require("livery.framework.internal.class")

---@alias livery.Feature.applicant fun(w: livery.Writer, v: any)

---@class livery.Feature.opts
---@field id          string
---@field description string?
---@field default     any
---@field constraint  livery.Constraint
---@field applicant   livery.Feature.applicant
---@field context     livery.Context

---@class livery.Feature : livery.Class, livery.Feature.opts
---@field New fun(self: self, opts: livery.Feature.opts): self
local Feature = classModule.Define("Feature")
function Feature:Init(opts)
  self.id = opts.id
  self.description = opts.description
  self.default = opts.default
  self.constraint = opts.constraint
  self.applicant = opts.applicant
  self.context = opts.context
end

-- Formats a colorscheme id to fit vim's global namespace
-- standards.
function format_colorscheme_id(id, feature)
  return ("%s_%s"):format(id, feature)
end

-- Returns the value configured for this instance, either
-- from self.default or vim globals.
---@return any
function Feature:get_config_value()
  local value = vim.g[format_colorscheme_id(self.context.name, self.id)]
  if value == nil then value = self.default end
  return value
end

-- Apply the feature to the passed writer, if value is not
-- passed it defaults to the configuration.
---@param writer livery.Writer
---@param value any?
function Feature:apply(writer, value)
  value = value or self:get_config_value()
  if not self.constraint:validate(value) then
    vim.notify(
      ("livery (%s) feature error: Recieved invalid value, expected %s got %s"):format(
        self.context.name, 
        self.constraint:explain_expected(),
        vim.inspect(value)
      )
    , vim.log.levels.WARN)
    return
  end

  local success, err = pcall(self.applicant, writer, value)
  if success then return end

  vim.notify(
    ("livery (%s) feature error: Failed to execute applicant function. Applicant error: %s"):format(
      self.context.name, err
    )
  , vim.log.levels.WARN)
end

return Feature
