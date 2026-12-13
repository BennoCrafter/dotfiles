#!/bin/sh
set -e
DOT="$HOME/dotfiles"

if ! [ -x /opt/homebrew/bin/brew ]; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

# Nix + nix-darwin apply flake.nix: macOS settings, Dock, Brewfile apps
if ! [ -x /nix/var/nix/profiles/default/bin/nix ]; then
  curl -fsSL https://install.determinate.systems/nix | sh -s -- install --no-confirm
fi
sudo /nix/var/nix/profiles/default/bin/nix run nix-darwin/master#darwin-rebuild -- switch --flake "$DOT#mac"

for f in zprofile zshrc gitconfig; do
  target="$HOME/.$f"
  [ -e "$target" ] && ! [ -L "$target" ] && mv "$target" "$target.backup"
  ln -sf "$DOT/$f" "$target"
done

# link each file in config/ into ~/.config/ (per file: apps keep their own state next to it)
find "$DOT/config" -type f ! -name .DS_Store | while IFS= read -r src; do
  target="$HOME/.config/${src#"$DOT/config/"}"
  mkdir -p "$(dirname "$target")"
  [ -e "$target" ] && ! [ -L "$target" ] && mv "$target" "$target.backup"
  ln -sf "$src" "$target"
done

# wallpaper on every display (no nix-darwin option for it)
osascript -e "tell application \"System Events\" to tell every desktop to set picture to POSIX file \"$DOT/wallpaper/1.png\""

echo "Done. Log out and back in for the trackpad settings. See README.md for manual steps."
