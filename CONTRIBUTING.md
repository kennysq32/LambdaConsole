# Contributing

The single most valuable thing you can do right now is **tell us whether
this works on your uConsole OS image**.

## Compatibility reports (the main ask)

This project has only ever been tested on one community-customized Debian 12
"Trixie" build. uConsole hardware runs a variety of
community OS images, and the trigger mechanisms this project relies on
(NetworkManager, systemd, sysfs battery paths) can differ across them.

If you install this on a different OS image, please open an issue using the
"Compatibility report" template and tell us:

- Your uConsole board revision
- The OS image name/version and where you got it
- Whether it has a desktop environment or is headless
- Whether NetworkManager is present and active (`systemctl is-active NetworkManager`)
- Which audio backend is in use (PipeWire, PulseAudio, or plain ALSA)
- Which of the three events (boot / wifi-connected / battery-low) worked and which didn't
- Relevant `journalctl` output if something failed

Working reports (not just failures) are just as useful — they let us grow
`docs/COMPATIBILITY.md` into an actual reference table.

## Code contributions

- Scripts should stay POSIX-ish/bash-compatible and pass `shellcheck`
  (`.github/workflows/shellcheck.yml` runs this on every PR).
- If you're proposing support for an alternative trigger mechanism (e.g. a
  wpa_supplicant hook for OS images without NetworkManager, or a upower-based
  battery listener), see `docs/TRIGGER-MECHANISMS.md` first — it documents
  the alternatives already considered and why the current defaults were
  chosen, so new mechanisms should be additive/opt-in rather than replacing
  the defaults.
- Keep `install.sh` idempotent: re-running it must not duplicate units,
  clobber user-edited config, or clobber user-provided sound files.

## Sound assets

Please don't send PRs that add real audio files — see
[`sounds/README.md`](sounds/README.md) for why, and for where that
discussion is happening.
