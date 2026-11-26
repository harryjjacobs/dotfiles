# Agent instructions

Personal dotfiles: Neovim config, an install script and a dev container launcher. Used on any Linux host or dev container.

## Layout

- `install.sh`: pinned tools with SHA-256 checks, links, plugin install. Runs on the host and in containers.
- `shell/bash_aliases`: linked to `~/.bash_aliases`.
- `bin/dev`: opens the current project's dev container with this repo mounted.
- `nvim/lua/config/`: options, keymaps, autocommands.
- `nvim/lua/plugins/`: one file per area, loaded in the order listed in `init.lua`. A file returns `{ tools = {...} }`
  to have Mason install what it needs.

## Rules

- Keep it generic. No paths, names, or settings for a specific machine, employer, or project. Project settings go in that project's `.nvim.lua`.
- Plugins use `vim.pack`. Commit `nvim/nvim-pack-lock.json` after plugin changes.
- Pin tool versions in `install.sh` with their SHA-256. Only use releases at least 7 days old.
- Never commit secrets, tokens, or downloaded binaries.
- `install.sh` must be safe to run more than once.

## Writing

Applies to everything: comments, docs, commit messages, and replies to the user.

- Plain English. Short words.
- Short, simple sentences. No semicolons.
- Concise. State only what is needed. No filler, no repetition, no marketing tone.
- Comment only when the code can't show why.

## Testing

- Run `./install.sh`. It must finish without errors.
- Open a Rust, C++ and Python file and confirm the language server attaches (`:checkhealth vim.lsp`).
