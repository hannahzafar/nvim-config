-- Opens files chosen in lazygit in the window that was active before lazygit opened
local M = {}

function M.open(file, line)
  local path = file
  if not vim.startswith(file, "/") then
    local root = Snacks.git.get_root() or vim.fn.getcwd()
    path = vim.fs.joinpath(root, file)
  end

  if not vim.uv.fs_stat(path) then
    vim.notify("lazygit open: file not found: " .. path, vim.log.levels.ERROR)
    return ""
  end

  for _, win in ipairs(vim.api.nvim_list_wins()) do
    local buf = vim.api.nvim_win_get_buf(win)
    if vim.api.nvim_win_get_config(win).relative ~= "" and vim.bo[buf].buftype == "terminal" then
      pcall(vim.api.nvim_win_hide, win)
    end
  end

  local target = vim.g.lazygit_return_win
  if target and vim.api.nvim_win_is_valid(target) then
    vim.api.nvim_set_current_win(target)
  end

  vim.cmd.edit(vim.fn.fnameescape(path))
  if line and line > 1 then
    vim.api.nvim_win_set_cursor(0, { line, 0 })
  end
  return ""
end

return M
