# TODO

_Updated 2026-12-17 on dell7450_

## Goal
One shared desktop config across the screen machines, applied with `install.sh`.

## State
- Moved from `~/dotfiles` to `~/projects/dotfiles` (2026-12-11); `setup.py` replaced by `install.sh`. Each other machine still has to apply it: see its note in `~/projects/knowledge/machines/`.
- Vim (2026-12-17): plugins audited and trimmed, speeddating added, ALE limited to files under `~/projects`, folds remembered with views. Applied on dell7450 and theofdesktop (there only `vimrc` was taken from `origin/master`; see its machine note).
- nc-sync (Nextcloud sync, 2026-12-17): running on minidell. dell7450 and theofdesktop: see the to-do in their machine notes.

## Next
- [ ] minidell: pull, `:PluginUpdate`, `:PluginClean`; rust.vim follows upstream's deleted `master`, so once: `rm -rf ~/.vim/bundle/rust.vim` and `:PluginInstall`.
- [ ] `scripts/create_desktop_cmd` writes to the literal path `"~/.local/share/applications"` (quoted `~` is not expanded, and it's a folder, not a file): fix or drop.

## Open questions
- Per-machine branches (as `42conf`, `t580`, `coc` were, 2018–2022) or one `master` with machine checks inside the files?
- `setup.py` used to run `chsh -s /bin/zsh`; `install.sh` doesn't change the login shell (dell7450 runs bash). Should it?
- Vim: Vundle is barely maintained and can't pin plugin commits. Keep it, or move to vim-plug (pinning) or Vim's native packages?
