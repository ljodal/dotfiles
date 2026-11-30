#!/bin/sh
#
# Symlink everything in home/ into $HOME. Files are linked one by one, so
# directories like ~/.config can contain other things as well. An existing
# file is moved to <name>.bak first. Safe to run again.
#
set -eu

cd "$(dirname "$0")/home"

find . -type f ! -name .DS_Store | while read -r file; do
    file="${file#./}"
    src="$PWD/$file"
    dst="$HOME/$file"

    mkdir -p "$(dirname "$dst")"
    if [ -e "$dst" ] && [ ! -L "$dst" ]; then
        mv "$dst" "$dst.bak"
        echo "Moved existing $dst to $dst.bak"
    fi
    ln -sfn "$src" "$dst"
    echo "Linked $dst"
done
