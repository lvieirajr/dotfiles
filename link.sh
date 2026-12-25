#!/bin/bash
# Symlinks the dotfiles into $HOME. Safe to re-run.
# Anything already in the way is moved to ~/.dotfiles-backup/<timestamp>/.

set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
BACKUP="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"

FILES=(
  .config/ghostty/config
  .config/git/allowed_signers
  .config/git/attributes
  .config/git/ignore
  .config/mise/config.toml
  .editorconfig
  .gitconfig
  .hushlogin
  .ssh/config
  .zshrc
)


# link <file in the repo> [path in $HOME, when it is different]
link() {
  local file="${2:-$1}"
  local source="$DOTFILES/$1"
  local target="$HOME/$file"

  if [[ ! -f "$source" ]]; then
    echo "Error: $source does not exist." >&2
    return 1
  fi

  if [[ -L "$target" && "$(readlink "$target")" == "$source" ]]; then
    return 0
  fi

  if [[ -e "$target" || -L "$target" ]]; then
    mkdir -p "$(dirname "$BACKUP/$file")"
    mv "$target" "$BACKUP/$file"
    echo "Backed up ~/$file to $BACKUP/$file"
  fi

  mkdir -p "$(dirname "$target")"
  ln -s "$source" "$target"
  echo "Linked ~/$file"
}


# known_hosts is written to by ssh, so add what is missing instead of linking it
merge_known_hosts() {
  local target="$HOME/.ssh/known_hosts"
  local line

  touch "$target"

  # Make sure the first appended entry starts on its own line
  if [[ -s "$target" && -n "$(tail -c 1 "$target")" ]]; then
    echo >> "$target"
  fi

  while IFS= read -r line || [[ -n "$line" ]]; do
    if [[ -n "$line" ]] && ! grep -qxF -- "$line" "$target"; then
      echo "$line" >> "$target"
    fi
  done < "$DOTFILES/.ssh/known_hosts"
}


if [[ ! -d "$HOME/.ssh" ]]; then
  mkdir -m 700 "$HOME/.ssh"
fi

for file in "${FILES[@]}"; do
  link "$file"
done

# Claude Code and Codex share one file, but each reads it from its own path
link .agents/AGENTS.md .claude/CLAUDE.md
link .agents/AGENTS.md .codex/AGENTS.md

merge_known_hosts

echo "Dotfiles linked."
