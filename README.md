# dotfiles

My tmux, starship, ble.sh and Claude Code configs, shell and git aliases, and a
git branch picker, kept in sync across machines with git and symlinks.

The real files live in this repo. `install.sh` symlinks each one to where its
program expects it (the `LINKS` list at the top of the script shows what goes
where), so editing either path edits the same file.

## Supported systems

- **Ubuntu** 24.04+ (GNOME, X11 or Wayland)
- **Omarchy** (Arch Linux with Hyprland, Wayland)
- **macOS** 15+ (zsh, Ghostty)

The same files are used everywhere. The only per-platform branches are the
dependency checks at the end of `install.sh`, the clipboard tool
`tmux/clipboard.sh` runs (`pbcopy` on macOS; `wl-copy` or `xclip` on Linux),
and how `notify.sh` shows its popup (a custom-icon copy of terminal-notifier on
macOS, falling back to `osascript`; `notify-send` on Linux).

`tmux.conf` is Omarchy's default tmux config. It lives at
`~/.config/tmux/tmux.conf`, where Omarchy puts it, so `prefix q` (reload) works
on every machine. The comment at the top of the file lists what differs from
Omarchy's version: mainly the `C-a` prefix (Omarchy ships `C-Space`), and
`prefix ?` showing tmux's own key list when Omarchy isn't installed.

## Omarchy notes

Omarchy owns `~/.config/tmux/tmux.conf` and `~/.config/starship.toml` and
changes them in a few ways that matter here:

- **Updates can break the links.** `omarchy-update` sometimes edits these
  files. Most edits write through the symlink into this repo. Some (those using
  `sed -i`) replace the symlink with a plain file instead, and the repo
  silently stops tracking it. So after every `omarchy-update`, run:

  ```bash
  ~/2.Personal/dotfiles/install.sh          # relinks anything an update replaced
  git -C ~/2.Personal/dotfiles status       # shows edits written into the repo
  ```

  If `install.sh` prints a `backup` line, an update replaced that link. Diff
  the backed-up file against the repo to see what the update changed, and copy
  over anything you want to keep. Use `git checkout -- <file>` to undo repo
  edits you don't want.
- **`omarchy-refresh-tmux` overwrites the repo copy.** It copies Omarchy's
  default over `tmux.conf` through the link, which brings back the `C-Space`
  prefix and drops the `clipboard.sh` copy path. Use `git checkout -- tmux/tmux.conf` to undo it.
- **Themes still apply.** The tmux colours are named terminal colours (`blue`,
  `brightblack`), so they follow whichever Omarchy theme is active.
- **Starship is already enabled.** Omarchy's `~/.bashrc` sources Omarchy's
  `default/bash/rc`, which runs `starship init`, so you don't need to add it.
  `install.sh` recognises this.
- **Git config may be rewritten.** If an Omarchy update replaces
  `~/.config/git/config`, the include for the [shared git aliases](#git) goes
  with it. `install.sh` warns when it's missing.

## macOS notes

- **Option as Alt.** The `M-…` tmux bindings (`M-Enter`, `M-1`…`M-9`,
  `M-arrows`) need the Option key to send Alt. In Ghostty, add
  `macos-option-as-alt = true` to its config (Cmd+, opens it).
- **Old `~/.tmux.conf`.** tmux loads `~/.tmux.conf` as well as
  `~/.config/tmux/tmux.conf`, so leftover settings from it (e.g. a different
  `copy-command` or unbound keys) mix with this config. Move any existing one
  aside before linking; `install.sh` warns if it's there.
- **Notification permission.** `notify.sh` posts through
  `~/Applications/ClaudeNotifier.app` (see
  [Custom notification icon](#custom-notification-icon-macos)). Run from a
  terminal, it never gets a permission prompt: macOS marks it denied and it
  exits 3. Turn on **Claude Code** in System Settings → Notifications by hand,
  and again after each rebuild. Without the app, `notify.sh` falls back to
  `osascript`, which posts as Script Editor; grant that by running
  `display notification "test"` in Script Editor and clicking **Allow**.
- **Focus must be off.** Do Not Disturb or any Focus mode (e.g. Work) silently
  hides the popups and their sounds; `notify.sh` still exits 0, so nothing
  looks broken. Turn Focus off, or add Claude Code (or Script Editor, for the
  fallback) to that Focus's allowed apps.
- **Clipboard.** tmux copies go through OSC 52, which works in Ghostty but not
  in the VS Code terminal.

## Setup on a new machine

1. Install the dependencies:

   ```bash
   # Ubuntu (starship isn't in 24.04's apt)
   sudo apt install tmux jq fzf libnotify-bin pulseaudio-utils sound-theme-freedesktop
   curl -sS https://starship.rs/install.sh | sh

   # Omarchy (most of these are preinstalled)
   sudo pacman -S --needed tmux starship jq fzf libnotify sound-theme-freedesktop

   # macOS (jq ships with macOS 15)
   brew install tmux fzf
   curl -sS https://starship.rs/install.sh | sh
   ```

   Starship comes from its own installer rather than Homebrew because on Intel
   Macs Homebrew may have no prebuilt package and builds from source:
   `brew install starship` then compiles the whole Rust toolchain first (hours).
   tmux builds from source in a few minutes if needed.

   You also need:
   - tmux 3.3+ (for `display-popup -T` and `allow-passthrough`)
   - A [Nerd Font](https://www.nerdfonts.com) set as your terminal font (for the
     icons in the prompt's git status)
   - A clipboard path for tmux copies. tmux sends each copy two ways:
     - **OSC 52** (`set-clipboard on`), through the terminal. Works locally and
       over SSH, but only in terminals that support it (Alacritty, Kitty,
       Ghostty; not gnome-terminal or macOS Terminal.app).
     - **`tmux/clipboard.sh`** (`copy-command`), which runs `pbcopy` (macOS),
       `wl-copy` (Wayland) or `xclip` (X11) when the tmux client is on this
       machine's own desktop. This is what makes copying work in gnome-terminal
       (including over NoMachine) and Terminal.app. It does nothing for SSH clients, which rely on OSC 52. On
       Ubuntu, install `xclip` (`sudo apt install xclip`): it covers both X11
       and Wayland (through XWayland). If `wl-copy` is also installed, the
       script uses it on Wayland instead. Omarchy ships `wl-copy`, and macOS
       ships `pbcopy`.
   - Starship enabled in your shell: `eval "$(starship init bash)"` in `~/.bashrc`
     on Ubuntu (Omarchy already does this), or `eval "$(starship init zsh)"` in
     `~/.zshrc` on macOS
   - The shared aliases loaded in your shell: see [Shell aliases](#shell-aliases)
   - The shared git aliases included in your git config: see [Git](#git)
   - `~/.local/bin` on your PATH, for `git sw`. Ubuntu and Omarchy already have
     it; on macOS add `export PATH="$HOME/.local/bin:$PATH"` to `~/.zshrc`
   - Optionally, ble.sh: see [ble.sh (optional)](#blesh-optional)
2. Clone the repo and run the installer:

   ```bash
   git clone https://github.com/TeoIlie/dotfiles.git ~/2.Personal/dotfiles
   ~/2.Personal/dotfiles/install.sh
   ```

   The repo can live anywhere; `~/2.Personal/dotfiles` is just where it is on
   my machines, and the paths in this README assume it. `install.sh` finds the
   repo from its own location and links to it by absolute path, so if you move
   the repo later, run `install.sh` again to repoint the links. Existing config
   files are moved to `~/.dotfiles_backup/<timestamp>/` first, and re-running
   the script is safe. At the end it lists any missing dependencies or
   leftover files (like an old `~/.tmux.conf`); it doesn't install anything.
3. Add the Claude Code settings by hand, as described in [Claude Code](#claude-code).

## Daily usage

**Change a setting.** Edit the file either in the repo or at its usual path
(they're the same file), then reload:

```bash
tmux source-file ~/.config/tmux/tmux.conf   # or: prefix + q
```

Starship picks up changes on the next prompt, and ble.sh and aliases in new
shells.

**Save and share the change:**

```bash
cd ~/2.Personal/dotfiles
git add -A
git commit -m "tmux: describe the change"
git push
```

**Get changes on another machine:**

```bash
cd ~/2.Personal/dotfiles
git pull
tmux source-file ~/.config/tmux/tmux.conf
```

Pulled edits take effect immediately because the files are symlinked. You only
need to re-run `install.sh` after adding a new config to the repo.

## Shell aliases

`bash/aliases` (linked to `~/.bash_aliases_shared`) holds the aliases every
machine gets. Machine-specific ones go in `~/.bash_aliases`, which isn't synced.

Load the shared file by adding this line once per machine:

```bash
[ -f ~/.bash_aliases_shared ] && . ~/.bash_aliases_shared
```

- **Ubuntu:** in `~/.bashrc`, just above the block that loads `~/.bash_aliases`,
  so a local alias overrides a shared one with the same name.
- **Omarchy:** in `~/.bashrc`, after the line that sources Omarchy's
  `default/bash/rc`. Omarchy doesn't load `~/.bash_aliases`, so if you want local
  aliases too, add a similar line for it after this one.
- **macOS:** in `~/.zshrc`. The aliases must therefore work in zsh as well as bash.

## Git

**Aliases.** `git/aliases` (linked to `~/.config/git/aliases`) holds the git
aliases every machine gets (`git co`, `git br`, `git ci`, `git st`). Only
aliases are shared: name, email, credential helpers and other settings stay in
each machine's own git config. Load the shared file once per machine:

```bash
git config --global --add include.path ~/.config/git/aliases
```

This writes to whichever global config the machine uses (`~/.gitconfig` or
`~/.config/git/config`). The include goes at the end of that file, so a shared
alias wins over a local one with the same name.

**`git sw`.** `git/git-sw` (linked to `~/.local/bin/git-sw`) is an fzf branch
picker. Git runs any `git-<name>` program on your PATH as `git <name>`.

```bash
git sw          # pick a branch and switch to it
git sw login    # same, with "login" already typed into the search
```

- Local branches come first, newest first, then remote branches you have no
  local copy of. The preview shows the branch's last 20 commits.
- Picking a remote branch (e.g. `origin/feature-x`) creates a local
  `feature-x` that tracks it.
- The remote list is as of your last fetch, so run `git fetch` first if you
  expect new branches.
- Esc cancels. If `git switch` can't switch (uncommitted changes in the way,
  or the branch is checked out in another worktree), it says why and nothing
  changes.

## ble.sh (optional)

[ble.sh](https://github.com/akinomyoga/ble.sh) adds syntax highlighting and
autosuggestions to bash. `blesh/blerc` (linked to `~/.blerc`) sets its colours,
using only the 16 basic ones so they follow the terminal theme.

It's bash-only, and only ble.sh reads `~/.blerc`, so the link does nothing on
machines without ble.sh or on macOS with zsh. To use it:

1. Install it, from a temporary directory. Use this on Omarchy too, rather than
   the AUR package, so the path matches the lines below:

   ```bash
   curl -L https://github.com/akinomyoga/ble.sh/releases/download/nightly/ble-nightly.tar.xz | tar xJf -
   bash ble-nightly/ble.sh --install ~/.local/share
   ```

2. Add both lines to `~/.bashrc`. They do nothing if ble.sh isn't installed:

   ```bash
   # near the top
   [[ $- == *i* && -f ~/.local/share/blesh/ble.sh ]] && source -- ~/.local/share/blesh/ble.sh --noattach

   # at the very end, after starship, fzf and completion
   [[ ! ${BLE_VERSION-} ]] || ble-attach
   ```

## Claude Code

Two Claude Code customizations:

- **`notify.sh`** (in the repo): a hook that plays a sound and shows a desktop
  popup when a session finishes or needs your permission. On Linux, popups use
  normal urgency, so they expire on their own and respect Do Not Disturb. On
  macOS they're regular Notification Center banners with the Glass (finished)
  or Ping (needs permission) sound, and a custom icon (see below).
- **Model name** (settings only): a `statusLine` that shows the current model,
  dimmed, as `◆ Opus 5.5` on its own line under the prompt.

If you used the old `model-tail` mod, delete `~/.claude/mods/model-tail` and the
`CLAUDE_CODE_PLUGIN_DIRS` entry in `env`.

`~/.claude/settings.json` is **not** synced. Claude Code rewrites it itself, and
it holds machine- and work-specific settings that don't belong in a public repo.
On a new machine, merge these keys into it once (create the file if it doesn't
exist), then restart Claude Code:

```json
{
  "statusLine": {
    "type": "command",
    "command": "jq -r '\"\\u001b[2m◆ \" + (.model.display_name // \"unknown\") + \"\\u001b[0m\"'"
  },
  "hooks": {
    "Stop": [
      { "hooks": [{ "type": "command", "command": "~/.claude/hooks/notify.sh", "timeout": 10 }] }
    ],
    "Notification": [
      {
        "matcher": "permission_prompt|elicitation_dialog",
        "hooks": [{ "type": "command", "command": "~/.claude/hooks/notify.sh", "timeout": 10 }]
      }
    ]
  },
  "model": "opus",
  "editorMode": "vim",
  "tui": "fullscreen",
  "theme": "auto"
}
```

### Custom notification icon (macOS)

macOS takes a notification's icon from the sending app, and terminal-notifier
3.x dropped `-sender` and `-appIcon`. So `notify.sh` uses a copy of
[terminal-notifier](https://github.com/julienXX/terminal-notifier) with its own
icon and bundle ID:

1. Download `terminal-notifier-3.1.0.zip` from the project's GitHub releases
   and move `terminal-notifier.app` to `~/Applications`. (On Intel Macs
   `brew install terminal-notifier` builds from source and needs full Xcode.)
2. Build the copy from any square image, and re-run this to change the icon:

   ```bash
   ~/2.Personal/dotfiles/claude/hooks/make-notifier.sh /Applications/Ghostty.app/Contents/Resources/Ghostty.icns
   ```

3. Allow **Claude Code** in System Settings → Notifications, then test:

   ```bash
   ~/Applications/ClaudeNotifier.app/Contents/MacOS/terminal-notifier -message test; echo "exit $?"
   ```

   Exit 3 means permission is still off (`-diagnose` says why). If a banner
   shows the old icon, `killall NotificationCenter` clears the cache.

## Adding another config

1. Move the file into the repo, e.g. `mv ~/.config/foo/config ~/2.Personal/dotfiles/foo/config`.
2. Add a line to `LINKS` in `install.sh`: `"foo/config:$HOME/.config/foo/config"`.
3. Run `./install.sh` and commit.

Never commit secrets (tokens, SSH keys, `.env` files).
