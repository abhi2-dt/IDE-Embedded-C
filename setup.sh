#!/usr/bin/env bash
set -euo pipefail

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

info()  { echo -e "${GREEN}[setup]${NC} $1"; }
warn()  { echo -e "${YELLOW}[warn]${NC}  $1"; }

info "=== Embedded C/C++ VS Code IDE Setup ==="

# Detect OS
if [[ "$OSTYPE" == "linux-gnu"* ]]; then
    info "Installing system packages (Ubuntu/Debian)..."
    sudo apt-get update -qq
    sudo apt-get install -y \
        gcc-arm-none-eabi \
        gdb-multiarch \
        cmake \
        ninja-build \
        clang \
        clangd \
        clang-format \
        clang-tidy \
        cppcheck \
        openocd \
        python3-pip \
        python3-serial \
        direnv \
        curl

elif [[ "$OSTYPE" == "darwin"* ]]; then
    info "Installing packages via Homebrew..."
    if ! command -v brew &>/dev/null; then
        warn "Homebrew not found. Install from https://brew.sh"
        exit 1
    fi
    brew install \
        --cask gcc-arm-embedded \
        cmake ninja llvm openocd direnv python
else
    warn "Unsupported OS: $OSTYPE. Install tools manually."
fi

# Install just (task runner)
info "Installing 'just' task runner..."
if ! command -v just &>/dev/null; then
    curl --proto '=https' --tlsv1.2 -sSf \
      https://just.systems/install.sh | bash -s -- --to /usr/local/bin
fi

# Install pre-commit
info "Installing pre-commit..."
pip3 install --quiet pre-commit
pre-commit install
info "Git hooks installed."

# Setup direnv
info "Configuring direnv..."
SHELL_RC=""
if [[ -f "$HOME/.bashrc" ]]; then SHELL_RC="$HOME/.bashrc"; fi
if [[ -f "$HOME/.zshrc" ]];  then SHELL_RC="$HOME/.zshrc";  fi

if [[ -n "$SHELL_RC" ]] && ! grep -q "direnv hook" "$SHELL_RC"; then
    echo 'eval "$(direnv hook bash)"' >> "$SHELL_RC"
    warn "direnv hook added to $SHELL_RC — restart your shell or run: source $SHELL_RC"
fi

direnv allow . 2>/dev/null || true

# Copy .env template
if [[ ! -f .env ]]; then
    cp .env.example .env
    warn ".env created from template — edit SERIAL_PORT if needed."
fi

# Create build dir placeholder
mkdir -p build

info ""
info "=== Setup complete! ==="
info "Next steps:"
info "  1. Open this folder in VS Code: code ."
info "  2. Accept the 'Install recommended extensions' prompt"
info "  3. Run: just build"
info "  4. Press F5 to start debugging"
