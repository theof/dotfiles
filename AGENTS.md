# dotfiles

The desktop setup shared by the user's screen machines: Bash, Zsh, Vim, Tmux, Alacritty, X, i3, Dunst, XDG user folders, and small scripts.

- `install.sh` links each file into `~` and each `scripts/*` file into `~/.local/bin` without its extension. Safe to re-run; a real file in the way is moved to `<file>.bak`. Same `link()` as `~/projects/knowledge/install.sh`.
- Edit files here, never the links in `~`.
- Add a file: put it here and add a `link` line to `install.sh`.
- Some files are rewritten by their program and can't be linked: Arduino IDE `~/.arduino15/preferences.txt`, Bitwig's binary prefs.
- `bashrc` is Debian's default `/etc/skel/.bashrc` plus a block of additions at the end. Each addition checks that its tool exists, so the same file works on every machine. When an installer (rustup, nvm…) appends to `~/.bashrc`, tidy its lines into that block.
- tmux recalculates automatic window names only when a window prints something. After changing `automatic-rename-format`, reload `tmux.conf`, then run `tmux set -g automatic-rename on` to refresh idle windows too.
