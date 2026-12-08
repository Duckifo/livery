# <center>Livery</center>


![image](.media/1665_Girl_with_a_Pearl_Earring_cropped.jpg)
---

Livery is an opinionated Neovim colorscheme development framework.

There are countless ways of writing a colorscheme. Neovim's base highlighting system provides a very open and minimal approach that can easily be extended, like in the case of this framework. But most colorschemes share the same structure and components. Livery defines most parts of the colorscheme structure, while providing the necessary tools.


### Not Just a Wrapper

Livery does not need to keep it minimal. As stated a minimal interface is great for extensibility, but it lacks convention. At its core livery operates on mutations, merges and builds. While this has more overhead than a hardcoded mapping, it also brings a lot of possibilities that work in favour of both the maintainer and colorscheme users. One pro of this system is that colorscheme mutations can be traced and analyzed back to the exact function call that created it. This is especially important when it comes to the feature system, where features might accidentally overlap to create unwanted results.

### Still Early in Development

Livery is not an established framework yet, neither is its code. I expect the core interface writer, feature and scheme to stay but names might still change before 1.0 While debugging tools and code outside of the core interface are more likely to change


## What You Get

 * **Features** - Lets users configure the scheme to their liking.
 * **Self documenting** - Livery can maintain a feature documentation help-page for the colorscheme. The documentation is generated from the context of the feature definitions. Description, accepted values and grouping are all descriptors.
  * **Structure rules** - Livery has rules for keeping a colorscheme maintainable, and warns you when you break them. Guidelines and reasoning behind them at [guidelines](#usage-guidelines).

## Installation
Livery is a separate plugin that your users install as a dependency of your colorscheme. Here is an example with lazy.nvim. As for framework integration with your colorscheme there is a [chapter](#framework-intergration) on it in the documentation.
```lua
{
    "you/colorscheme",
    dependencies = { 
        "duckifo/livery" 
    }
}
```

## First look 

A first look at the interface. It's fine if not everything makes sense yet; the documentation explains it
```lua
local liv = require("livery")
local scheme = liv.package({
    context = { 
        name = "minimal",
        background = "both",

        version = "0.0.0",
        authors = { "me" },
        website = "https://ex.foo/minimal",
        license = "MIT"
    }
})

scheme.static:map {
    Normal = { fg = "#ffffff", bg = "#000000" },
    -- ...
}

-- Register a feature that a user can change.
scheme.features:new {
    id = "italics",
    description = "Adds / removes italics from the scheme.",
    default = true,
    constraint = liv.constraints.undocumented_boolean()

    -- Applicant is scriptive.
    applicant = function(writer, value)
        writer:overlay {
            Number = { italic = value },
            String = { italic = value },
            Boolean = { italic = value },
            Special = { italic = value },
        }
    end
}
 

-- Builds and loads the colorscheme to neovim.
scheme:load()

return scheme
```

Then to change the feature option you can do the following.
```lua
vim.g.minimal_italics = false                   -- either
require("minimal"):configure({italics = false}) -- or

-- Reload the colorscheme to apply changes.
require("minimal"):load()
```


