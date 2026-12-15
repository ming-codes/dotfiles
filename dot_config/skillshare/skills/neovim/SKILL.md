---
name: neovim
description: Control the user's Neovim from the agent by Lua over RPC. Use when the user says "in Neovim" or "in Vim", asks to open a file or jump to a line in the editor, wants annotated code review or a guided walkthrough, or a prompt arrives with an "(Agent prompt via Neovim server …)" footer.
---

# neovim

Talk to the Neovim in a sibling tmux pane. Neovim publishes its server socket in the tmux pane option `@nvim_server`. No `ps`, no pid walking.

## Find the socket

```bash
sock=$(tmux list-panes -F '#{@nvim_server}' | grep -m1 .)
```

- This lists every pane in the current window. The first pane with `@nvim_server` set wins.
- Empty result means no Neovim was found. Tell the user. Do not guess a socket.
- A prompt footer `(Agent prompt via Neovim server <addr>)` carries the socket too. Use that if tmux has none.

## Run Lua in Neovim

```bash
code='require("_.agents.private.open")("src/main.lua", 42) return "opened"'
b64=$(printf '%s' "$code" | base64 | tr -d '\n')
nvim --headless --server "$sock" --remote-expr \
  "luaeval('(function() local f, e = loadstring(vim.base64.decode(_A)); if not f then error(e) end; return f() end)()', '$b64')"
```

- The code runs as a Lua chunk. Use `return` to get a value back.
- Base64 keeps quotes safe.
- Run the socket lookup and the call in one Bash command. Shell state does not persist.

## Helpers

All line numbers are 1-indexed.

| Task | Lua |
| --- | --- |
| Open a file, optional line | `require('_.agents.private.open')(path, line)` |
| Jump in the current buffer | `require('_.agents.private.jump')(line)` |
| Annotate below a line | `require('_.agents.private.annotate')(line, text, hl)` |
| Clear annotations | `require('_.agents').clear_marks()` |
| Next or previous mark | `require('_.agents').next_mark()` / `.previous_mark()` |

Highlight groups for `annotate`:

- `DiagnosticInfo`: notes (default).
- `DiagnosticWarn`: warnings.
- `DiagnosticError`: problems.
- `DiagnosticHint`: suggestions.

Annotations apply to the current buffer. Open the file first.

## When to use it

- The user says "in Neovim", or asks to show something in the editor.
- Annotated review: mark lines with issues.
- Walkthrough: open files and jump to lines as you explain.
- Search results: jump to the best match.

## Rules

- Clear old annotations before adding new ones.
- Tell the user they can move between marks with `[c` and `]c`.
- In a multi-file walkthrough, pause after each file. Wait for the user before the next.
- Clear annotations when the user is done reviewing.
- Do not use `--remote-send`. Keys break in insert mode.
- The call blocks until Neovim finishes the Lua. Keep chunks short.
