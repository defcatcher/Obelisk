#!/bin/bash
set -euo pipefail
B=$(cd "$(dirname "$0")" && pwd)
P="${RUNNER_TEMP:?}/bb"
mkdir -p "$P"
cd "$P"
W="$P/voile-lkd/tests/elf-i386/wine"
fetch() {
    curl --proto '=https' --proto-redir '=https' -fLsS --retry 4 --max-time 600 "$1" -o "$2"
    echo "$3  $2" | shasum -a 256 -c -
}
checkout() {
    git init -q "$2"
    git -C "$2" fetch -q --depth 1 "https://github.com/defcatcher/$1.git" "$3"
    git -C "$2" checkout -q --detach FETCH_HEAD
    test "$(git -C "$2" rev-parse HEAD)" = "$3"
}
case "${1:?}" in
checkout)
    test "$(uname -m)" = arm64
    checkout Voile Voile a89b0318c4f73868413e3c13affb1a87b4380e4f
    checkout voile-wine Voile/wine 7dbde5c0a1f70ab7baa5b77eaf6c73ed5db69644
    checkout voile-lkd voile-lkd af59cb75dd872ea842adf36af72eb62af19384e2
    git -C voile-lkd submodule update --init --depth 1 fex
    for bins in fex-gcc-target-tests-bins fex-gvisor-tests-bins fex-posixtest-bins; do
        git -C voile-lkd/fex config "submodule.External/$bins.update" none
    done
    git -C voile-lkd/fex submodule update --init --recursive --depth 1
    ;;
host)
    export CMAKE_POLICY_VERSION_MINIMUM=3.5
    bash voile-lkd/lkd/build.sh lkd
    bash voile-lkd/fexdarwin/scripts/build.sh
    codesign --verify --strict voile-lkd/fexdarwin/build/host/fexdarwin-run
    ;;
wine)
    mkdir -p stage3/{i386-root,sysroot32,obj/tools} debs
    python3 -m venv tools
    echo 'ziglang==0.17.1 --hash=sha256:09953b6af7f64168b915180a42774f520f92d86ef6331b28e33915c7e1f0bb23' >zig.txt
    tools/bin/python -m pip install --only-binary=:all: --require-hashes -r zig.txt
    zig=$(tools/bin/python -c 'import ziglang,pathlib; print(pathlib.Path(ziglang.__file__).parent/"zig")')
    test -x "$zig"
    while read -r sha path; do
        deb="debs/${path##*/}"
        fetch "https://snapshot.debian.org/archive/debian/20261109T000000Z/$path" "$deb" "$sha"
        case "$deb" in *-dev_*) target=sysroot32 ;; *) target=i386-root ;; esac
        data=$(tar -tf "$deb" | grep '^data.tar\.')
        tar -xOf "$deb" "$data" | tar -xf - -C "stage3/$target"
    done < "$B/debian.lock"
    export PATH="/opt/homebrew/opt/bison/bin:$PATH"
    (cd stage3/obj/tools; "$P/Voile/wine/configure" --enable-win64 --without-x --without-freetype --disable-tests >configure.log 2>&1; make -j3 __tooldeps__ >tools.log 2>&1)
    sed -e "s|^ZIG=.*|ZIG=$zig|" -e "s|^LLD=.*|LLD=$(brew --prefix lld)/bin/ld.lld|" -e 's/^JOBS=4/JOBS=3/' "$W/build32.sh" >cross.sh
    bash cross.sh "$P"
    bash "$W/stage4-payload.sh" "$P"
    ;;
test)
    fetch https://github.com/Zagrios/Voile/releases/download/v26.3.0-27/voile-v26.3.0-27.tar.xz stock.tar.xz 0af43dc4b6ae310e3007ca34af5cc0816bd0db5a454eece8b2cc6451146f66af
    mkdir stock
    tar -xf stock.tar.xz --strip-components 1 -C stock
    sed 's|^R=.*|R="$TOP/stock"|' "$W/stage4.sh" >test.sh
    bash test.sh "$P"
    bash Voile/scripts/stage-i386.sh "$P/stock" "$P/stage3/stage4-payload" "$P/combined"
    bash "$B/bundle/configure.sh" "$P/combined"
    test -x combined/linux/wine/bin/wine64
    ;;
package)
    fetch https://github.com/Zagrios/Obelisk/releases/download/v0.6.4/Obelisk-0.6.4-arm64.dmg Obelisk-0.6.4-arm64.dmg 1684f0cdea69a38770e70a934f75054454d9bd16f79571e0074292e11dec330c
    bash "$B/package.sh" "$P/stage3/stage4-payload" "$P/Voile" "$P/Obelisk-0.6.4-arm64.dmg" "$GITHUB_WORKSPACE/dist"
    ;;
*) exit 2 ;;
esac
