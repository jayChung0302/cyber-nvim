-- mason: LSP server installer/manager
local mason = require("mason")
local mason_lspconfig = require("mason-lspconfig")
local lsp_util = require("lspconfig.util")

mason.setup()
mason_lspconfig.setup({
  ensure_installed = { "pyright" },
})

-- completion capabilities from nvim-cmp
local cmp = require("cmp")
local luasnip = require("luasnip")

local has_words_before = function()
  local line, col = unpack(vim.api.nvim_win_get_cursor(0))
  return col ~= 0 and vim.api.nvim_buf_get_lines(0, line - 1, line, true)[1]:sub(col, col):match("%s") == nil
end

cmp.setup({
  snippet = { expand = function(args) luasnip.lsp_expand(args.body) end },
  mapping = cmp.mapping.preset.insert({
    ["<CR>"] = cmp.mapping(function(fallback)
      if cmp.visible() then
        cmp.confirm({ select = true })
      else
        fallback() -- insert newline with indent
      end
    end),
    -- <C-Space> is often intercepted on macOS/terminals; add <C-@> as alias.
    ["<C-Space>"] = cmp.mapping.complete(),
    ["<C-@>"] = cmp.mapping.complete(),
    -- Tab for cycling through completions
    ["<Tab>"] = cmp.mapping(function(fallback)
      if cmp.visible() then
        cmp.select_next_item()
      elseif luasnip.expand_or_jumpable() then
        luasnip.expand_or_jump()
      elseif has_words_before() then
        cmp.complete()
      else
        fallback()
      end
    end, { "i", "s" }),
    ["<S-Tab>"] = cmp.mapping(function(fallback)
      if cmp.visible() then
        cmp.select_prev_item()
      elseif luasnip.jumpable(-1) then
        luasnip.jump(-1)
      else
        fallback()
      end
    end, { "i", "s" }),
    -- Scroll documentation
    ["<C-b>"] = cmp.mapping.scroll_docs(-4),
    ["<C-f>"] = cmp.mapping.scroll_docs(4),
    ["<C-e>"] = cmp.mapping.abort(),
  }),
  sources = cmp.config.sources({
    { name = "nvim_lsp", priority = 100 },
    { name = "luasnip", priority = 50 },
  }, {
    { name = "buffer", priority = 10 },
  }),
  completion = {
    completeopt = "menu,menuone,noinsert",
  },
})

local capabilities = require("cmp_nvim_lsp").default_capabilities()

-- Global diagnostic display (virtual text + signs)
vim.diagnostic.config({
  virtual_text = true,
  signs = true,
  underline = true,
  update_in_insert = false,
  severity_sort = true,
})
vim.diagnostic.enable()

local root_markers = {
  "pyrightconfig.json",
  "pyproject.toml",
  "setup.py",
  "setup.cfg",
  "Pipfile",
  "requirements.txt",
  ".git",
}

local function get_python_path(root_dir)
  root_dir = root_dir or vim.loop.cwd()
  local venv = lsp_util.path.join(root_dir, ".venv", "bin", "python")
  if vim.fn.filereadable(venv) == 1 then
    return venv
  end
  local py3 = vim.fn.exepath("python3")
  if py3 ~= "" then return py3 end
  return "python"
end

local function pyright_cmd()
  local mason_bin = vim.fn.stdpath("data") .. "/mason/bin/pyright-langserver"
  if vim.fn.executable(mason_bin) == 1 then
    return { mason_bin, "--stdio" }
  end
  return { "pyright-langserver", "--stdio" }
end

local function pyright_root_dir(fname)
  return lsp_util.root_pattern(unpack(root_markers))(fname)
    or lsp_util.find_git_ancestor(fname)
    or vim.loop.cwd()
end

-- Setup pyright via lspconfig
require("lspconfig").pyright.setup({
  cmd = pyright_cmd(),
  capabilities = capabilities,
  root_dir = pyright_root_dir,
  settings = {
    python = {
      analysis = {
        typeCheckingMode = "basic",
        autoSearchPaths = true,
        useLibraryCodeForTypes = true,
        diagnosticMode = "workspace",
      },
    },
  },
  on_init = function(client)
    local root = client.config.root_dir or vim.loop.cwd()
    client.config.settings.python.pythonPath = get_python_path(root)
  end,
})

-- LSP keymaps on attach
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ev)
    local opts = { buffer = ev.buf }
    local map = vim.keymap.set
    map("n", "gd", vim.lsp.buf.definition, opts)
    map("n", "gr", vim.lsp.buf.references, opts)
    map("n", "K", vim.lsp.buf.hover, opts)
    map("n", "<leader>rn", vim.lsp.buf.rename, opts)
    map("n", "<leader>ca", vim.lsp.buf.code_action, opts)
  end,
})
