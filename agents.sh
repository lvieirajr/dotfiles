#!/bin/bash
# Connects Claude Code and Codex to Slack, Sentry and Datadog. T3 Code uses the same settings.
# Safe to re-run: sign-ins that already work are skipped.

set -euo pipefail

export PATH="$HOME/.local/share/mise/shims:/opt/homebrew/bin:$PATH"

PUP_CONFIG="$HOME/.config/pup/config.yaml"
SENTRY="$HOME/.local/share/mise/shims/sentry"
SENTRY_COMPANIES=(datafold sinatra)


# Returns 1 when the sign-in is skipped or fails, so the rest of the script still runs
sign_in() {
  local name="$1"
  local answer
  shift

  read -p "Press Enter to sign in to $name, or type 'skip': " -r answer
  if [[ "$answer" == "skip" ]]; then
    echo "Skipped $name."
    return 1
  fi

  "$@" || { echo "$name sign-in did not complete. Run agents.sh again later."; return 1; }
}


# Datadog (read-only)
if ! grep -q '^site:' "$PUP_CONFIG" 2>/dev/null; then
  read -p "Datadog site, from its web address (e.g. us5.datadoghq.com), or Enter to skip: " -r site
  if [[ -n "$site" ]]; then
    mkdir -p "$(dirname "$PUP_CONFIG")"
    echo "site: $site" >> "$PUP_CONFIG"
  fi
fi

if grep -q '^site:' "$PUP_CONFIG" 2>/dev/null; then
  if ! pup auth status 2>/dev/null | grep -q '"authenticated": *true'; then
    sign_in "Datadog" pup auth login --read-only || true
  fi
fi

for skill in dd-pup dd-logs dd-apm dd-monitors; do
  pup skills install claude --name "$skill" >/dev/null
  pup skills install codex --name "$skill" >/dev/null
done


# Sentry (read-only). Each company has its own account, so each gets its own login folder and MCP server.
# Both agents share the sign-ins.
for company in "${SENTRY_COMPANIES[@]}"; do
  server="sentry-$company"
  config_dir="$HOME/.config/$server"

  if ! SENTRY_CONFIG_DIR="$config_dir" sentry auth status &>/dev/null; then
    echo "Approve the next sign-in with your $company Sentry account. Switch accounts in the browser first if needed."
    sign_in "Sentry for $company" env SENTRY_CONFIG_DIR="$config_dir" sentry auth login --read-only || continue
  fi

  if ! claude mcp get "$server" 2>/dev/null | grep -qF "$SENTRY"; then
    claude mcp add --scope user "$server" --env SENTRY_CONFIG_DIR="$config_dir" -- "$SENTRY" mcp
  fi

  if ! codex mcp get "$server" 2>/dev/null | grep -qF "$SENTRY"; then
    codex mcp add "$server" --env SENTRY_CONFIG_DIR="$config_dir" -- "$SENTRY" mcp
  fi
done


# Slack. Each agent has its own plugin and sign-in.
if ! claude plugin list 2>/dev/null | grep -q 'slack@'; then
  claude plugin marketplace add anthropics/claude-plugins-official &>/dev/null || true
  claude plugin install slack@claude-plugins-official || echo "Could not install Claude's Slack plugin."
fi

# The name of OpenAI's marketplace depends on how Codex is signed in
if ! codex plugin list 2>/dev/null | grep -E '^slack@openai' | grep -qv 'not installed'; then
  slack_plugin="$(codex plugin list 2>/dev/null | grep -oE '^slack@openai[a-z-]*' | head -1 || true)"
  if [[ -n "$slack_plugin" ]]; then
    codex plugin add "$slack_plugin" || echo "Could not install Codex's Slack plugin."
  else
    echo "Codex has no Slack plugin yet. Sign in to Codex, then run agents.sh again."
  fi
fi

if claude mcp get plugin:slack:slack 2>/dev/null | grep -q 'Needs authentication'; then
  sign_in "Slack for Claude Code" claude mcp login plugin:slack:slack || true
fi

if codex mcp list 2>/dev/null | grep -qE '^slack .*Not logged in'; then
  sign_in "Slack for Codex" codex mcp login slack || true
fi


echo "Agent tools are set up."
