local terminal_float = require("config.terminal_float")

local function select_ai_cli()
  require("sidekick.cli").select({ filter = { installed = true } })
end

local function toggle_ai_cli()
  local latest
  for _, terminal in pairs(require("sidekick.cli.terminal").sessions()) do
    if terminal:is_running() and (not latest or terminal.atime > latest.atime) then
      latest = terminal
    end
  end

  if latest then
    require("sidekick.cli").toggle({ filter = { session = latest.id } })
  else
    select_ai_cli()
  end
end

local function cycle_ai_cli()
  local sessions = vim.tbl_filter(function(terminal)
    return terminal:is_running()
  end, require("sidekick.cli.terminal").sessions())
  if #sessions == 0 then
    select_ai_cli()
    return
  end

  -- Keep the cycle stable as switching updates the last-focused timestamp.
  table.sort(sessions, function(a, b)
    return a.ctime < b.ctime
  end)
  local current = 1
  for index, terminal in ipairs(sessions) do
    if terminal:is_focused() then
      current = index
      break
    end
    if terminal.atime > sessions[current].atime then
      current = index
    end
  end

  local next_terminal = sessions[current % #sessions + 1]
  local tab = vim.api.nvim_get_current_tabpage()
  next_terminal:focus()
  for _, terminal in ipairs(sessions) do
    if terminal ~= next_terminal and terminal:is_open() and vim.api.nvim_win_get_tabpage(terminal.win) == tab then
      terminal:hide()
    end
  end
end

return {
  "folke/sidekick.nvim",
  opts = {
    nes = { enabled = false },
    cli = {
      win = {
        layout = "float",
        float = { width = terminal_float.scale, height = terminal_float.scale, border = "rounded" },
        config = function(terminal)
          terminal.opts.float.title = require("config.terminal_ui").ai_title(terminal.tool.name)
          vim.api.nvim_create_autocmd("WinEnter", {
            group = terminal.group,
            callback = function()
              if not terminal:is_float() or not terminal:is_focused() then return end
              local tab = vim.api.nvim_get_current_tabpage()
              for _, shell in pairs(Snacks.terminal.list()) do
                if not shell.cmd and shell:valid() and shell:is_floating() and vim.api.nvim_win_get_tabpage(shell.win) == tab then
                  shell:hide()
                end
              end
            end,
          })
          vim.api.nvim_create_autocmd("VimResized", {
            group = terminal.group,
            callback = function()
              if terminal:is_open() then
                vim.api.nvim_win_set_config(terminal.win, terminal_float.geometry())
              end
            end,
          })
        end,
      },
    },
  },
  keys = {
    { "<leader>as", select_ai_cli, desc = "Select AI CLI" },
    { "<A-a>", select_ai_cli, desc = "Select AI CLI" },
    { "<C-.>", toggle_ai_cli, mode = { "n", "t" }, desc = "Toggle AI CLI" },
    { "<C-;>", cycle_ai_cli, mode = { "n", "t" }, desc = "Next Agent" },
    {
      "<leader>af",
      function()
        require("sidekick.cli").send({ msg = "{file}" })
      end,
      desc = "Send Current File to AI",
    },
    {
      "<leader>av",
      function()
        require("sidekick.cli").send({ msg = "{selection}" })
      end,
      mode = "x",
      desc = "Send Selected Code to AI",
    },
  },
}
