vim.opt.rtp:prepend(".")                 -- livery                 
vim.opt.rtp:prepend("deps/mini.test")    -- mini.test
MiniTest = require("mini.test")
MiniTest.setup()
