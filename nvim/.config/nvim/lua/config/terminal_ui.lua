local M = {}

-- Pick glyphs available in the terminal's Maple Mono Nerd Font.
local tools = {
  aider = { "󱍓", "Aider", "MiniIconsGreen" },
  amazon_q = { "", "Amazon Q", "MiniIconsOrange" },
  antigravity = { "󰊭", "Antigravity", "MiniIconsAzure" },
  claude = { "󰛄", "Claude Code", "MiniIconsOrange" },
  codex = { "󰞷", "Codex", "MiniIconsCyan" },
  copilot = { "", "Copilot", "MiniIconsGrey" },
  crush = { "󰇈", "Crush", "MiniIconsRed" },
  cursor = { "󰆧", "Cursor", "MiniIconsGrey" },
  gemini = { "󰫢", "Gemini", "MiniIconsPurple" },
  grok = { "󰰱", "Grok", "MiniIconsGrey" },
  opencode = { "󱃖", "OpenCode", "MiniIconsAzure" },
  pi = { "󰐀", "Pi", "MiniIconsYellow" },
  qwen = { "󰕠", "Qwen", "MiniIconsPurple" },
}

local function tool_style(name)
  return unpack(tools[name] or { "󰚩", name, "Special" })
end

function M.ai_title(name)
  local icon, label, hl = tool_style(name)
  return { { " " .. icon .. " ", hl }, { label .. " ", "FloatTitle" } }
end

function M.format_ai(item)
  local icon, label, hl = tool_style(item.tool.name)
  local row = { { icon .. " ", hl }, { label } }
  if item.session then
    local session = item.session
    local icons = require("sidekick.config").ui.icons
    local status = item.attached and "attached" or "started"
    local kind = item.external and "external_" or "terminal_"
    local backend = session.mux_backend or session.backend
    local detail = item.external and session.mux_session and (backend .. ":" .. session.mux_session) or backend
    row[#row + 1] = { "  " .. icons[kind .. status] .. " ", item.attached and "DiagnosticOk" or "Comment" }
    row[#row + 1] = { detail .. "  " .. vim.fn.fnamemodify(session.cwd, ":~"), "Comment" }
  end
  return row
end

return M
