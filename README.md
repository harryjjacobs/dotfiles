# dotfiles

Neovim config and an install script for any Linux host or dev container.

## Install

```bash
git clone <this repo> ~/dotfiles && ~/dotfiles/install.sh
```

It installs pinned nvim, lazygit, the Copilot CLI and tree-sitter into `~/.local`, then links `~/.config/nvim` and
installs plugins, language servers and parsers. On the host it also installs a Nerd Font, the devcontainer CLI and
`dev`. Existing files are moved aside, not deleted. `~/.local/bin` must be on `PATH`.

After install, run `:Copilot auth` once in nvim, and `copilot` once in a shell to log in.

## Dev containers

Run `dev` from anywhere in a project that has a `.devcontainer/` folder:

```bash
dev               # shell in the container
dev nvim          # nvim in the container
dev copilot       # Copilot CLI in the container
dev --rebuild     # recreate the container
```

`dev` builds and starts the container if needed, and runs `install.sh` inside it the first time. It mounts:

- this repo at `/opt/dotfiles`, so edits here show up in every container at once.
- the host's `~/.copilot` and `~/.config/github-copilot`, so Copilot logins and sessions are shared and survive rebuilds.
  Every container opened with `dev` can read the Copilot token.
- a Docker volume per project for tools, plugins and nvim state, so rebuilds don't download them again.

A container created some other way (e.g. by VS Code) lacks the mounts; `dev` says so, and `dev --rebuild` fixes it.

## Shell aliases

`shell/bash_aliases` is linked to `~/.bash_aliases`, which Ubuntu's default `~/.bashrc` loads. nvim's `:!` commands
load it too.

## Project settings

- Python tools in the project's `.venv` take precedence over Mason's. If the venv has pyright, it is used instead of
  basedpyright.
- clangd finds `compile_commands.json` in `build/` by itself.
- Anything else goes in the project's `.nvim.lua`, approved once with `:trust`.

## Keys

Leader is Space. Press it and wait to see all keys.

| Keys | Action |
| --- | --- |
| `Ctrl-p`, `<leader>sf` | Find file |
| `<leader>sg` | Search text |
| `<leader><leader>` | Open buffers |
| `Shift-h`, `Shift-l` | Previous, next buffer (tabs at the top) |
| `<leader>bd`, `<leader>bo` | Close buffer (or middle-click its tab), close other buffers |
| `\`, `<leader>e` | File tree |
| `gd`, `grr`, `gri` | Definition, references, implementation |
| `K` | Hover docs |
| `grn`, `gra` | Rename, code action |
| `<leader>f` | Format (also runs on save) |
| `Tab` | Accept Copilot suggestion |
| `<leader>gd` | Review changes, side by side |
| `<leader>gs` | Review staged changes |
| `<leader>gh`, `<leader>gH` | File history, repo history |
| `<leader>gg` | Lazygit |
| `]c`, `[c` | Next, previous change |
| `<leader>hs`, `<leader>hr`, `<leader>hp` | Stage, reset, preview hunk |
| `F5`, `F10`, `<leader>db` | Debug: continue, step over, breakpoint |
| `Ctrl-h/j/k/l` | Move between windows |

Reviewing agent changes: open `<leader>gd`, stage what you accept. The next review then shows only new changes.

## Sessions

Starting `nvim` with no files reopens what was open last time in that folder. The session is saved on exit, without the
file tree and diff view. `:restart` (or `ZR`) restarts nvim and keeps the session.

## Updating plugins

`:lua vim.pack.update()`, then commit `nvim/nvim-pack-lock.json`.
