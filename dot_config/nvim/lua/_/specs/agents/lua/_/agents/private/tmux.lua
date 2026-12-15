-- Finds a CLI agent in a sibling pane of this tmux window and sends it a prompt.
local M = {}

local MAX_HOPS = 10

local function run(cmd, opts)
  return vim.system(cmd, vim.tbl_extend('force', { text = true }, opts or {})):wait()
end

-- Sibling panes of this window as { [pane_pid] = pane_id }, minus our own.
-- `-t` pins the window to ours. Without it, tmux uses the one the client views.
local function sibling_panes()
  local own = vim.env.TMUX_PANE
  local cmd = { 'tmux', 'list-panes', '-F', '#{pane_id} #{pane_pid}' }
  if own then
    vim.list_extend(cmd, { '-t', own })
  end
  local result = run(cmd)
  if result.code ~= 0 then
    return nil
  end
  local panes = {}
  for id, pid in result.stdout:gmatch('(%S+) (%d+)') do
    if id ~= own then
      panes[pid] = id
    end
  end
  return panes
end

-- Walks up from `pid`, which counts itself, to a pane's root process.
-- The pid itself counts for panes started as `split-window <cmd>`.
local function pane_of(pid, panes)
  for _ = 1, MAX_HOPS do
    if panes[pid] then
      return panes[pid]
    end
    pid = vim.trim(run({ 'ps', '-p', pid, '-o', 'ppid=' }).stdout or '')
    if pid == '' or pid == '1' then
      return nil
    end
  end
end

-- Returns pane id and agent name for the first agent found, in list order.
-- `pgrep -x` matches the process name. `pane_current_command` is no use here,
-- because agents often show as "node".
function M.find(agents)
  if vim.fn.executable('tmux') == 0 then
    return nil, 'tmux not found'
  end
  local panes = sibling_panes()
  if not panes then
    return nil, 'not inside tmux'
  end
  for _, name in ipairs(agents) do
    local result = run({ 'pgrep', '-x', name })
    for pid in (result.stdout or ''):gmatch('%d+') do
      local pane = pane_of(pid, panes)
      if pane then
        return pane, name
      end
    end
  end
  return nil, string.format('no agent (%s) found in a sibling pane of this tmux window', table.concat(agents, ' '))
end

-- Pastes `prompt` into the agent's pane and presses Enter.
-- Returns true, or nil and an error message.
function M.send(agents, prompt)
  local pane, err = M.find(agents)
  if not pane then
    return nil, err
  end
  -- Trailing newlines go, so the submit does not add a blank line.
  prompt = prompt:gsub('\n+$', '')
  -- A named buffer keeps concurrent sends from racing on tmux's buffer stack.
  local buffer = string.format('nvim-agent-%d-%d', vim.uv.os_getpid(), vim.uv.hrtime())
  local steps = {
    { cmd = { 'tmux', 'load-buffer', '-b', buffer, '-' }, stdin = prompt },
    -- -p: bracketed paste, so newlines stay literal and do not submit.
    -- -r: keep real newlines. -d: delete the buffer after pasting.
    { cmd = { 'tmux', 'paste-buffer', '-d', '-p', '-r', '-b', buffer, '-t', pane } },
    -- Enter goes outside the paste, to submit.
    { cmd = { 'tmux', 'send-keys', '-t', pane, 'Enter' } },
  }
  for _, step in ipairs(steps) do
    local result = run(step.cmd, { stdin = step.stdin })
    if result.code ~= 0 then
      return nil, vim.trim(result.stderr or '') ~= '' and vim.trim(result.stderr) or 'tmux failed'
    end
  end
  return true
end

return M
