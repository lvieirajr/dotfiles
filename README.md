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
5. Sign in to Datadog, Sentry and Slack, for Claude Code and Codex
6. Sign in to the App Store, to install Xcode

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

## Claude Code and Codex:

`setup.sh` also runs `agents.sh`, which connects both agents to these tools. T3 Code uses the same settings.
Run it again whenever one of them is signed out:

```bash
~/Workspace/lvieirajr/dotfiles/agents.sh
```

| Tool       | Connection                  | Access              |
|------------|-----------------------------|---------------------|
| GitHub     | `gh`                        | Same as yours       |
| Slack      | Plugin (MCP) in each agent  | Same as yours       |
| Sentry     | `sentry` CLI and its MCP    | Read-only sign-in   |
| Datadog    | `pup` CLI and its skills    | Read-only sign-in   |
| AWS        | `aws`                       | Same as the profile |
| Kubernetes | `kubectl`                   | Same as the context |

Sentry has one sign-in and one MCP per company. To add a company, add it to `SENTRY_COMPANIES` in `agents.sh`.

Both agents read their instructions from `.agents/AGENTS.md`, which `link.sh` links to `~/.claude/CLAUDE.md` and
`~/.codex/AGENTS.md`.

AWS accounts and EKS clusters are different on each machine, so add them by hand:

```bash
aws configure sso --profile <name>
aws eks update-kubeconfig --profile <name> --name <cluster> --alias <name>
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
