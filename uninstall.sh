#!/usr/bin/env bash
# Removes what install.sh added and puts back the files it moved aside.
# Usage: uninstall.sh [--all]    --all also deletes nvim's plugins, language servers, sessions and cache.
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OPT="${HOME}/.local/opt"
BIN="${HOME}/.local/bin"
STATE=/opt/dev-state
# Resolve before the ~/.local/opt link itself is removed.
OPT_REAL="$(readlink -f "${OPT}" 2>/dev/null || echo "${OPT}")"

all=false
if [[ "${1:-}" == --all ]]; then all=true; fi

# Removes $1 if it is a link into this repo, ~/.local/opt or the dev container state. Then restores its newest backup.
unlink_ours() {
  local path="$1" target
  [[ -L "${path}" ]] || return 0
  target="$(readlink "${path}")"
  case "${target}" in
    "${DOTFILES}"/* | "${OPT}"/* | "${OPT_REAL}"/* | "${STATE}"/*) ;;
    *) return 0 ;;
  esac
  rm "${path}"
  echo "Removed ${path}"
  local backup
  backup="$(compgen -G "${path}.bak-*" | sort | tail -n1 || true)"
  if [[ -n "${backup}" ]]; then
    mv "${backup}" "${path}"
    echo "Restored ${path} from ${backup}"
  fi
}

for tool in nvim lazygit copilot tree-sitter claude dev; do unlink_ours "${BIN}/${tool}"; done
unlink_ours "${HOME}/.config/nvim"
unlink_ours "${HOME}/.bash_aliases"

# install.sh writes this wrapper rather than linking it.
if [[ -f "${BIN}/devcontainer" ]] && grep -q "${OPT}/devcontainer-cli-" "${BIN}/devcontainer"; then
  rm "${BIN}/devcontainer"
  echo "Removed ${BIN}/devcontainer"
fi

for dir in "${OPT_REAL}"/{nvim,lazygit,copilot,tree-sitter,claude,node,devcontainer-cli}-*; do
  [[ -d "${dir}" ]] || continue
  rm -rf "${dir}"
  echo "Removed ${dir}"
done

fonts=("${HOME}"/.local/share/fonts/JetBrainsMonoNerdFont-*)
if [[ -d "${fonts[0]}" ]]; then
  rm -rf "${fonts[@]}"
  echo "Removed the JetBrainsMono Nerd Font"
  if command -v fc-cache >/dev/null; then fc-cache -f >/dev/null; fi
fi

# Inside a dev container, these point at the shared state and volume.
for path in "${OPT}" "${HOME}/.local/share/nvim" "${HOME}/.local/state/nvim" "${HOME}/.copilot" \
  "${HOME}/.config/github-copilot" "${HOME}/.claude" "${HOME}/.claude.json"; do
  unlink_ours "${path}"
done

if [[ "${all}" == true ]]; then
  for dir in "${HOME}/.local/share/nvim" "${HOME}/.local/state/nvim" "${HOME}/.cache/nvim"; do
    [[ -d "${dir}" && ! -L "${dir}" ]] || continue
    rm -rf "${dir}"
    echo "Removed ${dir}"
  done
fi

echo "Done. System packages and a Claude Code you installed yourself are left in place."
