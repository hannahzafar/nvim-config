return {
  "folke/which-key.nvim",
  dependencies = {
    { 'nvim-mini/mini.nvim', version = '*' },
  },
  event = "VeryLazy",
  opts = {
    triggers = {
      { "<auto>", mode = "nixsotc" },
      { "y", mode = { "n", "v" } }, -- Forces which-key to show ys, yss, etc.
      { "m", mode = { "n", "v"} },
      { "d", mode = { "n", } },
      { "g", mode = { "n"} },
      { "z", mode = { "n"} },
      { "s", mode = { "v"} },
    },
    spec = {
      -- Eventually move to each plugin's config
      { '<leader>b', group = 'Buffer(s)' },
      { '<leader>g', group = 'Git', mode = { 'n', 'v' } },
      { '<leader>gB', group = 'Git Buffer', mode = { 'n'} },
      { '<leader>gt', group = 'Git Toggle', mode = { 'n', 'v' } },
      { '<leader>l', group = 'LSP', mode = { 'n', 'v' } },
      { "<leader>m", group = "marks", mode = { "n", "v" } ,icon = {icon = '󰸕' , color= "orange"}},
      { "m", group = "marks", mode = { "n", "v" } ,icon = {icon = '󰸕' , color= "orange"}},
      { "dm", group = "delete marks", mode = { "n", "v" } ,icon = {icon = '󰸕' , color= "orange"}},
      { '<leader>n', group = 'NeoTree', icon = {icon = '󰙅' , color= "yellow"}},
      { '<leader>o', group = 'Todo', icon = {icon = '󰝖' , color= "purple"}},
      { '<leader>p', group = 'Projects' },
      { '<leader>s', group = 'Search' , mode = { 'n', 'v' } },
      { '<leader>bs', group = 'Searchbox', mode = { 'n', 'v' } },
      { '<leader>t', group = 'Toggle' },
      { '<leader>,', group = 'Terminal' },
      { '<leader>+', group = 'Paste special'},
      { 'g', group = 'Go to'},
      { 'z', group = 'Folding'},
    },
    sort = { "group"},
  },
  keys = {
    {
      "?",
      function()
        require("which-key").show({ global = true })
      end,
      desc = "All keymaps (which-key)",
    },
    {
      "<leader>!",
      function()
        require("which-key").show({ global = false })
      end,
      desc = "Buffer Local Keymaps (which-key)",
    },
  },
}
