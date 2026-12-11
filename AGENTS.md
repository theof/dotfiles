# dotfiles

The desktop setup shared by the user's screen machines: Zsh, Vim, Tmux, Alacritty, X, i3, Dunst, XDG user folders, and small scripts.

- `install.sh` links each file into `~` and each `scripts/*` file into `~/.local/bin` without its extension. Safe to re-run; a real file in the way is moved to `<file>.bak`. Same `link()` as `~/projects/knowledge/install.sh`.
- Edit files here, never the links in `~`.
- Add a file: put it here and add a `link` line to `install.sh`.
- Some files are rewritten by their program and can't be linked: Arduino IDE `~/.arduino15/preferences.txt`, Bitwig's binary prefs.
- Machine-specific settings (`~/.bashrc` on Debian, `PICO_SDK_PATH`) stay out of this repo.
