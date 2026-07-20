# TODO

Remaining work to get λConsole from scaffold to a published v0.1.0.

## Restructure — done

- [x] Reconciled the hand-hacked scripts that had been tried directly on the
      device (`bin/boot.sh`, `charge-alert.sh`, `check-battery.sh`, hardcoded
      to one user/home) back into the portable, config-driven scaffold: each
      event is now a standalone script in `bin/` (`boot.sh`,
      `wifi-connected.sh`, `battery-low.sh`, `announce-time.sh`,
      `charger-plugged.sh`, `charger-unplugged.sh`), registered by
      `install.sh` against its trigger and driven by
      `config/lambdaconsole.conf.example` + `bin/lib/common.sh`. Dropped the
      old `lambdaconsole-play <event>` indirection in favor of each script
      calling `lc_play_sound` directly.
- [x] Added charger-plugged/unplugged as a new event, triggered via a udev
      rule (`udev/rules.d/99-lambdaconsole-charger.rules` →
      `bin/charger-dispatch.sh`) rather than polling — see
      `docs/TRIGGER-MECHANISMS.md`.

## Test on the reference device (Rex's Trixie build)

- [ ] See `testing/TEST-CHECKLIST.md` (gitignored, local-only) for the
      manual test checklist.

## Publish

- [ ] **Decide on `sounds/announce-time/*.wav`.** These are real Valve/HEV
      voice clips, committed deliberately (see `NOTICE.md` and
      `sounds/announce-time/README.md`), which reverses this project's
      normal no-real-audio policy for that one directory. Before making the
      repo public: either accept the redistribution risk, strip the real
      audio from git history and ship placeholders like the other events,
      or find another resolution (freely-licensed replacement, separate
      private branch/release, etc).
- [ ] Tag `v0.1.0`, make the repo public.
- [ ] Seed `docs/COMPATIBILITY.md` with the one confirmed row (Rex's Trixie
      build).
- [ ] Decide what to do with `plan.md` (private planning notes) before
      going public — fold into `NOTICE.md`/README or remove.

## Open questions (not blocking v0.1.0)

- [ ] Sound-asset distribution: currently no real audio is bundled (see
      `sounds/README.md`). Revisit if a freely-licensed replacement pack or
      other resolution turns up.
- [ ] wpa_supplicant-based wifi trigger for OS images without
      NetworkManager (see `docs/TRIGGER-MECHANISMS.md`) — good first
      community contribution, not built yet.
- [ ] UPower-based battery trigger as an alternative to sysfs polling, if a
      compatibility report surfaces a board where sysfs polling doesn't work.
