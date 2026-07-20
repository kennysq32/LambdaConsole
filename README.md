# λConsole

Small uConsole addon for fellow hopium addicts.

Plays a sound on OS-level events: **boot**, **wifi connected**, **battery
low**, and **charger plugged/unplugged** — plus an optional spoken
time-of-day announcement at boot. Built for
[uConsole](https://www.clockworkpi.com/) hardware.

![license](https://img.shields.io/badge/license-MIT-blue)
![tested on](https://img.shields.io/badge/tested%20on-1%20OS%20image-yellow)

> **Compatibility disclaimer:** this has only ever been tested on one
> community-customized Debian 13 "Trixie" build for uConsole (by community
> member Rex). It may not work out of the box on other uConsole OS images —
> see [`docs/COMPATIBILITY.md`](docs/COMPATIBILITY.md) and please
> [contribute a report](CONTRIBUTING.md) if you try it elsewhere.

## What it does

| Event | Mechanism | Script |
|---|---|---|
| Boot | systemd user unit, started via lingering session | `bin/boot.sh` |
| Wifi connected | NetworkManager dispatcher script | `bin/wifi-connected.sh` |
| Battery low | systemd timer polling `/sys/class/power_supply/BAT*/capacity` | `bin/battery-low.sh` |
| Charger plugged/unplugged | udev rule on the `power_supply` subsystem | `bin/charger-plugged.sh`, `bin/charger-unplugged.sh` |
| Time announce | systemd user unit, runs at boot right after the boot sound | `bin/announce-time.sh` |

Each event is a standalone, self-contained script in `bin/` — `install.sh`
registers each against its trigger mechanism and copies it (plus the shared
`bin/lib/common.sh` helpers) to `/usr/local/lib/lambdaconsole/`.

See [`docs/TRIGGER-MECHANISMS.md`](docs/TRIGGER-MECHANISMS.md) for why these
mechanisms were chosen over the alternatives (upower, acpid, wpa_supplicant)
and what a contribution for a different OS image would need to look like.

## Requirements

- A Debian-based uConsole OS image with `systemd`, `udev`, and
  `NetworkManager`
- One of `paplay` (PipeWire/PulseAudio), `pw-play` (PipeWire native), or
  `aplay` (ALSA) on `PATH`
- `bash`

## Install

```sh
git clone https://github.com/<you>/lambdaconsole.git
cd lambdaconsole
sudo ./install.sh
```

Re-running `install.sh` is safe (idempotent) — it upgrades the installed
scripts/units but never overwrites your config or sound files.

### Safety

Everything here is userspace: systemd units, a udev rule, a NetworkManager
dispatcher script, and an optional `apt install` of an audio backend
(`pulseaudio-utils`/`pipewire-bin`, or `alsa-utils` if you opt in at the
prompt). Nothing touches `/boot/config.txt`, device tree overlays, kernel
modules, or anything else that could break booting — `uninstall.sh` cleanly
removes every unit/script/rule it installs (`--purge` also removes
`/etc/lambdaconsole`). The udev rule (`udev/rules.d/99-lambdaconsole-charger.rules`)
runs its script synchronously on every `power_supply` change event; it's
short and non-interactive, but a stuck/misbehaving edit to it could delay
processing of that device's udev events.

## Sound files

**No audio is bundled for boot/wifi/battery-low/charger.** Fresh installs use
tiny silent placeholder files so nothing crashes, but you won't hear
anything until you add your own sound files. See
[`sounds/README.md`](sounds/README.md) for exactly where to put them and why
real audio isn't shipped for those events.

The time-announce event is the exception: it ships real audio (Half-Life/HEV
voice clips) under [`sounds/announce-time/`](sounds/announce-time/README.md)
— see that file for the asset list and the licensing caveat before you make
a fork of this repo public.

## Configuration

Copy/edit `/etc/lambdaconsole/lambdaconsole.conf` (installed from
`config/lambdaconsole.conf.example`) to:

- enable/disable each event independently
- set volume
- override sound file paths (and the time-announce sounds directory)
- tune the battery-low threshold and poll interval
- override the battery sysfs path (for boards where it's not `BAT0`) — also
  used by the charger-plugged/unplugged trigger
- force a specific audio backend instead of auto-detection

## Uninstall

```sh
sudo ./uninstall.sh          # removes units/scripts, keeps your config & sounds
sudo ./uninstall.sh --purge  # also removes /etc/lambdaconsole
```

## Troubleshooting

- Boot sound not playing: `journalctl --user -u lambdaconsole-boot`
- Time announce not playing: `journalctl --user -u lambdaconsole-announce-time`,
  and see [`sounds/announce-time/README.md`](sounds/announce-time/README.md)
- Wifi sound not playing: confirm `systemctl is-active NetworkManager`, then
  check `journalctl -u NetworkManager` around the connection event. The
  dispatcher script must be owned `root:root` with mode `755` or
  NetworkManager silently ignores it (`install.sh` sets this for you).
- Battery sound not playing: `systemctl status lambdaconsole-battery-check.timer`
  and confirm `/sys/class/power_supply/BAT*` (or your configured override)
  exists and reports a `capacity` file.
- Charger sound not playing: confirm the rule is loaded with
  `udevadm control --reload-rules` and check
  `udevadm monitor --udev --subsystem-match=power_supply` while plugging/
  unplugging to confirm the kernel actually emits a `change` event on your
  board. `bin/charger-dispatch.sh` logs via `logger -t lambdaconsole`, so
  `journalctl -t lambdaconsole` shows its decisions.

## Credits

See [`NOTICE.md`](NOTICE.md) for full credits and a note on the sound-asset
situation.

## License

MIT for the code — see [`LICENSE`](LICENSE). Does not cover any sound files
you supply yourself.
