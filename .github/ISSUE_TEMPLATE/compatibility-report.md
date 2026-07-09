---
name: Compatibility report
about: Tell us whether lambdaconsole works on your uConsole OS image
title: "[compat] "
labels: compatibility
---

**uConsole board revision:**

**OS image name/version and source (link if community-distributed):**

**Desktop environment or headless?**

**Is NetworkManager present and active?** (`systemctl is-active NetworkManager`)

**Audio backend in use?** (PipeWire / PulseAudio / plain ALSA — `AUDIO_BACKEND=auto` should tell you which it picked, check `install.sh` output)

**Results:**
- Boot sound: works / doesn't work / N/A
- Wifi-connected sound: works / doesn't work / N/A
- Battery-low sound: works / doesn't work / N/A

**`install.sh` output (paste relevant warnings/errors):**

```
paste here
```

**Relevant `journalctl` output, if something failed:**

```
paste here
```
