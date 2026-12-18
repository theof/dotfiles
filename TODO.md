# TODO

_Updated 2026-12-18 on dell7450_

## Goal
One shared desktop config across the screen machines, applied with `install.sh`.

## State
- Moved from `~/dotfiles` to `~/projects/dotfiles` (2026-12-11); `setup.py` replaced by `install.sh`. Done on dell7450 and theofdesktop (2026-12-18); minidell: see its note in `~/projects/knowledge/machines/`.
- Vim (2026-12-17/18): plugins audited and trimmed, speeddating added, ALE limited to files under `~/projects`, folds remembered with views, leader is space (no local leader). Applied on dell7450 and theofdesktop.
- Neovim (2026-12-18): `nvim/init.lua` reuses the vimrc and adds nvim-orgmode (keywords `TODO NEXT | DONE CNCL`, as in the old Spacemacs). Running on theofdesktop, which now edits org in Neovim; Emacs removed there.
- nc-sync (Nextcloud sync, 2026-12-17): running on minidell. dell7450 and theofdesktop: see the to-do in their machine notes.

## Next
- [ ] minidell: pull, `:PluginUpdate`, `:PluginClean`; rust.vim follows upstream's deleted `master`, so once: `rm -rf ~/.vim/bundle/rust.vim` and `:PluginInstall`. Then delete old views that hold options: `grep -l 'setlocal foldmethod' ~/.vim/view/* | xargs -d '\n' rm`.
- [ ] `scripts/create_desktop_cmd` writes to the literal path `"~/.local/share/applications"` (quoted `~` is not expanded, and it's a folder, not a file): fix or drop.

## Open questions
- Per-machine branches (as `42conf`, `t580`, `coc` were, 2018–2022) or one `master` with machine checks inside the files?
- `setup.py` used to run `chsh -s /bin/zsh`; `install.sh` doesn't change the login shell (dell7450 runs bash). Should it?
- Vim: Vundle is barely maintained and can't pin plugin commits. Keep it, or move to vim-plug (pinning), Vim's native packages, or Neovim's `vim.pack` if Neovim stays?
