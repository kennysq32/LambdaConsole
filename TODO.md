# TODO

Remaining work to get λConsole from scaffold to a published v0.1.0.

## Blocking — only you can do this

- [ ] Pull the real scripts off the physical uConsole (scp/rsync) into a
      throwaway `raw-import` branch, to see what mechanism each event
      currently uses (systemd service? NM dispatcher, udev, or a polling
      loop for wifi? upower, acpid, or sysfs polling for battery?).
- [ ] While importing: check whether the real Valve/SourceSounds audio files
      sit alongside the scripts on the device, and **exclude them from
      staging entirely** — never `git add` them even once. `.gitignore`
      after the fact doesn't undo git history.

## Restructure

- [ ] Reconcile the imported logic against the scaffold already in this
      repo (`bin/`, `systemd/`, `networkmanager/dispatcher.d/`) — replace
      whichever mechanism differs, wire everything through
      `config/lambdaconsole.conf.example` and `lambdaconsole-play`.

## Test on the reference device (Rex's Trixie build)

- [ ] See `testing/TEST-CHECKLIST.md` (gitignored, local-only) for the
      manual test checklist.

## Publish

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
