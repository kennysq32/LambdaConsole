#!/usr/bin/env bash
# Checks that the expected sound files exist under the installed sounds
# directory, and flags any that are still the shipped silent placeholder so
# the user knows they haven't added real audio yet.
set -euo pipefail

SOUNDS_DIR="${1:-/etc/lambdaconsole/sounds}"

# sha256 of the silent placeholder WAVs shipped in sounds/ (all are
# generated identically, so they share one hash).
PLACEHOLDER_SHA256="ad9b664c1dd0deb4537103f4b3ff98bd65378dba8010135ddcf78eb6e6694d38"

files=(boot.wav wifi-connected.wav battery-low.wav charger-plugged.wav charger-unplugged.wav)
status=0

for name in "${files[@]}"; do
	path="${SOUNDS_DIR}/${name}"
	if [ ! -e "$path" ]; then
		echo "MISSING   $path"
		status=1
		continue
	fi
	if [ ! -r "$path" ]; then
		echo "UNREADABLE $path"
		status=1
		continue
	fi
	sha="$(sha256sum "$path" | cut -d' ' -f1)"
	if [ "$sha" = "$PLACEHOLDER_SHA256" ]; then
		echo "PLACEHOLDER $path (still silent -- see sounds/README.md to add your own)"
	else
		echo "OK        $path"
	fi
done

# Time-announce segments ship as real audio (not silent placeholders), so
# just check presence -- see sounds/announce-time/README.md for the list.
announce_dir="${SOUNDS_DIR}/announce-time"
announce_files=(bell.wav hev_logon_short.wav time_is_now.wav safe_day.wav am.wav pm.wav)
for i in $(seq 1 20) 30 40 50; do
	announce_files+=("${i}.wav")
done

for name in "${announce_files[@]}"; do
	path="${announce_dir}/${name}"
	if [ ! -e "$path" ]; then
		echo "MISSING   $path"
		status=1
	elif [ ! -r "$path" ]; then
		echo "UNREADABLE $path"
		status=1
	else
		echo "OK        $path"
	fi
done

exit "$status"
