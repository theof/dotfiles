#!/usr/bin/env bash
# Two-way sync of chosen Nextcloud folders with nextcloudcmd. Run every 10 minutes by nc-sync.timer.
# Needs: nextcloud-desktop-cmd, libnotify-bin, and an app password in ~/.netrc (chmod 600):
#   machine cloud.theof.fr login theof password <app password>
# Documents is always synced. Extra folders are opt-in per machine: list their server names, one per
# line, in ~/.config/nc-sync/opt-in (e.g. "dj"); each syncs with ~/<name>.
# Offline: skips quietly. A failed sync or a new conflicted copy: desktop notification + journal.
set -u
URL=https://cloud.theof.fr:4443
PAIRS=("Documents:$HOME/Documents")   # remote folder : local folder
optin="${XDG_CONFIG_HOME:-$HOME/.config}/nc-sync/opt-in"
[ -f "$optin" ] && while read -r name; do [ -n "$name" ] && PAIRS+=("$name:$HOME/$name"); done < <(grep -o '^[^#]*' "$optin" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')

warn() { echo "$1: $2" >&2; notify-send -u critical -a nc-sync "$1" "$2" 2>/dev/null; }

curl -sf -o /dev/null --max-time 15 "$URL/status.php" || { echo "server unreachable, skipped"; exit 0; }

state="${XDG_STATE_HOME:-$HOME/.local/state}/nc-sync"; mkdir -p "$state"
[ -e "$state/last-run" ] || touch "$state/last-run"
touch "$state/this-run"
status=0
for p in "${PAIRS[@]}"; do
  remote=${p%%:*}; dir=$(readlink -f "${p#*:}")
  [ -d "$dir" ] || { warn "nc-sync: $remote" "local folder ${p#*:} is missing"; status=1; continue; }
  echo "syncing /$remote <-> $dir"
  if ! out=$(nextcloudcmd -n -h --non-interactive --path "/$remote" "$dir" "$URL" 2>&1); then
    warn "nc-sync: $remote failed" "$(tail -n 3 <<<"$out")"; status=1
  fi
  conflicts=$(find "$dir" -newer "$state/last-run" \( -name '*(conflicted copy*' -o -name '*_conflict-*' \) | head -n 5)
  [ -n "$conflicts" ] && warn "nc-sync: conflict in $remote" "$conflicts"
done
mv "$state/this-run" "$state/last-run"
exit $status
