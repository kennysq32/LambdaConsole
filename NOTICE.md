# Notice

λConsole is code released under the MIT License (see `LICENSE`). This notice
covers where the idea came from and, importantly, what is and isn't included.

## What's in this repository

Shell scripts, systemd units, a NetworkManager dispatcher script, and
configuration templates that play a sound on three uConsole events: boot,
wifi-connected, and battery-low. That's it. No audio files with any real
content are committed here — see [`sounds/README.md`](sounds/README.md) for
what actually ships and why.

## Inspiration credits

The original idea for this project's sound set was inspired by:

- The **SourceSounds** community project
- **Valve Corporation** (Source engine sound design)
- The **uConsole community**, and specifically the custom Debian 12 "Trixie"
  build by community member **Rex**, which this project was developed and
  tested against
- Google Gemini, used as a development aid during early planning

These credits are for inspiration only. No assets from Valve, Source engine
games, or the SourceSounds project are redistributed in this repository, in
any commit, in any branch, or in any release artifact.

## Open question: bundled audio

Whether to ship a redistributable sound pack (and if so, sourced from where)
is an open, unresolved question — not a permanent decision. See
[`sounds/README.md`](sounds/README.md) for the current state of that
discussion and where to weigh in. If you have opinions or leads on
freely-licensed alternatives, contributions there are welcome.
