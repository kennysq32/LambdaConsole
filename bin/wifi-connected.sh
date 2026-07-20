#!/usr/bin/env bash
# Invoked by networkmanager/dispatcher.d/90-lambdaconsole-wifi when an
# interface of type wifi comes up.
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &>/dev/null && pwd)"
# shellcheck disable=SC1091
source "${SCRIPT_DIR}/lib/common.sh"

lc_load_config

if [ "${ENABLE_WIFI_SOUND:-true}" != "true" ]; then
	lc_log info "wifi sound disabled (ENABLE_WIFI_SOUND=false), skipping"
	exit 0
fi

lc_play_sound "${SOUND_WIFI_CONNECTED:?SOUND_WIFI_CONNECTED not set in $LAMBDACONSOLE_CONF}"
