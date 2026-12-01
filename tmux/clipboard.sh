#!/bin/sh
# tmux copy-command: copy stdin to this machine's clipboard, but only when the
# tmux client is on this machine's own desktop. tmux runs this with the
# session's environment, set by the client that attached last.
#
# SSH clients are skipped: their copies reach the clipboard where you're
# sitting through OSC 52 (set-clipboard). Writing here would instead hit this
# machine's desktop, or with `ssh -X`, run xclip through the X11 tunnel, which
# can hang ssh on logout and drops the copy when the connection closes.

[ -n "$SSH_CONNECTION" ] && exec cat >/dev/null

[ "$(uname)" = Darwin ] && exec pbcopy

[ -n "$WAYLAND_DISPLAY" ] && command -v wl-copy >/dev/null && exec wl-copy

# ":1" is a local X display; "localhost:10.0" is one forwarded over SSH
case "$DISPLAY" in
  :*) command -v xclip >/dev/null && exec xclip -selection clipboard -i ;;
esac

# No usable clipboard: drain stdin so tmux doesn't get a broken pipe
cat >/dev/null
