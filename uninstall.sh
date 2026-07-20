#!/usr/bin/env bash
# Removes lambdaconsole units/scripts. Leaves /etc/lambdaconsole (config and
# any sound files you added) unless --purge is passed.
set -euo pipefail

CONF_DIR=/etc/lambdaconsole
CONF_FILE="${CONF_DIR}/lambdaconsole.conf"
PKG_MARKER_FILE="${CONF_DIR}/.installed-packages"

PURGE=0
TARGET_USER=""
for arg in "$@"; do
	case "$arg" in
	--purge) PURGE=1 ;;
	--user=*) TARGET_USER="${arg#--user=}" ;;
	*)
		echo "unknown argument: $arg" >&2
		exit 2
		;;
	esac
done

if [ "$(id -u)" -ne 0 ]; then
	echo "uninstall.sh must be run as root (try: sudo ./uninstall.sh)" >&2
	exit 1
fi

# Grab this before any --purge removal below, since it lives under $CONF_DIR.
installed_pkgs=""
if [ -s "$PKG_MARKER_FILE" ]; then
	installed_pkgs="$(cat "$PKG_MARKER_FILE")"
fi

if [ -z "$TARGET_USER" ]; then
	TARGET_USER="${SUDO_USER:-}"
fi
if [ -z "$TARGET_USER" ] && [ -r "$CONF_FILE" ]; then
	TARGET_USER="$(grep '^LAMBDACONSOLE_USER=' "$CONF_FILE" | cut -d= -f2)"
fi

if [ -n "$TARGET_USER" ] && id "$TARGET_USER" >/dev/null 2>&1; then
	target_uid="$(id -u "$TARGET_USER")"
	sudo -u "$TARGET_USER" XDG_RUNTIME_DIR="/run/user/${target_uid}" \
		systemctl --user disable --now lambdaconsole-boot.service 2>/dev/null || true
	sudo -u "$TARGET_USER" XDG_RUNTIME_DIR="/run/user/${target_uid}" \
		systemctl --user disable --now lambdaconsole-announce-time.service 2>/dev/null || true
else
	echo "WARNING: could not determine the target user; skipping systemd --user unit teardown (re-run with --user=<name>)" >&2
fi
rm -f /etc/systemd/user/lambdaconsole-boot.service /etc/systemd/user/lambdaconsole-announce-time.service

systemctl disable --now lambdaconsole-battery-check.timer 2>/dev/null || true
rm -f /etc/systemd/system/lambdaconsole-battery-check.timer /etc/systemd/system/lambdaconsole-battery-check.service
systemctl daemon-reload

rm -f /etc/NetworkManager/dispatcher.d/90-lambdaconsole-wifi

rm -f /etc/udev/rules.d/99-lambdaconsole-charger.rules
if command -v udevadm >/dev/null 2>&1; then
	udevadm control --reload-rules 2>/dev/null || true
fi

rm -rf /usr/local/lib/lambdaconsole

if [ "$PURGE" -eq 1 ]; then
	rm -rf "$CONF_DIR"
	echo "==> Purged $CONF_DIR (config and any sound files you added)"
else
	echo "==> Left $CONF_DIR in place (config + your sound files). Re-run with --purge to remove it too."
fi

echo "==> Note: 'loginctl enable-linger' was not undone automatically; run"
echo "    'loginctl disable-linger ${TARGET_USER:-<user>}' if you no longer want that."

if [ -n "$installed_pkgs" ]; then
	echo
	echo "==> install.sh installed these audio packages on your behalf:"
	while IFS= read -r pkg; do
		printf '    - %s\n' "$pkg"
	done <<< "$installed_pkgs"
	echo "    They're left in place since other applications may depend on them."
	echo "    Remove manually with 'apt remove <pkg>' if you no longer need them."
fi

echo "==> lambdaconsole uninstalled"
