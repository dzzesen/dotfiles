-- Minimal Neovim for reviewing changes: Neogit (all changes in one buffer)
-- and Diffview (side-by-side diffs per file). Plugins come from the built-in
-- vim.pack manager (Neovim 0.12+); `:lua vim.pack.update()` updates them.

vim.g.mapleader = " "
vim.g.maplocalleader = " "

vim.o.number = true
vim.o.signcolumn = "yes"
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.undofile = true
vim.o.scrolloff = 5
vim.o.clipboard = "unnamedplus"
vim.opt.diffopt:append({ "algorithm:histogram", "indent-heuristic" })

vim.pack.add({
  "https://github.com/nvim-lua/plenary.nvim",
  "https://github.com/sindrets/diffview.nvim",
  "https://github.com/NeogitOrg/neogit",
})

require("diffview").setup({
  enhanced_diff_hl = true,
  use_icons = false,
})

require("neogit").setup({
  integrations = { diffview = true },
})

-- Default branch from origin/HEAD, falling back to main.
local function base_branch()
  local ref = vim.fn.systemlist("git symbolic-ref --short refs/remotes/origin/HEAD")[1]
  if vim.v.shell_error == 0 and ref and ref ~= "" then
    return ref
  end
  return "main"
end

local map = vim.keymap.set
map("n", "<leader>gs", "<cmd>Neogit<cr>", { desc = "Git status (all changes in one buffer)" })
map("n", "<leader>gl", "<cmd>Neogit log<cr>", { desc = "Git log (Enter opens a commit)" })
map("n", "<leader>gd", "<cmd>DiffviewOpen<cr>", { desc = "Diff working tree vs HEAD" })
map("n", "<leader>gb", function()
  vim.cmd("DiffviewOpen " .. base_branch() .. "...HEAD")
end, { desc = "Diff branch vs default branch" })
map("n", "<leader>gh", "<cmd>DiffviewFileHistory<cr>", { desc = "Repository commit history" })
map("n", "<leader>gf", "<cmd>DiffviewFileHistory %<cr>", { desc = "Current file history" })
map("n", "<leader>gq", "<cmd>DiffviewClose<cr>", { desc = "Close diff view" })
