# Server-Fo

<img src="docs/icon.png" width="96" align="right" alt="Server-Fo icon">

A macOS menu bar app for **one server over SSH**: what is running in Docker,
what each application is using, a rolling 30-day history, a scheduled `apt`
upgrade with logs, and a button to clear the server's RAM cache. The interface
follows the system theme, has a light/dark override, and lets you hide anything
you do not want to see.

Server-Fo deliberately does **not** show host CPU, overall RAM, or network totals —
the [dynamic island](https://github.com/Dhivyadhanush/islet) already tracks the
machine. This app answers a narrower question: *which application on the server
is doing what, and is the box up to date?*

> **Formerly S-Info.** The app, bundle and Homebrew cask are now `Server-Fo` /
> `server-fo`. A clean install starts with fresh history and preferences.

<p align="center">
  <img src="docs/panel.png" width="420" alt="Container list, dark">
  <img src="docs/panel-light.png" width="420" alt="Container list, light">
</p>

## What it shows

**Containers** — every container, grouped by compose stack, with live CPU,
memory used, published ports, image, uptime, health and restart count. Sort by
CPU, memory, name or restarts, or filter by name, image, stack or port.

**Container detail** — per-application figures from `docker stats`: CPU,
memory used (only a real per-container limit is shown, never host RAM), network
rx/tx, block I/O, PIDs and restart policy. Plus the image, command, compose
project and working directory, and on-demand mounts and the last 80 log lines.

**History** — a local SQLite database sampled every 5 minutes: CPU/memory series
per container, start/stop/restart/health events, and every maintenance run. Rolling
**30-day retention** is enforced automatically; older rows are deleted at launch,
hourly while sampling, and after every upgrade.

**Updates** — the pending package list, a reboot-required badge, a RAM cache
action, and one button that runs exactly:

```shell
sudo apt update && sudo apt upgrade -y
```

The same run happens **automatically every 30 days** (on by default), is logged
line by line, and retries the next day if it fails. Nothing else is ever run: no
`dist-upgrade`, no `autoremove`, no reboot.

<p align="center">
  <img src="docs/panel-history.png" width="420" alt="30-day history">
  <img src="docs/panel-updates.png" width="420" alt="Updates, cache action and activity log">
</p>

## Appearance and visibility

- **Theme** follows macOS by default. **Settings → Appearance** can force Light
  or Dark. The flat canvas, solid accent, hairline borders, charts and status
  colours adapt to both appearances.
- **Settings → What is visible** controls the panel piece by piece: status pill,
  hostname, footer; the History and Updates tabs;
  image / uptime / ports / health / restarts / CPU / memory / stack counts on
  each container row; detail metrics, charts, mounts & logs; history events,
  pending package list, activity log and the RAM cache action.
- Toggles apply instantly and are remembered. Hidden sections stay in the
  database; only the UI changes. **Show everything** resets the lot.
- The app icon and the menu bar glyph are the same two-unit rack, drawn from one
  shape at build time.

## How it connects

Server-Fo shells out to the system `/usr/bin/ssh` in batch mode with your existing
key. There is no agent, no daemon, no password prompt and no key stored by the
app. There is no default target; set the host and user in
**Settings → Connection**.

Requirements:

- macOS 14 or newer.
- SSH key access to the server (the app uses `BatchMode=yes`, so key auth must
  work without a password).
- Docker accessible to that SSH user (`docker ps` without `sudo`, usually via the
  `docker` group).
- Passwordless sudo **scoped to the exact maintenance commands** (see
  [Security](#security)). Viewing containers and history works without it.

Host keys must already be pinned in `~/.ssh/known_hosts`. The app uses
`StrictHostKeyChecking=yes` and refuses a changed key. Every refresh is a fresh,
key-only SSH session; there is no persistent control socket.

## Server widget

A small floating card shows the host vitals that the panel deliberately leaves
out: **RAM**, **CPU + load**, **disk**, **uptime**, **Docker counts**, **pending
updates** and the reboot flag. It is always-on-top, draggable, remembers its
position, and updates on the same refresh cycle as the panel.

Enable it with **Settings → General → Show server widget**, or close it with the
X on the card. It appears at login while enabled.

<img src="docs/widget.png" width="288" alt="Server-Fo floating server widget">

The widget uses the same SSH route as the rest of the app, including the
Tailscale jump host. When the server is unreachable it shows the connection
state instead of stale numbers.

## Tailscale

A globe toggle in the panel header — and the same switch in **Settings →
Connection** — routes the SSH session through Tailscale when you are away from
the server's LAN:

```
Mac  →  pi@<tailscale-ip> (Tailscale)  →  server1@<server-lan-ip> (LAN)
```

- The Pi only forwards TCP. The Mac still authenticates directly to `server1`,
  so the Pi does not need its own key for the server.
- On enable, Server-Fo reads `tailscale status --json` to find the Raspberry
  Pi's current IPv4 tailnet address and saves it as the jump host. The saved
  address is used if discovery fails; no jump host is preset.
- The route appears in Settings and as `via Tailscale` in the panel footer. The
  detected IP can be refreshed with **Detect Pi IP**.
- Leave it off on the server's LAN; turn it on from anywhere Tailscale reaches
  the Pi. Key-based SSH to the Pi and the Tailscale app running on the Mac are
  required.
- In Settings, only the address for the **active route** is editable: with
  Tailscale on, the Tailscale IP is editable and the server host is read-only;
  with it off, the reverse. Toggle the route to edit the other one.

<img src="docs/panel-tailscale.png" width="420" alt="Tailscale route active">

## Install

```shell
brew tap Dhivyadhanush/tap
brew trust Dhivyadhanush/tap   # Homebrew asks before loading third-party casks
brew install --cask server-fo
open /Applications/Server-Fo.app
```

The app signs itself ad-hoc, not notarised, so the cask clears the download
quarantine flag after install. Without that, macOS 27 shows “Server-Fo.app Not
Opened” and offers to move the app to the Trash. For a manual download of the
release zip, clear the flag once (or use **System Settings → Privacy & Security
→ Open Anyway**):

```shell
xattr -dr com.apple.quarantine /Applications/Server-Fo.app
```

Then open **Settings** (gear icon) and check:

1. **Host / User / Port** — enter the host, user and port (22 is the default).
2. **Identity** — leave empty to use your SSH config/agent, or point at a key.
3. **Test connection** — should print `ok <hostname> <kernel>`.
4. **Launch at login** — installed copies add themselves on first launch, so
   sampling and the 30-day schedule are ready when you log in. Turn it off in
   **Settings → General** if you prefer.
5. **Tailscale** — leave the globe toggle off on the LAN; enable it when remote.

### Opening the panel

Server-Fo is a **menu-bar app**: it has no main window. Click the server-rack
icon in the menu bar to open the panel. **⌃⌥⌘S** opens the same panel even when
the menu bar is full. Right-click the icon for **Open panel**, **Server widget**
and **Quit**.

If the icon is tucked into the menu-bar overflow, pin it with Align-MBar, Ice or
Bartender. The optional Dock-icon fallback is **off by default** in
**Settings → General → Show Dock icon**.

<img src="docs/panel-settings.png" width="420" alt="Settings">

## History and retention

- One sample every 5 minutes by default (configurable to 1/5/15/30).
- Stored on this Mac: `~/Library/Application Support/Server-Fo/history.sqlite`.
- State changes (start, stop, restart, health) are recorded as events.
- Everything older than **30 days** is deleted automatically. **Prune now** in
  Settings runs the same deletion immediately.
- Nothing is uploaded. The only network calls are SSH to your server and an
  optional read-only GitHub release check.

The app samples while it is running; the menu bar label starts the refresh timer
at login even if the panel has never been opened. If the Mac is asleep at the
due time, the upgrade runs at the first refresh after wake.

## RAM cache

**Updates → RAM cache → Clear cache** runs, after a `sync`:

```shell
sudo -n /usr/sbin/sysctl -w vm.drop_caches=3
```

This drops clean page cache, dentries and inodes. It does not free memory held
by running applications and restarts nothing; disk reads can be briefly slower
while the kernel rebuilds caches. The run and its output are stored in the local
activity log with the same 30-day retention. It needs passwordless sudo for
`sh`, not only `apt`.

## The 30-day upgrade

The first run is scheduled **30 days after first launch**. A successful run
resets the timer; a failed run retries after 24 hours. The panel shows the last
run, the next run and a countdown. Each run is stored in the local database with
its trigger (manual or scheduled), duration, exit code and output, and is
pruned with everything else after 30 days. Cache clears share the same log.

`apt upgrade` can install a new kernel or library. The app reports
`reboot required` when `/var/run/reboot-required` exists but **never reboots the
server** — that decision stays with you. Docker package upgrades may restart
containers; the app only observes that through the history.

## Command line

Every mode is available without the UI, which makes the app scriptable and
testable:

```shell
S=/Applications/Server-Fo.app/Contents/MacOS/ServerInfo

$S --probe             # one-line summary plus a container table
$S --dump              # the same, with image/stack/ports/IO for each container
$S --history           # retention, DB size and recent state changes
$S --sample            # fetch and write one history sample now
$S --prune             # delete rows older than 30 days
$S --upgrade           # run apt update && apt upgrade -y now, headless
$S --upgrade-if-due    # run only if the 30-day timer says so
$S --clear-cache       # sync and drop the Linux page cache now, headless
$S --update            # check GitHub for a newer release
$S --tailscale on|off  # route through the Pi's Tailscale address, or direct
$S --tailscale-ip      # print the detected Pi tailnet IP
$S --route             # print the active server/jump route
$S --toggle            # open/close the menu-bar panel of a running app
$S --vitals            # print RAM, CPU, disk, uptime, Docker and updates
$S --loginitem on|off  # manage the LaunchAgent
$S --selftest          # parser, byte units, schedule and retention tests
```

`--snapshot`, `--snapshot-detail` and `--snapshot-settings` render the UI to PNG
for documentation and visual checks.

To sample from a separate launchd job (for example when the app is not set to
launch at login), point a LaunchAgent at `--sample`; it writes to the same
database, and the app picks the samples up.

## Build

No Xcode project and no packages: `build.sh` compiles all Swift sources with
`swiftc`, links `libsqlite3`, and writes a hand-made `.app`.

```shell
./icon.sh    # regenerates the app icon, menu bar glyph and docs/icon.png
./build.sh
open .build/Server-Fo.app
```

Local builds land in a hidden `.build/` folder, so Spotlight and Launchpad only
ever show the copy installed in `/Applications`.

Command Line Tools on recent macOS releases ship without the SwiftUI macro
plugin, so `build.sh` locates `libSwiftUIMacros.dylib` in the active Xcode
toolchain and passes `-plugin-path` when needed. Build a universal app with:

```shell
ARCHS="arm64 x86_64" VERSION=1.3.3 ./build.sh
```

Layout:

```
Sources/        app, SSH, parsing, SQLite history, views
Resources/      icon generator, generated icns and menu bar glyphs
docs/           screenshots used by this README
build.sh        swiftc + lipo + Info.plist + ad-hoc codesign
.github/        tag-driven release workflow
```

## Security

**Transport.** The app only uses SSH. There is no HTTP API, no agent on the
server and no credential store. When Tailscale is on, the Pi forwards TCP
ciphertext; the SSH session is still authenticated and encrypted end-to-end
between the Mac and `server1`, so the Pi cannot read the payload.

**Host keys are pinned.** The client uses:

```
StrictHostKeyChecking=yes
PasswordAuthentication=no
KbdInteractiveAuthentication=no
PreferredAuthentications=publickey
ForwardAgent=no
ForwardX11=no
PermitLocalCommand=no
```

A changed host key is a hard failure; the app never accepts it silently. Set up
the pins once with the same route the app uses:

```shell
ssh pi@<tailscale-ip>
ssh -J pi@<tailscale-ip> server1@<server-lan-ip>
```

Verify the fingerprints out of band before accepting them. Each refresh opens a
fresh, short-lived SSH session; ControlMaster/ControlPath are deliberately not
used, so nothing authenticated stays behind on disk.

**Password SSH is disabled** on both the Pi and `server1` via
`/etc/ssh/sshd_config.d/00-server-fo-hardening.conf`:

```
PasswordAuthentication no
KbdInteractiveAuthentication no
PermitRootLogin prohibit-password
PubkeyAuthentication yes
```

**Sudo is scoped.** `/etc/sudoers.d/server1` keeps password-protected admin
access and allows only these exact commands without a password:

```
server1 ALL=(ALL) ALL
server1 ALL=(root) NOPASSWD: /usr/bin/apt update, /usr/bin/apt upgrade -y, /usr/bin/env DEBIAN_FRONTEND=noninteractive /usr/bin/apt upgrade -y, /usr/sbin/sysctl -w vm.drop_caches=3
```

The Pi is only a jump host; Server-Fo does not run sudo there. The Pi still has
its cloud-init `NOPASSWD: ALL` rule, which is worth scoping separately if you use
that account for admin.

**Tailscale.** Restrict the tailnet ACL so the Mac can reach the Pi on port 22
only, and leave `server1` off the tailnet. The Pi needs TCP forwarding for the
jump; password auth is off.

**Local files.** The history folder is `0700` and the SQLite database/WAL/SHM
files are `0600` under
`~/Library/Application Support/Server-Fo`. The SSH private key is `0600` in a
`0700` `~/.ssh`; FileVault is on. The database contains container names, resource
samples, and apt/cache output, so treat it as sensitive.

**Distribution.** The app is ad-hoc signed, not notarised. Verify the release
SHA-256 and install through the cask; nothing is downloaded at runtime except the
optional GitHub release check.

## Troubleshooting

**“Could not reach the server.”** Run `ssh server1@<server-lan-ip>` in Terminal
first. The app cannot answer a password prompt; set up a key
(`ssh-copy-id`) or an SSH config entry.

**“docker: command not found” or empty list.** The SSH user is not in the
`docker` group, or Docker is not running. `docker ps` in a plain SSH session is
the test.

**Upgrade fails with exit 1.** Check the exact rules with
`ssh server1@… 'sudo -n -l'` and open the run in the activity log. The scoped
rule allows only `/usr/bin/apt update`, `/usr/bin/apt upgrade -y` and
`/usr/sbin/sysctl -w vm.drop_caches=3`.

**Cache clear fails with exit 1.** The sudo rule does not allow `sh`. Grant it
for `/usr/bin/sh` (or the equivalent) and try again; the error is in the
activity log.

**History panel is empty.** History starts with the first sample. Click
`--sample` or wait for the next 5-minute sample; the app must be running.

**“Server-Fo.app” Not Opened, or the app vanished after the dialog.** Gatekeeper
moved the quarantined copy to the Trash. Reinstall with the current cask
(`brew reinstall --cask server-fo`), which clears quarantine, or run the `xattr`
command above. Nothing is wrong with the app or your data.

## Releasing

```shell
# 1. bump the version in build.sh (default VERSION) and CHANGELOG.md
git commit -am "release v1.3.3"
git tag v1.3.3 && git push --tags

# 2. the release workflow builds a universal zip and publishes the GitHub
#    release with RELEASE_NOTES.md

# 3. if the repository has a TAP_TOKEN secret (a PAT with contents:write on
#    homebrew-tap) the workflow also bumps Casks/server-fo.rb and its checksum;
#    otherwise update that file by hand

# 4. users move with
brew upgrade --cask server-fo
```

Tagging a release needs `TAP_TOKEN` to make step 3 automatic. Without it,
copy the new `sha256` from the release's `.sha256` asset into the tap cask.

## License

MIT. See [LICENSE](LICENSE).
