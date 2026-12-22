# First Look at Livery

In this tutorial you'll write a tiny colorscheme, load it in Neovim and change it live. It takes about five minutes, and only requires Neovim and a package manager.

### Editor setup for exercise

To see the exercise actually work you need to install livery to Neovim. Use your package manager of choice, below I am showing the spec to do so with `folke/lazy.nvim`.

```lua
return { "duckifo/livery" }
```

## Apply first colors to Neovim

Open a new file in Neovim. The filetype should be set to lua for this to work. 
### Import livery
In the file you should import livery with `require("livery")`, if you have installed livery correctly, this will work.

```lua
local liv = require("livery")
```

### Create scheme instance

Now you can create your scheme instance. This is the object that will hold all of the information that will be loaded into Neovim. You create your instance via the `package()` function inside the livery module that you just imported. For this example the scheme instance should be a global variable, so that we can easily access it from the cmdline.
```lua
scheme = liv.package({
    -- Required context field that quickly describes the instance.
    context = {
        name = "scheme",     -- A unique name for the scheme
        background = "dark", -- The background colors that the scheme supports. ("dark" | "light" | "both")
    }
})
```

### Apply colors to scheme instance

When you have your colorscheme instance you can start to plan out your colors. Colors that never change go in static, and colors that depend on user options come later as features. Important to note that colors written to the colorscheme is not applied until you load it.
```lua
-- Map method maps capture groups to highlight definitions.
scheme.static:map({
    Normal = { fg = "#aaffaa" }, -- mint foreground
})
```

### Test and apply

Now to test it out. Firstly source the lua file with your scheme inside with `:source %`. Then you can access your scheme instance from the cmd line. To check that you got access you can run the following command.
```vim
:lua print(scheme.context.name) ---> "scheme"
```

When you have access to your scheme instance you can apply it to Neovim with the `load()` method. Text marked with the Normal capture should now be mint green.
```vim
:lua scheme:load()
```

### Changing something
A change to the scheme requires it to be reloaded for the change to come into effect.
```vim
:lua scheme.static:set("String", { fg = "#00ff00" })
:lua scheme:load()
```
