#!/usr/bin/env bash
# Invoked by charger-dispatch.sh when the charger transitions to unplugged.
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &>/dev/null && pwd)"
# shellcheck disable=SC1091
source "${SCRIPT_DIR}/lib/common.sh"

lc_load_config

if [ "${ENABLE_CHARGER_SOUND:-true}" != "true" ]; then
	lc_log info "charger sound disabled (ENABLE_CHARGER_SOUND=false), skipping"
	exit 0
fi

lc_play_sound "${SOUND_CHARGER_UNPLUGGED:?SOUND_CHARGER_UNPLUGGED not set in $LAMBDACONSOLE_CONF}"
