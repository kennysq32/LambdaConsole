#!/usr/bin/env bash
# Shared helpers for lambdaconsole-* scripts. Meant to be sourced, not run.

LAMBDACONSOLE_CONF="${LAMBDACONSOLE_CONF:-/etc/lambdaconsole/lambdaconsole.conf}"

lc_log() {
	local tag="$1"
	shift
	logger -t "lambdaconsole" -- "[${tag}] $*" 2>/dev/null
	echo "lambdaconsole[${tag}]: $*" >&2
}

lc_load_config() {
	if [ ! -r "$LAMBDACONSOLE_CONF" ]; then
		lc_log error "config not found or not readable: $LAMBDACONSOLE_CONF"
		return 1
	fi
	# shellcheck disable=SC1090
	source "$LAMBDACONSOLE_CONF"
}

# Resolve AUDIO_BACKEND=auto to a concrete playback command name.
lc_resolve_backend() {
	local requested="${AUDIO_BACKEND:-auto}"
	case "$requested" in
	pipewire)
		echo pw-play
		return 0
		;;
	pulse)
		echo paplay
		return 0
		;;
	alsa)
		echo aplay
		return 0
		;;
	auto)
		for candidate in paplay pw-play aplay; do
			if command -v "$candidate" >/dev/null 2>&1; then
				echo "$candidate"
				return 0
			fi
		done
		return 1
		;;
	*)
		lc_log error "unknown AUDIO_BACKEND '$requested'"
		return 1
		;;
	esac
}

# Find the battery's sysfs directory: BATTERY_SYSFS_PATH override if set,
# otherwise the first /sys/class/power_supply/BAT* match. Shared by the
# battery-low and charger-plugged/unplugged triggers. Echoes the path and
# returns 0, or returns 1 if none found.
lc_find_battery_path() {
	if [ -n "${BATTERY_SYSFS_PATH:-}" ]; then
		echo "$BATTERY_SYSFS_PATH"
		return 0
	fi
	for bat in /sys/class/power_supply/BAT*; do
		[ -d "$bat" ] && echo "$bat" && return 0
	done
	return 1
}

# Run a command as LAMBDACONSOLE_USER with that user's audio session
# environment, when the caller is root. Falls back to running directly if
# already running as the target user.
lc_run_as_audio_user() {
	local target_user="${LAMBDACONSOLE_USER:?LAMBDACONSOLE_USER not set in config}"
	if [ "$(id -un)" = "$target_user" ]; then
		"$@"
		return $?
	fi
	local uid
	uid="$(id -u "$target_user" 2>/dev/null)" || {
		lc_log error "no such user: $target_user"
		return 1
	}
	sudo -u "$target_user" \
		XDG_RUNTIME_DIR="/run/user/${uid}" \
		DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/${uid}/bus" \
		"$@"
}

# Play a sound file at the configured volume using the resolved backend.
# Usage: lc_play_sound /path/to/file.wav
lc_play_sound() {
	local file="$1"
	if [ ! -r "$file" ]; then
		lc_log error "sound file not readable: $file"
		return 1
	fi

	local backend
	backend="$(lc_resolve_backend)" || {
		lc_log error "no supported audio backend found (tried paplay, pw-play, aplay)"
		return 1
	}

	local volume="${VOLUME:-70}"

	case "$backend" in
	paplay)
		# paplay volume is 0-65536; scale from 0-100.
		local pa_vol=$((volume * 65536 / 100))
		lc_run_as_audio_user paplay --volume="$pa_vol" "$file"
		;;
	pw-play)
		lc_run_as_audio_user pw-play "$file"
		;;
	aplay)
		lc_run_as_audio_user amixer -q sset Master "${volume}%" 2>/dev/null
		lc_run_as_audio_user aplay -q "$file"
		;;
	esac
}
