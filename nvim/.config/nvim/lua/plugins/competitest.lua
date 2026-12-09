return {
  {
    "annalhq/competitest.nvim",
    dependencies = "MunifTanjim/nui.nvim",
    lazy = false,
    config = function()
      require("competitest").setup({
        testcases_use_single_file = true,
        run_without_testcases = true,
        remove_compiled_binary = true,
        filename_strategy = "url",
        git = {
          enabled = true,
        },
        workspace = { run_key = "<F5>" },
        compile_command = {
          cpp = { exec = "cpc", args = { "-Wall", "$(FABSPATH)", "-o", "$(FNOEXT)" } },
        },
      })
    end,
  },
}
