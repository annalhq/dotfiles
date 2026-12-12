vim.keymap.set("n", "<leader>cg", "<cmd>CompetiGit<cr>", {
  desc = "CompetiTest Git UI",
})

local function term_buf_dir()
  local dir = vim.fn.expand("%:p:h")
  if dir == "" or vim.fn.isdirectory(dir) == 0 then
---@diagnostic disable-next-line: cast-local-type
    dir = vim.uv.cwd()
  end
  Snacks.terminal(nil, { cwd = dir })
end
vim.keymap.set("n", "<c-/>", term_buf_dir, { desc = "Terminal (Buffer Dir)" })
vim.keymap.set("n", "<c-_>", term_buf_dir, { desc = "which_key_ignore" })
