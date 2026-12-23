return {
  {
    "chentoast/marks.nvim",
    event = { "BufReadPost", "BufNewFile" }, -- Loads when opening a file, before you press 'm'
    opts = {
      mappings = {
        set = false,
      }
    },
    keys = {
      { "<leader>mt", ":MarksToggleSigns<CR>", desc = "[T]oggle mark signs" },
      { "<leader>ml", ":MarksListBuf<CR>", desc = "[L]ist marks in buffer" },
    },
  }
}
