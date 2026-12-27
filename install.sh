#!/usr/bin/env bash
# Link the desktop setup (shell, editor, terminal, window manager, scripts) into ~.
# Safe to re-run. Existing files that would be replaced are moved to <file>.bak.
set -euo pipefail
D="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"

link() {  # link <target> <link-path>
  local target=$1 path=$2
  mkdir -p "$(dirname "$path")"
  if [ -L "$path" ]; then ln -sfn "$target" "$path"
  elif [ -e "$path" ]; then mv "$path" "$path.bak"; echo "backed up $path -> $path.bak"; ln -s "$target" "$path"
  else ln -s "$target" "$path"; fi
  echo "linked $path"
}

link "$D/vimrc"         "$HOME/.vimrc"
link "$D/nvim/init.lua" "$HOME/.config/nvim/init.lua"
link "$D/tmux.conf"     "$HOME/.tmux.conf"
link "$D/zshrc"         "$HOME/.zshrc"
link "$D/zprofile"      "$HOME/.zprofile"
link "$D/bashrc"        "$HOME/.bashrc"
link "$D/gitconfig"     "$HOME/.config/git/config"
# Without ~/.gitconfig, `git config --global` would write into the linked file, i.e. this repo
[ -e "$HOME/.gitconfig" ] || { touch "$HOME/.gitconfig"; echo "created empty ~/.gitconfig"; }
link "$D/alacritty.yml" "$HOME/.alacritty.yml"
link "$D/Xresources"    "$HOME/.Xresources"
link "$D/xinitrc"       "$HOME/.xinitrc"
link "$D/i3config"      "$HOME/.config/i3/config"
link "$D/dunstrc"       "$HOME/.config/dunst/dunstrc"
# theofdesktop keeps its own copy, with Videos (~/Videos links to /data/Videos)
[ "$(hostname)" = theofdesktop ] || link "$D/user-dirs.dirs" "$HOME/.config/user-dirs.dirs"
link "$D/systemd/nc-sync.service" "$HOME/.config/systemd/user/nc-sync.service"
link "$D/systemd/nc-sync.timer"   "$HOME/.config/systemd/user/nc-sync.timer"

# Scripts: on PATH through ~/.local/bin, without their extension
for f in "$D"/scripts/*; do
  [ -f "$f" ] || continue
  b=$(basename "$f"); link "$f" "$HOME/.local/bin/${b%%.*}"
done

# Vim plugins
if [ ! -d "$HOME/.vim/bundle/Vundle.vim" ]; then
  git clone https://github.com/VundleVim/Vundle.vim.git "$HOME/.vim/bundle/Vundle.vim"
  vim +PluginInstall +qall
fi

# Leftovers of the old setup.py layout
[ -d "$HOME/scripts" ] && find "$HOME/scripts" -maxdepth 1 -type l \( -lname '*dotfiles/scripts/*' -o -lname '*dotfiles/./scripts/*' \) -delete && rmdir --ignore-fail-on-non-empty "$HOME/scripts"
for d in Public Templates Videos; do rmdir "$HOME/$d" 2>/dev/null && echo "removed empty ~/$d"; done
true
