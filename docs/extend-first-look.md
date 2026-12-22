# Extend your First Look

In this tutorial you will extend the scheme you wrote in the the [last tutorial](first-look.md) by learning about other writer methods, and creating features. Feature are in short user options for your colorscheme. The exercise should take about 10 minutes, and only requires the code from the previous exercise, Neovim and that you have livery installed and available in your path.

## Extend your first Capture Field

Learn how to add new information to a capture group, without overriding all the data.


### The new writer methods

Livery only allows one write operation per capture field. For example `Normal.fg` is not allowed to be written to more then once. The scheme will still load, even if you write to a field more then once. But once you test your scheme with the debugging diagnostics, it will whine at you until you fix it. For instance, take the below as situation **A**. 

```lua
scheme.static:set("Normal", { fg = "#ffffff" })
scheme.static:set("Normal", { fg = "#ffaaaa" }) 
-- !!! NOOOOOOOOOO, how long has this been going on for <:(
```

The writer methods that have been showcased so far are `:map()` and `:set()`. Both of these override the entirety of the capture/s that they effect. That means that not only is the above not permitted, as is the below that we will call situation **B**.

```lua
scheme.static:set("Normal", { fg = "#ffffff" })
scheme.static:set("Normal", { underline = true })
-- !!!! NOOOOOO even though they don't write the same fields
-- ... set will override fg to be undefined. <<:(
```

But not to worry, `:map()` and `:set()` have their twin operations that doesn't override the entire capture. This solves situation **B**, while situation **A** still isn't permitted. The methods are called `:overlay()` and `:patch()` and correspond to relative override operation `:map()` and `:set()`.


### Doing the extending

Lets make your schemes text italic by patching the Normal capture that you assigned a mint foreground to in the last exercise. And lets do it from the cmdline, so make sure your scheme file is sourced, and the scheme instance is defined in the global scope.

```vim
:lua scheme.static:patch("Normal", { italic = true })
:lua scheme:load() -- reload to view the change
```

After running this your text should be mint green, and in wonky italic.


## Create your first Scheme Feature

Now that you know how to extend a capture group, you can get to learn about features. Open the file that you have your scheme defined in, and you can continue from there.
### Create the Feature

Now the first step to creating a feature option. Is to actually create it. And that you can do via the `features` sub interface. The `:add()` method constructs and adds a new feature to the scheme. Take notice of the id, as we will use that later. 


```lua
scheme.features:add({
    id = "my_option",
    description = "Adds mustard numbers.",

    default = false,                                    -- when no user value is set.
    constaint = liv.constraints.undocumented_boolean(), -- value needs to match this constraint.

    -- this code will run once you :load() the scheme. 
    --  * writer - the thing you write your changes to. `scheme.static` is a
    --  writer in of itself, so the same methods are valid here.
    --  * value - the option that either comes from the user, or the default
    --  defined value of the feature.
    applicant = function(writer, value) 
         -- Mmm, mustard... or grey. Whatever the user likes.
        writer:set("Number", { fg = value and "#e1ad01" or "#ececec" })
    end
})
```

### Test, set and apply

Now when you have defined your feature you can test it out. Do the following command in your cmdline to print out metadata about it.

```vim
:lua= scheme.features:get("my_option").description ---> *your description*
:lua= scheme.features:get("my_option").default ---> false
```

The feature is already registered to the scheme so all you have to do to apply it is to load the scheme.

```vim
:lua scheme:load()
```

But now the numbers aren't mustard <:( But we can change that, in the same way any user or your colorscheme would do. Remember that the scheme name is "scheme" and our feature is called "my_option".
```vim
:set scheme_my_option=1
:lua scheme:load()
```

Now you should have the mustard numbers.
