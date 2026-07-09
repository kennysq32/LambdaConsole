# Trigger mechanisms

This project fires three events. For each, here's the mechanism used, the
alternatives considered, and why they were set aside for v1 — useful context
if you're proposing support for an OS image where the default doesn't work.

## Boot → systemd `--user` unit

`systemd/user/lambdaconsole-boot.service`, enabled via
`systemctl --user enable --now`, combined with `loginctl enable-linger` so
it starts even without an interactive login.

Why a **user** unit and not a system-level (root) unit: sound playback needs
the target user's running audio session (PipeWire/PulseAudio), which lives
under that user's `XDG_RUNTIME_DIR` (`/run/user/<uid>`). A root-level oneshot
service run very early at boot typically runs before any user audio session
exists, or can't reach it at all without extra plumbing. The user-unit +
linger combination sidesteps that.

## Wifi connected → NetworkManager dispatcher script

`networkmanager/dispatcher.d/90-lambdaconsole-wifi`, installed to
`/etc/NetworkManager/dispatcher.d/`. NetworkManager invokes scripts there
with `<interface> <action>` whenever connection state changes.

Alternatives considered:

- **udev rules** — fire on device add/remove (interface appearing/disappearing),
  not on "associated and got an IP." Wrong abstraction level for "wifi
  connected"; not used.
- **wpa_supplicant action scripts** (`wpa_cli -a`) — the right fallback for
  minimal/headless images that manage wifi directly via wpa_supplicant
  instead of NetworkManager. **Not implemented in v1** since the reference
  build uses NetworkManager. This is the most likely place a compatibility
  contribution is needed — `install.sh` already detects when NetworkManager
  isn't active and skips this trigger with a warning, so it's a clean
  extension point rather than a conflict with the existing code.

Operational gotcha worth knowing: NetworkManager silently ignores dispatcher
scripts that aren't owned `root:root` or aren't mode `755` — `install.sh`
sets this explicitly, but it's a common source of "nothing happens, no
error" reports.

## Battery low → systemd timer polling sysfs

`systemd/system/lambdaconsole-battery-check.{service,timer}`, polling
`/sys/class/power_supply/BAT*/capacity` (path overridable via
`BATTERY_SYSFS_PATH` in the config, since some boards use a differently
named power supply, e.g. a fuel-gauge driver name instead of `BAT0`).

Alternatives considered:

- **UPower/DBus signal listening** — event-driven, but needs a persistent
  listener process (not a clean oneshot) and depends on the `upower` daemon
  plus the kernel driver correctly reporting `IsLowBattery`/state — custom
  carrier-board fuel-gauge drivers are a common place for this to be
  unreliable or simply not wired up.
- **acpid** — ACPI is essentially an x86/UEFI convention. uConsole is an ARM
  SBC-class device, so acpid is very likely not applicable regardless of OS
  image; not pursued.

Sysfs polling has no dependency beyond systemd (already required for the
boot trigger), works headless, and behaves the same regardless of desktop
environment. The check script maintains a small state file under
`/run/lambdaconsole/` so the sound fires once per threshold crossing rather
than on every poll tick, resetting once capacity recovers (with
configurable hysteresis) or charging starts.
