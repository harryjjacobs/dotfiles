# Agent instructions

Personal dotfiles: Neovim, tmux, and an install script. Used on any Linux host or dev container.

## Rules

- Keep it generic. No paths, names, or settings for a specific machine, employer, or project. Project settings go in that project's `.nvim.lua`.
- One plugin or area per file in `nvim/lua/plugins/`.
- Pin versions. Commit `nvim/lazy-lock.json` after plugin changes. Only use releases at least 7 days old.
- Never commit secrets, tokens, or downloaded binaries.
- `install.sh` must be safe to run more than once.

## Writing

Applies to everything: comments, docs, commit messages, and replies to the user.

- Plain English. Short words.
- Concise. State only what is needed. No filler, no repetition, no marketing tone.
- Comment only when the code can't show why.

## Testing

- Start nvim headless and check for errors: `nvim --headless "+Lazy! sync" +qa`.
- Open a Rust, C++, and Python file and confirm the language server attaches (`:checkhealth vim.lsp`).
