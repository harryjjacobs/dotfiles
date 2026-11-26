#!/usr/bin/env bash
# Checks the language servers attach for Rust, C++ and Python. Run after install.sh.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
project="$(mktemp -d)"
trap 'rm -rf "${project}"' EXIT

cd "${project}"
git init -q
mkdir src
printf '[package]\nname = "demo"\nversion = "0.1.0"\nedition = "2021"\n' >Cargo.toml
printf 'fn main() {}\n' >src/main.rs
printf 'int main() { return 0; }\n' >main.cpp
printf 'print("hi")\n' >main.py

status=0
check() {
  EXPECT="$2" nvim --headless "$1" -c "luafile ${here}/lsp_attach.lua" || status=1
}
check src/main.rs rust_analyzer
check main.cpp clangd
check main.py ruff,basedpyright
exit "${status}"
