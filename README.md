# λConsole

Small uConsole addon for fellow hopium addicts.

Plays a sound on three OS-level events: **boot**, **wifi connected**, and
**battery low**. Built for [uConsole](https://www.clockworkpi.com/) hardware.

![license](https://img.shields.io/badge/license-MIT-blue)
![tested on](https://img.shields.io/badge/tested%20on-1%20OS%20image-yellow)

> **Compatibility disclaimer:** this has only ever been tested on one
> community-customized Debian 13 "Trixie" build for uConsole (by community
> member Rex). It may not work out of the box on other uConsole OS images —
> see [`docs/COMPATIBILITY.md`](docs/COMPATIBILITY.md) and please
> [contribute a report](CONTRIBUTING.md) if you try it elsewhere.

## What it does

| Event | Mechanism |
|---|---|
| Boot | systemd user unit, started via lingering session |
| Wifi connected | NetworkManager dispatcher script |
| Battery low | systemd timer polling `/sys/class/power_supply/BAT*/capacity` |

See [`docs/TRIGGER-MECHANISMS.md`](docs/TRIGGER-MECHANISMS.md) for why these
mechanisms were chosen over the alternatives (upower, acpid, udev,
wpa_supplicant) and what a contribution for a different OS image would need
to look like.

## Requirements

- A Debian-based uConsole OS image with `systemd` and `NetworkManager`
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

## Sound files

**No audio is bundled.** Fresh installs use tiny silent placeholder files so
nothing crashes, but you won't hear anything until you add your own sound
files. See [`sounds/README.md`](sounds/README.md) for exactly where to put
them and why real audio isn't shipped here.

## Configuration

Copy/edit `/etc/lambdaconsole/lambdaconsole.conf` (installed from
`config/lambdaconsole.conf.example`) to:

- enable/disable each of the three events independently
- set volume
- override sound file paths
- tune the battery-low threshold and poll interval
- override the battery sysfs path (for boards where it's not `BAT0`)
- force a specific audio backend instead of auto-detection

## Uninstall

```sh
sudo ./uninstall.sh          # removes units/scripts, keeps your config & sounds
sudo ./uninstall.sh --purge  # also removes /etc/lambdaconsole
```

## Troubleshooting

- Boot sound not playing: `journalctl --user -u lambdaconsole-boot`
- Wifi sound not playing: confirm `systemctl is-active NetworkManager`, then
  check `journalctl -u NetworkManager` around the connection event. The
  dispatcher script must be owned `root:root` with mode `755` or
  NetworkManager silently ignores it (`install.sh` sets this for you).
- Battery sound not playing: `systemctl status lambdaconsole-battery-check.timer`
  and confirm `/sys/class/power_supply/BAT*` (or your configured override)
  exists and reports a `capacity` file.

## Credits

See [`NOTICE.md`](NOTICE.md) for full credits and a note on the sound-asset
situation.

## License

MIT for the code — see [`LICENSE`](LICENSE). Does not cover any sound files
you supply yourself.
