#!/usr/bin/env bash
set -euo pipefail

echo "==> Installing system dependencies..."
sudo apt-get update
sudo apt-get install -y --no-install-recommends \
  build-essential \
  curl \
  fd-find \
  fzf \
  jq \
  ripgrep \
  unzip

echo "==> Installing latest stable Neovim..."
ARCH=$(uname -m)
if [ "$ARCH" = "x86_64" ]; then
  NVIM_ARCHIVE="nvim-linux-x86_64.tar.gz"
  NVIM_DIR="nvim-linux-x86_64"
else
  NVIM_ARCHIVE="nvim-linux-arm64.tar.gz"
  NVIM_DIR="nvim-linux-arm64"
fi

curl -fsSL "https://github.com/neovim/neovim/releases/latest/download/${NVIM_ARCHIVE}" -o "/tmp/${NVIM_ARCHIVE}"
sudo rm -rf /opt/nvim
sudo tar -C /opt -xzf "/tmp/${NVIM_ARCHIVE}"
sudo mv "/opt/${NVIM_DIR}" /opt/nvim
sudo ln -sf /opt/nvim/bin/nvim /usr/local/bin/nvim
rm -f "/tmp/${NVIM_ARCHIVE}"

echo "==> Installing Go tools (gopls; gofmt is built-in)..."
go install golang.org/x/tools/gopls@latest

echo "==> Installing Python tools (ruff, pyright, uv)..."
pipx install ruff
pipx install pyright
pipx install uv

echo "==> Installing Rust components (rust-analyzer, rustfmt, clippy)..."
rustup component add rust-analyzer rustfmt clippy

echo "==> Installing JS/TS global tools (typescript, eslint, prettier)..."
npm install -g \
  typescript \
  typescript-language-server \
  eslint \
  prettier

echo "==> Setting up NvChad with custom mappings and plugins..."
NVIM_CONFIG_DIR="$HOME/.config/nvim"
if [ ! -d "$NVIM_CONFIG_DIR" ]; then
  git clone --depth 1 https://github.com/NvChad/starter "$NVIM_CONFIG_DIR"
  rm -rf "$NVIM_CONFIG_DIR/.git"
fi

cp .devcontainer/nvim/mappings.lua "$NVIM_CONFIG_DIR/lua/mappings.lua"
cp .devcontainer/nvim/plugins.lua "$NVIM_CONFIG_DIR/lua/plugins/init.lua"

# Pre-install Neovim plugins during the Prebuild snapshot
nvim --headless "+Lazy! sync" +qa || true

# Prevent Ctrl+S from freezing the terminal so <C-s> save works in Neovim
if ! grep -q "stty -ixon" "$HOME/.bashrc"; then
  echo "stty -ixon" >> "$HOME/.bashrc"
fi

echo "==> Devcontainer setup complete."
