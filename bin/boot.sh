#!/usr/bin/env bash
# Invoked by the lambdaconsole-boot systemd --user unit at login/boot.
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &>/dev/null && pwd)"
# shellcheck disable=SC1091
source "${SCRIPT_DIR}/lib/common.sh"

lc_load_config

if [ "${ENABLE_BOOT_SOUND:-true}" != "true" ]; then
	lc_log info "boot sound disabled (ENABLE_BOOT_SOUND=false), skipping"
	exit 0
fi

lc_play_sound "${SOUND_BOOT:?SOUND_BOOT not set in $LAMBDACONSOLE_CONF}"
