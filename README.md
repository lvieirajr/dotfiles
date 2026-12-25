# Luis Vieira's DotFiles

## Setup:

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/lvieirajr/dotfiles/main/setup.sh)"
```

It is safe to re-run. It pauses when it needs you to:

1. Enter your password once, to turn on Touch ID for `sudo`
2. Name the computer
3. Sign in to 1Password and turn on its SSH agent
4. Sign in to GitHub
5. Sign in to the App Store, to install Xcode

## Linking:

`setup.sh` runs `link.sh`, which symlinks the dotfiles into your home directory, so editing either one edits the repo.
Existing files are moved to `~/.dotfiles-backup/`. To link again after adding a file to the list in `link.sh`:

```bash
~/Workspace/lvieirajr/dotfiles/link.sh
```

## Machine-specific settings:

This repo is public, so keep tokens, work emails and anything else for one machine in these files. They are optional and
stay out of the repo:

- `~/.zshrc.local`
- `~/.gitconfig.local`

## macOS preferences:

`setup.sh` also runs `macos.sh`. Log out and back in after running it.

```bash
~/Workspace/lvieirajr/dotfiles/macos.sh
```

## Raycast:

Raycast can't be set up from a script. In Raycast Settings, search for each command and record its hotkey:

| Command    | Hotkey            |
|------------|-------------------|
| Left Half  | `Cmd+Left Arrow`  |
| Right Half | `Cmd+Right Arrow` |
| Maximize   | `Cmd+Up Arrow`    |

## EasyCLIProxyAPI:

Homebrew's own catalog doesn't have it, so download it from the
[official releases](https://github.com/router-for-me/EasyCLIProxyAPI/releases).
