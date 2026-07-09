## What this changes

## Why

## Checklist

- [ ] `shellcheck` passes on any modified/added scripts
- [ ] `install.sh` is still idempotent (re-running it doesn't duplicate units or clobber config/sounds)
- [ ] No real audio files are included in this PR (see `sounds/README.md`)
- [ ] If this adds a new trigger mechanism, `docs/TRIGGER-MECHANISMS.md` is updated
