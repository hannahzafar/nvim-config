return {
  "nvim-neo-tree/neo-tree.nvim",
  branch = "v3.x",
  dependencies = {
    "nvim-lua/plenary.nvim",
    "nvim-tree/nvim-web-devicons", -- not strictly required, but recommended
    "MunifTanjim/nui.nvim",
  },
  lazy = false, -- neo-tree will lazily load itself
  keys = {
    { '\\', ':Neotree reveal<CR>', desc = 'NeoTree reveal', silent = true },
    { '<leader>nf', ':Neotree float<CR>', desc = 'NeoTree Float window', silent = true },
  },
  filesystem = {
    follow_current_file = {
      enabled = true, -- This will find and focus the file in the active buffer every time
                    -- the current file is changed while the tree is open.
      leave_dirs_open = false, -- `false` closes auto expanded dirs, such as with `:Neotree reveal`
    },
  },
 -- },
  opts = {
    filesystem = {
      window = {
        mappings = {
          ['\\'] = 'close_window',
        },
      },
    },
    window = {
      mappings = {
        -- Copy filename key
        ["y"] = function(state)
          local node = state.tree:get_node()
          local filename = node.name 
          vim.fn.setreg("+", filename)
          vim.notify("Copied filename: " .. filename)
        end,
        -- Copy relative path to file
        ["Y"] = {
          function(state)
            local node = state.tree:get_node()
            local path = vim.fn.fnamemodify(node:get_id(), ":.")
            vim.fn.setreg("+", path)
            vim.notify("Copied relative path: " .. path)
          end,
          desc = "Copy Relative Path",
        },
        -- Copy absolute path
        ["gy"] = {
          function(state)
            local node = state.tree:get_node()
            local path = node:get_id()
            vim.fn.setreg("+", path)
            vim.notify("Copied absolute path: " .. path)
          end,
          desc = "Copy Absolute Path",
        },
      }
    }
  },
}
