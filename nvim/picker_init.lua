vim.opt.laststatus = 0
vim.opt.shortmess:append("F")

local search_dir = vim.env.DIFF_REVIEW_SEARCH_DIR or "."
local picker_depth = vim.env.DIFF_REVIEW_PICKER_DEPTH or "5"
local sel_file = vim.env.DIFF_REVIEW_SELECTION_FILE

local buf = vim.api.nvim_get_current_buf()
vim.bo[buf].buftype = "nofile"
vim.bo[buf].modifiable = true
vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "Searching..." })

local repos = {}
local search_done = false

vim.fn.jobstart(
  { "find", search_dir, "-maxdepth", picker_depth, "-name", ".git" },
  {
    on_stdout = function(_, data)
      for _, line in ipairs(data) do
        if line ~= "" then
          table.insert(repos, (line:gsub("/.git$", "")))
        end
      end
    end,
    on_exit = function()
      vim.schedule(function()
        search_done = true
        if #repos == 0 then
          vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "diff-review: no git repos found" })
        else
          table.sort(repos)
          vim.api.nvim_buf_set_lines(buf, 0, -1, false, repos)
          vim.api.nvim_win_set_cursor(0, { 1, 0 })
        end
        vim.bo[buf].modifiable = false
        vim.bo[buf].readonly = true
      end)
    end,
  }
)

vim.keymap.set("n", "<CR>", function()
  if not search_done or #repos == 0 then return end
  local line = vim.api.nvim_get_current_line()
  if line == "" then return end
  if sel_file ~= nil and sel_file ~= "" then
    local fh = io.open(sel_file, "w")
    if fh then
      fh:write(line)
      fh:close()
    end
  end
  vim.cmd("qa!")
end, { buffer = buf, silent = true })

vim.keymap.set("n", "q", function()
  vim.cmd("qa!")
end, { buffer = buf, silent = true })
