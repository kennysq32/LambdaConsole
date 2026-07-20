#!/usr/bin/env bash
# Invoked by the lambdaconsole-announce-time systemd --user unit at
# login/boot, right after boot.sh. Speaks the current time by concatenating
# the numbered audio segments in TIME_ANNOUNCE_SOUNDS_DIR -- see
# sounds/announce-time/README.md for the exact file list.
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &>/dev/null && pwd)"
# shellcheck disable=SC1091
source "${SCRIPT_DIR}/lib/common.sh"

lc_load_config

if [ "${ENABLE_TIME_ANNOUNCE:-true}" != "true" ]; then
	lc_log info "time announce disabled (ENABLE_TIME_ANNOUNCE=false), skipping"
	exit 0
fi

sounds_dir="${TIME_ANNOUNCE_SOUNDS_DIR:-/etc/lambdaconsole/sounds/announce-time}"

# Play one segment. A missing file or playback failure is logged and
# skipped rather than aborting the rest of the announcement.
say() {
	local file="${sounds_dir}/${1}"
	if [ ! -r "$file" ]; then
		lc_log error "missing time-announce segment: $file"
		return 0
	fi
	lc_play_sound "$file" || lc_log error "failed to play $file"
}

hour="$(date +%I | sed 's/^0//')"
minute_int=$((10#$(date +%M)))
am_pm="$(LC_ALL=C date +%p | tr '[:upper:]' '[:lower:]')"

say bell.wav
say hev_logon_short.wav
say time_is_now.wav
say "${hour}.wav"

if [ "$minute_int" -eq 0 ]; then
	# Top of the hour -- needs oclock.wav, which is not currently shipped
	# (see sounds/announce-time/README.md). say() will log and skip if absent.
	say oclock.wav
elif [ "$minute_int" -lt 10 ]; then
	say "${minute_int}.wav"
elif [ "$minute_int" -ge 11 ] && [ "$minute_int" -le 19 ]; then
	say "${minute_int}.wav"
elif [ $((minute_int % 10)) -eq 0 ]; then
	say "${minute_int}.wav"
else
	tens=$(((minute_int / 10) * 10))
	ones=$((minute_int % 10))
	say "${tens}.wav"
	say "${ones}.wav"
fi

say "${am_pm}.wav"
say safe_day.wav
