return {
  {
    "linux-cultist/venv-selector.nvim",
    opts = {
      options = {
        -- Keep the selected interpreter in the editor, independent of the shell.
        activate_venv_in_terminal = false,
        set_environment_variables = false,
      },
    },
    config = function(_, opts)
      -- The pinned version clears inherited variables on deactivation even with the option disabled.
      local venv = require("venv-selector.venv")
      local unset_env_variables = venv.unset_env_variables
      venv.unset_env_variables = function()
        if require("venv-selector.config").user_settings.options.set_environment_variables then
          unset_env_variables()
        end
      end

      require("venv-selector").setup(opts)
    end,
  },
}
