local M = {}

-- Publishes this Neovim's server address as the @nvim_server option of its
-- tmux pane, so an agent can find it with `tmux list-panes -F '#{@nvim_server}'`.
local function publish_server()
  local pane = vim.env.TMUX_PANE
  if not pane or vim.v.servername == '' then
    return
  end
  vim.system({ 'tmux', 'set-option', '-p', '-t', pane, '@nvim_server', vim.v.servername }):wait()
  vim.api.nvim_create_autocmd('VimLeavePre', {
    group = vim.api.nvim_create_augroup('agents_publish_server', { clear = true }),
    callback = function()
      vim.system({ 'tmux', 'set-option', '-p', '-u', '-t', pane, '@nvim_server' }):wait()
    end,
  })
end

function M.setup(opts)
  require('_.agents.private').set_agents((opts or {}).agents)
  publish_server()
end

-- Opens the prompt window. In visual mode, the selection becomes the context.
function M.prompt()
  local opts = { range = 0 }
  if vim.fn.mode():match('[vV\22]') then
    vim.cmd('normal! \27')
    opts = { range = 2, line1 = vim.fn.getpos("'<")[2], line2 = vim.fn.getpos("'>")[2] }
  end
  require('_.agents.private').prompt(opts)
end

function M.next_mark()
  require('_.agents.next_mark')()
end

function M.previous_mark()
  require('_.agents.previous_mark')()
end

function M.clear_marks()
  require('_.agents.clear_marks')()
end

return M
