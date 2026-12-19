# Obelisk + BattleBit, experimental Apple Silicon kit

This download includes the unchanged, signed upstream Obelisk 0.6.4 DMG and a separate community runtime overlay. The overlay is not notarized. It does not include the game, Steam credentials or a Wine prefix.

1. Quit Obelisk and all its games. Use the included DMG to copy Obelisk to Applications if needed. Keep your old app if you already have a different version.
2. Extract the whole kit. Review Install.command and the shell scripts before running. Run Install.command while Obelisk is closed. It uses the original Voile v26.3.0-27 if installed, otherwise downloads and verifies it. Allow 7 GB free. No compiler or sudo required.
3. Start Obelisk, choose Wine Linux and DXMT for BattleBit Remastered and leave launch arguments blank. Install the game through your own Steam account.

The shared development runtime takes precedence for all Obelisk games. The renderer and SDL settings target the exact title BattleBit Remastered. The i386 list matches EasyAntiCheat.exe by filename across titles. Online compatibility and future updates are unverified. Keep the original game and anti-cheat files.

To undo, quit Obelisk and all games. In Finder use Go to Folder and enter `~/Library/Application Support/com.zagrios.obelisk/Voile`. Move the kit's `current` folder elsewhere. If the installer printed a backup path, move that backup's `current` back here. Otherwise the official runtime is used on next launch.

Sources and build instructions are in https://github.com/defcatcher/Obelisk/tree/battlebit-build/experimental/battlebit . Official app and runtime by Zagrios. This is a community build.
