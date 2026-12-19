#!/bin/bash
set -eu
if [[ ${OBELISK_APP_NAME:-} == 'BattleBit Remastered' ]]; then
    set -- --env SDL_RENDER_DRIVER=software --env 'WINEPATH=Z:\opt\game\BattleBit_Data\Plugins\x86_64' "$@"
fi
exec "${0%/*}/fexdarwin-run.original" "$@"
