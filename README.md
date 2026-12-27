# dotfiles

The desktop setup shared by the user's screen machines: Bash, Zsh, Git, Vim, Neovim, Tmux, Alacritty, X, i3, Dunst, XDG user folders, and small scripts.

- `install.sh` links each file into `~` and each `scripts/*` file into `~/.local/bin` without its extension. Safe to re-run; a real file in the way is moved to `<file>.bak`. Same `link()` as `~/projects/knowledge/install.sh`.
- Add a file: put it here and add a `link` line to `install.sh`.
- Some files are rewritten by their program and can't be linked: Arduino IDE `~/.arduino15/preferences.txt`, Bitwig's binary prefs.
- `bashrc` is Debian's default `/etc/skel/.bashrc` plus a block of additions at the end. Each addition checks that its tool exists, so the same file works on every machine. When an installer (rustup, nvm…) appends to `~/.bashrc`, tidy its lines into that block.
- `gitconfig` is linked to `~/.config/git/config`, not `~/.gitconfig`: identity and whatever `git config --global` or installers write stay in the untracked `~/.gitconfig`, which wins over it. `install.sh` creates it empty if missing: without it, `git config --global` writes into the linked file, so into this repo. Diffs use delta where it is installed (`sudo apt install git-delta`).
- tmux recalculates automatic window names only when a window prints something. After changing `automatic-rename-format`, reload `tmux.conf`, then run `tmux set -g automatic-rename on` to refresh idle windows too.

## Vim

- Plugins come from Vundle: latest commit of each repo, no pinning. After pulling a vimrc change, run `:PluginUpdate` (installs new plugins and follows a changed plugin URL by itself) and `:PluginClean` (deletes removed ones). It updates every plugin at once.
- A plugin whose upstream renames its default branch gets stuck: Vundle's clone fetches only the branch it was cloned on, so `:PluginUpdate` fails for it. Fix: delete its folder in `~/.vim/bundle` and `:PluginInstall` (rust.vim, `master` → `main`, 2026-12-17).
- ALE runs project code: `cargo check` (build scripts, proc macros) on open and save, rust-analyzer on `gd`/`gr`/`K`, the project's own `node_modules` eslint. So the vimrc turns ALE and its completion off for files outside `~/projects` (`g:ale_pattern_options`), and `gd`/`gr`/`K` fall back to Vim's keys there, because those ALE commands ignore `b:ale_enabled`. Checked 2026-12-17 with a `build.rs` that leaves a marker file.
- Folds are remembered with `mkview`/`loadview` in `~/.vim/view`. `viewoptions=folds,cursor` drops most local options, but `folds` still saves fold options (`foldmethod`, `foldexpr`…), which then override the filetype's folding. If a file's folding is wrong, delete its view. Views written before 2026-12-17 hold every option: delete those that contain `setlocal foldmethod` (done on theofdesktop 2026-12-18).
- Vim draws a closed fold in one colour (`Folded`), never with syntax colours; Neovim keeps them when `foldtext` is empty.

## Neovim

- `nvim/init.lua` sources the vimrc (same Vundle plugins in `~/.vim/bundle`) and adds nvim-orgmode with `vim.pack`, which needs Neovim ≥ 0.12 (Debian 13 ships 0.10.4). Its first start compiles a grammar: needs a C compiler. In use on theofdesktop since 2026-12-18, and on the shell VM.
- vim-orgmode is loaded only under Vim, so `:PluginClean` run from Neovim would delete it from `~/.vim/bundle`: run it from Vim.

## Nextcloud sync (nc-sync)

`scripts/nc-sync.sh` and `systemd/nc-sync.{service,timer}` replace the Nextcloud desktop app: every 10 minutes, `nextcloudcmd` syncs the server's `Documents` with `~/Documents`, both ways. Other folders are opt-in per machine: their names, one per line, in `~/.config/nc-sync/opt-in` (not tracked), each synced with `~/<name>` (e.g. `dj`). The rest of the server is reached with davfs. Offline runs are skipped; a failed sync or a new conflicted copy raises a desktop notification. Logs: `journalctl --user -u nc-sync`.

To enable on a machine, after `install.sh`:
1. `sudo apt install nextcloud-desktop-cmd libnotify-bin`
2. Create an app password (Nextcloud web → Settings → Security) and put it in `~/.netrc` (`chmod 600`): `machine cloud.theof.fr login theof password <app password>`.
3. Opt in to extra folders if wanted (`echo dj >> ~/.config/nc-sync/opt-in`). Make `~/Documents` (and each opted-in folder) a real folder, not a link, then run `nc-sync` once by hand and check the result.
4. `systemctl --user daemon-reload && systemctl --user enable --now nc-sync.timer`

- First sync over existing files: files present on both sides are downloaded and compared; identical ones stay as they are, with no conflicted copy (checked on minidell, 2026-12-17).
- Before opting in a folder, compare it with the server: a folder the old desktop app excluded can differ a lot (minidell's `dj` had 52.5 GB only local). See the tidy skill, "Nextcloud folders on disk".
- The old desktop app can be restarted over D-Bus even with its autostart entries gone: remove the `nextcloud-desktop` package.
