#!/usr/bin/env bash
# Invoked periodically by lambdaconsole-battery-check.timer. Polls sysfs for
# battery capacity and plays the battery-low sound once per threshold
# crossing (not on every poll), resetting once capacity recovers or the
# battery starts charging.
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &>/dev/null && pwd)"
# shellcheck disable=SC1091
source "${SCRIPT_DIR}/lib/common.sh"

lc_load_config

if [ "${ENABLE_BATTERY_LOW_SOUND:-true}" != "true" ]; then
	exit 0
fi

battery_path="$(lc_find_battery_path)" || {
	lc_log error "no battery found under /sys/class/power_supply/BAT* (set BATTERY_SYSFS_PATH to override)"
	exit 1
}

if [ ! -r "${battery_path}/capacity" ]; then
	lc_log error "no capacity file at ${battery_path}/capacity"
	exit 1
fi

capacity="$(cat "${battery_path}/capacity")"
status="$(cat "${battery_path}/status" 2>/dev/null || echo Unknown)"

threshold="${BATTERY_LOW_THRESHOLD:-15}"
hysteresis="${BATTERY_HYSTERESIS:-5}"
reset_at=$((threshold + hysteresis))

state_dir=/run/lambdaconsole
state_file="${state_dir}/battery-low-triggered"
mkdir -p "$state_dir"

is_charging=false
[ "$status" = "Charging" ] && is_charging=true

if [ "$capacity" -le "$threshold" ] && [ "$is_charging" = false ]; then
	if [ ! -e "$state_file" ]; then
		lc_log info "battery low: ${capacity}% <= ${threshold}%, playing sound"
		lc_play_sound "${SOUND_BATTERY_LOW:?SOUND_BATTERY_LOW not set in $LAMBDACONSOLE_CONF}"
		touch "$state_file"
	fi
elif [ "$capacity" -ge "$reset_at" ] || [ "$is_charging" = true ]; then
	rm -f "$state_file"
fi
