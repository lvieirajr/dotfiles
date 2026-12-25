#!/bin/bash
# Sets up a new Mac. Safe to re-run: steps that are already done are skipped.


# Shell options
set -euo pipefail


# Constants
HOMEBREW="/opt/homebrew"
MISE="$HOME/.local/bin/mise"
OH_MY_ZSH="$HOME/.oh-my-zsh"
ONEPASSWORD_AGENT="$HOME/Library/Group Containers/2BUA8C4S2C.com.1password/t/agent.sock"
POWERLEVEL10K="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/themes/powerlevel10k"
SUDO_LOCAL="/etc/pam.d/sudo_local"
WORKSPACE="$HOME/Workspace"
PERSONAL_PROJECTS="$WORKSPACE/lvieirajr"
DOTFILES="$PERSONAL_PROJECTS/dotfiles"


# Setup start
echo "Setting up Luis Vieira's dotfiles..."
cd "$HOME"


# Touch ID for sudo
# Homebrew resets sudo's cached login, so sudo asks several times during setup.
if ! grep -qE '^auth[[:space:]]+sufficient[[:space:]]+pam_tid\.so' "$SUDO_LOCAL" 2>/dev/null; then
  echo "Enabling Touch ID for sudo (needs your password once)..."
  echo "auth       sufficient     pam_tid.so" | sudo tee -a "$SUDO_LOCAL" >/dev/null
fi


# Computer Identity
if ! scutil --get HostName &>/dev/null; then
  while true; do
    read -p "Computer name (e.g. Luis Vieira's M4 MacBook Pro): " -r computer_name

    # Luis Vieira's M4 MacBook Pro -> luis-vieiras-m4-macbook-pro
    host_name="$(
      printf '%s' "$computer_name" \
        | LC_ALL=C sed -E "s/['’]//g; s/[^A-Za-z0-9]+/-/g; s/^-+//; s/-+$//" \
        | LC_ALL=C tr '[:upper:]' '[:lower:]'
    )"

    if [[ -n "$host_name" ]]; then
      break
    fi
    echo "Computer name must contain letters or numbers. Please try again."
  done

  # Luis Vieira's M4 MacBook Pro -> LVM4MBP (NetBIOS names are limited to 15 characters)
  net_bios_name="$(printf '%s' "$computer_name" | LC_ALL=C tr -cd 'A-Z0-9' | cut -c 1-15)"
  if [[ -z "$net_bios_name" ]]; then
    net_bios_name="$(printf '%s' "$host_name" | LC_ALL=C tr '[:lower:]' '[:upper:]' | cut -c 1-15)"
  fi

  echo "Setting computer name: $computer_name, host name: $host_name, NetBIOS name: $net_bios_name"
  sudo defaults write /Library/Preferences/SystemConfiguration/com.apple.smb.server NetBIOSName -string "$net_bios_name"
  sudo scutil --set ComputerName "$computer_name"
  sudo scutil --set LocalHostName "$host_name"
  sudo scutil --set HostName "$host_name"
fi


# Install Xcode Command Line Tools
if ! xcode-select -p &>/dev/null; then
  echo "Installing Xcode Command Line Tools..."
  xcode-select --install

  echo "Waiting for Xcode Command Line Tools installation to complete..."

  for _ in {1..360}; do
    if xcode-select -p &>/dev/null; then
      break
    fi
    sleep 5
  done

  if ! xcode-select -p &>/dev/null; then
    echo "Xcode Command Line Tools installation did not complete." >&2
    exit 1
  fi
fi


# Install Rosetta 2
if [[ "$(uname -m)" == "arm64" ]]; then
  if ! /usr/bin/arch -x86_64 /usr/bin/true &>/dev/null; then
    echo "Installing Rosetta 2..."
    sudo softwareupdate --agree-to-license --install-rosetta
  fi
fi


# Dotfiles
mkdir -p "$PERSONAL_PROJECTS"

if [ -d "$DOTFILES/.git" ]; then
  echo "Updating existing dotfiles clone..."
  git -C "$DOTFILES" pull --ff-only --no-autostash \
    || echo "Could not update the dotfiles. Continuing with the version in $DOTFILES."
elif [ -e "$DOTFILES" ]; then
  echo "Error: $DOTFILES exists but is not a Git repository." >&2
  exit 1
else
  echo "Cloning dotfiles..."
  git clone https://github.com/lvieirajr/dotfiles.git "$DOTFILES"
fi


# Homebrew
if [ ! -x "$HOMEBREW/bin/brew" ]; then
  echo "Setting up Homebrew..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

if [ ! -x "$HOMEBREW/bin/brew" ]; then
  echo "Homebrew installation failed." >&2
  exit 1
fi

eval "$("$HOMEBREW/bin/brew" shellenv)"

brew bundle install --file="$DOTFILES/Brewfile"

if [ -d "$HOMEBREW/share" ]; then
  chmod go-w "$HOMEBREW/share"
fi

if [ -d "$HOMEBREW/share/zsh" ]; then
  chmod -R go-w "$HOMEBREW/share/zsh"
fi


# 1Password SSH agent (commits are signed with a key that lives in 1Password)
signing_key="$(git config --file "$DOTFILES/.gitconfig" user.signingkey)"

has_signing_key() {
  SSH_AUTH_SOCK="$ONEPASSWORD_AGENT" ssh-add -L 2>/dev/null | grep -F -- "$signing_key" >/dev/null
}

if ! has_signing_key; then
  open -a "1Password" || true
  echo "Sign in to 1Password, then turn on Settings > Developer > Use the SSH agent."

  until has_signing_key; do
    read -p "Press Enter to check again, or type 'skip' to continue without it: " -r answer
    if [[ "$answer" == "skip" ]]; then
      echo "Skipped. Git commits will fail until the 1Password SSH agent is on."
      break
    fi
  done
fi


# Oh My ZSH
if [ ! -d "$OH_MY_ZSH" ]; then
  echo "Installing Oh My Zsh..."
  RUNZSH=no CHSH=no KEEP_ZSHRC=yes /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi


# Powerlevel10k
if [ ! -d "$POWERLEVEL10K" ]; then
  echo "Installing Powerlevel10k..."
  git clone --depth=1 https://github.com/romkatv/powerlevel10k.git "$POWERLEVEL10K"
fi


# Link dotfiles into the home directory
echo "Linking dotfiles..."
/bin/bash "$DOTFILES/link.sh"


# macOS preferences
echo "Applying macOS preferences..."
/bin/bash "$DOTFILES/macos.sh"


# Mise
if [ ! -x "$MISE" ]; then
  echo "Installing Mise-en-place..."
  curl -fsSL https://mise.run | sh
fi

echo "Installing Mise tools..."
"$MISE" install


# GitHub CLI
if ! "$MISE" exec -- gh auth status --hostname github.com &>/dev/null; then
  echo "Signing in to GitHub..."
  "$MISE" exec -- gh auth login --hostname github.com --git-protocol ssh --skip-ssh-key --web \
    || echo "GitHub sign-in did not complete. Run 'gh auth login' later."
fi


# App Store apps (last, because they are slow and need an App Store account)
if ! brew bundle check --no-upgrade --file="$DOTFILES/Brewfile.appstore" &>/dev/null; then
  open -a "App Store" || true
  echo "Sign in to the App Store to install the remaining apps (Xcode is a large download)."

  while true; do
    read -p "Press Enter to install, or type 'skip' to finish without them: " -r answer
    if [[ "$answer" == "skip" ]]; then
      echo "Skipped. Run this later: brew bundle install --file=\"$DOTFILES/Brewfile.appstore\""
      break
    fi

    if brew bundle install --no-upgrade --file="$DOTFILES/Brewfile.appstore"; then
      break
    fi
    echo "App Store install failed. Check that you are signed in."
  done
fi


echo "Setup complete. Log out and back in to finish applying the macOS preferences."
