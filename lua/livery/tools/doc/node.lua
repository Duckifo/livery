local Class = require("livery.internal.class")
local builtin = require("dressing.select.builtin")



---@alias livery.Node.opts { id: string?, attr: table?, kind: string, parent: livery.ContainerNode? }

-- A node is a single component in the AST (abstract syntax
-- tree) of a document. It serves as either a container of
-- other nodes or a container of information.
---@class livery.Node : livery.Class
---
--- Identity used to capture this node from a parent node.
---@field id string?
---
--- Represents the content kind of the node, e.g. paragraph,
--- link, etc...
---@field kind string 
---
--- Attributes are passed evaluated by the formatter.
---@field attributes table?
---
---@field parent livery.ContainerNode?
---
---@field New fun(s: self, opts: livery.Node.opts): self
local Node = Class.Define("Node")
function Node:Init(opts)
  self.kind = opts.kind
  self.attributes = opts.attr
  self.id = opts.id
  self.parent = opts.parent
end

---@class livery.ContentNode : livery.Node
---
--- The content of the node is expected to match the content
--- described by the kind.
---@field content any

-- Represents section, list, and table with respective kind.
--
---@class livery.ContainerNode : livery.Node
---@field children livery.Node[]
local ContainerNode = Class.Define("ContainerNode", Node)
function ContainerNode:Init(opts)
  Node.Init(self, opts)
  self.children = {}
end

--- Options for affixing of container nodes.
---  * id - Will change the id of the passed node to that id
---
---@alias livery.ContainerNode.affixOpts { id: string? }

-- Appends the passed node element to the current container
-- node. Returns self.
--
---@param node livery.Node
---@param opts livery.ContainerNode.affixOpts?
---@return livery.Node The affixed node
function ContainerNode:prepend(node, opts)
  node.id = (opts or {}).id or node.id
  node.parent = self
  table.insert(self.children,1,node)
  return self
end

-- Appends the passed node element to the current container
-- node. Returns self.
--
---@param node livery.Node
---@param opts livery.ContainerNode.affixOpts?
---@return livery.Node The affixed node
function ContainerNode:append(node, opts)
  node.id = (opts or {}).id or node.id
  node.parent = self
  table.insert(self.children,node)
  return self
end

--- Finds a child node by id then returns it. If no child
--- node is found with the passed id, returns nil.
---
---@param id string
---@return livery.Node?
function ContainerNode:find(id)
for _, node in ipairs(self.children) do
  if node.id == id then return node end
end
end


--- Returns a list of all of the children that matches the
--- passed kind.
---
---@param kind string
---@return livery.Node[]
function ContainerNode:all_of_kind(kind)
local out = {}
for _, node in ipairs(self.children) do
  if node.kind == kind then out[#out+1] = node end
end
return out
end




-- § Extra functionality.




local M = {}


--- Inspects the passed node and generates a representative
--- string that is much more pleasing to inspect then with
--- vim.inspect().
---
---@param node livery.Node
---@return string
function M.inspect(node)
  local function inspect(node,indent)
    local name = node.kind:sub(1,1):upper() .. node.kind:sub(2)
    local padding = (" "):rep(indent*4)

    if Class.IsOf(ContainerNode, node) then
      local out = padding..name.."[\n"
      for _, subnode in ipairs(node.children) do
        out = out .. inspect(subnode,indent+1)
        out = out .. "\n"
      end
      out = out .. padding .. "]"
      return out
    else
      local fmt = name.."(%s)"
      return padding..fmt:format(vim.inspect(node.content))
    end
  end

  return inspect(node,0)
end




-- § Node definitions.




M.builtin = {}



--- A raw node holds text-data, but unlike paragraph raw
--- doesn't format it. The string should remain the same as
--- it was inputted for any formatter.
---
--- @param raw string
--- @param attr table?
--- @return livery.ContentNode
function M.builtin.raw(raw, attr)
  local node = Node:New({kind = "raw", attr = attr}) ---@as livery.ContentNode
  node.content = raw
  return node
end



--- A paragraph node holds text-data. The input is trimmed
--- from redundant white-spaces. To get formats like bold in
--- your paragraph you should use the `parsed` node.
---
--- @param source string
--- @param source string
--- @return livery.ContentNode
function M.builtin.paragraph(source, attr)
  -- Trim the white spaces.
  local trimmed = source:gsub("(%s+)", " ")
  if trimmed:sub(1,1):match("%s") then trimmed = trimmed:sub(2) end
  if trimmed:sub(#trimmed,#trimmed):match("%s") then trimmed = trimmed:sub(1,#trimmed-1) end

  local node = Node:New({kind = "paragraph", attr = attr}) ---@as livery.ContentNode
  node.content = trimmed
  return node
end


function M.builtin.section()
  local section = ContainerNode:New({kind = "section"})
  return section
end



--- A parsed node is a container node that will parse it's
--- input, to easily create |links|, *italics*, and
--- **bolds**. This is the nodekind that the feature
--- description gets, hence the similarities in syntax.
---
--- Further see [syntax documentation](https://github.com/TODO).
---
---@param source string
---@param attr table?
---@return livery.ContainerNode
function M.builtin.parsed(source, attr) end


return M
