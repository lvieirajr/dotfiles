# Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi


# Homebrew shell environment
eval "$(/opt/homebrew/bin/brew shellenv)"


# Env vars
export PATH="$HOME/.local/bin:$PATH"
export ZSH="$HOME/.oh-my-zsh"
FPATH="$HOMEBREW_PREFIX/share/zsh-completions:$FPATH"
ZSH_THEME="powerlevel10k/powerlevel10k"


# Zsh plugins
plugins=(common-aliases macos)


# Oh My Zsh
source "$ZSH/oh-my-zsh.sh"
SAVEHIST=50000  # Oh My Zsh saves only 10000
unalias cp mv rm  # common-aliases makes these ask for confirmation, which hangs scripts and agents
unalias fd  # common-aliases hides the fd tool behind a find shortcut


# Powerlevel10k
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh


# Fuzzy search (Ctrl+R history, Ctrl+T files, Option+C folders)
(( $+commands[fzf] )) && source <(fzf --zsh)


# Brew zsh plugins
source "$HOMEBREW_PREFIX/share/zsh-autosuggestions/zsh-autosuggestions.zsh"
source "$HOMEBREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"


# Mise en place shell environment
eval "$(~/.local/bin/mise activate zsh)"


# Lock computer and activate ScreenSaver
function afk() {
  open -a /System/Library/CoreServices/ScreenSaverEngine.app/Contents/MacOS/ScreenSaverEngine
}


# Upgrade all Brew and Mise dependencies, Oh My Zsh and Powerlevel10k
function up() {
  brew update && brew upgrade --greedy && brew autoremove && brew cleanup \
    && mise up \
    && "$ZSH/tools/upgrade.sh" \
    && git -C "$ZSH_CUSTOM/themes/powerlevel10k" pull \
    && brew doctor
}


# Get most up-to-date state of the git branch
function gitup() {
  if [ "$1" ]; then
    git checkout "$1"
  fi

  git pull
}


# Go to a specific project in the Workspace
function work() {
  # Zsh arrays
  local -a matches match_paths
  local target="$1"  # The folder name or path to search for
  local flag="$2"    # Optional flag: -o (organization), -p (project), or -f (full)
  local base_dir="$HOME/Workspace"

  setopt localoptions null_glob  # Don't choke on empty globs

  # If no argument is given, just cd into Workspace
  if [ -z "$target" ]; then
    cd "$base_dir" || return
    return 0
  fi

  ####################################################
  # Search "project" folders (any organization/project)
  # Return codes:
  #   0 -> exactly one match
  #   1 -> multiple matches
  #   2 -> no matches
  ####################################################
  function search_project() {
    matches=()
    match_paths=()

    for org_dir in "$base_dir"/*; do
      for proj_dir in "$org_dir"/*; do
        if [ -d "$proj_dir" ] && [[ "$(basename "$proj_dir")" == "$target" ]]; then
          matches+=("$(basename "$org_dir")")
          match_paths+=("$proj_dir")
        fi
      done
    done

    if [ "${#matches[@]}" -gt 1 ]; then
      echo "work: Multiple projects named '$target' found under different organizations:"
      for m in "${matches[@]}"; do
        echo "  - $m"
      done
      return 1  # multiple matches
    fi

    if [ "${#matches[@]}" -eq 1 ]; then
      cd "${match_paths[1]}" || return
      return 0  # found one match
    fi

    return 2    # no matches
  }

  ####################################################
  # Search "full" path:
  #   0 -> exactly one match
  #   1 -> multiple (if you want that scenario)
  #   2 -> no matches
  ####################################################
  function search_full() {
    local full_path="$base_dir/$target"

    # Direct folder under ~/Workspace
    if [ -d "$full_path" ]; then
      cd "$full_path" || return
      return 0
    fi

    # Otherwise check if it's an organization/project combo
    for org_dir in "$base_dir"/*; do
      for proj_dir in "$org_dir"/*; do
        if [ -d "$proj_dir" ] && [[ "$org_dir/$(basename "$proj_dir")" == "$full_path" ]]; then
          cd "$proj_dir" || return
          return 0
        fi
      done
    done
    return 2
  }

  ####################################################
  # Search "organization" folders (top level only)
  #   0 -> found
  #   2 -> not found
  ####################################################
  function search_org() {
    for org_dir in "$base_dir"/*; do
      if [ -d "$org_dir" ] && [[ "$(basename "$org_dir")" == "$target" ]]; then
        cd "$org_dir" || return
        return 0
      fi
    done
    return 2
  }

  # Helper to stop searching if we get return=1 or 0
  # usage: run_search search_function_name
  #  - If 0, we return immediately (success).
  #  - If 1, we return immediately (multiple matches).
  #  - If 2, keep going.
  function run_search() {
    "$1"
    local code=$?
    if [ $code -eq 0 ] || [ $code -eq 1 ]; then
      return $code
    fi
    # otherwise, code == 2 (not found), keep going
    return 2
  }

  # If the user specified a flag, use that specific search only
  case "$flag" in
    -p)  # Project
      run_search search_project
      case $? in
        0) return 0 ;;
        1) return 1 ;;
      esac
      echo "work: '$target' not found as a project"
      return 1
      ;;
    -f)  # Full path
      run_search search_full
      case $? in
        0) return 0 ;;
        1) return 1 ;;
      esac
      echo "work: '$target' not found as a full path in $base_dir"
      return 1
      ;;
    -o)  # Organization
      run_search search_org
      case $? in
        0) return 0 ;;
        1) return 1 ;;  # not used for organization
      esac
      echo "work: '$target' not found as an organization"
      return 1
      ;;
  esac

  # Otherwise, do the default order: project -> full -> organization
  run_search search_project
  case $? in
    0) return 0 ;;
    1) return 1 ;;
  esac

  run_search search_full
  case $? in
    0) return 0 ;;
    1) return 1 ;;
  esac

  run_search search_org
  case $? in
    0) return 0 ;;
    1) return 1 ;;
  esac

  # If all returned 2 (no matches)
  echo "work: '$target' not found"
  return 1
}


# Settings for this machine only (tokens, work tools). Not in the repo.
[[ ! -f ~/.zshrc.local ]] || source ~/.zshrc.local
