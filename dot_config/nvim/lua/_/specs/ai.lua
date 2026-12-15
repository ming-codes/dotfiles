--
-- This module bundles ai related plugins
--
return {
  {
    -- Local fork of wincent/shannon
    dir = "~/.config/nvim/lua/_/specs/agents",
    name = "agent",
    event = "VeryLazy",
    keys = {
      { "<leader>cc", function() require('_.agents').prompt() end,        desc = "Agent Chat", mode = { "n", "v" } },
      { "[c",         function() require('_.agents').previous_mark() end, desc = "Previous agent mark" },
      { "]c",         function() require('_.agents').next_mark() end,     desc = "Next agent mark" },
    },
    config = function()
      require('_.agents').setup({
        agents = { 'claude', 'claude-darwin-arm64', 'opencode' },
      })
    end,
  },
}
