#!/usr/bin/env bash
# Installs lambdaconsole. Safe to re-run: code/units are always refreshed,
# but config and sound files are only installed if missing.
set -euo pipefail

REPO_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" &>/dev/null && pwd)"

PREFIX_LIB=/usr/local/lib/lambdaconsole
CONF_DIR=/etc/lambdaconsole
CONF_FILE="${CONF_DIR}/lambdaconsole.conf"
SOUNDS_DIR="${CONF_DIR}/sounds"
ANNOUNCE_TIME_SOUNDS_DIR="${SOUNDS_DIR}/announce-time"
PKG_MARKER_FILE="${CONF_DIR}/.installed-packages"
SYSTEMD_USER_DIR=/etc/systemd/user
SYSTEMD_SYSTEM_DIR=/etc/systemd/system
NM_DISPATCHER_DIR=/etc/NetworkManager/dispatcher.d
UDEV_RULES_DIR=/etc/udev/rules.d

TARGET_USER=""
for arg in "$@"; do
	case "$arg" in
	--user=*) TARGET_USER="${arg#--user=}" ;;
	*)
		echo "unknown argument: $arg" >&2
		exit 2
		;;
	esac
done

if [ "$(id -u)" -ne 0 ]; then
	echo "install.sh must be run as root (try: sudo ./install.sh)" >&2
	exit 1
fi

if [ -z "$TARGET_USER" ]; then
	TARGET_USER="${SUDO_USER:-}"
fi
if [ -z "$TARGET_USER" ] || [ "$TARGET_USER" = "root" ]; then
	echo "could not determine a non-root target user; re-run as 'sudo ./install.sh' from your normal login, or pass --user=<name>" >&2
	exit 1
fi

TARGET_UID="$(id -u "$TARGET_USER" 2>/dev/null)" || {
	echo "no such user: $TARGET_USER" >&2
	exit 1
}

echo "==> Installing lambdaconsole for user: $TARGET_USER"

# Created early (ahead of the "Directories" step below) so pre-flight checks
# can record packages they install, e.g. the audio backend check.
mkdir -p "$CONF_DIR"

# Record a package this script installed, so uninstall.sh can point it out
# later. Only call this for packages we actually installed -- not ones that
# were already present -- so uninstall doesn't suggest removing something
# lambdaconsole never touched.
record_installed_pkg() {
	local pkg="$1"
	touch "$PKG_MARKER_FILE"
	grep -qxF "$pkg" "$PKG_MARKER_FILE" 2>/dev/null || echo "$pkg" >>"$PKG_MARKER_FILE"
}

# --- Pre-flight checks (warn, don't hard-fail) ---
command -v systemctl >/dev/null 2>&1 || echo "WARNING: systemd not found; boot/battery triggers will not work here"

have_nm=0
if systemctl is-active --quiet NetworkManager 2>/dev/null; then
	have_nm=1
else
	echo "WARNING: NetworkManager not active; skipping wifi-connected trigger install (see docs/TRIGGER-MECHANISMS.md)"
fi

have_udev=0
if command -v udevadm >/dev/null 2>&1; then
	have_udev=1
else
	echo "WARNING: udevadm not found; skipping charger-plugged/unplugged trigger install"
fi

# Try to install a missing playback tool via apt, in priority order
# (paplay, then pw-play). aplay is a last resort: it writes straight to the
# ALSA device and does NOT respect the uConsole's software mute/unmute
# state, so it needs explicit user confirmation before we touch it.
install_audio_pkg() {
	local pkg="$1"
	command -v apt-get >/dev/null 2>&1 || return 1
	echo "==> Attempting to install $pkg ..."
	if DEBIAN_FRONTEND=noninteractive apt-get install -y "$pkg" >/dev/null 2>&1; then
		record_installed_pkg "$pkg"
		return 0
	fi
	return 1
}

have_backend=0

if command -v paplay >/dev/null 2>&1; then
	have_backend=1
elif install_audio_pkg pulseaudio-utils && command -v paplay >/dev/null 2>&1; then
	have_backend=1
	echo "==> Audio backend: installed pulseaudio-utils (paplay)"
else
	echo "WARNING: paplay not available and pulseaudio-utils could not be installed"
fi

if [ "$have_backend" -eq 0 ]; then
	if command -v pw-play >/dev/null 2>&1; then
		have_backend=1
	elif install_audio_pkg pipewire-bin && command -v pw-play >/dev/null 2>&1; then
		have_backend=1
		echo "==> Audio backend: installed pipewire-bin (pw-play)"
	else
		echo "WARNING: pw-play not available and pipewire-bin could not be installed"
	fi
fi

if [ "$have_backend" -eq 0 ]; then
	echo
	echo "WARNING: neither paplay nor pw-play is available or installable."
	echo "         The only remaining option is aplay (alsa-utils), which writes"
	echo "         directly to the ALSA device and does NOT respect the"
	echo "         uConsole's software mute/unmute state -- sounds will play"
	echo "         even while the device is muted."
	reply=n
	if [ -t 0 ]; then
		read -r -p "Fall back to aplay anyway? [y/N] " reply
	else
		echo "==> Not an interactive terminal; skipping aplay fallback by default"
	fi
	case "$reply" in
	[yY] | [yY][eE][sS])
		if command -v aplay >/dev/null 2>&1; then
			have_backend=1
		elif install_audio_pkg alsa-utils && command -v aplay >/dev/null 2>&1; then
			have_backend=1
			echo "==> Audio backend: installed alsa-utils (aplay)"
		else
			echo "WARNING: aplay not available and alsa-utils could not be installed"
		fi
		;;
	*)
		echo "==> Skipping aplay; no audio backend will be configured"
		;;
	esac
fi

[ "$have_backend" -eq 1 ] || echo "WARNING: no audio backend found (paplay/pw-play/aplay); sounds won't play until one is installed"

# --- Directories ---
mkdir -p "$CONF_DIR" "$SOUNDS_DIR" "$ANNOUNCE_TIME_SOUNDS_DIR" "${PREFIX_LIB}/lib"

# --- Config: install only if missing, never overwrite user edits ---
if [ ! -e "$CONF_FILE" ]; then
	cp "${REPO_DIR}/config/lambdaconsole.conf.example" "$CONF_FILE"
	echo "==> Installed default config to $CONF_FILE"
else
	echo "==> Config already exists at $CONF_FILE, leaving it untouched"
fi

if grep -q '^LAMBDACONSOLE_USER=' "$CONF_FILE"; then
	sed -i "s/^LAMBDACONSOLE_USER=.*/LAMBDACONSOLE_USER=${TARGET_USER}/" "$CONF_FILE"
else
	echo "LAMBDACONSOLE_USER=${TARGET_USER}" >>"$CONF_FILE"
fi

# --- Sound files: install placeholders only if missing ---
for name in boot.wav wifi-connected.wav battery-low.wav charger-plugged.wav charger-unplugged.wav; do
	dest="${SOUNDS_DIR}/${name}"
	if [ ! -e "$dest" ]; then
		cp "${REPO_DIR}/sounds/${name}" "$dest"
	fi
done
cp "${REPO_DIR}/sounds/README.md" "${SOUNDS_DIR}/README.md"

for src in "${REPO_DIR}"/sounds/announce-time/*.wav; do
	dest="${ANNOUNCE_TIME_SOUNDS_DIR}/$(basename "$src")"
	if [ ! -e "$dest" ]; then
		cp "$src" "$dest"
	fi
done
cp "${REPO_DIR}/sounds/announce-time/README.md" "${ANNOUNCE_TIME_SOUNDS_DIR}/README.md"

# --- Code: always overwrite with the repo's current version ---
install -m 644 "${REPO_DIR}/bin/lib/common.sh" "${PREFIX_LIB}/lib/common.sh"
for name in boot.sh wifi-connected.sh battery-low.sh announce-time.sh \
	charger-plugged.sh charger-unplugged.sh charger-dispatch.sh; do
	install -m 755 "${REPO_DIR}/bin/${name}" "${PREFIX_LIB}/${name}"
done
install -m 755 "${REPO_DIR}/tools/validate-sounds.sh" "${PREFIX_LIB}/validate-sounds.sh"

# --- Boot trigger: systemd --user unit ---
mkdir -p "$SYSTEMD_USER_DIR"
install -m 644 "${REPO_DIR}/systemd/user/lambdaconsole-boot.service" "${SYSTEMD_USER_DIR}/lambdaconsole-boot.service"
install -m 644 "${REPO_DIR}/systemd/user/lambdaconsole-announce-time.service" "${SYSTEMD_USER_DIR}/lambdaconsole-announce-time.service"

loginctl enable-linger "$TARGET_USER"
sudo -u "$TARGET_USER" XDG_RUNTIME_DIR="/run/user/${TARGET_UID}" systemctl --user daemon-reload
sudo -u "$TARGET_USER" XDG_RUNTIME_DIR="/run/user/${TARGET_UID}" systemctl --user enable --now lambdaconsole-boot.service
sudo -u "$TARGET_USER" XDG_RUNTIME_DIR="/run/user/${TARGET_UID}" systemctl --user enable --now lambdaconsole-announce-time.service

# --- Battery trigger: systemd timer, poll interval from config ---
battery_poll_interval="$(grep '^BATTERY_POLL_INTERVAL=' "$CONF_FILE" | cut -d= -f2)"
battery_poll_interval="${battery_poll_interval:-60}"

install -m 644 "${REPO_DIR}/systemd/system/lambdaconsole-battery-check.service" "${SYSTEMD_SYSTEM_DIR}/lambdaconsole-battery-check.service"
sed "s/@@BATTERY_POLL_INTERVAL@@/${battery_poll_interval}/" \
	"${REPO_DIR}/systemd/system/lambdaconsole-battery-check.timer" \
	>"${SYSTEMD_SYSTEM_DIR}/lambdaconsole-battery-check.timer"
chmod 644 "${SYSTEMD_SYSTEM_DIR}/lambdaconsole-battery-check.timer"

systemctl daemon-reload
systemctl enable --now lambdaconsole-battery-check.timer

# --- Wifi trigger: NetworkManager dispatcher script ---
if [ "$have_nm" -eq 1 ]; then
	install -D -o root -g root -m 755 \
		"${REPO_DIR}/networkmanager/dispatcher.d/90-lambdaconsole-wifi" \
		"${NM_DISPATCHER_DIR}/90-lambdaconsole-wifi"
	echo "==> Installed NetworkManager dispatcher script"
fi

# --- Charger trigger: udev rule ---
if [ "$have_udev" -eq 1 ]; then
	mkdir -p "$UDEV_RULES_DIR"
	install -m 644 \
		"${REPO_DIR}/udev/rules.d/99-lambdaconsole-charger.rules" \
		"${UDEV_RULES_DIR}/99-lambdaconsole-charger.rules"
	udevadm control --reload-rules
	echo "==> Installed udev rule for charger-plugged/unplugged"
fi

echo
echo "==> Checking sound files"
"${PREFIX_LIB}/validate-sounds.sh" "$SOUNDS_DIR" || true

echo
echo "==> Install summary"
echo "  boot sound:    enabled (systemd --user unit, user=$TARGET_USER)"
echo "  time announce: enabled (systemd --user unit, user=$TARGET_USER)"
if [ "$have_nm" -eq 1 ]; then
	echo "  wifi sound:    enabled (NetworkManager dispatcher)"
else
	echo "  wifi sound:    NOT installed (NetworkManager not active)"
fi
echo "  battery sound: enabled (systemd timer, polling every ${battery_poll_interval}s)"
if [ "$have_udev" -eq 1 ]; then
	echo "  charger sound: enabled (udev rule)"
else
	echo "  charger sound: NOT installed (udevadm not found)"
fi
if [ -s "$PKG_MARKER_FILE" ]; then
	echo "  packages installed for audio playback:"
	sed 's/^/    - /' "$PKG_MARKER_FILE"
	echo "    (tracked in $PKG_MARKER_FILE; uninstall.sh will remind you about these)"
fi
echo
echo "Edit $CONF_FILE to configure. See $SOUNDS_DIR/README.md to add real sound files."
