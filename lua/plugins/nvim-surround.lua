return {
  {
    "kylechui/nvim-surround",
    version = "^4.0.0", -- Use for stability; omit to use `main` branch for the latest features
    event = "VeryLazy",
    config = function()
      require("nvim-surround").setup({
        surrounds = {
          ["T"] = {
            add = function()
              -- Get the indentation of the first line of the visual selection
              local start_line = vim.fn.line("'<")
              local indent = vim.fn.getline(start_line):match("^%s*") or ""

              return {
                { indent .. "'''" },
                { indent .. "'''" },
              }
            end
          },
        },
      })
    end,
  }
}
