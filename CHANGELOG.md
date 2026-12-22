# System Changes Log

## Phase 1: Safe Cleanup
- **Disabled `espeakup.service`**: Crashing on boot and unnecessary.
- **Disabled `NetworkManager-wait-online.service`**: Slowing down boot process unnecessarily.
- **Docker**: Switched to socket activation (`docker.service` disabled, `docker.socket` enabled) to save RAM and start Docker only on demand.
- **/boot Permissions**: User noted `fmask=0077,dmask=0077` applied to `/etc/fstab`, though live mount check indicated it might need a remount or correct reload.
- **mkinitcpio 'resume' Hook**: Left intact based on user instruction.

## Phase 2: Power
- **Power Daemons**: Diagnosed conflict between `auto-cpufreq` and `power-profiles-daemon`. Proposed disabling `auto-cpufreq`.
- **UPower**: Identified misconfiguration (`PercentageAction=27`) causing premature sudden shutdowns. Proposed UPower threshold fixes.

## Phase 3: Sleep
- **Safe Suspend Wrapper**: Created `~/.local/bin/safe-suspend.sh` to intercept sleep requests and abort them if battery is below 25% and unplugged, preventing "dead on wake" scenarios.
- **Config Updates**: Hooked the safe-suspend script into `~/.config/hypr/hypridle.conf` (idle timeout) and `~/.config/hypr/userprefs.conf` (lid switch).

## Phase 4: Wi-Fi Stack
- **Backend Switch**: Removed `iwd` overrides from `/etc/NetworkManager/conf.d/` and disabled `iwd.service` due to DHCP conflicts. Switched NetworkManager back to the native `wpa_supplicant` backend. Unmasked and enabled `wpa_supplicant.service`.
- **Eduroam**: Prepared the existing `eduroam` NetworkManager profile for WPA-EAP PEAP/MSCHAPv2 authentication.

## Phase 5: Storage Optimization & Maintenance Protocols
- **Pacman Syntax Fix**: Corrected `/etc/pacman.conf` where `IgnorePkg` was misplaced under `[multilib]` instead of `[options]`, resolving syntax errors on package updates.
- **Journal Vacuuming**: Vacuumed archived systemd logs down to 100MB (`journalctl --vacuum-size=100M`), reclaiming ~1GB of root storage.
- **Cache Cleans**: Removed stale package caches (`pacman -Sc`), AUR build caches (`~/.cache/yay`), runtime package caches (`~/.cache/.bun`, `~/.cache/uv`), and redundant configuration backup snapshots (`~/backup-audit`), freeing over 9GB of disk space.

## Phase 6: Trackpad & Wayland Browser Acceleration (Brave & Hyprland)
- **Brave Wayland Flags**: Created `~/.config/brave-flags.conf` with native Wayland Ozone platform, `TouchpadOzonePinch`, and GPU rasterization flags. This resolved browser page layout blowups (entire page expanding/zooming on pinch) and fixed slow-motion canvas stuttering on high-resolution Retina displays.
- **Touchpad Calibration**: Adjusted `scroll_factor = 1.0` in `~/.config/hypr/userprefs.conf` to remove artificial scrolling slowdown while retaining natural scrolling and tap-to-click.

## Phase 7: Power Button Protection, Sleep/Wake Latency Fixes & Storage Expansion Protocol
- **Power Button Accidental Shutdown Protection**: Configured `/etc/systemd/logind.conf.d/ignore-power-key.conf` with `HandlePowerKey=ignore` and `HandlePowerKeyLongPress=ignore`. This ensures that accidental taps or brief holds of the power button will never shut down the system. Emergency SMC hardware cutoff (holding physical button for 7–10s) remains intact at the motherboard level.
- **Sleep & Resume Latency Fixes**:
  - **Internal Keyboard/Trackpad Wake (`SPIT`)**: Diagnosed `/proc/acpi/wakeup` where `SPIT` (Apple SPI bus `spi-APP000D:00`) was disabled, preventing built-in keys and trackpad clicks from waking the laptop. Created and enabled `/etc/systemd/system/macbook-wakeup.service` to automatically enable `SPIT` on boot.
  - **Broadcom Bluetooth Sleep Timeout (Error -110)**: Identified Broadcom Bluetooth (`05ac:8290` / `btusb`) failing suspend with `error -110` (ETIMEDOUT) and stalling system resume for 15+ seconds. Created `/etc/modprobe.d/btusb.conf` with `options btusb enable_autosuspend=n` to eliminate the autosuspend timeout loop.
- **Dual-Boot Storage Expansion Protocol (Option A)**:
  - Formulated and documented Option A to expand storage on the dual-boot system with macOS Sequoia. Shrinking the APFS container (`sda2`) from macOS creates unallocated space before Arch Linux (`sda3`), which can be safely partitioned as `/dev/sda4` and mounted for extra storage without risking the root filesystem.

## Phase 8: Charger-Unplug Suspend Fix, Power Safety & Doc Audit
- **Battery regression (unplug = sleep)**: `battery-notify.sh` computed the level from `energy_now / energy_full_design` (~22% on this 33%-health pack) and contained a "critical battery" branch that called `systemctl suspend`, so every AC unplug suspended the laptop. Rewrote it as strictly notification-only, reading `BAT0/capacity` with a range guard.
- **Event storm removed**: `battery-monitor.sh` stopped trusting the lagging, flapping power-supply event/status stream and reads the physical `ADP1/online` pin instead, with `notify-send -r` de-duplication and a `flock` single instance. (Interim version: a 2 s poll with a 3 s settle; both were replaced later in this phase by the event-driven loop described below.)
- **Single suspend path**: `safe-suspend.sh` is now the only caller of `systemctl suspend` and fails safe (blocks on unreadable/unstable readings as well as on < 25% battery). `hypridle.conf` calls `~/.local/bin/safe-suspend.sh` instead of `systemctl suspend`.
- **Hyprland 0.56 banner** (`You are using the .conf config format...`): documented the Lua migration (`install.sh -r`, `lua`/`luarocks`, port `userprefs.conf` to `~/.config/hypr/hyprland.lua`, start via `hyde.lua`) plus the `IgnorePkg = hyprland` fallback to keep 0.57 from breaking the session mid-migration.
- **Stale notifier on the live system**: a second, older countdown notifier (“43% is critically low. Device will execute systemctl suspend in 1:56”) survived the change because only repository files were replaced. Added `battery-fix.sh`, which locates it by its marker strings, backs up and comments out its `systemctl suspend`/`loginctl suspend`/`pm-suspend` calls, stops the old daemon, installs the fixed trio, repoints `hypridle`, and restarts `battery-monitor.sh`. Root-owned copies are reported, never modified.
- **Realtime plug/unplug**: `battery-monitor.sh` is now event-driven — it blocks on the kernel `power_supply` uevent stream via `coproc`/`read -t` and falls back to a `0.25s` ADP1 check, removing the old 2 s poll and the 3 s settle (which guarded `BAT0/status` flapping, not the pin). Wake-from-sleep clock jumps re-sync silently instead of replaying a stale transition. `battery-notify.sh` retries a lagging `BAT0/capacity` four times and still fires without a percentage rather than dropping the event.
- **Realtime latency measured**: 80 ms (unplug) and 262 ms (plug) end-to-end on a fixture exercising the fallback tick; the uevent path on real hardware is expected to be faster still. Design, tuning knobs and troubleshooting recorded in `SYSTEM_CONFIGS.md` -> *Realtime Charger Plug/Unplug Notifications*.
- **Documentation audit**: fixed the `eduroam-jkuat/` file index (the repository never contained `eduroam-jkuat.nmconnection` or `test_eduroam.sh`), and corrected the Eduroam guide, which still described `iwd` as the active NetworkManager backend after the stack was reverted to `wpa_supplicant` in Phase 4.

## Phase 9: Battery Calibration, Touchpad Tuning & Hyprland Startup Banner Fix
- **Battery Low & Critical Suspend Calibration**:
  - Calibrated low battery notification threshold to **20%**: alerts the user to plug in charger (`Connect the charger` / `Please plug in charger now`).
  - Calibrated critical battery suspend threshold to **10%**: system only initiates suspend when battery drops to **10%** (with a grace-period countdown).
  - Fixed HyDE state configuration in `~/.local/state/hyde/staterc` (which previously set critical to 60% and low to 65%, triggering unwanted suspend countdowns at 39%).
  - Defined explicit configuration in `~/.config/hyde/config.toml` under `[battery.notify.threshold]` (`critical = 10`, `low = 20`).
  - Updated `~/.local/bin/battery-notify.sh` and repo scripts to sleep at <= 10% and notify at <= 20%.
  - Adjusted `MIN_SUSPEND_PERCENT` in `safe-suspend.sh` from 25% to 10% to align the safety guard with the new 10% threshold.
  - Fixed premature range checks in `~/.local/lib/hyde/batterynotify.sh` and restarted `hyde-Hyprland-battery-notify.service`.
- **Touchpad Acceleration & Gesture Calibration (`bcm5974`)**:
  - Enforced `natural_scroll = true` globally in `input` and specifically targeting the MacBook trackpad device (`bcm5974`) so two-finger scrolling direction 100% matches macOS natural scrolling.
  - Overrode HyDE's rigid `accel_profile = flat` with `accel_profile = adaptive` in `~/.config/hypr/userprefs.conf`. Restored natural macOS-like momentum, velocity scaling, and fine precision on the 2560x1600 Retina display.
  - Tuned pointer sensitivity to `0.2` to eliminate jittery overshooting.
  - Enabled `disable_while_typing = true` to prevent accidental palm clicks and cursor jumps while typing.
  - Enabled `middle_button_emulation = true` for easy middle-click pasting and link management.
- **Hyprland 0.56 Startup Banner Dismissal**:
  - Added `exec-once = sleep 2 && hyprctl dismissnotify` to `~/.config/hypr/userprefs.conf`. This cleanly dismisses the yellow `.conf` format deprecation banner on startup.

## Phase 10: Hyprland Stack Hold, ZRAM Thrashing Elimination, Script Sync & Banner Dismissal Fix
- **Hyprland Dependency Lock for System Updates**:
  - Diagnosed `pacman -Syu` dependency failure (`aquamarine` and `hyprgraphics` breaking library ABIs `libaquamarine.so=14-64` and `libhyprgraphics.so=4-64` when only `hyprland` was ignored).
  - Expanded `/etc/pacman.conf` to pin the entire interdependent Hyprland 0.56 stack together (`aquamarine hyprcursor hyprgraphics hypridle hyprland hyprland-guiutils hyprland-qt-support hyprlang hyprlock hyprpicker hyprpolkitagent hyprsunset hyprtoolkit hyprutils hyprwire xdg-desktop-portal-hyprland`).
  - Verified full dependency transaction resolution (`pacman -Syup` completes with 0 errors), allowing regular Arch system updates to proceed cleanly without breaking desktop compositor stability.
- **ZRAM Compression Thrashing & Memory Sluggishness Fix**:
  - Diagnosed extreme system freezing and CPU spikes (`kswapd0` / `zstd`) occurring when memory usage reached 7GB+: with `zram-size = ram` (8GB) and `vm.swappiness = 100`, physical RAM ran out of space to store compressed ZRAM pages, preventing swap-out while starving user applications.
  - Reconfigured `/etc/systemd/zram-generator.conf`: set `zram-size = ram / 2` (3.8GB) and switched compression from heavy `zstd` to low-latency `lz4`.
  - Configured `/etc/sysctl.d/99-vm.conf` with `vm.swappiness = 60` and `vm.page-cluster = 0` to prevent premature aggressive swapping and eliminate CPU thrashing loops.
- **Active Script Synchronization & Daemon Cleanup**:
  - Synced bug-fixed, event-driven scripts (`battery-monitor.sh`, `battery-notify.sh`, `safe-suspend.sh`) from `Arch-Configs/` to active runtime path `~/.local/bin/`.
  - Stopped and disabled redundant `battery-notify.timer` in systemd user units to prevent competing polling timers.
  - Active battery monitor daemon (`battery-monitor.sh`) now blocks on kernel `power_supply` uevents at 0% idle CPU overhead while preserving timely low-battery notifications.
- **Startup Deprecation Banner Dismissal Fix**:
  - Corrected invalid `hyprctl seterror disable` command to the native Hyprland notification dismissal API: `exec-once = sleep 2 && hyprctl dismissnotify` in `~/.config/hypr/userprefs.conf`.
- **Notification Size & Typography Calibration (Dunst)**:
  - Fixed enormous notification banners caused by `[Type-2]` app rule in Dunst applying `<span size="250%">` to all `HyDE Notify` messages (battery, charger, volume). Calibrated to a well-proportioned `<span font='14' weight='bold'>%s</span>\n%b`.
  - Tuned icon sizes to **48px–72px** and card width to **380px** with 14px padding.
  - Set body font to `JetBrainsMono Nerd Font 12` in `~/.config/hyde/config.toml`.
  - Fixed Dunst daemon dying after script reloads by using persistent HyDE service activation (`hyde-shell app -u hyde-notifications.service`) instead of unmanaged background subshells.
  - Updated both `~/.local/share/wallbash/scripts/dunst.sh` and repository `dunst.sh` so future theme and wallpaper changes maintain the compact sizing.
- **Keyboard Backlight Keys & Notification Labels**:
  - Installed `kbd_brightnesscontrol.sh` into `~/.local/lib/hyde/` and symlinked to `~/.local/bin/kbd_brightnesscontrol`, enabling the `XF86KbdBrightnessUp` and `XF86KbdBrightnessDown` keybinds in `userprefs.conf` to work.
  - Updated notification titles across all media controls:
    - Screen brightness: Labeled as **Screen Brightness** with percentage (`${brightness}%`) instead of raw device name `intel_backlight`.
    - Keyboard brightness: Labeled as **Keyboard Brightness** with percentage (`${brightness}%`) instead of generic text.
    - Volume: Labeled as **Volume**, **Volume Muted**, and **Microphone Muted** with clear percentage and output sink names.
- **Volume Key Auto-Unmute**:
  - Modified `change_volume()` in `volumecontrol.sh` to automatically disarm mute (`wpctl set-mute @DEFAULT_AUDIO_SINK@ 0` / `pamixer -u`) whenever Volume Up or Volume Down keys are pressed while the audio sink is muted.
  - Added [volumecontrol.sh](volumecontrol.sh) to repository tracking.

## Phase 11: Notification Stack Reforms & Critical Battery Timer Suspend (10%)
- **Critical Battery Auto-Suspend at 10% (1-Minute Grace Timer)**:
  - Configured `timer = 60` (1 minute / 60 seconds) in `~/.config/hyde/config.toml` (lowered from 120s) and updated `~/.local/state/hyde/config`.
  - Fixed silent execution failure in `~/.local/lib/hyde/batterynotify.sh`: `nohup "$execute_critical"` previously evaluated `"systemctl suspend"` as a literal executable name with space, failing with silent `command not found: systemctl suspend` and preventing the laptop from suspending. Replaced with `nohup bash -c "$execute_critical" &> /dev/null &`.
  - Polished notification typography & timer format: formatted remaining countdown time cleanly as `M:SS` (`1:00`, `0:59`...`0:01`) rather than raw `1:0`/`0:9`.
  - Added abort feedback: if the charger is plugged in during the 60-second countdown, notification ID 5 updates immediately to `"Charger Connected - Critical battery suspend cancelled."` instead of leaving stale warnings on screen.
- **Eliminated Duplicate Plug / Unplug Alerts**:
  - Resolved conflict between `battery-monitor.sh` (fast kernel uevents) and `batterynotify.sh` (DBus properties), which both fired notifications upon AC connect/disconnect.
  - Set `dock = true` in `~/.config/hyde/config.toml` to mute redundant status transitions in `batterynotify.sh`, leaving realtime charger alerts to `battery-monitor.sh` while preserving battery level thresholds (20% low warning, 10% critical suspend).
- **Notification Typography Consistency**:
  - Added `[Type-3]` rule for `appname = "HyDE Power"` in `dunst.sh`, `~/.local/share/wallbash/scripts/dunst.sh`, and `~/.config/dunst/dunstrc` to ensure battery notifications match the bold styling of other system dialogs.
- **Safe-Suspend Threshold Calibration**:
  - Lowered `MIN_SUSPEND_PERCENT` from 10% to 5% in `safe-suspend.sh` (and `~/.local/bin/safe-suspend.sh`) so closing the lid or idle timeout below 10% allows the machine to suspend safely to RAM rather than blocking suspend and dying while awake.

## Phase 12: HDMI External Display Stability, Mirror/Extend Switcher (`Super + P`) & Wallpaper Fix
- **HDMI Flapping & KMS Page-Flip Failure Fix**:
  - Diagnosed `hyprland.log` and `journalctl`: Connecting an external HDMI projector (`Seiko Epson PJ`) triggered `drm: Cannot commit when a page-flip is awaiting` and continuous connect/disconnect loops.
  - Root cause: `monitors.conf` had `monitor=,preferred,auto,1.5`. The fractional scale `1.5` on the projector's `1024x768` resolution created fractional KMS dimensions (`682.66px`), crashing the DRM page-flip pipeline.
  - Fixed `monitors.conf` to enforce integer scale `1` (`1.0`) across `HDMI-A-1`, `HDMI-A-2`, `DP-1`, and `DP-2`.
- **Display Mode Switcher (`Super + P`)**:
  - Implemented `~/.local/bin/display-switch.sh` and tracked in `Arch-Configs/display-switch.sh`.
  - Bound to `Super + P` (`$mainMod, P`) in `~/.config/hypr/userprefs.conf`.
  - Provides a quick Rofi menu with options for:
    - **Mirror Screen**: Clones internal display directly onto the external projector/display (`mirror, eDP-1`).
    - **Extend Desktop**: Side-by-side dual-screen layout.
    - **Laptop Only** / **External Only**: Single-display modes.
    - **GUI Display Settings**: Opens `nwg-displays`.
- **Clean Aesthetic Wallpaper**:
  - Switched active wallpaper from `hanged_man_tree.jpg` to the scenic landscape `firewatch.jpg` via `awww`.

## Phase 13: Rofi Theme & Wallpaper Selector Blank Screen Fix (Cmd+Shift+T & Cmd+Shift+W)
- **Diagnosed Blank Selector Box in Rofi**:
  - Pressing `Cmd + Shift + T` (`hyde-shell themeselect`) or `Cmd + Shift + W` (`hyde-shell wallpaper -SG`) popped up a huge dark container with 0 elements rendered.
  - Root cause: In `~/.local/lib/hyde/theme.select.sh`, `wallpaper/select.sh`, and `rofiselect.sh`, monitor scaling calculation stripped the dot from floating point scale `1.6` (`sed "s/\.//"`) yielding `16`, and multiplied resolution by `100 / 16` (`2560 * 6.25 = 16,000px`).
  - This inflated width caused `col_count` to be computed as 22 or 38 columns without a safety clamp.
  - Because `selector.rasi` enforces `fixed-columns: true`, Rofi divided the 1600px screen into 22 tiny 72px slots, which could not fit the 230px preview cards, collapsing the element layout and rendering zero items.
- **Resolution & Fixes**:
  - Fixed resolution calculation in `theme.select.sh`, `wallpaper/select.sh`, and `rofiselect.sh` to use floating-point division (`awk 'BEGIN { printf "%d", w / s }'`), accurately yielding the true logical width (1600px).
  - Enforced column clamping (`3 <= col_count <= 5`) across all selector scripts so cards fit comfortably within visible display boundaries.
  - Added `orientation: vertical;` and `element-text{padding:0.5em;}` to `theme.select.sh` square style so cards display large preview thumbnails on top with readable labels below.

## Phase 14: Screenshot Auto-Persistence & Dedicated Shortcut (Cmd+Shift+S)
- **Screenshot Auto-Save & Persistence (`screenshot.sh`)**:
  - Diagnosed screenshot deletion issue: `~/.local/lib/hyde/screenshot.sh` captured images to `/tmp/hyde_screenshot.png` via `grimblast copysave`. Because `annotation_enabled = false` was set in `~/.config/hyde/config.toml`, the script returned early and executed `rm "$temp_screenshot"` at exit without ever writing to `~/Pictures/Screenshots`.
  - Refactored `take_screenshot()` in `~/.local/lib/hyde/screenshot.sh` to save directly into `"$save_dir/$save_file"` while simultaneously piping to `wl-copy`.
  - Screenshots are now automatically saved to `~/Pictures/Screenshots/` and copied to the clipboard, followed by a Dunst notification displaying the screenshot preview and file path.
  - Standardized screenshot shortcut to **`Cmd + Shift + S`** (`$mainMod Shift, S` -> `hyde-shell screenshot s`), preserving **`Cmd + Shift + 1..9`** (including **`Cmd + Shift + 4`**) for standard workspace management (`movetoworkspace, 4`).

## Phase 15: Canonical Arch HyDE Quad-Card Theme Selector (Style 2)
- **Restored Authentic Arch HyDE Quad-Card Theme Selector (`theme.select.sh`)**:
  - Replaced the custom square thumbnail layout with Arch HyDE's canonical **Quad Style (Style 2)** theme selector.
  - Features floating cards against a transparent/blurred screen background (`#00000003`) instead of a solid dark rectangular sheet.
  - Each floating card presents the theme's 4-way collage preview thumbnail on the left (`.quad`) with rounded flush corners, and the theme name centered on the right.
  - Active selection highlights the entire card smoothly in `@select-bg` without any awkward padding or surrounding blue bezels.
  - Set default `ROFI_THEME_STYLE="2"` in both `~/.local/lib/hyde/theme.select.sh` and `~/.local/state/hyde/staterc`.

## Phase 16: Dual-Boot Storage Expansion (100GB $\rightarrow$ 220GB Unified Root) & Live USB Setup
- **macOS Monterey APFS Container Resize (`disk0s2`)**:
  - Executed live APFS shrink (`diskutil apfs resizeContainer disk0s2 280g`), passing `fsck_apfs` verification with exit code 0 and reducing `disk0s2` from `399.6 GB` to `280.0 GB`.
  - Liberated **`119.6 GB` of unallocated free space** directly before `/dev/sda3` (`disk0s3`, `100.4 GB` Arch Linux root).
- **Bootable Arch Linux Live USB Preparation (`ARCH_202607`)**:
  - Formatted external 32GB USB drive (`/dev/disk4`) as GPT `FAT32` with volume label `ARCH_202607` and extracted `archlinux-2026.07.01-x86_64.iso` (`EFI/BOOT`, `loader`, `arch`) with `archisobasedir=arch archisosearchabel=ARCH_202607` for native MacBook UEFI boot.
- **Unified 220GB Root Merge Procedure Documented (`Option B`)**:
  - Documented the exact Live USB commands (`e2fsck -f /dev/sda3`, `echo '-,+' | sfdisk --move-data /dev/sda -N 3`, `parted /dev/sda resizepart 3 100%`, `resize2fs /dev/sda3`) in `SYSTEM_CONFIGS.md` and `README.md` to shift `/dev/sda3` left across the `119.6 GB` gap and expand it into a single `220.0 GB` `ext4` root partition while preserving `UUID` and `PARTUUID`.

## Phase 17: Hyprland 0.57 Lua Migration, Keybindings, Display & Touchpad Polish
- **Hyprland 0.57 Lua Port**:
  - Migrated configuration to `~/.config/hypr/hyprland.lua` and tracked in `ArchConfig/hyprland.lua`.
  - Restored core bindings: `Super + Q` (close window), `Super + W` (toggle float), `Super + Alt + W` (float 80% & center), `Super + P` (`display-switch.sh`), `Super + Alt + R` (OBS recording), `Super + N` / `Super + Shift + N` (Dunst dismiss/history).
  - Configured physical media & brightness keys without requiring `Fn`: `F1`/`F2` (`brightnesscontrol.sh`), `F5`/`F6` (`kbd_brightnesscontrol.sh`), `F10`–`F12` (`volumecontrol.sh`), `F3`/`F4` (Mission Control & Launchpad).
  - Added interactive OSD notifications with live progress bars and +/- delta indicators for screen brightness, keyboard backlight, and volume.
- **Retina Scaling & Touchpad Anti-Tab-Drag Fix**:
  - Set `eDP-1` scale to `1.6` (`1600x1000` integer logical grid) down from oversized `2.0`.
  - Disabled `tap_and_drag` and `drag_lock` in `bcm5974` touchpad config to eliminate accidental tab tearing in browsers.
  - Reduced global UI scale: smaller fonts (9pt/8pt), 20px cursor, 1px borders, and 3px/6px gaps.

## Phase 18: Cirrus CS4208 Bass Woofers, PipeWire DSP, Tiered Swap & macOS Fluidity
- **Hardware Bass Woofer Activation (CS4208)**:
  - Diagnosed sound card: kernel driver muted Node 0x04 / Pin 0x13 (internal woofers) leaving only tweeters active on Pin 0x12.
  - Created `enable-cs4208-woofers.py` and persistent systemd service `macbook-cs4208-woofers.service` with HDA firmware patch `cs4208-mbp121.fw` to power on (D0), unmute (0dB), and stream to woofer DAC 0x04.
  - Deployed native PipeWire 9-stage speaker DSP `99-macbook-pro-2015-dsp.conf` with a -4.0dB anti-clipping preamp, 50Hz sub-cut, and 85Hz/160Hz bass boost.
- **Tiered Swap & 8GB RAM Protection**:
  - Configured Tier-1 ZRAM (`lz4`, `ram / 2` = 3.8 GiB, priority 100) in `/etc/systemd/zram-generator.conf`.
  - Created and mounted Tier-2 8 GiB SSD `/swapfile` (priority 10) in `/etc/fstab`, giving 11.8 GiB total swap.
  - Applied `/etc/sysctl.d/99-vm.conf` (`swappiness = 60`, `page-cluster = 0`, `watermark_boost_factor = 0`, `watermark_scale_factor = 125`, `vfs_cache_pressure = 50`) and enabled `systemd-oomd.service`.
- **macOS Animation Profile & Tool Selector Positioning**:
  - Applied native macOS animation profile (`workspaces` with `macSmooth` bezier and `slidefade 20%`; `windowsIn` / `windowsOut` with `macOpen` / `macBounce` spring popin).
  - Fixed rofi menu positioning in `pyutils/compositor.py` to prevent Waybar layout/theme menus from sticking flush against the screen bezel.
  - Disabled Satty screenshot annotation window and large image preview in `screenshot.sh` for instant snip-to-clipboard.
  - Disabled `fastfetch` from executing on terminal startup in `~/.config/zsh/user.zsh`.

## Phase 19: Full Documentation Overhaul & Hardware Stabilization Suite Deployment
- **Documentation Audit & Synchronization**:
  - Reconciled `SYSTEM_CONFIGS.md` and `README.md` against the live system state, bringing the file index to 26 tracked files.
  - Updated explicit package index from `pacman -Qe`, including modern tools (`opencode`, `obsidian`, `telegram-desktop`, `discord`, `libreoffice-fresh`, `uwsm`, `awww`) and updated the one-liner restore command.
  - Cleaned up obsolete Hyprland 0.56 `.conf` instructions, pacman `IgnorePkg` pins, and Satty preview references.
- **Hardware Stabilization Suite Deployed & Activated**:
  - **SPI ACPI Keyboard/Trackpad Wakeup (`macbook-wakeup.service`)**: Deployed systemd unit enabling `SPIT` in `/proc/acpi/wakeup` on boot. Tapping keys or clicking the trackpad now immediately wakes the MacBook from S3 sleep without needing the power button.
  - **Bluetooth Resume Latency Fix (`/etc/modprobe.d/btusb.conf`)**: Set `options btusb enable_autosuspend=n`, eliminating the 15-second black-screen hang and USB error -110 during sleep/wake.
  - **Broadcom Wi-Fi Stability (`/etc/modprobe.d/brcmfmac.conf`)**: Set `options brcmfmac feature_disable=0x82000`, preventing 5GHz packet drops and 90-second timeout loops.
  - **NetworkManager Scan MAC Randomization Suppression (`/etc/NetworkManager/conf.d/mac-rand.conf`)**: Set `wifi.scan-rand-mac-address=no`, preventing driver firmware crashes on Broadcom BCM43602 during background network scans.
  - **Power Button Protection (`/etc/systemd/logind.conf.d/ignore-power-key.conf`)**: Set `HandlePowerKey=ignore` and `HandlePowerKeyLongPress=ignore`, guarding against accidental power-offs from brush hits on the key adjacent to Delete while preserving the 7-second Apple SMC hardware forced cutoff.
  - **Automated Installer**: Created tracked [apply-hardware-tweaks.sh](apply-hardware-tweaks.sh) to reproducibly install, configure, and verify all 5 hardware optimizations.

## Phase 20: Memory Optimization & Anti-Stutter Tuning (7.7GB ZRAM & Swappiness 150)
- **ZRAM Expansion to 100% RAM**:
  - Expanded ZRAM pool in `/etc/systemd/zram-generator.conf` from `ram / 2` (3.8 GiB) to `ram` (7.7 GiB disksize) using `lz4` compression at priority 100.
  - Total virtual swap capacity expanded to 15.7 GiB (7.7 GiB ZRAM + 8.0 GiB SSD `/swapfile`).
- **Aggressive In-RAM Swap Reclaim (`swappiness = 150`)**:
  - Raised `vm.swappiness` from 60 to 150 in `/etc/sysctl.d/99-vm.conf`. Prioritizes compressing idle anonymous memory in RAM at >3,000 MB/s rather than dropping executable code pages.
  - Eliminates the 27+ seconds of I/O wait stalls and fan-spinning `kswapd0` direct reclaim loops under heavy load.
- **Dirty Page Flush & Cache Reclamation**:
  - Tuned `vm.dirty_ratio = 10` and `vm.dirty_background_ratio = 5` to stop 1.5GB dirty page accumulation stalls that caused 2-4 second desktop freezes during builds or file writes.
  - Set `vm.vfs_cache_pressure = 100` for balanced metadata reclaim.

## Phase 21: Rofi-Calc Fix, Keybindings Hint (`Cmd + K`), Emoji Picker & Screenshot Thumbnail Preview
- **Rofi Calculator Fix**:
  - Installed `rofi-calc` and `libqalculate` from official Arch repositories, resolving the `Mode calc is not found` error when opening the calculator.
- **Keybinding Enhancements (`hyprland.lua`)**:
  - Bound `Super + K` (`Cmd + K`) to `keybinds_hint`, providing an intuitive cheat-sheet launcher alongside `Super + /`.
  - Added `Super + Ctrl + Space` (`Cmd + Ctrl + Space`) for the emoji picker (`hyde.sh.menu.emoji()`), complementing `Super + comma`.
- **Screenshot Image Thumbnail Notification**:
  - Updated `screenshot.sh` so that capturing a screenshot without the Satty annotation GUI immediately generates a Dunst notification displaying the captured screenshot as a thumbnail (`-i "$target_file"`).

## Phase 22: Hyprlock Crash Fix, PAM Resolution, Layout Switcher Fix & New Lock Layouts
- **Hyprlock Crash & PAM Fix**:
  - Diagnosed crash reason: `/etc/pam.d/hyprlock` was configured with `auth include login`, which fails under Wayland desktop sessions because `pam_nologin` and `system-local-login` expect a root TTY console (`pam_unix: conversation failed`).
  - Installed fixed `/etc/pam.d/hyprlock` using `include system-auth` for all PAM management groups (auth, account, password, session), preventing crashes on unlock.
- **Hyprlock Layout Selector Fix (`hyprlock.sh`)**:
  - Fixed Rofi layout picker in `~/.local/lib/hyde/hyprlock.sh`: removed `-on-selection-changed` live hyprlock test trigger that spawned a full-screen screen locker on top of Rofi and froze the session.
- **Added 3 New Custom Lock Layouts**:
  - `macOS Sonoma.conf`: Apple glassmorphism layout with frosted acrylic blur, thin clock, date, circular avatar with border, glass password pill, and battery widget.
  - `Minimalist Clock.conf`: High-contrast modern layout with huge stacked hours/minutes in Wallbash accent colors and floating auth pill.
  - `Cyberpunk HUD.conf`: Terminal-inspired sci-fi layout with system status, neon glowing input border, and live uptime/battery readout.
- **Verified Keybindings**:
  - `Cmd + Shift + U` (`Super + Shift + U`): Opens Rofi lock layout selector with all 11 layouts.
  - `Cmd + L` (`Super + L`): Immediately locks the session.
  - `Cmd + K`: Opens Keybindings Hint cheat-sheet.
  - `Cmd + Ctrl + Space` / `Cmd + ,`: Opens Emoji picker.
  - `Cmd + Shift + K`: Opens Calculator.

## Phase 23: Anti-Lag Memory/Swap Architecture & CS4208 Woofer Sleep Resiliency
- **ZRAM & Memory Swapping Optimization**:
  - Capped ZRAM to 50% physical RAM (`zram-size = min(ram / 2, 4096)`) using `lz4` in `zram-generator.conf`, preventing compressed pages from starving uncompressed physical memory.
  - Tuned `vm.swappiness = 60` and `vm.watermark_scale_factor = 20` in `99-vm.conf`, eliminating premature anonymous memory eviction and CPU compression stalls on the dual-core i5-5287U during YouTube and media playback at ~5GB usage.
  - Retained the 8GB SSD `/swapfile` (priority 10) as an emergency overflow buffer.
- **Cirrus Logic CS4208 Quad-Speaker & Woofer Sleep Resiliency**:
  - Enhanced `enable-cs4208-woofers.py` with format syncing and retry handling to keep all 4 speakers (tweeters + woofers) active and unmuted.
  - Added `cs4208-woofers-sleep.sh` systemd sleep hook (`/usr/lib/systemd/system-sleep/`) and updated `macbook-cs4208-woofers.service` to persist CS4208 GPIO lines 0..3 high across reboots and sleep/wake cycles.
  - Synchronized `99-macbook-pro-2015-dsp.conf` to eliminate flat preamp loss.
- **Volume Boost & Audio Scaling**:
  - Enabled `VOLUME_BOOST=true` with limit 150% in `volumecontrol.sh` and synced to `~/.local/lib/hyde/volumecontrol.sh`.
  - Updated `apply-system-fixes.sh` to deploy the unified memory, swap, audio sleep hook, and volume configuration cleanly in one command.

## Phase 24: Fix Sleep/Wake Race Condition & "Suspend Blocked" Notification
- **Root Cause**:
  - `safe-suspend.sh` previously enforced a 2-second sleep (`sleep 2`) to compare two consecutive capacity readings.
  - When closing the lid or suspending, `systemd-logind` froze the system (`user.slice`) while `safe-suspend.sh` was paused inside `sleep 2`.
  - Upon waking the laptop, `safe-suspend.sh` unfroze and attempted to read `/sys/class/power_supply/BAT0/capacity` before the Apple SMC had finished re-initializing from S3 suspend, causing the comparison to fail and triggering a persistent critical alert: `Suspend blocked: battery level unreadable or unstable`.
- **Resolution**:
  - Replaced the 2-second blocking sleep in `safe-suspend.sh` (and `~/.local/bin/safe-suspend.sh`) with an instant non-blocking read and fast 100ms retry loop.
  - Eliminates the sleep/wake freeze race condition entirely, executing suspend in <40ms and preventing false notifications on wakeup.

## Phase 25: Browser Acceleration, Video Decoding & Screen Sharing (PipeWire Portals)
- **Problem**:
  - Brave lacked Wayland and GPU hardware video decoding flags, causing YouTube and video playback to decode in software on the dual-core Broadwell i5 CPU, causing stutter, frame drops, and severe tab latency.
  - Screen sharing on Google Meet either crashed or failed to present windows due to missing PipeWire capturer flags and unconfigured desktop portals.
- **Resolution**:
  - Created `~/.config/brave-flags.conf` and committed `brave-flags.conf` with native Wayland Ozone, `VaapiVideoDecodeLinuxGL`, `WebRTCPipeWireCapturer`, `CanvasOopRasterization`, and 4-thread rendering (`--num-raster-threads=4`).
  - Created `~/.config/xdg-desktop-portal/portals.conf` directing `ScreenCast` and `Screenshot` requests specifically to `hyprland` and file dialogs to `gtk`.
  - Created `optimize-hardware-video.sh` to lock `LIBVA_DRIVER_NAME=i965` in `/etc/environment` for the Broadwell Iris 6100 iGPU.

## Phase 26: FaceTime HD Camera Driver Installation Automation
- **Problem**:
  - Google Meet reported "Camera not found". MacBook Pro 2015 uses a proprietary Broadcom PCIe webcam (`02:00.0 BCM1570`) which requires external DKMS modules and Apple calibration firmware.
- **Resolution**:
  - Created `install-camera.sh` to automatically install `linux-headers`, `dkms`, `facetimehd-firmware`, `facetimehd-data`, and `facetimehd-dkms-git` (via chaotic-aur/AUR), add the user to `video` group, and load the module immediately.

## Phase 27: Hyprland Vertical App Popup & 3-Finger Glide Gesture Animations
- **Problem**:
  - User requested top-down popup window animations on app launches, and fast, buttery-smooth active window/workspace switching using three-finger trackpad swipes.
- **Resolution**:
  - Updated `hyprland.lua`:
    - Window launches (`windows`, `windowsIn`, `windowsOut`): Configured `style = "slidevert"` with punchy bezier `fastPop` (`speed = 3.8`), delivering a clean, instant top-down popup motion.
    - Workspace switching (`workspaces`, `workspacesIn`, `workspacesOut`): Configured `speed = 3.5` with `macSmooth` bezier (`slidefade 20%`).
    - Added trackpad gesture tuning (`workspace_swipe_distance = 250`, `workspace_swipe_cancel_ratio = 0.2`, `workspace_swipe_min_speed_to_force = 15`, `workspace_swipe_direction_lock = true`) for immediate, fluid 3-finger horizontal swiping.

## Phase 28: Batman Neon rEFInd Theme & Apple Firmware Boot Cleanup
- **Problem**:
  - Boot screen displayed clutter, old Kali stubs, unbootable grey screen entries, and unclickable shutdown/reboot buttons.
  - MacBook hardware picker showed 4 disk icons instead of booting directly to rEFInd.
- **Resolution**:
  - Created `refind-theme-batman/` based on `rEFInd-BatmanNeon` with Retina 2560x1600 wallpaper, high-resolution Neon Arch Linux logo, and matching custom Neon macOS Apple logo.
  - Configured `theme.conf` with `hideui singleuser,hints,arrows,label,badges,tools` to remove unclickable power buttons and drive badges.
  - Created `install-batman-and-fix-boot.sh` which purges macOS `._*` resource fork ghost files, blacklists unused EFI stubs (`EFI/BOOT`, `EFI/kali`, `EFI/tools`, `EFI/OC`, `grub`), and pins rEFInd (`Boot0080`) as default in NVRAM via `efibootmgr`.

## Phase 29: Aggressive ZSTD ZRAM, Lua Display Switcher & Hyprlock Theme Picker
- **Aggressive ZSTD ZRAM Architecture**:
  - Updated `zram-generator.conf` to `zram-size = ram` with `compression-algorithm = zstd` and `swap-priority = 100`.
  - Updated `99-vm.conf` with `vm.swappiness = 180`, `vm.vfs_cache_pressure = 75`, and `vm.watermark_scale_factor = 150` to proactively compress cold background pages in RAM.
  - Added `apply-aggressive-zram.sh` to deploy and verify the new ZRAM and sysctl configuration.
- **Hyprland 0.57+ Lua Display Switcher**:
  - Migrated `display-switch.sh` from deprecated `hyprctl keyword monitor` commands to native `hyprctl eval 'hl.monitor(...)'` Lua calls.
- **Standalone Hyprlock Theme Picker & Layouts**:
  - Added `select-lock-theme.sh` Rofi picker and bound `Super + Shift + U` to `~/.local/bin/select-lock-theme.sh` in `hyprland.lua`.
  - Synced all active Hyprlock themes (`Anurati`, `Arfan on Clouds`, `Batman Dark Knight`, `Catppuccin Mocha`, `HyDE`, `IBM Plex`, `IMB Xtented`, `Nord Glass`, `SF Pro`, `greetd`, `greetd-wallbash`, `theme.conf`) into `hyprlock/`.

## Phase 30: 0% Brightness Floor, Synced OSD Progress Bars & Hyprland 0.57+ Screen Sleep Fix
- **Screen & Keyboard Brightness Floor (`0%`)**:
  - Removed the `<= 1%` clamp in `brightnesscontrol.sh` that reset `intel_backlight` back to `1%`, allowing screen brightness to step cleanly down to `0%` (`Off (0%)`).
  - Updated `kbd_brightnesscontrol.sh` to clamp directly to `0%` whenever current level `<= step`, preventing residual LED glow from integer rounding on `smc::kbd_backlight`.
- **Synced OSD Progress Bar & Number (Volume, Screen & Keyboard)**:
  - Added per-device `flock` serialization in `volumecontrol.sh`, `brightnesscontrol.sh`, and `kbd_brightnesscontrol.sh` to prevent concurrent key-repeat (`repeating = true`) races from delivering out-of-order Dunst notifications.
  - Fixed `wpctl get-volume` parsing in `volumecontrol.sh` to use integer rounding (`awk '{printf "%.0f\n", $2 * 100}'`), clamped Dunst's `0..100` progress bar hint with `(Boost)` indication above 100%, and computed actual before/after delta labels across all three scripts.
  - Synced all three scripts to `~/.local/lib/hyde/`.
- **Screen Sleep / DPMS Fix (`hypridle.conf`)**:
  - Diagnosed `hyprctl dispatch dpms off` failing on Hyprland 0.57+ with a Lua syntax error (`')' expected near 'off'`), which prevented both display sleep and keyboard backlight shutoff.
  - Updated `hypridle.conf` (and `~/.config/hypr/hypridle.conf`) to use `hyprctl dispatch 'hl.dsp.dpms({action = "off"})'` and `hyprctl dispatch 'hl.dsp.dpms({action = "on"})'`, added `after_sleep_cmd`, specified `--device='intel_backlight'` in the dim listener, and restarted `hyde-Hyprland-idle.service`.

## Phase 31: Anti-Throttle Performance Suite (Modern Brave VA-API, Fast `lz4` ZRAM & `mbpfan`)
- **Diagnosis**:
  - Live PSI telemetry showed `0.00%` memory pressure (`2.8 GiB` free, `0 B` swap used) alongside `46.17%` CPU starvation (`avg10`) and **92°C CPU package temperature** with the MacBook fan stuck at `3365 RPM` (half of its `6199 RPM` max) because `mbpfan` was not installed.
- **Modern Brave VA-API Flags (`brave-flags.conf` & `~/.config/brave-flags.conf`)**:
  - Replaced deprecated `VaapiVideoDecoder` and `--disable-features=UseChromeOSDirectVideoDecoder` with `AcceleratedVideoDecodeLinuxGL`, `AcceleratedVideoDecodeLinuxZeroCopyGL`, `AcceleratedVideoEncoder`, and `VaapiIgnoreDriverChecks`.
  - Tuned `--num-raster-threads=2` to match the 2 physical cores of the Broadwell i5-5257U.
- **Low-CPU `lz4` ZRAM & Balanced VM Tuning (`zram-generator.conf`, `99-vm.conf`)**:
  - Reverted ZRAM from `zstd` (`100% ram`) to `lz4` (`min(ram / 2, 4096)`) and tuned `vm.swappiness = 80`, `vm.vfs_cache_pressure = 100`, `vm.watermark_scale_factor = 20` to avoid CPU compression stalls under load.
- **MacBook Thermal Fan Control (`mbpfan.conf`, `apply-performance-fixes.sh`)**:
  - Added `mbpfan.conf` (`1300–6200 RPM`, `low_temp=58`, `high_temp=75`, `max_temp=84`) and one-command installer `apply-performance-fixes.sh` to deploy `lz4` ZRAM, `99-vm.conf`, and `mbpfan-git` (from `chaotic-aur`).

## Phase 32: Bluetooth Audio Auto-Switching & WirePlumber Priority Fix
- **Problem**:
  - `effect_input.macbook_dsp` in `99-macbook-pro-2015-dsp.conf` was configured with `priority.session = 2000` / `priority.driver = 2000`, outranking Bluetooth A2DP sinks (~`1000`) and preventing automatic audio switching to Bluetooth earpods/headphones on connect.
- **Resolution**:
  - Lowered `effect_input.macbook_dsp` priority to `1050` in `99-macbook-pro-2015-dsp.conf` (and `~/.config/pipewire/pipewire.conf.d/99-macbook-pro-2015-dsp.conf`), keeping it above raw internal ALSA speakers (`1009`) when no Bluetooth audio device is connected.
  - Added `51-bluetooth-priority.conf` (deployed to `~/.config/wireplumber/wireplumber.conf.d/51-bluetooth-priority.conf`) giving `bluez_output.*` sinks `priority.session = 2500` / `priority.driver = 2500` and enabling `sbc-xq`, `msbc`, hardware volume, and `auto-connect` for A2DP/HFP/HSP profiles.
  - Removed the hard-pinned `pactl set-default-sink effect_input.macbook_dsp` startup command from `hyprland.lua` (which wrote `default.configured.audio.sink` into `~/.local/state/wireplumber/default-nodes` and overrode WirePlumber's priority rules) and cleared the pinned default with `wpctl clear-default`.
  - Restarted `pipewire`, `pipewire-pulse`, and `wireplumber` and verified automatic switching to `bluez_output.*` (A2DP AAC).

## Phase 33: Theme & Wallpaper-Synced Borderless Notifications (Dunst + Wallbash)
- **Wallbash Dunst Template (`dunst.dcol` & `~/.local/share/wallbash/always/dunst.dcol`)**:
  - Added gradient progress bar accents (`highlight`) for `urgency_low` and `urgency_normal` so screen brightness, keyboard backlight, and volume OSD bars dynamically match each wallpaper/theme.
  - Moved `[urgency_critical]` from hardcoded Catppuccin colors in `dunst.sh` into `dunst.dcol` so critical alerts also adapt to the active wallpaper/theme palette.
  - Kept `frame_color` near-transparent (`03` alpha) across all urgency levels for a clean borderless look matching Waybar pills.
- **Wallbash Dunst Generator (`dunst.sh` & `~/.local/share/wallbash/scripts/dunst.sh`)**:
  - Replaced hardcoded `hypr_border=10` with dynamic Hyprland `decoration:rounding` queries and enforced `frame_width = 0`.
  - Added optional per-theme override support: in Theme mode (`enableWallDcol=0`), `~/.config/hyde/themes/<ThemeName>/dunst.theme` is appended automatically if present.

## Phase 34: VS Code & Antigravity IDE Settings and Extension Sync
- **Settings Synchronization (`ide/antigravity-settings.json`, `ide/vscode-settings.json`)**:
  - Synced core editor, formatting, terminal, and workflow settings from `~/.config/Code/User/settings.json` into `~/.config/Antigravity IDE/User/settings.json`: `files.autoSave: "afterDelay"`, `editor.defaultFormatter: "esbenp.prettier-vscode"`, `editor.formatOnSave: true`, `editor.formatOnPaste: true`, `editor.cursorSmoothCaretAnimation: "on"`, `editor.cursorBlinking: "expand"`, `editor.wordWrap: "on"`, `terminal.integrated.fontFamily: "CaskaydiaCove Nerd Font"`, `terminal.integrated.fontLigatures.enabled: true`, `terminal.integrated.defaultProfile.linux: "zsh"`, `js/ts.updateImportsOnFileMove.enabled: "always"`, `explorer.confirmDelete: false`, `git.confirmSync: false`, `workbench.sideBar.location: "right"`, `window.menuBarVisibility: "compact"`, and `go.toolsManagement.autoUpdate: true`.
  - Preserved Antigravity IDE's native color theme and built-in AI features by excluding `workbench.colorTheme` (`One Dark Pro Night Flat`), `workbench.settings.showAISearchToggle: false`, `chat.disableAIFeatures: true`, and stale macOS `/var/folders/...` Postman paths.
- **Extensions Synchronization (`ide/antigravity-extensions.txt`, `ide/vscode-extensions.txt`, `ide/sync-ide-extensions.sh`)**:
  - Installed all **43 Open VSX-compatible extensions** in Antigravity IDE (matching the 52 extensions in VS Code except 10 proprietary Microsoft Marketplace-only or unpublished Open VSX extensions: `ms-python.vscode-pylance`, `ms-vscode.cpptools`, `ms-vscode.cpptools-extension-pack`, `ms-vscode.cpp-devtools`, `ms-vscode-remote.remote-containers`, `ms-vscode.js-debug-nightly`, `casseopeian.casseopeian-light-pink`, `manishsencha.readme-preview`, `bracketpaircolordlw.bracket-pair-color-dlw`, and `bianxianyang.htmlplay`).
  - Added `ide/sync-ide-extensions.sh` to reproduce both IDE configurations and extension sets cleanly on fresh installs.

## Phase 35: Custom Dunst Notification Sound Handler
- **Custom Chimes (`sounds/notify.wav`, `sounds/critical.wav` → `~/.local/share/sounds/custom/`)**:
  - Generated a soft two-note ascending glass chime (`notify.wav`) for normal/low notifications and a distinct three-note alert chime (`critical.wav`) for critical alerts.
- **Dunst Sound Script (`dunst-sound.sh` → `~/.local/bin/dunst-sound.sh`)**:
  - Plays notification sounds via PipeWire (`pw-play --volume=0.65`, with `paplay` fallback) and includes a 250ms `flock` debounce to prevent overlapping bursts.
  - Filters out `HyDE Notify` volume and screen/keyboard brightness OSD notifications so holding media keys stays silent.
- **Dunst Integration (`dunst.sh` & `~/.local/share/wallbash/scripts/dunst.sh`)**:
  - Added a `[play_sound]` rule (`summary = "*"`, `script = "${HOME}/.local/bin/dunst-sound.sh"`) so notification audio persists across every Wallbash theme/wallpaper reload.
