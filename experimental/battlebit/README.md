# BattleBit Remastered on Apple Silicon

Experimental source changes for Steam app 671860, tested locally on an M4. No runtime, game files, account data or session logs are included. The patch set is for review and development.

## Review order

| Repository under github.com/Zagrios | Patch | Scope |
| --- | --- | --- |
| Obelisk | Already applied in this branch | Per-title graphics compatibility in the host DXMT launcher |
| voile-lkd | voile-lkd.patch | i386 ELF loading, syscall compatibility, process transitions and tests |
| voile-wine | voile-wine.patch | Large pages and per-program selection of the native i386 Unix side |
| Voile | Voile.patch | Optional script to stage an existing payload into a new local runtime with 64-bit loader aliases |

Each patch is independent at the Git level. See bases.txt for exact commits from the Obelisk 0.6.4 and Voile v26.3.0-27 checkouts. Use a separate branch per repository. Apply the matching patch once in a clean checkout of its base with `git apply --check /path/to/NAME.patch`, then `git apply --index /path/to/NAME.patch`. Review with `git diff --cached --check` and `git diff --cached --stat`. No submodule pointers have been changed. Review upstream changes before rebasing.

## Local build notes

Use a dedicated scratch directory PROJECT containing voile-lkd, Voile and stage3. The Wine checkout belongs under Voile/wine. Use the patched voile-lkd checkout as the sibling PROJECT/voile-lkd for the test scripts. Initialize its upstream FEX submodules. Scripts assume macOS, Homebrew under /opt/homebrew, a Zig toolchain in the project's Python 3.14 environment and MinGW for Windows probes. Inspect paths before running. Some scripts recreate their own scratch directories.

1. Follow the upstream engine build and the Wine test README in tests/elf-i386/wine. The Debian i386 inputs were from trixie snapshot 20261109T000000Z. i386-packages.sha256 lists the local package versions and hashes. Verify upstream signatures separately. Runtime libraries go in stage3/i386-root, development headers in stage3/sysroot32. Build the native Wine tools in stage3/obj/tools.
2. Use build32.sh, then stage4-payload.sh from that test folder with PROJECT as argument. The scripts expect the rebuilt fexdarwin-run in voile-lkd/fexdarwin/build/host. Test with all.sh and stage4.sh using a disposable tree. The latter expects stock v26.3.0-27 in Obelisk's standard location.
3. From Voile run `bash scripts/stage-i386.sh STOCK_RUNTIME PROJECT/stage3/stage4-payload NEW_RUNTIME` with real paths. Use a trusted stock v26.3.0-27 and a new location outside the installation. This creates a separate test tree. The list at linux/wine/lib/wine/wine32-programs starts empty. The tested local setup selected EasyAntiCheat.exe only. The Windows prefix had SDL_RENDER_DRIVER=software and the game's x86_64 plugin directory on PATH. The latter change alone did not resolve server mode.
4. Build this branch of Obelisk for the per-title DXMT change. A standalone graphics probe is included. Build with `x86_64-w64-mingw32-gcc -static -o gpu.exe dxgi-probe.c -ldxgi -ldxguid`. Expected device IDs on the test M4 were 0001 for BattleBit Remastered, 0000 for the control title and 0002 with an explicit DXMT override of 0002.

## Evidence and limits

The working local runtime reached the menu, training range and an online server. The game and anti-cheat files remained unmodified. This does not establish broad compatibility, official support or account safety.

Earlier local runs passed 15 grouped i386 checks including getrusage (19/19) and FS_IOC_GETFLAGS (9/9), 16 Wine checks and 26 stage 4 checks. The optional library probe found 33/34, with libodbc.so missing. The baseline check suite had 45 passes and two known failures, test_fs_glibc and test_procfs_self.

The fork patches also include a long-comment parser fix and regression case absent from the live binaries. The isolated C selector passed six cases. The staging script was exercised with the earlier working payload. The patched launch.sh passed three DXGI cases on that staged runtime. The full suite and multiplayer have not been rerun against a clean build of all four branches.

## Downloadable Apple Silicon kit

On the defcatcher/Obelisk fork, push to battlebit-build to run [BattleBit macOS kit](https://github.com/defcatcher/Obelisk/actions/workflows/battlebit.yml). Download the artifact from a successful run within 30 days. Extract it, verify the inner ZIP with `shasum -a 256 -c SHA256SUMS`, then extract that ZIP and follow [the installer instructions](bundle/README.md).

The workflow rebuilds LKD, the FEX host, Wine i386 Unix components and x86_64 ntdll. It applies the Voile staging script to the official runtime for testing. The kit ships the original signed app DMG plus the overlay. The wrappers supply per-title DXMT and environment settings without recompiling the GUI or editing the Wine prefix. It does not sign a new app or publish a GitHub Release.

To update a component, review and replace the relevant checkout SHA in build.sh and push the change to battlebit-build. Changes in sibling repositories alone do not start or modify the build. See debian.lock for the Debian snapshot input digests. The kit includes component notices and source references in licenses/.
