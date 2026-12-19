#!/bin/bash
set -euo pipefail
B=$(cd "$(dirname "$0")" && pwd)
payload=$1
voile=$2
dmg=$3
mkdir -p "$4"
dist=$(cd "$4" && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
kit="$tmp/Obelisk-BattleBit"
mkdir "$kit"
echo "1684f0cdea69a38770e70a934f75054454d9bd16f79571e0074292e11dec330c  $dmg" | shasum -a 256 -c -
(cd "$payload"; shasum -a 256 -c SHA256SUMS >/dev/null)
cp -p "$B"/bundle/*.sh "$B"/bundle/*.command "$B"/bundle/*.md "$voile/scripts/stage-i386.sh" "$dmg" "$kit/"
project=${5:-$(dirname "$voile")}
wine=${WINE_SOURCE:-$voile/wine}
lkd=$project/voile-lkd
docs=$project/stage3/i386-root/usr/share/doc
mkdir -p "$kit/licenses/debian"
cp "$B/../../LICENSE" "$kit/licenses/Obelisk.txt"
cp "$voile/LICENSE" "$kit/licenses/Voile.txt"
cp "$wine/COPYING.LIB" "$kit/licenses/Wine.txt"
cp "$lkd/LICENSE" "$kit/licenses/LKD.txt"
cp "$lkd/fex/LICENSE" "$kit/licenses/FEX.txt"
(cd "$lkd"; find lkd -name NOTICE -type f -print | LC_ALL=C sort | while read -r path; do echo "=== $path ==="; cat "$path"; echo; done) >"$kit/licenses/modules.txt"
cp "$lkd/NOTICE" "$B/debian.lock" "$kit/licenses/"
for file in "$docs"/*/copyright; do
    name=$(basename "$(dirname "$file")")
    cp -L "$file" "$kit/licenses/debian/$name.txt"
done
{
    echo "Obelisk kit https://github.com/defcatcher/Obelisk/tree/$(git -C "$B" rev-parse HEAD)"
    echo 'App https://github.com/Zagrios/Obelisk/tree/v0.6.4'
    echo 'Base https://github.com/Zagrios/Voile/tree/v26.3.0-27'
    awk '/^    checkout / {print "https://github.com/defcatcher/" $2 "/tree/" $4}' "$B/build.sh"
    echo 'Debian binary and source package pool https://snapshot.debian.org/archive/debian/20261109T000000Z/ (paths in debian.lock)'
    echo "Payload SHA-256 manifest digest $(shasum -a 256 "$payload/SHA256SUMS" | cut -d" " -f1)"
    echo "Build ${GITHUB_RUN_ID:-local working payload, predates the Wine long-comment fix}"
} > "$kit/licenses/SOURCES.txt"
cp -pR "$payload" "$tmp/payload"
export COPYFILE_DISABLE=1
tar -czf "$kit/payload.tar.gz" --exclude='.DS_Store' -C "$tmp" payload
(cd "$kit"; shasum -a 256 *.sh *.command *.md *.dmg *.gz licenses/*.* licenses/NOTICE licenses/debian/*.txt >SHA256SUMS)
(cd "$tmp"; zip -q -0 -X -r "$tmp/Obelisk-BattleBit.zip" Obelisk-BattleBit)
mv "$tmp/Obelisk-BattleBit.zip" "$dist/"
(cd "$dist"; unzip -tq Obelisk-BattleBit.zip; shasum -a 256 Obelisk-BattleBit.zip > SHA256SUMS)
