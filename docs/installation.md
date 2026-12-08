---
---

# Framework Installation

The framework installation is all about how you can integrate livery into your colorscheme. It is up to personal preference, and livery does not require you to follow any standard. Thought this section includes tips and tricks.

## Multiple Files

It is recommended that the colorscheme is split into multiple files. This is because you need to be able to access the scheme instance to be able to interface with the colorscheme. For instance when using debugging tools.

Lets take colorscheme `scheme` as an example. One file will go at `colors/scheme.lua` and the other will go at `lua/scheme.lua`. The file in the lua folder is the one holding the actual scheme instance. While the colors folder file only loads the existing instance.

::: code-group
```lua{6-8} [lua/scheme.lua]
local liv = require("livery")
local scheme = liv.package({...})

...

-- Return the scheme at the end of the file so other files can
-- manage the instance. Like the colors/scheme.lua file.
return scheme
```

```lua [colors/scheme.lua]
require("scheme"):load() -- get the scheme instance, and load it.
```

:::

## Installation for Users

It is recommended that livery is installed as a separate dependency to your colorscheme with the users package manager.
```lua 
{
    "you/colorscheme",
    dependencies = { "duckifo/livery" }
} 
```





