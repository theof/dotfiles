# dotfiles: to do

As of 2026-12-11. Moved from `~/dotfiles` to `~/projects/dotfiles`; `setup.py` replaced by `install.sh`. Each other machine still has to apply it: see its note in `~/projects/knowledge/machines/`.

## Next
- `scripts/create_desktop_cmd` writes to the literal path `"~/.local/share/applications"` (quoted `~` is not expanded, and it's a folder, not a file): fix or drop.
- `setup.py` used to run `chsh -s /bin/zsh`; `install.sh` doesn't change the login shell (dell7450 runs bash).
