# Sound files

This directory ships three **silent placeholder** WAV files:

- `boot.wav`
- `wifi-connected.wav`
- `battery-low.wav`

They exist so a fresh `install.sh` run works out of the box (no missing-file
errors) — but you will not hear anything until you replace them with real
audio.

## Why no real sounds are bundled

This project's original sound set was inspired by the SourceSounds project
and Valve's Source engine sound design (see [`../NOTICE.md`](../NOTICE.md)).
Those are copyrighted assets. Bundling actual extracted game audio in a
public git repository — even a small hobby one — isn't something this
project is willing to do, so **no real audio is committed here, in any
commit, in any branch**.

This is the current (v1) stance, not a permanent policy. It's an open
question the project would like to revisit — e.g. if a genuinely
freely-licensed replacement pack (CC0/CC-BY, or an original recording) shows
up, or some other resolution is found. If you have leads or opinions, please
open an issue to discuss rather than sending a PR with audio attached.

## Adding your own sounds

Install your own files at:

```
/etc/lambdaconsole/sounds/boot.wav
/etc/lambdaconsole/sounds/wifi-connected.wav
/etc/lambdaconsole/sounds/battery-low.wav
```

(or point `SOUND_BOOT`, `SOUND_WIFI_CONNECTED`, `SOUND_BATTERY_LOW` in
`/etc/lambdaconsole/lambdaconsole.conf` at files anywhere else). `install.sh`
never overwrites these once they exist, so upgrading the project won't touch
your sounds.

Format: plain PCM WAV is the safest bet (works with `aplay` with zero extra
dependencies). Other formats work fine too if your resolved backend is
`paplay` or `pw-play` — see the `AUDIO_BACKEND` setting in the config.

Run `tools/validate-sounds.sh` any time to check whether each expected file
exists and whether it's still the placeholder.
