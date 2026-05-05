#!/usr/bin/env bash
# install.sh — one-command setup for jarvis
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEFAULT_MODEL="${JARVIS_MODEL:-llama3.2}"
BIN_DIR="$HOME/bin"

GREEN='\033[32m'; YELLOW='\033[33m'; RED='\033[31m'; BOLD='\033[1m'; RESET='\033[0m'
ok()   { echo -e "${GREEN}[OK]${RESET}    $*"; }
warn() { echo -e "${YELLOW}[WARN]${RESET}  $*"; }
info() { echo -e "${BOLD}>>>>${RESET} $*"; }
die()  { echo -e "${RED}[ERROR]${RESET} $*" >&2; exit 1; }

echo ""
echo -e "${BOLD}==== jarvis installer ====${RESET}"
echo ""

# ── 1. Check the script is run from the cloned repo ──────────────────────────
if [ ! -f "$REPO_DIR/jarvis" ]; then
  die "jarvis not found in $REPO_DIR. Clone the repo and run install.sh from inside it."
fi

# ── 2. Python 3.8+ ───────────────────────────────────────────────────────────
info "Checking Python..."
PYTHON=$(command -v python3 2>/dev/null || command -v python 2>/dev/null || true)
[ -z "$PYTHON" ] && die "Python 3.8+ is required. Install from https://python.org"
"$PYTHON" -c "import sys; sys.exit(0 if sys.version_info >= (3,8) else 1)" \
  || die "Python 3.8+ required. Found: $($PYTHON --version)"
ok "Python $($PYTHON --version | awk '{print $2}')"

# ── 3. Ollama ─────────────────────────────────────────────────────────────────
info "Checking Ollama..."
OS="$(uname -s)"

if command -v ollama &>/dev/null; then
  ok "Ollama already installed ($(ollama --version 2>&1 | head -1))"
elif [ "$OS" = "Darwin" ] && [ -d "/Applications/Ollama.app" ]; then
  ok "Ollama.app found at /Applications/Ollama.app"
elif [ "$OS" = "Darwin" ] && command -v brew &>/dev/null; then
  info "Installing Ollama via Homebrew..."
  brew install ollama
  ok "Ollama installed via Homebrew"
elif [ "$OS" = "Linux" ]; then
  info "Installing Ollama for Linux..."
  curl -fsSL https://ollama.com/install.sh | sh
  ok "Ollama installed"
else
  warn "Could not install Ollama automatically."
  echo "  → Download from: https://ollama.com/download"
  echo "  → Then re-run this script."
  [ "$OS" = "Darwin" ] && open "https://ollama.com/download" 2>/dev/null || true
  exit 1
fi

# ── 4. ~/bin directory and PATH ───────────────────────────────────────────────
info "Setting up ~/bin..."
mkdir -p "$BIN_DIR"

SHELL_NAME="$(basename "${SHELL:-bash}")"
case "$SHELL_NAME" in
  zsh)   PROFILE="$HOME/.zshrc" ;;
  bash)
    if [ "$OS" = "Darwin" ]; then PROFILE="$HOME/.bash_profile"
    else                          PROFILE="$HOME/.bashrc"; fi ;;
  *)     PROFILE="$HOME/.profile" ;;
esac

if grep -q 'HOME/bin\|\/bin"' "$PROFILE" 2>/dev/null; then
  ok "~/bin already in PATH ($PROFILE)"
else
  echo 'export PATH="$HOME/bin:$PATH"' >> "$PROFILE"
  ok "Added ~/bin to PATH in $PROFILE"
  warn "Run 'source $PROFILE' after this script to activate it in the current shell."
fi

# ── 5. Install jarvis binary ───────────────────────────────────────────────
info "Installing jarvis..."
cp "$REPO_DIR/jarvis" "$BIN_DIR/jarvis"
chmod +x "$BIN_DIR/jarvis"
ok "Installed to $BIN_DIR/jarvis"

# ── 6. Start Ollama and pull default model ────────────────────────────────────
info "Starting Ollama..."
if ! curl -sf http://localhost:11434/api/tags >/dev/null 2>&1; then
  if [ "$OS" = "Darwin" ] && [ -d "/Applications/Ollama.app" ]; then
    open /Applications/Ollama.app
  elif command -v ollama &>/dev/null; then
    ollama serve &>/dev/null &
  fi
  echo -n "  Waiting for Ollama"
  for i in $(seq 1 20); do
    sleep 1
    if curl -sf http://localhost:11434/api/tags >/dev/null 2>&1; then
      echo ""
      ok "Ollama is running"
      break
    fi
    echo -n "."
    if [ "$i" -eq 20 ]; then
      echo ""
      warn "Ollama didn't start in time. Start it manually and re-run: ollama pull $DEFAULT_MODEL"
      exit 1
    fi
  done
else
  ok "Ollama is already running"
fi

info "Pulling model: $DEFAULT_MODEL"
if ollama list 2>/dev/null | grep -q "^${DEFAULT_MODEL}"; then
  ok "Model '$DEFAULT_MODEL' already pulled"
else
  ollama pull "$DEFAULT_MODEL"
  ok "Model '$DEFAULT_MODEL' ready"
fi

# ── 7. Verify ────────────────────────────────────────────────────────────────
echo ""
info "Verifying installation..."
export PATH="$BIN_DIR:$PATH"
if jarvis --version >/dev/null 2>&1; then
  ok "$(jarvis --version)"
else
  die "jarvis not working. Check the steps above."
fi

# ── Done ─────────────────────────────────────────────────────────────────────
echo ""
echo -e "${BOLD}${GREEN}Installation complete!${RESET}"
echo ""
echo "  Reload your shell first:"
echo -e "    ${BOLD}source $PROFILE${RESET}"
echo ""
echo "  Then try:"
echo -e "    ${BOLD}jarvis \"what does this project do?\"${RESET}"
echo -e "    ${BOLD}jarvis --list${RESET}"
echo ""
