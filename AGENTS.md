# Agent instructions

Personal dotfiles with a Neovim config, an install script and a dev container launcher. Used on any Linux host or dev
container.

## Layout

- `install.sh` installs pinned tools with SHA-256 checks, links configs and installs plugins. It runs on the host and in
  containers.
- `uninstall.sh` removes what `install.sh` added and restores the files it moved aside.
- `shell/bash_aliases` is linked to `~/.bash_aliases`.
- `bin/dev` opens the current project's dev container with this repo mounted.
- `nvim/lua/config/` holds options, keymaps and autocommands.
- `nvim/lua/plugins/` has one file per area, loaded in the order listed in `init.lua`. A file can return
  `{ tools = {...} }` to have Mason install what it needs.

## Rules

- Keep it generic. No paths, names, or settings for a specific machine, employer, or project. Project settings go in
  that project's `.nvim.lua`.
- Plugins use `vim.pack`. Commit `nvim/nvim-pack-lock.json` after plugin changes.
- Pin tool versions in `install.sh` with their SHA-256. Only use releases at least 7 days old.
- Never commit secrets, tokens, or downloaded binaries.
- `install.sh` must be safe to run more than once.
- When `install.sh` installs or links something new, make `uninstall.sh` remove it.

## Writing

These apply to comments, docs, commit messages and replies to the user.

- Plain English.
- Short, simple sentences. Avoid semicolons and colons in prose.
- Concise. State only what is needed. No filler, no repetition, no marketing tone.
- Comment only when the code can't show why.

## Testing

- Run `./install.sh`. It must finish without errors.
- Open a Rust, C++ and Python file and confirm the language server attaches (`:checkhealth vim.lsp`).
