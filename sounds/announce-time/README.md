# Time-announce sound files

Unlike `boot.wav`, `wifi-connected.wav`, and `battery-low.wav` (silent
placeholders, see [`../README.md`](../README.md)), the files in this
directory are **real audio**: Half-Life/HEV-suit voice clips (Valve
Corporation / SourceSounds). This is a deliberate, scoped exception to this
project's normal "no real audio committed" policy -- see the note in
[`../../TODO.md`](../../TODO.md) about revisiting this before the repo is
made public, and [`../../NOTICE.md`](../../NOTICE.md) for credits.

## Expected files

Played in order by `bin/lambdaconsole-announce-time`:

| File | Used for |
|---|---|
| `bell.wav` | Intro chime |
| `hev_logon_short.wav` | Intro chime |
| `time_is_now.wav` | "The time is now" |
| `1.wav` .. `12.wav` | Hour |
| `13.wav` .. `19.wav` | Minutes 13-19 (teens) |
| `1.wav` .. `9.wav` | Minutes 1-9 (reused from hour files) |
| `10.wav`, `20.wav`, `30.wav`, `40.wav`, `50.wav` | Minute tens |
| `oclock.wav` | Minute is exactly `:00` |
| `am.wav`, `pm.wav` | AM/PM |
| `safe_day.wav` | Outro |

## `oclock.wav` is intentionally not shipped

It never existed in the source `boot-chime` folder this was copied from, and
that's fine -- this matches the original script's behavior exactly.
`lambdaconsole-announce-time` logs it and moves on (rest of the announcement
still plays); on the hour (e.g. 4:00) you just won't hear an "o'clock"
segment. If you ever want it, drop a file at
`/etc/lambdaconsole/sounds/announce-time/oclock.wav` (or into this directory
before install).

## Overriding

Point `TIME_ANNOUNCE_SOUNDS_DIR` in
`/etc/lambdaconsole/lambdaconsole.conf` at a different directory to use your
own voice pack instead. `install.sh` only copies files that don't already
exist at the destination, so re-running it won't clobber your changes.
