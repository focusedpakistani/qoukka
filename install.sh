#!/usr/bin/env bash
# ============================================================================
# Qoukka Installer
# Cross-platform installer for Termux, Linux, macOS, Windows (Git Bash/WSL)
# Usage: bash install.sh
# ============================================================================

set -euo pipefail

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Logging
log_info() { echo -e "${BLUE}[INFO]${NC} $1"; }
log_success() { echo -e "${GREEN}[✓]${NC} $1"; }
log_warn() { echo -e "${YELLOW}[!]${NC} $1"; }
log_error() { echo -e "${RED}[✗]${NC} $1"; }
log_header() { echo -e "\n${PURPLE}━━━ $1 ━━━${NC}\n"; }

# Detect OS
detect_os() {
  if [[ -n "${TERMUX_VERSION:-}" ]] || [[ -d "/data/data/com.termux" ]]; then
    echo "termux"
  elif [[ "$OSTYPE" == "darwin"* ]]; then
    echo "macos"
  elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
    if grep -qEi "(microsoft|wsl)" /proc/version &> /dev/null; then
      echo "wsl"
    else
      echo "linux"
    fi
  elif [[ "$OSTYPE" == "msys" ]] || [[ "$OSTYPE" == "cygwin" ]]; then
    echo "windows"
  else
    echo "unknown"
  fi
}

# Check command exists
command_exists() { command -v "$1" &> /dev/null; }

# Install package based on OS
install_package() {
  local pkg="$1"
  local os="$2"
  
  case "$os" in
    termux)
      pkg install -y "$pkg" || { log_warn "Failed to install $pkg"; return 1; }
      ;;
    linux|wsl)
      if command_exists apt-get; then
        sudo apt-get update -qq && sudo apt-get install -y "$pkg"
      elif command_exists dnf; then
        sudo dnf install -y "$pkg"
      elif command_exists yum; then
        sudo yum install -y "$pkg"
      elif command_exists pacman; then
        sudo pacman -S --noconfirm "$pkg"
      else
        log_warn "Unknown package manager. Please install $pkg manually."
        return 1
      fi
      ;;
    macos)
      if command_exists brew; then
        brew install "$pkg"
      else
        log_warn "Homebrew not found. Install from https://brew.sh"
        return 1
      fi
      ;;
    windows)
      log_warn "Windows detected. Please install $pkg manually or use WSL."
      return 1
      ;;
  esac
}

# Find Python (3.8+)
find_python() {
  for cmd in python3 python; do
    if command_exists "$cmd"; then
      local version=$($cmd -c "import sys; print(f'{sys.version_info.major}.{sys.version_info.minor}')")
      local major=$($cmd -c "import sys; print(sys.version_info.major)")
      local minor=$($cmd -c "import sys; print(sys.version_info.minor)")
      if [[ "$major" -ge 3 ]] && [[ "$minor" -ge 8 ]]; then
        echo "$cmd"
        return 0
      fi
    fi
  done
  return 1
}

# Main installation
main() {
  clear
  echo -e "${CYAN}"
  cat << "EOF"
   ____                   _             
  / ___ \                 | |           
 | |   | |_   _  ___  _  _| | ___   __ _
 | |   | | | | |/ _ \| |/ / |/ _ \ / _` |
 | |___| | |_| | (_) |   <| | (_) | (_| |
  \____\__\__,_|\___/|_|\_\_|\___/ \__,_|
                                         
  Agentic Chat Launcher - Cross-Platform
EOF
  echo -e "${NC}"
  
  log_header "Detecting environment"
  local os=$(detect_os)
  log_info "Platform: ${CYAN}$os${NC}"
  
  # Determine installation paths
  local install_dir
  local bin_dir
  
  case "$os" in
    termux)
      install_dir="$HOME/.qoukka"
      bin_dir="$HOME/../usr/bin"
      ;;
    linux|wsl)
      install_dir="$HOME/.local/share/qoukka"
      bin_dir="$HOME/.local/bin"
      ;;
    macos)
      install_dir="$HOME/.qoukka"
      bin_dir="/usr/local/bin"
      ;;
    windows)
      install_dir="$HOME/.qoukka"
      bin_dir="$HOME/.local/bin"
      ;;
    *)
      install_dir="$HOME/.qoukka"
      bin_dir="$HOME/.local/bin"
      ;;
  esac
  
  log_info "Install directory: ${CYAN}$install_dir${NC}"
  log_info "Binary directory: ${CYAN}$bin_dir${NC}"
  
  # Create directories
  log_header "Setting up directories"
  mkdir -p "$install_dir"
  mkdir -p "$bin_dir"
  log_success "Directories created"
  
  # Check and install Python
  log_header "Checking Python"
  local python_cmd
  if python_cmd=$(find_python); then
    log_success "Python found: ${CYAN}$python_cmd${NC}"
  else
    log_warn "Python 3.8+ not found. Installing..."
    install_package "python3" "$os" || {
      log_error "Failed to install Python. Please install Python 3.8+ manually."
      exit 1
    }
    python_cmd=$(find_python) || {
      log_error "Python installation failed."
      exit 1
    }
    log_success "Python installed: ${CYAN}$python_cmd${NC}"
  fi
  
  # Check pip
  log_header "Checking pip"
  if ! $python_cmd -m pip --version &> /dev/null; then
    log_warn "pip not found. Installing..."
    install_package "python3-pip" "$os" || {
      log_error "Failed to install pip."
      exit 1
    }
  fi
  log_success "pip ready"
  
  # Copy project files
  log_header "Installing Qoukka files"
  local script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  
  # Copy required files
  local files_to_copy=(
    "index.html"
    "gemini_web2api.py"
    "requirements.txt"
    "gemini_web2api"
  )
  
  for file in "${files_to_copy[@]}"; do
    if [[ -e "$script_dir/$file" ]]; then
      if [[ -d "$script_dir/$file" ]]; then
        cp -r "$script_dir/$file" "$install_dir/"
      else
        cp "$script_dir/$file" "$install_dir/"
      fi
      log_success "Copied: $file"
    else
      log_warn "File not found: $file (skipping)"
    fi
  done
  
  # Install Python dependencies
  log_header "Installing Python dependencies"
  cd "$install_dir"
  if [[ -f "requirements.txt" ]]; then
    $python_cmd -m pip install --upgrade pip --quiet
    $python_cmd -m pip install -r requirements.txt --quiet || {
      log_warn "Some dependencies failed. Trying without --quiet..."
      $python_cmd -m pip install -r requirements.txt
    }
    log_success "Dependencies installed"
  else
    log_warn "requirements.txt not found"
  fi
  
  # Create launcher script
  log_header "Creating launcher"
  local launcher_path="$install_dir/qoukka-launcher.sh"
  
  cat > "$launcher_path" << 'LAUNCHER_EOF'
#!/usr/bin/env bash
# Qoukka Launcher - Starts proxy + web server + opens browser

set -euo pipefail

INSTALL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROXY_PORT=8081
WEB_PORT=3000
PYTHON_CMD="python3"

# Find Python
for cmd in python3 python; do
  if command -v "$cmd" &> /dev/null; then
    PYTHON_CMD="$cmd"
    break
  fi
done

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

log() { echo -e "${CYAN}[Qoukka]${NC} $1"; }
log_success() { echo -e "${GREEN}[✓]${NC} $1"; }
log_error() { echo -e "${RED}[✗]${NC} $1"; }

# Cleanup function
cleanup() {
  log "Shutting down..."
  if [[ -n "${PROXY_PID:-}" ]] && kill -0 "$PROXY_PID" 2>/dev/null; then
    kill "$PROXY_PID" 2>/dev/null || true
    wait "$PROXY_PID" 2>/dev/null || true
  fi
  if [[ -n "${WEB_PID:-}" ]] && kill -0 "$WEB_PID" 2>/dev/null; then
    kill "$WEB_PID" 2>/dev/null || true
    wait "$WEB_PID" 2>/dev/null || true
  fi
  log_success "Qoukka stopped"
  exit 0
}

trap cleanup SIGINT SIGTERM EXIT

# Start proxy
log "Starting Gemini proxy on port $PROXY_PORT..."
cd "$INSTALL_DIR"
$PYTHON_CMD gemini_web2api.py > /tmp/qoukka-proxy.log 2>&1 &
PROXY_PID=$!

# Wait for proxy to be ready
log "Waiting for proxy..."
for i in {1..30}; do
  if curl -s "http://localhost:$PROXY_PORT/health" > /dev/null 2>&1 || curl -s "http://localhost:$PROXY_PORT" > /dev/null 2>&1; then
    log_success "Proxy ready (PID: $PROXY_PID)"
    break
  fi
  if ! kill -0 "$PROXY_PID" 2>/dev/null; then
    log_error "Proxy failed to start. Check /tmp/qoukka-proxy.log"
    exit 1
  fi
  sleep 0.5
done

# Start web server
log "Starting web server on port $WEB_PORT..."
$PYTHON_CMD -m http.server $WEB_PORT > /tmp/qoukka-web.log 2>&1 &
WEB_PID=$!
sleep 1
log_success "Web server ready (PID: $WEB_PID)"

# Open browser
open_browser() {
  local url="$1"
  if command -v xdg-open &> /dev/null; then
    xdg-open "$url" 2>/dev/null || true
  elif command -v open &> /dev/null; then
    open "$url" 2>/dev/null || true
  elif command -v start &> /dev/null; then
    start "$url" 2>/dev/null || true
  elif command -v termux-open-url &> /dev/null; then
    termux-open-url "$url" 2>/dev/null || true
  else
    log "Open this URL manually: $url"
  fi
}

log "Opening browser..."
open_browser "http://localhost:$WEB_PORT/index.html"

echo ""
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${GREEN}  Qoukka is running!${NC}"
echo -e "${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""
echo -e "  ${CYAN}Web UI:${NC}  http://localhost:$WEB_PORT"
echo -e "  ${CYAN}Proxy:${NC}   http://localhost:$PROXY_PORT"
echo ""
echo -e "  Press ${YELLOW}Ctrl+C${NC} to stop"
echo ""

# Keep running
wait
LAUNCHER_EOF

  chmod +x "$launcher_path"
  log_success "Launcher script created"
  
  # Create qoukka command
  log_header "Installing 'qoukka' command"
  local qoukka_bin="$bin_dir/qoukka"
  
  cat > "$qoukka_bin" << CMD_EOF
#!/usr/bin/env bash
# Qoukka - Agentic Chat Launcher
exec "$launcher_path" "\$@"
CMD_EOF

  chmod +x "$qoukka_bin"
  log_success "Command installed: ${CYAN}$qoukka_bin${NC}"
  
  # Add to PATH if needed
  if [[ ":$PATH:" != *":$bin_dir:"* ]]; then
    log_warn "Adding $bin_dir to PATH"
    
    # Detect shell
    local shell_name=$(basename "$SHELL")
    local rc_file
    
    case "$shell_name" in
      bash) rc_file="$HOME/.bashrc" ;;
      zsh) rc_file="$HOME/.zshrc" ;;
      fish) rc_file="$HOME/.config/fish/config.fish" ;;
      *) rc_file="$HOME/.profile" ;;
    esac
    
    if [[ "$shell_name" == "fish" ]]; then
      echo "set -gx PATH \$PATH $bin_dir" >> "$rc_file"
    else
      echo "export PATH=\"\$PATH:$bin_dir\"" >> "$rc_file"
    fi
    
    log_info "Added to $rc_file"
    log_warn "Run 'source $rc_file' or restart your terminal"
  fi
  
  # Create uninstall script
  log_header "Creating uninstaller"
  local uninstaller="$install_dir/uninstall.sh"
  cat > "$uninstaller" << UNINSTALL_EOF
#!/usr/bin/env bash
# Qoukka Uninstaller
set -euo pipefail

INSTALL_DIR="$install_dir"
BIN_FILE="$bin_dir/qoukka"

echo "This will remove Qoukka completely."
read -p "Continue? (y/N) " -n 1 -r
echo
if [[ \$REPLY =~ ^[Yy]\$ ]]; then
  rm -rf "\$INSTALL_DIR"
  rm -f "\$BIN_FILE"
  echo "Qoukka uninstalled."
else
  echo "Cancelled."
fi
UNINSTALL_EOF

  chmod +x "$uninstaller"
  log_success "Uninstaller created: $uninstaller"
  
  # Success message
  log_header "Installation Complete!"
  echo -e "${GREEN}"
  cat << "EOF"
   ____                   _             
  / ___ \                 | |            
 | |   | |_   _  ___  _  _| | ___   __ _
 | |   | | | | |/ _ \| |/ / |/ _ \ / _` |
 | |___| | |_| | (_) |   <| | (_) | (_| |
  \____\__\__,_|\___/|_|\_\_|\___/ \__,_|
                                         
EOF
  echo -e "${NC}"
  
  echo -e "  ${CYAN}Run Qoukka:${NC}       ${GREEN}qoukka${NC}"
  echo -e "  ${CYAN}Uninstall:${NC}        ${YELLOW}$uninstaller${NC}"
  echo ""
  echo -e "  ${CYAN}Web UI:${NC}           http://localhost:3000"
  echo -e "  ${CYAN}API Proxy:${NC}        http://localhost:8081"
  echo ""
  
  if [[ ":$PATH:" != *":$bin_dir:"* ]]; then
    echo -e "  ${YELLOW}⚠ Important:${NC} Run 'source $rc_file' or restart terminal first!"
    echo ""
  fi
  
  echo -e "  ${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
  echo -e "  ${GREEN}  Ready to launch!${NC}"
  echo -e "  ${GREEN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
  echo ""
}

# Run main
main "$@"