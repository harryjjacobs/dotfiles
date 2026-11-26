# dotfiles

My development setup for Rust, C++ and Python.

- **Neovim**, with language servers, completion, a file tree, side-by-side git diffs and a debugger.
- **Copilot CLI and Claude Code**, run in their own terminal pane next to nvim.
- **`dev`**, a command that opens a project's dev container with this same setup inside.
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

If `~/.local/bin` didn't exist before, log out and back in so it is added to `PATH`.

Run `copilot` and `claude` once each to log in.

The install puts fixed versions of nvim, lazygit, the Copilot CLI and tree-sitter in `~/.local`. It adds Claude Code if
it's missing. It then links the configs and downloads plugins, language servers and parsers.

If you already have your own `~/.config/nvim`, `~/.bash_aliases` or one of those tools in `~/.local/bin`, it is renamed
to `<name>.bak-<date>` before the link replaces it. Run the install again at any time. It only does what's missing.

To remove everything it added and restore those files, run `~/dotfiles/uninstall.sh`. Add `--all` to also delete
nvim's plugins, language servers and sessions.

## Dev containers

From anywhere inside a project with a `.devcontainer/` directory:

```bash
dev               # shell
dev nvim          # nvim
dev copilot       # Copilot CLI
dev claude        # Claude Code
dev --rebuild     # recreate the container, e.g. after changing the devcontainer config
```

`dev` starts the container if it isn't running and sets it up the first time. Inside the container:

- This repo is mounted, so config changes apply to every container straight away.
- Copilot and Claude Code use your host logins and settings. Any container opened with `dev` can read those tokens. If
  the project mounts its own `~/.claude`, Claude uses that instead.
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
| `<leader>ab`, `<leader>as` | Add file, send selection to Claude |
| `<leader>aa`, `<leader>ad` | Accept, reject Claude's proposed edit |
| `<leader>gd` | Review changes, side by side |
| `<leader>gs` | Review staged changes |
| `<leader>gh`, `<leader>gH` | File history, repo history |
| `<leader>gg` | Lazygit |
| `]c`, `[c` | Next, previous change |
| `<leader>hs`, `<leader>hr`, `<leader>hp` | Stage, reset, preview hunk |
| `F5`, `F10`, `<leader>db` | Debug: continue, step over, breakpoint |
| `Ctrl-h/j/k/l` | Move between windows |

### Agents

Agents such as `claude` and `copilot` are not part of nvim. Run them in another terminal pane, in the same directory.
In a dev container, run them with `dev claude` or `dev copilot` so they work on the same files as `dev nvim`. Open
files reload in nvim when an agent changes them.

To connect Claude to nvim, start it with `claude --ide`, or run `/ide` once it's running. It must run in the same place
as nvim, both on the host or both in the same container. Claude then sees the open file and selection, and shows each
edit in nvim as a diff to accept or reject.

### Sessions

Starting `nvim` with no files reopens what was open last time in that directory. `:restart` (or `ZR`) restarts nvim and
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

To update plugins, run `:lua vim.pack.update()` and commit `nvim/nvim-pack-lock.json`.

To update a tool, change its version and checksum in `install.sh` and run it.

## Licence

MIT. Parts of the nvim config are based on [kickstart.nvim](https://github.com/nvim-lua/kickstart.nvim), also MIT.
