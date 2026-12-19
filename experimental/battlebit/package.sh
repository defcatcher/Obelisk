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
cp -pR "$payload" "$tmp/payload"
export COPYFILE_DISABLE=1
tar -czf "$kit/payload.tar.gz" --exclude='.DS_Store' -C "$tmp" payload
(cd "$kit"; shasum -a 256 *.sh *.command *.md *.dmg *.gz >SHA256SUMS)
(cd "$tmp"; zip -q -0 -X -r "$tmp/Obelisk-BattleBit.zip" Obelisk-BattleBit)
mv "$tmp/Obelisk-BattleBit.zip" "$dist/"
(cd "$dist"; unzip -tq Obelisk-BattleBit.zip; shasum -a 256 Obelisk-BattleBit.zip > SHA256SUMS)
