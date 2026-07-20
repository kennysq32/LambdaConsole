# Time-announce sound files

Unlike `boot.wav`, `wifi-connected.wav`, and `battery-low.wav` (silent
placeholders, see [`../README.md`](../README.md)), the files in this
directory are **real audio**: Half-Life/HEV-suit voice clips (Valve
Corporation / SourceSounds). This is a deliberate, scoped exception to this
project's normal "no real audio committed" policy — see the note in
[`../../TODO.md`](../../TODO.md) about revisiting this before the repo is
made public, and [`../../NOTICE.md`](../../NOTICE.md) for credits.

## Expected files

Played in order by `bin/announce-time.sh`:

| File | Used for |
|---|---|
| `bell.wav` | Intro chime |
| `hev_logon_short.wav` | Intro chime |
| `time_is_now.wav` | "The time is now" |
| `1.wav` .. `12.wav` | Hour |
| `13.wav` .. `19.wav` | Minutes 13-19 (teens) |
| `1.wav` .. `9.wav` | Minutes 1-9 (reused from hour files) |
| `10.wav`, `20.wav`, `30.wav`, `40.wav`, `50.wav` | Minute tens |
| `am.wav`, `pm.wav` | AM/PM |
| `safe_day.wav` | Outro |

## Overriding

Point `TIME_ANNOUNCE_SOUNDS_DIR` in
`/etc/lambdaconsole/lambdaconsole.conf` at a different directory to use your
own voice pack instead. `install.sh` only copies files that don't already
exist at the destination, so re-running it won't clobber your changes.
