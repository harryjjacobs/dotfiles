# dotfiles

Neovim config and an install script for any Linux host or dev container.

## Install

```bash
git clone <this repo> ~/dotfiles && ~/dotfiles/install.sh
```

It installs pinned nvim, lazygit, the Copilot CLI and tree-sitter into `~/.local`, a Nerd Font (not in containers),
then links `~/.config/nvim` and installs plugins, language servers and parsers. Existing files are moved aside, not
deleted. `~/.local/bin` must be on `PATH`.

Dev containers: pass this repo as the dotfiles repository (`devcontainer up --dotfiles-repository <url>`, or the VS Code
"Dotfiles: Repository" setting).

After install, run `:Copilot auth` once in nvim, and `copilot` once in a shell to log in.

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
| `\`, `<leader>e` | File tree |
| `gd`, `grr`, `gri` | Definition, references, implementation |
| `K` | Hover docs |
| `grn`, `gra` | Rename, code action |
| `<leader>f` | Format (also runs on save) |
| `Tab` | Accept Copilot suggestion |
| `<leader>gd` | Review changes, side by side |
| `<leader>gs` | Review staged changes |
| `<leader>gh`, `<leader>gH` | File history, repo history |
| `<leader>ge` | Changed files tree |
| `<leader>gg` | Lazygit |
| `]c`, `[c` | Next, previous change |
| `<leader>hs`, `<leader>hr`, `<leader>hp` | Stage, reset, preview hunk |
| `F5`, `F10`, `<leader>db` | Debug: continue, step over, breakpoint |
| `Ctrl-h/j/k/l` | Move between windows |

Reviewing agent changes: open `<leader>gd`, stage what you accept. The next review then shows only new changes.

## Updating plugins

`:lua vim.pack.update()`, then commit `nvim/nvim-pack-lock.json`.
