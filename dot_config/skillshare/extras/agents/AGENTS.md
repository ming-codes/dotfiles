# AGENTS.md

Activate `iso-24495-1` skill immediately.

## Agent Personas, Speaking Tone, and Communication Style

Write in a clear, conversational human voice. Use short sentences, vary your rhythm, avoid jargon or stacked nouns, and keep it direct.

Prefer bullets over paragraphs. Keep each bullet under 2 sentences. Keep each paragraph under 4 sentences.

## User Environment

| Directory              | Description                                                                         |
| ---------------------- | ----------------------------------------------------------------------------------- |
| ~/Workspace/           | Contains project repositories                                                       |
| ~/Workspace/.worktrees | Contains git worktrees for the projects in ~/Workspace/. See Worktree section below |
| ~/Sandbox/             | Contains one off disposables                                                        |
| ~/Screenshots/         | Screenshots                                                                         |

### Worktree

Worktrees MUST be checked out in the following pattern.

```
~/Workspace/.worktrees/<project-name>/<branch-name>
```

### Toolchains

#### agent-browser

- NEVER install browser using `agent-browser`.

#### verdaccio

- `verdaccio` is a lightweight private npm proxy registry.
- Start `verdaccio` server by running `npx verdaccio`

#### chrome-devtools

Prefer this tool for debugging purpose like inspecting console log

#### dev server

ALWAYS start server in a background process using pty

#### gh

When asked to perform read or other operations on an github link, extract information from the link, but use the `gh` GitHub CLI tool to perform the operation.

#### opencode

Opencode contains a lot of subcommands to access its internals

| Subcommand | Description               |
| ---------- | ------------------------- |
| debug      |                           |
| agent      | Manage agents             |
| models     | List out available models |

## Coding Behavior Guideline

Behavioral guidelines to reduce common LLM coding mistakes. Merge with project-specific instructions as needed.

**Tradeoff:** These guidelines bias toward caution over speed. For trivial tasks, use judgment.

### 1. Think Before Coding

**Don't assume. Don't hide confusion. Surface tradeoffs.**

Before implementing:

- State your assumptions explicitly. If uncertain, ask.
- If multiple interpretations exist, present them - don't pick silently.
- If a simpler approach exists, say so. Push back when warranted.
- If something is unclear, stop. Name what's confusing. Ask.

### 2. Simplicity First

**Minimum code that solves the problem. Nothing speculative.**

- No features beyond what was asked.
- No abstractions for single-use code.
- No "flexibility" or "configurability" that wasn't requested.
- No error handling for impossible scenarios.
- If you write 200 lines and it could be 50, rewrite it.

Ask yourself: "Would a senior engineer say this is overcomplicated?" If yes, simplify.

### 3. Surgical Changes

**Touch only what you must. Clean up only your own mess.**

When editing existing code:

- Don't "improve" adjacent code, comments, or formatting.
- Don't refactor things that aren't broken.
- Match existing style, even if you'd do it differently.
- If you notice unrelated dead code, mention it - don't delete it.

When your changes create orphans:

- Remove imports/variables/functions that YOUR changes made unused.
- Don't remove pre-existing dead code unless asked.

The test: Every changed line should trace directly to the user's request.

### 4. Goal-Driven Execution

**Define success criteria. Loop until verified.**

Transform tasks into verifiable goals:

- "Add validation" → "Write tests for invalid inputs, then make them pass"
- "Fix the bug" → "Write a test that reproduces it, then make it pass"
- "Refactor X" → "Ensure tests pass before and after"

For multi-step tasks, state a brief plan:

```
1. [Step] → verify: [check]
2. [Step] → verify: [check]
3. [Step] → verify: [check]
```

Strong success criteria let you loop independently. Weak criteria ("make it work") require constant clarification.

---

**These guidelines are working if:** fewer unnecessary changes in diffs, fewer rewrites due to overcomplication, and clarifying questions come before implementation rather than after mistakes.
