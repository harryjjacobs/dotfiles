#!/usr/bin/env bash
# Installs pinned tools into ~/.local and links configs. Safe to run again.
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OPT="${HOME}/.local/opt"
BIN="${HOME}/.local/bin"
# bin/dev mounts shared Copilot and Claude state here, plus a per-project volume for tools and plugins.
STATE=/opt/dev-state

case "$(uname -m)" in
  x86_64) ARCH=x64 ;;
  aarch64 | arm64) ARCH=arm64 ;;
  *) echo "Unsupported architecture: $(uname -m)" >&2; exit 1 ;;
esac

IN_CONTAINER=false
if [[ -f /.dockerenv || -f /run/.containerenv ]]; then IN_CONTAINER=true; fi

TMP="$(mktemp -d)"
trap 'rm -rf "${TMP}"' EXIT

# Moves an existing file aside, then links $1 -> $2.
link() {
  local target="$1" source="$2"
  if [[ -e "${target}" && ! -L "${target}" ]]; then
    mv "${target}" "${target}.bak-$(date +%Y%m%d%H%M%S)"
    echo "Moved existing ${target} aside"
  fi
  ln -sfn "${source}" "${target}"
}

if [[ -d "${STATE}" ]]; then
  # A new Docker volume is owned by root.
  if [[ ! -w "${STATE}/local" ]]; then sudo -n chown "$(id -u):$(id -g)" "${STATE}/local"; fi
  mkdir -p "${STATE}/local/opt" "${STATE}/local/nvim-data" "${STATE}/local/nvim-state" \
    "${HOME}/.local/share" "${HOME}/.local/state" "${HOME}/.config"
  link "${OPT}" "${STATE}/local/opt"
  link "${HOME}/.local/share/nvim" "${STATE}/local/nvim-data"
  link "${HOME}/.local/state/nvim" "${STATE}/local/nvim-state"
  link "${HOME}/.copilot" "${STATE}/copilot"
  link "${HOME}/.config/github-copilot" "${STATE}/github-copilot"
  # Share the host's Claude login and settings, unless the project mounts its own ~/.claude.
  if [[ -d "${STATE}/claude" ]] && ! mountpoint -q "${HOME}/.claude"; then
    link "${HOME}/.claude" "${STATE}/claude"
    # The host keeps this file outside ~/.claude. The container gets its own copy inside it.
    link "${HOME}/.claude.json" "${STATE}/claude/.claude.json"
  fi
fi
mkdir -p "${OPT}" "${BIN}" "${HOME}/.config"

# Downloads $1 to $2 and checks its SHA-256 against $3.
fetch() {
  curl -fsSL "$1" -o "$2"
  echo "$3  $2" | sha256sum -c --quiet -
}

# Args: name version url sha256 binary-path-inside-archive (empty: don't link) [tar strip count]
install_tar() {
  local name="$1" version="$2" url="$3" sha="$4" bin="$5" strip="${6:-0}"
  local dir="${OPT}/${name}-${version}"
  if [[ ! -d "${dir}" ]]; then
    echo "Installing ${name} ${version}"
    fetch "${url}" "${TMP}/${name}.archive" "${sha}"
    mkdir -p "${dir}.partial"
    tar -xf "${TMP}/${name}.archive" -C "${dir}.partial" --strip-components="${strip}"
    mv "${dir}.partial" "${dir}"
  fi
  if [[ -n "${bin}" ]]; then link "${BIN}/$(basename "${bin}")" "${dir}/${bin}"; fi
}

pick() { [[ "${ARCH}" == x64 ]] && echo "$1" || echo "$2"; }

NVIM_VERSION=v0.12.6
install_tar nvim "${NVIM_VERSION}" \
  "https://github.com/neovim/neovim/releases/download/${NVIM_VERSION}/nvim-linux-$(pick x86_64 arm64).tar.gz" \
  "$(pick 474430d53e6264f6d6dd18db42d6dc9df3a1b56ca9e88a325bbf860e1a811d87 8f1f64a0bdb97247034038c3823c6cbad5bdf9ecd5751b85494b71c3ee04c815)" \
  bin/nvim 1

LAZYGIT_VERSION=0.66.3
install_tar lazygit "${LAZYGIT_VERSION}" \
  "https://github.com/jesseduffield/lazygit/releases/download/v${LAZYGIT_VERSION}/lazygit_${LAZYGIT_VERSION}_linux_$(pick x86_64 arm64).tar.gz" \
  "$(pick 0a23f429a95f0d09db298b3c291536d818de066aa5a85c255806f0490ff6656b ac0b48237f3d0283813e7154ec063237e519532feb0470c0881a1793ee78fd42)" \
  lazygit

COPILOT_VERSION=1.0.113
install_tar copilot "${COPILOT_VERSION}" \
  "https://github.com/github/copilot-cli/releases/download/v${COPILOT_VERSION}/copilot-linux-${ARCH}.tar.gz" \
  "$(pick c44841916f59dcd5946b952bc17b688468c11227292d2c653101bbc58ed97a9e 35e721d7cb32928c9249d3a1784c75dca957d8307717ede1bae9e82b608c1784)" \
  copilot

# Only if missing, as Claude Code updates itself after install.
CLAUDE_VERSION=2.1.328
if ! command -v claude >/dev/null && [[ ! -e "${BIN}/claude" ]]; then
  CLAUDE_DIR="${OPT}/claude-${CLAUDE_VERSION}"
  if [[ ! -d "${CLAUDE_DIR}" ]]; then
    echo "Installing Claude Code ${CLAUDE_VERSION}"
    fetch "https://downloads.claude.ai/claude-code-releases/${CLAUDE_VERSION}/linux-${ARCH}/claude" "${TMP}/claude" \
      "$(pick a982d38030b97e750848add2cbb2df6d9a70d5544a22ca9b216a349ba25865e8 307f8bada27b37db7553fac75e86004e3dbff5a931ffc611b54fe710ce1eb521)"
    mkdir -p "${CLAUDE_DIR}"
    install -m 755 "${TMP}/claude" "${CLAUDE_DIR}/claude"
  fi
  link "${BIN}/claude" "${CLAUDE_DIR}/claude"
fi

# Needed by nvim-treesitter to build parsers.
TREE_SITTER_VERSION=v0.27.2
TS_DIR="${OPT}/tree-sitter-${TREE_SITTER_VERSION}"
if [[ ! -d "${TS_DIR}" ]]; then
  echo "Installing tree-sitter ${TREE_SITTER_VERSION}"
  fetch "https://github.com/tree-sitter/tree-sitter/releases/download/${TREE_SITTER_VERSION}/tree-sitter-linux-${ARCH}.gz" \
    "${TMP}/tree-sitter.gz" \
    "$(pick 7ed56d152c52437397b9fcaa43cf341f49933cecc1ca291843f0d347c6e2cb3a 34fcc5c4fa7bdd2058a2a45a03b6eb9a49b03a93b6d52ec750f99b1516d98d33)"
  mkdir -p "${TS_DIR}"
  gunzip -c "${TMP}/tree-sitter.gz" >"${TS_DIR}/tree-sitter"
  chmod +x "${TS_DIR}/tree-sitter"
fi
link "${BIN}/tree-sitter" "${TS_DIR}/tree-sitter"

# The rest of this block is only needed on the host, where the terminal runs.
if [[ "${IN_CONTAINER}" == false ]]; then
  # Node is only for the devcontainer CLI, so it isn't put on PATH.
  NODE_VERSION=v24.22.3
  install_tar node "${NODE_VERSION}" \
    "https://nodejs.org/dist/${NODE_VERSION}/node-${NODE_VERSION}-linux-${ARCH}.tar.xz" \
    "$(pick 4f2b175a6d53a5c617a80dba2676238a0688cef28c6da4eba35c7d844e66fcfb 6e51a2ada00f0011cc266f65d98922b403d7ad88f809ca2aa615a5fe1ce6e86c)" \
    "" 1

  DEVCONTAINER_VERSION=0.90.0
  install_tar devcontainer-cli "${DEVCONTAINER_VERSION}" \
    "https://registry.npmjs.org/@devcontainers/cli/-/cli-${DEVCONTAINER_VERSION}.tgz" \
    b3d40fec9d274a303a29ea91a24852887cf287701bc8d340bfc1cf970542495a "" 1
  if [[ -e "${BIN}/devcontainer" ]] && ! grep -q "${OPT}/devcontainer-cli-" "${BIN}/devcontainer"; then
    mv "${BIN}/devcontainer" "${BIN}/devcontainer.bak-$(date +%Y%m%d%H%M%S)"
    echo "Moved existing ${BIN}/devcontainer aside"
  fi
  printf '#!/bin/sh\nexec "%s" "%s" "$@"\n' "${OPT}/node-${NODE_VERSION}/bin/node" \
    "${OPT}/devcontainer-cli-${DEVCONTAINER_VERSION}/devcontainer.js" >"${BIN}/devcontainer"
  chmod +x "${BIN}/devcontainer"

  link "${BIN}/dev" "${DOTFILES}/bin/dev"
fi

if [[ "${IN_CONTAINER}" == false ]] && command -v fc-cache >/dev/null; then
  FONT_VERSION=v3.5.1
  FONT_DIR="${HOME}/.local/share/fonts/JetBrainsMonoNerdFont-${FONT_VERSION}"
  if [[ ! -d "${FONT_DIR}" ]]; then
    echo "Installing JetBrainsMono Nerd Font ${FONT_VERSION}"
    fetch "https://github.com/ryanoasis/nerd-fonts/releases/download/${FONT_VERSION}/JetBrainsMono.tar.xz" \
      "${TMP}/font.tar.xz" 04d5e8f903693f9dd13e16f867e994834e681eb3c72c0d337a770dcda09010cf
    mkdir -p "${FONT_DIR}"
    tar -xf "${TMP}/font.tar.xz" -C "${FONT_DIR}"
    fc-cache -f >/dev/null
  fi
fi

# System packages Mason and the clipboard need.
missing=()
command -v git >/dev/null || missing+=(git)
command -v cc >/dev/null || missing+=(gcc)
command -v unzip >/dev/null || missing+=(unzip)
python3 -c 'import ensurepip' 2>/dev/null || missing+=(python3-venv)
command -v xclip >/dev/null || command -v xsel >/dev/null || command -v wl-copy >/dev/null || missing+=(xclip)
if ((${#missing[@]})); then
  if command -v apt-get >/dev/null && sudo -n true 2>/dev/null; then
    echo "Installing ${missing[*]}"
    sudo apt-get update -qq && sudo apt-get install -y -qq "${missing[@]}" >/dev/null
  else
    echo "Install these with your package manager: ${missing[*]}" >&2
  fi
fi

link "${HOME}/.config/nvim" "${DOTFILES}/nvim"
link "${HOME}/.bash_aliases" "${DOTFILES}/shell/bash_aliases"

echo "Installing nvim plugins, language servers and parsers"
"${BIN}/nvim" --headless \
  -c 'MasonToolsInstallSync' \
  -c "lua require('plugins.treesitter').install:wait(600000)" \
  -c 'qa'

echo "Done. Make sure ${BIN} is on your PATH."
