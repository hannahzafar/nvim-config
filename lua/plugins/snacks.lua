-- Adds a marker to file pickers when a file has unsaved changes in an open buffer.
-- Paths are resolved with fs_realpath because HPC paths often alias (e.g. /discover -> /gpfsm/dnb33)
local function unsaved_marker()
  return {
    col = 0,
    virt_text = { { "[+]", "NeoTreeModified" }, { " " } },
    virt_text_pos = "right_align",
    hl_mode = "combine",
  }
end

local function unsaved_buffer_format(item, picker)
  local ret = Snacks.picker.format.buffer(item, picker)
  if item.buf and vim.bo[item.buf].modified then
    table.insert(ret, unsaved_marker())
  end
  return ret
end

local function unsaved_file_format(item, picker)
  local ret = Snacks.picker.format.file(item, picker)
  if item.file and not item.dir then
    local path = item.file
    if not vim.startswith(path, "/") then
      path = vim.fs.joinpath(picker:cwd(), path)
    end
    path = vim.uv.fs_realpath(path) or path
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
      local name = vim.bo[buf].modified and vim.api.nvim_buf_get_name(buf) or ""
      if name ~= "" and (vim.uv.fs_realpath(name) or name) == path then
        table.insert(ret, unsaved_marker())
        break
      end
    end
  end
  return ret
end

return {
  {
  "folke/snacks.nvim",
    dependencies = {"folke/persistence.nvim", -- needed for session restore (separate from project management)
    event = "BufReadPre", -- Starts saving sessions as soon as you open any real file
    init = function()
      -- Remove "terminal" and "blank" from sessionoptions so Neovim doesn't try to restore dead UIs
      vim.opt.sessionoptions = {
        "buffers",
        "curdir",
        "tabpages",
        "winsize",
        "help",
        "globals",
        "skiprtp",
        "folds",
      }
      -- Close Neo-tree and Snacks terminals right before persistence.nvim saves
      vim.api.nvim_create_autocmd("User", {
        pattern = "PersistenceSavePre",
        callback = function()
          pcall(vim.cmd, "Neotree close")
          for _, win in ipairs(vim.api.nvim_list_wins()) do
            local buf = vim.api.nvim_win_get_buf(win)
            if vim.bo[buf].filetype == "snacks_terminal" or vim.bo[buf].buftype == "terminal" then
              vim.api.nvim_win_close(win, true)
            end
          end
        end,
      })
    end,
    opts = {
      -- Saves to ~/.local/state/nvim/sessions/ by default
    need = 1, -- Minimum number of file buffers required to save a session
    },
  },
  priority = 1000,
  lazy = false,
  keys = {
    {"<leader>/",
      function() 	Snacks.picker.lines({ 
        matcher = {fuzzy = false },
        title = "Snacks picker",
        layout = {
          position = "bottom",     -- Anchors the popup near the bottom width = 0.6,             -- Takes up 60% of the screen width
          height = 10,             -- Only 10 lines tall maximum
          border = "rounded",
          box = "vertical",
        }
      })
      end,
      desc = "Snacks Buffer Exact Search" }, -- Substitute native forward search with Snacks lines picker
    { "<leader>>", function() Snacks.picker.resume() end, desc = "Snacks Resume Search" }, -- resume search
    -- { '<leader>bd', function() Snacks.bufdelete() end, desc = 'Buffer delete' },
    { '<leader>#', function() Snacks.picker.lines() end, desc = 'Snacks Buffer Fuzzy Search' },
    { '<leader>i', function() Snacks.notifier.show_history() end, desc = 'Notifications history' },
    { "<leader>d", function() vim.cmd("vsplit")
Snacks.dashboard() end, desc = "Open Dashboard vsplit" },
    { "<leader>D", function() vim.cmd("split")
Snacks.dashboard() end, desc = "Open Dashboard in hsplit" },

    -- Pickers (replaces the former Telescope search keys)
    { '<leader>sh', function() Snacks.picker.help() end, desc = 'Search Help' },
    { '<leader>sk', function() Snacks.picker.keymaps() end, desc = 'Search Keymaps' },
    { '<leader>sf', function() Snacks.picker.files() end, desc = 'Search Files' },
    { '<leader>ss', function() Snacks.picker.pickers() end, desc = 'Search Pickers' },
    { '<leader>sw', function() Snacks.picker.grep_word() end, desc = 'Search current word/selection' },
    { '<leader>sd', function() Snacks.picker.diagnostics() end, desc = 'Search Diagnostics' },
    { '<leader>sr', function() Snacks.picker.resume() end, desc = 'Search Resume' },
    { '<leader><leader>', function() Snacks.picker.buffers() end, desc = 'Find existing buffers' },
    { '<leader>s.', function() Snacks.picker.recent() end, desc = 'Search Recent Files' },
    { '<leader>sg', function()
        Snacks.picker.grep({ title = 'Grep in ' .. vim.fn.pathshorten(vim.fn.fnamemodify(vim.fn.getcwd(), ':~')) })
      end, desc = 'Live Grep in CWD' },
    { '<leader>sG', function() Snacks.picker.grep({ args = { '-l' } }) end, desc = 'Grep (files only)' },
    { '<leader>s/', function() Snacks.picker.grep_buffers() end, desc = 'Search in Open Files' },
    { '<leader>sn', function() Snacks.picker.files({ cwd = vim.fn.stdpath('config') }) end, desc = 'Search Neovim files' },
    { '<leader>sN', function() Snacks.picker.grep({ cwd = vim.fn.stdpath('config') }) end, desc = 'Search Neovim files with Grep' },
    { '<leader>sz', function() Snacks.picker.zoxide() end, desc = 'Search zoxide directories' },

    {'<leader>gb', function() Snacks.git.blame_line() end,  desc = 'Git [b]lame line' },
    {'<leader>gg', function()
        if vim.api.nvim_win_get_config(0).relative == "" then
          vim.g.lazygit_return_win = vim.api.nvim_get_current_win()
        end
        Snacks.lazygit()
      end,  desc = 'Lazygit' },
    -- { "<leader>gh", function() Snacks.lazygit.log_file() end, desc = "Lazygit Current File History" },
    -- { "<leader>gi", function() Snacks.lazygit.log() end, desc = "Lazygit Log" },
    {'<leader>gl', function() Snacks.picker.git_log_file() end,  desc = 'Git [l]og file' },
    {'<leader>gc', function() Snacks.picker.git_log() end, desc = 'Git [c]ommits' },
    {'<leader>gf', function() Snacks.picker.git_files() end, desc = 'Git [f]iles' },
    {'<leader>gm', function() Snacks.picker.git_status() end, desc = 'Git [m]odified files' },
    -- {'<leader>z', function() Snacks.zen() end,  desc = 'Zen mode' },
  },
  opts = {
    bigfile = { enabled = true },

    -- Replace alpha
    dashboard = {
      preset = {
        keys = {
          { icon = " ", key = "f", desc = "Find File", action = ":lua Snacks.dashboard.pick('files')" },
          { icon = " ", key = "n", desc = "New File", action = ":ene | startinsert" },
          { icon = " ", key = "g", desc = "Find Text", action = ":lua Snacks.dashboard.pick('live_grep')" },
          { icon = " ", key = "r", desc = "Recent Files", action = ":lua Snacks.dashboard.pick('oldfiles')" },
          { icon = " ", key = "p", desc = "Projects", action = ":NeovimProjectDiscover" },
          { icon = " ", key = "s", desc = "Restore CWD Session", section = "session" },
          -- { icon = "  ", key = "S", desc = "Restore Last Session", action = function() require("persistence").load({ last = true }) end },
          { icon = " ", key = "c", desc = "Config", action = ":lua Snacks.dashboard.pick('files', {cwd = vim.fn.stdpath('config')})" },
          { icon = "󰒲 ", key = "l", desc = "Lazy", action = ":Lazy" },
          { icon = " ", key = "q", desc = "Quit", action = ":qa" },
        },
      },

        sections = {
        { section = "header" },
        { icon = "", title = "Recent Files", section = "recent_files", indent = 2, padding = 1 },
        { icon = "", title = "Recent Projects", section = "projects", indent = 2, padding = 1 }, -- This is different from neovim projects plugin
        {
          icon = "",
          title = "Git Status",
          section = "terminal",
          enabled = function()
            return Snacks.git.get_root() ~= nil
          end,
          cmd = "git status --short --branch --renames",
          height = 4,
          padding = 1,
          ttl = 60,
          indent = 3,
        },
        { section = "keys", gap = 1, padding = 1 },
        { section = "startup" },
        },
      },
    -- Git blame line
    git = { enabled = true},
    -- Replace indent
    indent = { enabled = true },
    -- UI popups
    input = {
      enabled = true,
    },
    lazygit = {
      enabled = true,
      config = {
        quitOnTopLevelReturn = true,
        gui = {
          showCommandLog = false,
        },
        os = {
          editPreset = "",
          edit = [[nvim --server "$NVIM" --remote-expr "v:lua.require'config.lazygit'.open('{{filename}}', 1)"]],
          editAtLine = [[nvim --server "$NVIM" --remote-expr "v:lua.require'config.lazygit'.open('{{filename}}', {{line}})"]],
        },
      },
    },
    -- Replace nvim-notify
    notifier = {
      enabled = true,
      timeout = 3000,
      wo = {
        wrap = true,
        linebreak = true,
        breakindent = true,
      },
    },
    -- Picker for search
    picker = {
      enabled = true,
      sources = {
        buffers = {
          format = unsaved_buffer_format,
          -- win = {
          --   input = {
          --     keys = {
          --       ["dd"] = { "bufdelete", mode = "n" },
          --     },
          --   },
          --   },
        },
        files = { format = unsaved_file_format, },
        grep = { format = unsaved_file_format, },
        git_files = { format = unsaved_file_format },
        recent = { format = unsaved_file_format },
        win = { -- I don't recall what this is for
          input = { wo = {winbar = ""} },
          list = { wo = {winbar = ""} },
          preview = { wo = {winbar = ""} },
        },
      },
      win = {
        input = {
          keys = {
            -- ["dd"] = { "bufdelete", mode = "n" },
            ["s"] = { "edit_vsplit", mode = "n" },
            ["S"] = { "edit_split", mode = "n" },
          },
        },
      },
      list = { keys = {
        ["s"] = {"edit_vsplit", mode = "n"},
        ["S"] = {"edit_split" , mode = "n" },
        },
      },
    },
    quickfile = { enabled = true },
    zen = { enabled = false },
  },
  },
}
