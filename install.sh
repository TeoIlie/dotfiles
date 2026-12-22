#!/usr/bin/env bash
# Symlink the configs in this repo into place. Safe to re-run: links that
# already point here are skipped, and existing files are backed up first.
set -euo pipefail

case "$(uname)" in
  Linux|Darwin) ;;
  *) echo "Linux or macOS only"; exit 1 ;;
esac

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP="$HOME/.dotfiles_backup/$(date +%Y%m%d-%H%M%S)"

# "source in repo:target on this machine"
LINKS=(
  "tmux/tmux.conf:$HOME/.config/tmux/tmux.conf"
  "tmux/clipboard.sh:$HOME/.config/tmux/clipboard.sh"
  "starship/starship.toml:$HOME/.config/starship.toml"
  "blesh/blerc:$HOME/.blerc"
  "bash/aliases:$HOME/.bash_aliases_shared"
  "git/aliases:$HOME/.config/git/aliases"
  "git/git-sw:$HOME/.local/bin/git-sw"
  "claude/hooks/notify.sh:$HOME/.claude/hooks/notify.sh"
)

for entry in "${LINKS[@]}"; do
  src="$DOTFILES/${entry%%:*}"
  dst="${entry#*:}"

  if [ "$(readlink "$dst" 2>/dev/null)" = "$src" ]; then
    echo "ok       $dst"
    continue
  fi

  # A symlink holds no data (e.g. a stale one left after moving this repo),
  # so replace it directly; only real files get backed up.
  if [ -L "$dst" ]; then
    rm "$dst"
  elif [ -e "$dst" ]; then
    mkdir -p "$BACKUP"
    mv "$dst" "$BACKUP/"
    echo "backup   $dst -> $BACKUP/"
  fi

  mkdir -p "$(dirname "$dst")"
  ln -s "$src" "$dst"
  echo "linked   $dst -> $src"
done

# Reload tmux if a server is running
if command -v tmux >/dev/null && tmux info >/dev/null 2>&1; then
  tmux source-file "$HOME/.config/tmux/tmux.conf" && echo "reloaded tmux"
fi

# Warn about anything the configs need but this script doesn't install
for cmd in tmux starship jq fzf; do
  command -v "$cmd" >/dev/null || echo "missing  $cmd (see README)"
done
case ":$PATH:" in
  *":$HOME/.local/bin:"*) ;;
  *) echo "warning  ~/.local/bin isn't on PATH, so git sw won't run (see README)" ;;
esac
git config --global --get-all include.path 2>/dev/null | grep -qF "config/git/aliases" ||
  echo "warning  shared git aliases aren't included in your git config (see README)"
[ ! -e "$HOME/.tmux.conf" ] ||
  echo "warning  ~/.tmux.conf exists and tmux loads it too; delete it"

if [ "$(uname)" = Linux ]; then
  for cmd in notify-send paplay; do
    command -v "$cmd" >/dev/null || echo "missing  $cmd (see README)"
  done
  command -v wl-copy >/dev/null || command -v xclip >/dev/null ||
    echo "missing  xclip or wl-copy (tmux copies in gnome-terminal; see README)"
  [ -e /usr/share/sounds/freedesktop/stereo/complete.oga ] ||
    echo "missing  notification sounds (install sound-theme-freedesktop)"
  # Omarchy's ~/.bashrc enables starship by sourcing Omarchy's default/bash/rc
  grep -qsE "starship init|/default/bash/rc" "$HOME/.bashrc" ||
    echo "warning  starship isn't enabled in ~/.bashrc (see README)"
  grep -qsF ".bash_aliases_shared" "$HOME/.bashrc" ||
    echo "warning  shared aliases aren't loaded in ~/.bashrc (see README)"
  # ble.sh is optional: without it, ~/.blerc is never read
  if [ ! -f "$HOME/.local/share/blesh/ble.sh" ]; then
    echo "optional ble.sh isn't installed; ~/.blerc is unused (see README)"
  elif ! grep -qs "blesh/ble.sh" "$HOME/.bashrc"; then
    echo "warning  ble.sh isn't loaded in ~/.bashrc (see README)"
  fi
else
  # macOS uses zsh by default
  grep -qs "starship init" "$HOME/.zshrc" ||
    echo "warning  starship isn't enabled in ~/.zshrc (see README)"
  grep -qsF ".bash_aliases_shared" "$HOME/.zshrc" ||
    echo "warning  shared aliases aren't loaded in ~/.zshrc (see README)"
  [ -x "$HOME/Applications/ClaudeNotifier.app/Contents/MacOS/terminal-notifier" ] ||
    echo "missing  ClaudeNotifier.app; notify.sh falls back to osascript (see README)"
fi
