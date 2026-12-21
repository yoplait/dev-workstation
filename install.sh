#!/usr/bin/env bash
# Bootstrap a DevOps workstation (Ubuntu / WorkSpaces): zsh + oh-my-zsh + p10k, Nerd Font, Homebrew, tools.
# Idempotent: safe to re-run.
set -uo pipefail
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
log() { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }
warn() { printf '\033[1;33m!! %s\033[0m\n' "$*"; }
SUDO=""; [[ $EUID -ne 0 ]] && command -v sudo >/dev/null && sudo -n true 2>/dev/null && SUDO="sudo"
[[ $EUID -ne 0 && -z $SUDO ]] && command -v sudo >/dev/null && SUDO="sudo"

. /etc/os-release 2>/dev/null && log "OS: $PRETTY_NAME"
[[ "${VERSION_ID:-}" == "14.04" ]] && warn "Ubuntu 14.04 is EOL and below Homebrew's supported baseline. Some formulae will build from source or fail; the script continues."

log "System prerequisites (apt)"
if command -v apt-get >/dev/null && [[ -n $SUDO || $EUID -eq 0 ]]; then
  $SUDO apt-get update || warn "apt-get update failed (EOL repos?). Continuing."
  $SUDO apt-get install -y build-essential curl file git procps fontconfig unzip ca-certificates \
    || warn "Some apt packages failed. Continuing."
else
  warn "No root/sudo: skipping apt. Needs git, curl, gcc/make already present."
fi

log "Homebrew"
BREW=""
for b in /home/linuxbrew/.linuxbrew/bin/brew "$HOME/.linuxbrew/bin/brew"; do [[ -x $b ]] && BREW=$b && break; done
if [[ -z $BREW ]]; then
  if [[ -n $SUDO || $EUID -eq 0 ]] && [[ $EUID -ne 0 ]]; then
    NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" \
      || warn "Official installer failed."
  fi
  for b in /home/linuxbrew/.linuxbrew/bin/brew; do [[ -x $b ]] && BREW=$b; done
  if [[ -z $BREW ]]; then
    warn "Falling back to user-local Homebrew in ~/.linuxbrew (no root needed)."
    [[ -d $HOME/.linuxbrew/Homebrew ]] || { mkdir -p "$HOME/.linuxbrew" && git clone --depth 1 https://github.com/Homebrew/brew "$HOME/.linuxbrew/Homebrew"; }
    mkdir -p "$HOME/.linuxbrew/bin" && ln -sf ../Homebrew/bin/brew "$HOME/.linuxbrew/bin/brew"
    BREW="$HOME/.linuxbrew/bin/brew"
  fi
fi
[[ -x $BREW ]] || { echo "Homebrew install failed." >&2; exit 1; }
eval "$("$BREW" shellenv)"
export HOMEBREW_NO_AUTO_UPDATE=1 HOMEBREW_NO_ANALYTICS=1 HOMEBREW_NO_ENV_HINTS=1

log "Brew packages (packages.txt)"
FAILED=()
while read -r pkg; do
  [[ -z $pkg || $pkg == \#* ]] && continue
  brew list --formula "$pkg" >/dev/null 2>&1 && { echo "ok   $pkg"; continue; }
  echo "inst $pkg"; brew install "$pkg" || FAILED+=("$pkg")
done < "$REPO_DIR/packages.txt"

log "terraform -> tofu symlink"
mkdir -p "$HOME/.local/bin"
if command -v tofu >/dev/null; then ln -sf "$(command -v tofu)" "$HOME/.local/bin/terraform"; echo "terraform -> $(command -v tofu)"
else warn "tofu not installed; no terraform symlink."; fi

log "oh-my-zsh, powerlevel10k, plugins"
[[ -d $HOME/.oh-my-zsh ]] || git clone --depth 1 https://github.com/ohmyzsh/ohmyzsh "$HOME/.oh-my-zsh"
C="$HOME/.oh-my-zsh/custom"
clone() { [[ -d $2 ]] || git clone --depth 1 "$1" "$2"; }
clone https://github.com/romkatv/powerlevel10k "$C/themes/powerlevel10k"
clone https://github.com/zsh-users/zsh-autosuggestions "$C/plugins/zsh-autosuggestions"
clone https://github.com/zsh-users/zsh-syntax-highlighting "$C/plugins/zsh-syntax-highlighting"

log "Dotfiles (existing files backed up as .bak)"
for pair in "zshrc:.zshrc" "p10k.zsh:.p10k.zsh"; do
  src="$REPO_DIR/dotfiles/${pair%%:*}"; dst="$HOME/${pair##*:}"
  [[ -e $dst && ! -L $dst ]] && mv "$dst" "$dst.bak"
  ln -sf "$src" "$dst"; echo "$dst -> $src"
done

log "Nerd Font (MesloLGS NF)"
FD="$HOME/.local/share/fonts"; mkdir -p "$FD"
for s in "Regular" "Bold" "Italic" "Bold Italic"; do
  f="MesloLGS NF $s.ttf"
  [[ -f "$FD/$f" ]] || curl -fsSL -o "$FD/$f" "https://github.com/romkatv/powerlevel10k-media/raw/master/${f// /%20}" || warn "font $f failed"
done
command -v fc-cache >/dev/null && fc-cache -f "$FD"

log "Default shell -> brew zsh"
ZSH_BIN="$(brew --prefix)/bin/zsh"
if [[ -x $ZSH_BIN ]]; then
  grep -qx "$ZSH_BIN" /etc/shells 2>/dev/null || { [[ -n $SUDO || $EUID -eq 0 ]] && echo "$ZSH_BIN" | $SUDO tee -a /etc/shells >/dev/null; }
  if ! chsh -s "$ZSH_BIN" 2>/dev/null; then
    warn "chsh not possible; adding exec-into-zsh to ~/.bashrc"
    grep -q "dev-workstation" "$HOME/.bashrc" 2>/dev/null || cat >> "$HOME/.bashrc" <<RC

# dev-workstation: switch interactive bash to brew zsh
if [[ \$- == *i* && -x "$ZSH_BIN" && -z "\${ZSH_VERSION:-}" ]]; then exec "$ZSH_BIN" -l; fi
RC
  fi
fi

log "Done"
[[ ${#FAILED[@]} -gt 0 ]] && warn "Failed packages: ${FAILED[*]}"
echo "Open a new terminal. Set the terminal font to 'MesloLGS NF'."
echo "Check: tofu version && terraform version && kubectl version --client"
