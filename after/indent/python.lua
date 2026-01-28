-- use treesitter indentation (new API for nvim-treesitter 1.x)
vim.opt_local.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
vim.opt_local.indentkeys = "!^F,o,O,<:>,0),0],0},=elif,=except"
