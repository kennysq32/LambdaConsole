#!/usr/bin/env bash
# Invoked by the udev rule (udev/rules.d/99-lambdaconsole-charger.rules) on
# every power_supply "change" uevent -- which fires on far more than just
# plug/unplug (e.g. capacity ticking down while already discharging). This
# script re-reads the battery's sysfs status, diffs it against the
# last-seen value in a state file, and only hands off to charger-plugged.sh
# / charger-unplugged.sh on an actual Charging<->Discharging transition.
#
# Runs as root under udev, so it does not touch audio directly -- that's
# left to the per-event scripts (via lc_run_as_audio_user in common.sh).
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &>/dev/null && pwd)"
# shellcheck disable=SC1091
source "${SCRIPT_DIR}/lib/common.sh"

lc_load_config

battery_path="$(lc_find_battery_path)" || exit 0
[ -r "${battery_path}/status" ] || exit 0
status="$(cat "${battery_path}/status")"

state_dir=/run/lambdaconsole
state_file="${state_dir}/charger-last-status"
mkdir -p "$state_dir"

prev_status="Unknown"
[ -e "$state_file" ] && prev_status="$(cat "$state_file")"

[ "$status" = "$prev_status" ] && exit 0
echo "$status" >"$state_file"

case "$status" in
Charging)
	# Don't announce just because this is the first check since boot/install.
	[ "$prev_status" = "Unknown" ] || exec "${SCRIPT_DIR}/charger-plugged.sh"
	;;
Discharging)
	case "$prev_status" in
	Charging | Full) exec "${SCRIPT_DIR}/charger-unplugged.sh" ;;
	esac
	;;
esac
