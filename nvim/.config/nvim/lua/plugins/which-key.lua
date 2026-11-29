return {
  "folke/which-key.nvim",
  opts = {
    spec = {
      { "<leader>;", icon = { icon = "󰙅", color = "cyan" } },
      { "<leader>K", desc = "Keyword Help", icon = { icon = "", color = "cyan" } },
      { "<leader>a", group = "Agent", icon = { icon = "󰚩", color = "purple" }, mode = { "n", "x" } },
      { "<leader>as", icon = { icon = "󰙴", color = "green" } },
    },
    icons = {
      rules = {
        { pattern = "overseer", icon = "", color = "green" },
      },
    },
  },
}
