#!/bin/bash
# Only run against the fresh, private staging tree.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
root="${1:?}/linux"
for file in engine/fexdarwin-run graphics/bin/virgl_test_server; do
    [ -x "$root/$file" ] && [ ! -e "$root/$file.original" ] || exit 1
done
for file in engine/fexdarwin-run graphics/bin/virgl_test_server; do
    mv "$root/$file" "$root/$file.original"
    install -m 755 "$here/${file%%/*}.sh" "$root/$file"
done
printf '%s\n' EasyAntiCheat.exe > "$root/wine/lib/wine/wine32-programs"
printf '%s\n' 'BattleBit kit v1' > "$root/battlebit-kit.txt"
