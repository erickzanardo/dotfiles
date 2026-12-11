#!/usr/bin/env bash
# Sets up nvim config from this repo on the current machine.
#   - symlinks init.vim into ~/.config/nvim
#   - generates ~/.config/nvim/coc-settings.json from coc-settings.json,
#     filling in this machine's Flutter SDK path (coc-flutter needs it, or the
#     Dart LSP never starts — see the comments in coc-settings.json)
# Safe to re-run. Pass a path to override Flutter detection:
#   ./install.sh /path/to/flutter
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
NVIM_DIR="$HOME/.config/nvim"
mkdir -p "$NVIM_DIR"

ln -sfn "$DOTFILES/init.vim" "$NVIM_DIR/init.vim"
echo "linked  $NVIM_DIR/init.vim -> $DOTFILES/init.vim"

FLUTTER_ROOT="${1:-}"
if [ -z "$FLUTTER_ROOT" ]; then
  if FLUTTER_BIN="$(command -v flutter)"; then
    FLUTTER_ROOT="$(dirname "$(dirname "$(readlink -f "$FLUTTER_BIN")")")"
  else
    echo "flutter not found on PATH; pass the SDK root: ./install.sh /path/to/flutter" >&2
    exit 1
  fi
fi

if [ ! -x "$FLUTTER_ROOT/bin/flutter" ]; then
  echo "$FLUTTER_ROOT does not look like a Flutter SDK (no bin/flutter)" >&2
  exit 1
fi

sed "s|/ABSOLUTE/PATH/TO/flutter|$FLUTTER_ROOT|" "$DOTFILES/coc-settings.json" \
  > "$NVIM_DIR/coc-settings.json"
echo "wrote   $NVIM_DIR/coc-settings.json (flutter.sdk.path = $FLUTTER_ROOT)"
echo "Done. In nvim run :PlugClean (removes unused plugins) and :CocRestart."
