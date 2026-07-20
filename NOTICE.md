# Notice

λConsole is code released under the MIT License (see `LICENSE`). This notice
covers where the idea came from and, importantly, what is and isn't included.

## What's in this repository

Shell scripts, systemd units, a NetworkManager dispatcher script, a udev
rule, and configuration templates that play a sound on uConsole events:
boot, wifi-connected, battery-low, and charger-plugged/unplugged, plus a
spoken time-of-day announcement at boot. See
[`sounds/README.md`](sounds/README.md) for what actually ships and why.

**Exception to the "no real audio" policy below:** the time-announce event's
sound segments under [`sounds/announce-time/`](sounds/announce-time/README.md)
*are* real audio — Half-Life/HEV-suit voice clips (Valve Corporation /
SourceSounds) — committed here deliberately at the repo owner's request. This
is a scoped carve-out for that one directory, not a change to the policy for
`boot.wav` / `wifi-connected.wav` / `battery-low.wav` /
`charger-plugged.wav` / `charger-unplugged.wav`, which remain silent
placeholders. See the note in [`TODO.md`](TODO.md) — this needs to be
revisited before the repo is made public, since publicly redistributing
Valve's copyrighted assets is a real legal exposure this project otherwise
goes out of its way to avoid.

## Inspiration credits

The original idea for this project's sound set was inspired by:

- The **SourceSounds** community project
- **Valve Corporation** (Source engine sound design)
- The **uConsole community**, and specifically the custom Debian 12 "Trixie"
  build by community member **Rex**, which this project was developed and
  tested against
- Google Gemini, used as a development aid during early planning

These credits were originally for inspiration only, under a strict
no-redistribution policy. That policy still holds for `boot.wav`,
`wifi-connected.wav`, `battery-low.wav`, `charger-plugged.wav`, and
`charger-unplugged.wav`. It no longer holds for
`sounds/announce-time/*.wav`, which **are** real Valve/SourceSounds HEV-suit
voice clips, committed to this repository — see the exception noted above and
in [`sounds/announce-time/README.md`](sounds/announce-time/README.md).

## Open question: bundled audio

Whether to ship a redistributable sound pack (and if so, sourced from where)
is an open, unresolved question — not a permanent decision. See
[`sounds/README.md`](sounds/README.md) for the current state of that
discussion and where to weigh in. If you have opinions or leads on
freely-licensed alternatives, contributions there are welcome.
