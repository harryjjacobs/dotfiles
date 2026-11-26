# dotfiles

My terminal setup for Rust, C++ and Python:

- **Neovim**, set up like an IDE: language servers, completion, Copilot, a file tree, side-by-side git diffs and a
  debugger.
- **`dev`**, a command that opens any project's dev container with this same setup inside.
- **Shell aliases**, used in the shell and in nvim.

## Requirements

- Linux on x86-64 or ARM64, with `bash`, `curl` and `tar`.
- Docker, for `dev`.
- A Nerd Font in the terminal, for icons. The install adds JetBrainsMono Nerd Font. Select it in your terminal.

## Install

```bash
git clone https://github.com/harryjjacobs/dotfiles ~/dotfiles
~/dotfiles/install.sh
```

Then make sure `~/.local/bin` is on `PATH`, and run `copilot` once to log in. nvim uses the same login.

The install puts fixed versions of nvim, lazygit, the Copilot CLI and tree-sitter in `~/.local`, links the configs, and
downloads plugins, language servers and parsers. If you already have your own `~/.config/nvim`, `~/.bash_aliases` or
one of those tools in `~/.local/bin`, it is renamed to `<name>.bak-<date>` before the link replaces it. Run the install
again at any time. It only does what's missing.

## Dev containers

From anywhere inside a project with a `.devcontainer/` folder:

```bash
dev               # shell
dev nvim          # nvim
dev copilot       # Copilot CLI
dev --rebuild     # recreate the container, e.g. after changing the devcontainer config
```

`dev` starts the container if it isn't running and sets it up the first time. Inside the container:

- This repo is mounted, so config changes apply to every container straight away.
- Copilot uses your host login and sessions. Any container opened with `dev` can read your Copilot token.
- Tools and plugins live in a Docker volume per project, so a rebuild doesn't download them again.

Containers started another way, such as by VS Code, don't have these mounts. `dev` tells you. Run `dev --rebuild`
to fix it.

## Using nvim

### Keys

Leader is Space. Press it and wait to see every key.

| Keys | Action |
| --- | --- |
| `Ctrl-p`, `<leader>sf` | Find file |
| `<leader>sg` | Search text in all files |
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

### Reviewing agent changes

Run the agent in another terminal pane. Open files reload when it changes them. Press `<leader>gd` to see its changes
side by side. Stage the ones you accept. The next review shows only what's new.

### Sessions

Starting `nvim` with no files reopens what was open last time in that folder. `:restart` (or `ZR`) restarts nvim and
keeps the session.

### Per-project settings

Put settings for one project in `.nvim.lua` at its root. nvim asks you to approve the file once with `:trust`. For
example, to have rust-analyzer build with all features:

```lua
vim.lsp.config('rust_analyzer', { settings = { ['rust-analyzer'] = { cargo = { features = 'all' } } } })
```

### Shell commands

`:!cmd` runs a shell command and can use the aliases in `shell/bash_aliases`.

## Updating

- Plugins: `:lua vim.pack.update()`, then commit `nvim/nvim-pack-lock.json`.
- Tools: change the version and checksum in `install.sh`, then run it.
