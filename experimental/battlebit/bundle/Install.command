#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
base="$HOME/Library/Application Support/com.zagrios.obelisk/Voile"
stock="$base/v26.3.0-27"
current="$base/current"
idle() {
    if pgrep -x Obelisk >/dev/null || pgrep -x fexdarwin-run >/dev/null || pgrep -f '/fexdarwin-run.original( |$)' >/dev/null; then
        echo 'Quit Obelisk and its games before installing.' >&2
        exit 1
    fi
}
idle
test "$(uname -m)" = arm64
shasum -a 256 -c SHA256SUMS
mkdir -p "$base"
tmp=$(mktemp -d "$base/.battlebit.XXXXXXXX")
trap 'rm -rf "$tmp"' EXIT
if [[ ! -d "$stock" ]]; then
    echo 'Downloading original Voile v26.3.0-27...'
    curl -fLsS --proto '=https' --proto-redir '=https' --retry 3 https://github.com/Zagrios/Voile/releases/download/v26.3.0-27/voile-v26.3.0-27.tar.xz -o "$tmp/stock.tar.xz"
    echo "0af43dc4b6ae310e3007ca34af5cc0816bd0db5a454eece8b2cc6451146f66af  $tmp/stock.tar.xz" | shasum -a 256 -c -
    stock="$tmp/stock"
    mkdir "$stock"
    tar -xf "$tmp/stock.tar.xz" --strip-components 1 -C "$stock"
fi
tar -xf payload.tar.gz -C "$tmp"
bash stage-i386.sh "$stock" "$tmp/payload" "$tmp/next"
bash configure.sh "$tmp/next"
codesign --verify --strict "$tmp/next/linux/engine/fexdarwin-run.original"
idle
old=
if [[ -e "$current" || -L "$current" ]]; then
    old=$(mktemp -d "$base/previous.XXXXXXXX")
    mv "$current" "$old/current"
    echo "Backup: $old/current"
fi
if ! mv "$tmp/next" "$current"; then
    if [[ -n "$old" ]]; then mv "$old/current" "$current"; fi
    exit 1
fi
echo 'Runtime ready. Open the included official DMG to install Obelisk 0.6.4 if needed. Choose Wine Linux and DXMT.'
