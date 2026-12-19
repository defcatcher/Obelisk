#!/bin/bash
# BattleBit treats a zero DXGI DeviceId as a headless adapter.
set -eu
if [[ ${OBELISK_APP_NAME:-} == 'BattleBit Remastered' && -z ${DXMT_CONFIG:-} ]]; then
    export DXMT_CONFIG='dxgi.customDeviceId = 0001'
fi
exec "${0%/*}/virgl_test_server.original" "$@"
