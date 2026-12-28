# TODO

_Updated 2026-12-28 on theofdesktop_

## Goal
One shared desktop config across the screen machines, applied with `install.sh`.

## State
- `install.sh` is applied on dell7450 and theofdesktop; minidell: see its note in `~/projects/knowledge/machines/`.
- Vim: the current setup is applied on all three machines. Neovim runs on theofdesktop and the shell VM (where infra's playbook installs these dotfiles), and edits the org files on both.
- Tmux: mouse on, and copies reach the desktop clipboard; both work on minidell. theofdesktop has pulled them (not tried there yet), dell7450 still has to; a running tmux needs `tmux source-file ~/.tmux.conf`; under Wayland the clipboard also needs `wl-clipboard`.
- nc-sync runs on minidell. dell7450: see the to-do in its machine note. theofdesktop: left off (the user, 2026-12-28).

## Next
- [ ] Shell VM: `touch ~/.gitconfig` (or re-run `install.sh`), so that `git config --global` doesn't write into this repo (README, `gitconfig`)
- [ ] `scripts/create_desktop_cmd` writes to the literal path `"~/.local/share/applications"` (quoted `~` is not expanded, and it's a folder, not a file): fix or drop.

## Open questions
- Per-machine branches (as `42conf`, `t580`, `coc` were, 2018–2022) or one `master` with machine checks inside the files?
- `setup.py` used to run `chsh -s /bin/zsh`; `install.sh` doesn't change the login shell (dell7450 runs bash). Should it?
- Vim: Vundle is barely maintained and can't pin plugin commits. Keep it, or move to vim-plug (pinning), Vim's native packages, or Neovim's `vim.pack` if Neovim stays?
