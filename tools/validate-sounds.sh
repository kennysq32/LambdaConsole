#!/usr/bin/env bash
# Checks that the three expected sound files exist under the installed
# sounds directory, and flags any that are still the shipped silent
# placeholder so the user knows they haven't added real audio yet.
set -euo pipefail

SOUNDS_DIR="${1:-/etc/lambdaconsole/sounds}"

# sha256 of the silent placeholder WAVs shipped in sounds/ (all three are
# generated identically, so they share one hash).
PLACEHOLDER_SHA256="ad9b664c1dd0deb4537103f4b3ff98bd65378dba8010135ddcf78eb6e6694d38"

files=(boot.wav wifi-connected.wav battery-low.wav)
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

exit "$status"
