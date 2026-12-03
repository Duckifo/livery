-- ========================= Livery =========================
-- livery is a framework for neovim that implements a
-- standard to built color schemes around. Livery is quite
-- quite heavy for a colorscheme framework. But it makes up
-- by being more user friendly towards both maintainers of
-- the colorscheme and users of it.
-- ==========================================================
-- * LICENSE: MIT
-- * EXTERNAL REPOSITORY: https://github.com/duckifo/livery
--
-- Framework documentation and description can be found on
-- the Github page. Happy colorscheming! :P


local livery = {}
local Scheme = require("livery.interface.scheme")

livery.term = require("livery.interface.custom-captures").terminal
livery.constraints = require("livery.internal.constraint") --TODO: split interface from implementaitions. 

-- Creates a new colorscheme instance for the framework
-- user. Options are instance local, and instances does not
-- (should not) effect each other.
--
---@param opts livery.Scheme.opts
function livery.package(opts)
  return Scheme:New(opts)
end

return livery
