# dotfiles

my macos dotfiles

## new mac

```sh
xcode-select --install
git clone https://github.com/BennoCrafter/dotfiles ~/dotfiles
sh ~/dotfiles/scripts/install.sh
```

## Files

| File | What |
|---|---|
| `Brewfile` | apps and CLI tools |
| `zprofile` → `~/.zprofile` | PATH: Homebrew first, so `python3` is brew's, not macOS 3.9 |
| `zshrc` → `~/.zshrc` | aliases, prompt |
| `gitconfig` → `~/.gitconfig` | git user and settings |
| `flake.nix` | nix-darwin: System Settings, Dock, installs the Brewfile |
| `dock-apps.txt` | Dock apps in order (one path per line) |
| `config/zed/` → `~/.config/zed/` | Zed settings and keymap |
| `scripts/update.sh` | save current Brewfile + Dock order into the repo |
| `scripts/defaults.sh` | dump all macOS defaults to `defaults/all.txt`, non-noise ones as `defaults write` lines to `defaults/changed.txt` |
| `wallpaper/` | wallpapers |

## Keep it current

After installing apps or rearranging the Dock: `sh ~/dotfiles/scripts/update.sh`, then commit.

Changed something in System Settings:

1. `sh ~/dotfiles/scripts/defaults.sh` before the change (or have `defaults/changed.txt` committed)
2. change the setting, run `defaults.sh` again
3. `git -C ~/dotfiles diff defaults/changed.txt` shows the key; add it to `flake.nix`
4. `sudo darwin-rebuild switch --flake ~/dotfiles#mac` (new files must be `git add`ed first, flakes ignore untracked files)

## Manual steps

- [ ] Sign into iCloud
- [ ] Register mail accounts
