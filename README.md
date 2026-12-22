#  Arch-Configs: MacBook Pro 2015 (Retina) System Suite

A complete, production-grade configuration suite, hardware workarounds, and stabilization scripts for **Arch Linux** running on an **Apple MacBook Pro 13-inch (Early 2015 - MacBookPro12,1)** with **Hyprland** (HyDE framework).

---

## 💻 Hardware Profile & Specifications

| Component | Hardware Specification | Driver / Subsystem | Key Configuration |
| :--- | :--- | :--- | :--- |
| **Model** | MacBook Pro 13" (Early 2015, Retina) | Apple ACPI / SMC | `MacBookPro12,1` |
| **Processor** | Intel Core i5-5257U @ 2.70GHz | Broadwell microcode | `intel-ucode`, `power-profiles-daemon` |
| **Graphics** | Intel Iris Graphics 6100 (GT3) | Mesa `crocus` / OpenGL 4.5 | Wayland native, 2560x1600 @ 1.6 scale |
| **Display** | 13.3" IPS Retina Display (2560x1600) | Wayland / DRM | Fractional scaling 1.6 in `monitors.conf` |
| **Trackpad** | Broadcom BCM5974 Multitouch | `bcm5974` / libinput | `scroll_factor = 1.0`, natural scroll |
| **Keyboard** | Apple Internal Keyboard & Backlight | `apple` HID / SMC | Custom brightness via `kbd_brightnesscontrol.sh` |
| **Wi-Fi / BT** | Broadcom BCM43602 (802.11ac) | `brcmfmac` / `wpa_supplicant` | `feature_disable=0x82000`, MAC rand off |
| **Battery** | Internal Li-Poly (Degraded capacity) | UPower / ACPI | Calibrated monitor (20% low warning, 10% 1-min suspend timer) |
| **Compositor**| Hyprland 0.57.2 (Wayland) | HyDE Lua framework | Native Lua API (`hyprland.lua`), macOS animations, Dunst, Waybar |
| **Audio Subsystem**| Cirrus Logic CS4208 Dual Array | PipeWire / HDA Intel | Internal woofers active (`Pin 0x13`), 9-stage DSP anti-clipping filter |
| **Memory / Swap**| 8GB DDR3L + Tiered Swap | zram-generator / fstab | 3.85GB ZRAM (`lz4`, prio 100) + 8GB SSD swapfile (prio 10) + `swappiness=80` |

---

##  Repository Architecture & File Index

```text
Arch-Configs/
├── README.md                  # Master repository documentation (this file)
├── SYSTEM_CONFIGS.md          # Comprehensive architectural reference & setup guide
├── CHANGELOG.md               # Chronological log of system changes & modifications (Phases 1-35)
├── config.jsonc               # Waybar / HyDE system status configuration
├── macos.jsonc                # macOS-inspired styling configuration for Waybar
├── user-style.css             # Custom desktop & panel CSS overrides
├── monitors.conf              # Multi-monitor & HiDPI configuration (integer scale 1 for external displays)
├── hyprland.lua               # Hyprland 0.57+ (HyDE Lua) user overrides, keybindings, monitor & touchpad config
├── display-switch.sh          # Quick projector/display mode switcher (Super + P: Mirror, Extend, Single)
├── hypridle.conf              # Screen dim, lock screen, DPMS, and safe-suspend listeners
├── zram-generator.conf        # Tier-1 ZRAM swap config (lz4, min(ram/2, 4096), priority 100)
├── 99-vm.conf                 # Kernel VM & 8GB RAM balanced lz4 ZRAM sysctl tuning
├── mbpfan.conf                # MacBook Pro 2015 SMC thermal fan curve (1300-6200 RPM, max at 84°C)
├── apply-performance-fixes.sh # One-command installer for lz4 ZRAM, VM sysctl & mbpfan
├── apply-aggressive-zram.sh   # Legacy installer for aggressive ZSTD ZRAM tuning
├── 99-macbook-pro-2015-dsp.conf # Native PipeWire 9-stage anti-clipping EQ & speaker DSP for CS4208 (prio 1050)
├── 51-bluetooth-priority.conf # WirePlumber 0.5 Bluetooth audio priority (2500) & auto-switch config
├── cs4208-mbp121.fw           # HDA firmware patch enabling CS4208 Bass Woofers (Pin 0x13 / DAC 0x04)
├── alsa-macbook.conf          # snd_hda_intel modprobe config loading cs4208-mbp121.fw
├── enable-cs4208-woofers.py   # Live HDA verb enabler for CS4208 dual-speaker/woofer array
├── MacBook-Pro-2015-Speakers.json # EasyEffects speaker mastering preset (Bass Enhancer + 10-band EQ + Limiter)
├── screenshot.sh              # Direct-to-clipboard & ~/Pictures/Screenshots capture (no preview popup)
├── brightnesscontrol.sh       # Screen backlight (intel_backlight) +/- helper with Dunst progress notification
├── kbd_brightnesscontrol.sh   # SMC keyboard backlight increment/decrement helper script
├── battery-monitor.sh         # Event-driven ADP1 watcher, 250ms fallback (notify only, never suspends)
├── battery-notify.sh          # Charger/battery notification script (notify only)
├── safe-suspend.sh            # Guarded suspend wrapper, the only path to S3
├── battery-fix.sh             # Finds/disarms the old countdown notifier and installs the trio
├── dunst.sh                   # HyDE notification daemon theme generator & launcher
├── dunst.dcol                 # Dynamic Wallbash color palette template for Dunst
├── dunst-sound.sh             # Dunst notification sound handler (custom chimes, OSD filter & debounce)
├── sounds/                    # Custom notification chime audio files (notify.wav, critical.wav)
├── macbook-wakeup.service     # Systemd unit enabling Apple SPI keyboard/trackpad ACPI wake (SPIT)
├── btusb.conf                 # Modprobe config disabling Bluetooth autosuspend (fixes 15s wake hang)
├── brcmfmac.conf              # Modprobe config disabling buggy Broadcom Wi-Fi offload (fixes 5GHz drops)
├── mac-rand.conf              # NetworkManager config disabling scan MAC randomization
├── ignore-power-key.conf      # systemd-logind config protecting against accidental power-key hits
├── hyprlock.sh                # HyDE hyprlock manager script with layout switcher fix
├── select-lock-theme.sh       # Standalone Rofi picker for Hyprlock layouts (Super + Shift + U)
├── hyprlock.pam               # System PAM configuration for hyprlock using system-auth
├── hyprlock/                  # Custom & synced Hyprlock layouts (Anurati, Batman, Catppuccin, macOS Sonoma, etc.)
├── apply-system-fixes.sh      # Automated root installer for ZRAM, swapfile, sysctl & woofers
├── apply-hardware-tweaks.sh   # Automated root installer for SPI wake, Bluetooth, Wi-Fi & power key
├── ide/                       # VS Code & Antigravity IDE synced settings, extension lists & installer
│   ├── antigravity-settings.json # Antigravity IDE user settings (auto-save, Prettier, zsh/Nerd Font, native theme)
│   ├── vscode-settings.json   # VS Code user settings snapshot
│   ├── antigravity-extensions.txt # 43 installed Antigravity IDE extensions (Open VSX compatible)
│   ├── vscode-extensions.txt  # 52 installed VS Code extensions
│   └── sync-ide-extensions.sh # Automated restore script for IDE settings & extensions
└── eduroam-jkuat/             # Enterprise WPA-EAP Wi-Fi suite for university access
    ├── README.md              # Eduroam setup, security model, and troubleshooting guide
    ├── eduroam.8021x          # WPA-EAP PEAP/MSCHAPv2 profile template (credentials redacted)
    ├── jkuat_ca.pem           # JKUAT RADIUS CA certificate
    ├── install_eduroam.sh     # Installs the profile with root-only permissions
    ├── claude_diagnostics.sh  # Automated Wi-Fi diagnostic & certificate analyzer
    └── claude_diagnostics_2.sh # Second-pass diagnostic (association + DHCP testing)
```

---

##  Key Subsystems & Hardware Workarounds

### 1. Wi-Fi Connectivity & Eduroam Enterprise (Broadcom BCM43602)
- **Problem:** The built-in Broadcom BCM43602 Wi-Fi chip repeatedly failed to associate with modern WPA2/WPA3 access points, causing 90-second timeout loops and `NO-CARRIER` states.
- **Root Cause:** Firmware bugs in hardware offloading/roaming, combined with NetworkManager MAC randomization and `iwd` DHCP backend incompatibilities.
- **Resolution:**
  1. Set kernel module option `options brcmfmac feature_disable=0x82000` in `/etc/modprobe.d/brcmfmac.conf`.
  2. Disable MAC randomization in `/etc/NetworkManager/conf.d/mac-rand.conf`.
  3. Revert NetworkManager backend to stable `wpa_supplicant` (`iwd` removed).
  4. Full university enterprise setup documented in [eduroam-jkuat/README.md](eduroam-jkuat/README.md).

### 2. Power Management & Safe Suspend Wrapper
- **Problem:** When unplugged, waking from sleep or sleeping below ~25% battery caused sudden power loss and hard shutdowns ("dead on wake").
- **Root Cause:** Hardware battery degradation coupled with aggressive UPower critical action thresholds (`PercentageAction=27`).
- **Resolution:**
  1. [safe-suspend.sh](safe-suspend.sh) checks AC power and battery level before sleeping. If the battery is < 5% and unplugged, suspend is prevented to avoid inrush voltage sag on resume.
  2. Integrated into [hypridle.conf](hypridle.conf) (idle timeout) and `~/.config/hypr/userprefs.conf` (laptop lid switch).
  3. **Critical Battery Auto-Suspend (10% with 1-Minute Timer):** When on battery and capacity drops to 10%, an active 60-second countdown notification begins. If the charger is plugged in during the countdown, the action is cancelled immediately with a confirmation notification. If 60 seconds elapse without plugging in, the system initiates `systemctl suspend` to sleep safely in RAM before the laptop runs out of power and dies.
  4. **Deduplicated Notifications:** Configured `dock = true` in `~/.config/hyde/config.toml` so `batterynotify.sh` delegates charger plug/unplug events to [battery-monitor.sh](battery-monitor.sh) (80 ms uevent detection) while managing capacity thresholds (20% low warning, 10% auto-suspend).
  5. Calibrated UPower thresholds in `/etc/UPower/UPower.conf` (`PercentageCritical=5`, `PercentageAction=2`).
  6. **Regression fixed:** [battery-notify.sh](battery-notify.sh) reads `BAT0/capacity` directly, is strictly notify-only, and [battery-monitor.sh](battery-monitor.sh) is event-driven on kernel `power_supply` uevents with a 250ms fallback tick. Design and tuning details in [SYSTEM_CONFIGS.md](SYSTEM_CONFIGS.md#realtime-charger-plugunplug-notifications).

### 3. Trackpad Calibration & Wayland Browser Acceleration
- **Problem:** 
  1. Pinch-to-zoom in Brave Browser triggered full-page zoom steps (`Ctrl + +/-`), causing the entire webpage UI to expand awkwardly instead of zooming into the canvas.
  2. Interactive canvas sites (like Stitch, Figma, Maps) stuttered in "slow motion" due to stepped DOM re-layouts at 2560x1600 Retina resolution.
  3. Touchpad scrolling had an artificial 20% slowdown.
- **Resolution:**
  1. Created `~/.config/brave-flags.conf` with `--ozone-platform-hint=auto` and `--enable-features=TouchpadOzonePinch,TouchpadOverscrollHistoryNavigation` for 1:1 smooth hardware pinch zoom.
  2. In `~/.config/hypr/userprefs.conf`, overrode HyDE's `accel_profile = flat` with `accel_profile = adaptive` and tuned `sensitivity = 0.2` with `disable_while_typing = true` and `middle_button_emulation = true` for natural momentum and palm rejection.
  3. Adjusted `scroll_factor = 1.0` in `~/.config/hypr/userprefs.conf`.

### 4. Storage Hygiene & Dual-Boot Expansion Protocol
- System storage is maintained through a strict budget:
  - Pacman cache pruned with `pacman -Sc` / `paccache -r`.
  - Systemd journals capped at 100MB with `journalctl --vacuum-size=100M`.
  - Unneeded debug symbols (`*-debug`) pruned periodically.
- **Dual-Boot Expansion (100GB $\rightarrow$ 220GB):** Reclaimed `120GB` from the macOS Monterey APFS container (`disk0s2` shrunk from `399.6GB` to `280.0GB`). Documented both **Method B (Unified `220GB` `/` Root Partition via Live USB `sfdisk --move-data` + `resize2fs`)** and **Method A (Dedicated `/dev/sda4` Secondary Partition)**.
  - Full protocol documented in [SYSTEM_CONFIGS.md](SYSTEM_CONFIGS.md).

### 5. Hyprland 0.57+ Native Lua Desktop Architecture
- **Evolution:** Hyprland 0.57 completely removed support for legacy `.conf` user configurations in favor of a native, programmable Lua configuration API.
- **Active Setup:** 
  1. Operating natively on Hyprland `0.57.2-1` using `hyprland.lua` (and version-controlled in [hyprland.lua](hyprland.lua)).
  2. All package pinning (`IgnorePkg`) in `/etc/pacman.conf` has been unpinned; updates resolve cleanly.
  3. Integrated MacBook Pro Retina scaling (`scale = 1.6` on `eDP-1`, integer `1.0` on external displays).
  4. Broadcom BCM5974 trackpad tuned with `tap_and_drag = false`, `drag_lock = false`, `natural_scroll = true`, and `accel_profile = "adaptive"` to eliminate tab tearing and pointer clumsiness.

### 6. Tiered Memory Architecture (7.7GB ZRAM + 8GB SSD Swapfile + Anti-Stutter VM Sysctl)
- **Problem:** Sluggishness, thrashing, and high I/O wait times under heavy load caused by low swappiness (60) purging executable app code and 1.5GB dirty page accumulation stalls.
- **Resolution:** Calibrated an optimized 15.7 GiB memory hierarchy:
  1. **Tier-1 ZRAM (`/dev/zram0`, 7.7 GiB, Priority 100):** Full physical RAM size pool using ultra-fast `lz4` compression in `/etc/systemd/zram-generator.conf` decompresses at >3,000 MB/s, absorbing 7–8 GB of data in ~2.5–3.0 GB RAM.
  2. **Tier-2 SSD Swapfile (`/swapfile`, 8.0 GiB, Priority 10):** Safe deep overflow cushion on the SSD to absorb cold background pages.
  3. **VM Watermark & Anti-Stutter Tuning (`/etc/sysctl.d/99-vm.conf`):** `vm.swappiness = 150` (prioritizes compressing idle anonymous memory into ZRAM over dropping executable app code), `vm.dirty_ratio = 10` & `vm.dirty_background_ratio = 5` (stops 1.5GB synchronous disk write freezes), `vm.vfs_cache_pressure = 100` (balanced metadata reclaim), and `vm.watermark_scale_factor = 125` (proactive kswapd wake).
  4. **Active OOM Guardian:** `systemd-oomd.service` enabled to prevent hard system freezes.

### 7. Power Button Protection & Sleep/Wake Latency (Applied & Active)
- **Power Button Protection:** Configured `/etc/systemd/logind.conf.d/ignore-power-key.conf` (`HandlePowerKey=ignore`, `HandlePowerKeyLongPress=ignore`) to guard against accidental shutdowns from brushing the power button next to Delete.
- **Sleep/Wake Latency:** Enabled SPI ACPI wakeup (`SPIT`) via `macbook-wakeup.service` for instant keyboard/trackpad wake, and disabled Bluetooth autosuspend (`btusb.enable_autosuspend=n` in `/etc/modprobe.d/btusb.conf`) to eliminate the 15-second resume delay (error -110).
- **Wi-Fi Stability & Scan Optimization:** Configured `/etc/modprobe.d/brcmfmac.conf` (`feature_disable=0x82000`) and `/etc/NetworkManager/conf.d/mac-rand.conf` (`wifi.scan-rand-mac-address=no`) to eliminate 5GHz packet drops and driver crashes.
- **Automated Installer:** All 5 tweaks are packaged in [apply-hardware-tweaks.sh](apply-hardware-tweaks.sh).

### 8. External Displays, Projectors & HDMI Hotplugging
- **Problem:** Connecting external displays or projectors resulted in KMS DRM page-flip errors (`Cannot commit when a page-flip is awaiting`) and blank outputs on Intel Iris 6100.
- **Resolution:**
  1. Enforced strict integer scaling (`scale = 1`) for all external outputs (`HDMI-A-1`, `HDMI-A-2`, `DP-1`, `DP-2`) in `monitors.conf`, avoiding driver crash loops caused by fractional scaling on legacy Intel DRM.
  2. Created [display-switch.sh](display-switch.sh) bound to **`Super + P`** (**`Cmd + P`**) with a quick Rofi menu for **Mirror**, **Extend**, **Laptop Only**, **External Only**, and GUI settings (`nwg-displays`).

### 9. Rofi HiDPI Layout Engine & Quad Theming
- **Problem:** Pressing `Cmd + Shift + T` (Theme Select) or `Cmd + Shift + W` (Wallpaper Select) opened an empty dark rectangle due to a fractional scaling math error (`sed "s/\.//"` multiplied 1.6 scale to 16, resulting in a false 16,000px display width and 38 columns that collapsed Rofi's element engine).
- **Resolution:**
  1. Fixed logical resolution calculation via `awk` floating-point division and clamped columns between 2 and 4.
  2. Restored Arch HyDE's canonical **Quad Style (Style 2)** theme selector with floating cards over a transparent background (`#00000003`), 4-way preview collage on the left (`.quad`), centered titles on the right, and clean selection highlighting without thick surrounding bezels.

### 10. Instant Snip-to-Clipboard & Image Thumbnail Notification
- **Problem:** Capturing screenshots previously opened a large Satty/Swappy preview window obstructing the screen and requiring extra clicks to close.
- **Resolution:**
  1. Enforced `SCREENSHOT_ANNOTATION_ENABLED=false` in [screenshot.sh](screenshot.sh) and `[screenshot] annotation_enabled = false` in `~/.config/hyde/config.toml`.
  2. Pressing **`Cmd + Shift + S`** (`Super + Shift + S`) immediately copies the selected area to the Wayland clipboard, auto-saves to `~/Pictures/Screenshots/`, and generates a clean Dunst notification displaying the captured screenshot as an image thumbnail icon.

### 11. Cirrus CS4208 Quad-Speaker & Woofer Activation (Audio Hardware Fix)
- **Problem:** Internal speakers sounded thin and tinny because the kernel audio driver only routed audio to the upper tweeters (`Pin 0x12` / `DAC 0x03`), leaving the bass woofers (`Pin 0x13` / `DAC 0x04`) asleep in power state `D3` and muted. Furthermore, sleep/wake cycles reset CS4208 GPIO amplifier lines, muting woofers again.
- **Resolution:**
  1. Created [enable-cs4208-woofers.py](enable-cs4208-woofers.py), systemd boot service `macbook-cs4208-woofers.service`, and systemd sleep hook [cs4208-woofers-sleep.sh](cs4208-woofers-sleep.sh) (`/usr/lib/systemd/system-sleep/cs4208-woofers.sh`) to permanently maintain GPIO lines 0..3 high and woofers active across reboots and sleep/wake cycles.
  2. Installed [99-macbook-pro-2015-dsp.conf](99-macbook-pro-2015-dsp.conf) PipeWire filter chain providing sub-bass protection, enclosure resonance boost, and chassis resonance notch cuts.
  3. Configured [volumecontrol.sh](volumecontrol.sh) with `VOLUME_BOOST=true` (up to 150%) to unleash full speaker dynamic range.

### 12. macOS Fluidity & UI Polish
- **Smooth Workspace Transitions:** Configured `macSmooth` cubic bezier (`0.25, 0.1, 0.25, 1.0`) with `slidefade 20%` speed `6.0` on `workspaces`, `workspacesIn`, and `workspacesOut` for fluid, horizontal Spaces-like switching.
- **App Animations:** Windows open with physical popin spring curves (`spring:macOpen`) and close smoothly (`spring:macBounce`).
- **Rofi Bezel Margin:** Adjusted `get_rofi_pos()` in `~/.local/lib/hyde/pyutils/compositor.py` to prevent menus from clinging to the screen edge.
- **Instant Terminal Startup:** Disabled auto-running fastfetch in `~/.config/zsh/user.zsh`.

### 13. Dual-Tier Anti-Lag Memory & Swap Architecture
- **Problem:** YouTube and video playback lagged severely even at moderate (~5GB) RAM usage due to extreme `vm.swappiness = 150` and `watermark_scale_factor = 125` triggering premature memory compression and CPU contention on the dual-core i5-5287U.
- **Resolution:**
  1. Capped ZRAM to 50% physical RAM (`zram-size = min(ram / 2, 4096)`) in [zram-generator.conf](zram-generator.conf) to prevent compressed pages from starving active uncompressed RAM.
  2. Tuned [99-vm.conf](99-vm.conf) to `vm.swappiness = 60` and `vm.watermark_scale_factor = 20`, keeping browser video frames and JS heap uncompressed in RAM while retaining 8GB SSD swap as deep safety fallback.

---

### 14. Hardware Video Acceleration & WebRTC Screen Sharing
- **Problem:** Chromium/Brave defaulted to software CPU decoding for high-resolution video streams on the Intel Iris GT3 GPU, causing CPU stalls and hiccups. Screen sharing on Google Meet either failed or crashed due to missing PipeWire capturer flags and unconfigured desktop portals.
- **Resolution:**
  1. Configured [brave-flags.conf](brave-flags.conf) with native Wayland Ozone, `VaapiVideoDecodeLinuxGL`, `WebRTCPipeWireCapturer`, `CanvasOopRasterization`, and 4 rasterizer threads.
  2. Created [optimize-hardware-video.sh](optimize-hardware-video.sh) to lock `LIBVA_DRIVER_NAME=i965` in `/etc/environment` for the Broadwell Iris 6100 iGPU.
  3. Configured `~/.config/xdg-desktop-portal/portals.conf` to direct ScreenCast to `hyprland` and file pickers to `gtk`.

### 15. MacBook FaceTime HD Camera Driver Automation
- **Problem:** Broadcom PCIe webcam (`02:00.0 BCM1570`) was invisible in video conferencing applications due to missing proprietary firmware and out-of-tree kernel modules.
- **Resolution:**
  - Authored [install-camera.sh](install-camera.sh) to install `linux-headers`, `dkms`, and the `facetimehd` stack from AUR/chaotic-aur, add user to `video` group, and autoload `/etc/modules-load.d/facetimehd.conf`.

### 16. Vertical App Popup Motion & 3-Finger Gesture Gliding
- **Problem:** Window launches lacked punch and trackpad 3-finger workspace switching suffered from dead-zone travel friction.
- **Resolution:**
  - Updated [hyprland.lua](hyprland.lua) with `slidevert` window animations driven by an accelerated `fastPop` bezier (`speed = 3.8`), delivering a clean top-down popup launch.
  - Tuned trackpad gesture parameters (`workspace_swipe_distance = 250`, `workspace_swipe_cancel_ratio = 0.2`, `workspace_swipe_min_speed_to_force = 15`) and increased workspace glide speed to `3.5` with the `macSmooth` cubic bezier.

### 17. Custom Batman Neon rEFInd Theme & Apple Firmware Boot Cleanup
- **Problem:** MacBook hardware boot picker displayed 4 disks (including unbootable grey stubs) on every power-up, and rEFInd displayed unclickable power buttons and duplicate entries caused by macOS `._*` resource fork files.
- **Resolution:**
  1. Packaged [refind-theme-batman/](refind-theme-batman/) with 2560x1600 Retina Batman silhouette wallpaper, glowing Neon Arch Linux logo, and custom matching Neon macOS Apple logo.
  2. Authored [install-batman-and-fix-boot.sh](install-batman-and-fix-boot.sh) which deletes `._*` ghost files from `/boot`, filters unused EFI directories (`EFI/BOOT`, `EFI/kali`, `EFI/tools`, `EFI/OC`, `grub`), removes unclickable buttons, and pins rEFInd (`Boot0080`) as default in NVRAM.

### 18. Aggressive ZSTD ZRAM, Lua Display Switcher & Standalone Lock Theme Picker
- **Aggressive ZSTD ZRAM (`apply-aggressive-zram.sh`):** Updated [zram-generator.conf](zram-generator.conf) to `zram-size = ram` with `zstd` compression and tuned [99-vm.conf](99-vm.conf) (`vm.swappiness = 180`, `vm.vfs_cache_pressure = 75`, `vm.watermark_scale_factor = 150`) to proactively compress idle background pages in RAM.
- **Hyprland 0.57+ Lua Display Switcher:** Migrated [display-switch.sh](display-switch.sh) from legacy `hyprctl keyword monitor` calls to native `hyprctl eval 'hl.monitor(...)'`.
- **Standalone Lock Screen Theme Picker:** Added [select-lock-theme.sh](select-lock-theme.sh) (bound to `Super + Shift + U` in [hyprland.lua](hyprland.lua)) and tracked the full `hyprlock/` layout collection.

### 19. 0% Brightness Floor, Synced OSD Progress Bars & Hyprland 0.57+ Screen Sleep Fix
- **0% Screen & Keyboard Brightness:** Updated [brightnesscontrol.sh](brightnesscontrol.sh) and [kbd_brightnesscontrol.sh](kbd_brightnesscontrol.sh) to step cleanly down to `0%` (`Off (0%)`) instead of clamping at `1%` or leaving residual LED glow.
- **Synced OSD Progress Bar & Number:** Added `flock` serialization, clean integer rounding (`printf "%.0f"` for `wpctl`), and post-change actual delta computation across [volumecontrol.sh](volumecontrol.sh), [brightnesscontrol.sh](brightnesscontrol.sh), and [kbd_brightnesscontrol.sh](kbd_brightnesscontrol.sh) so rapid/held key repeats no longer cause out-of-order Dunst progress bars or mismatched numbers.
- **Screen Sleep (DPMS) Fix:** Migrated [hypridle.conf](hypridle.conf) from broken legacy `hyprctl dispatch dpms off/on` syntax to Hyprland 0.57+ Lua dispatcher syntax (`hyprctl dispatch 'hl.dsp.dpms({action = "off"})'` / `"on"`) and added `after_sleep_cmd` so the display properly turns off after 300s of idle and wakes cleanly.

### 20. Anti-Throttle Performance Suite (Modern Brave VA-API, Fast `lz4` ZRAM & `mbpfan`)
- **Modern Chromium VA-API Flags ([brave-flags.conf](brave-flags.conf)):** Replaced deprecated `VaapiVideoDecoder` / `UseChromeOSDirectVideoDecoder` flags with `AcceleratedVideoDecodeLinuxGL`, `AcceleratedVideoDecodeLinuxZeroCopyGL`, `AcceleratedVideoEncoder`, and `VaapiIgnoreDriverChecks`, and tuned `--num-raster-threads=2` for the dual-core Broadwell i5-5257U.
- **Low-CPU `lz4` ZRAM ([zram-generator.conf](zram-generator.conf), [99-vm.conf](99-vm.conf)):** Reverted from CPU-heavy `zstd` + `swappiness=180` to fast `lz4` (`min(ram / 2, 4096)`) with `vm.swappiness = 80` and `vm.watermark_scale_factor = 20` to prevent compression stalls during video playback and calls.
- **Thermal Fan Control ([mbpfan.conf](mbpfan.conf), [apply-performance-fixes.sh](apply-performance-fixes.sh)):** Added MacBookPro12,1 fan curve (`1300–6200 RPM`, full speed by `84°C`) via `mbpfan-git` to stop the CPU from hitting 92°C+ at half fan speed.

### 21. Bluetooth Audio Auto-Switching & Priority (WirePlumber 0.5 + PipeWire DSP)
- **Problem:** `effect_input.macbook_dsp` had `priority.session = 2000`, which outranked Bluetooth A2DP headphones/earpods (~`1000`), preventing PipeWire/WirePlumber from automatically routing audio to Bluetooth devices upon connection.
- **Resolution:**
  1. Lowered `effect_input.macbook_dsp` priority to `1050` in [99-macbook-pro-2015-dsp.conf](99-macbook-pro-2015-dsp.conf) (still above raw internal speakers at `1009`).
  2. Added [51-bluetooth-priority.conf](51-bluetooth-priority.conf) (`~/.config/wireplumber/wireplumber.conf.d/51-bluetooth-priority.conf`) assigning `priority.session = 2500` / `priority.driver = 2500` to all `bluez_output.*` sinks with `bluez5.auto-connect`, `sbc-xq`, `msbc`, and hardware volume enabled so Bluetooth earpods take over automatically when connected and fall back cleanly to MacBook DSP speakers on disconnect.

### 22. Theme & Wallpaper-Synced Borderless Notifications & Custom Sounds (Dunst + Wallbash)
- **Dynamic Palette & Progress Bars ([dunst.dcol](dunst.dcol)):** Wired `urgency_low`, `urgency_normal`, and `urgency_critical` (previously hardcoded to Catppuccin) to Wallbash color slots with gradient progress bar accents (`highlight`) for screen brightness, keyboard backlight, and volume OSDs, plus near-transparent `frame_color` (`03` alpha) for a clean borderless look matching Waybar pills.
- **Dynamic Theme Rounding & Per-Theme Overrides ([dunst.sh](dunst.sh)):** Replaced hardcoded `hypr_border=10` with live Hyprland `decoration:rounding` queries, enforced `frame_width = 0`, added optional per-theme `~/.config/hyde/themes/<Theme>/dunst.theme` override loading in Theme mode (`enableWallDcol=0`), and registered the `[play_sound]` rule invoking `~/.local/bin/dunst-sound.sh`.
- **Custom Notification Sounds ([dunst-sound.sh](dunst-sound.sh), [sounds/](sounds/)):**
  - Plays custom PipeWire chimes via `pw-play` (`~/.local/share/sounds/custom/notify.wav` for normal/low notifications and `critical.wav` for critical alerts) with a 250ms burst debounce and automatic silence for volume/brightness OSD keypress ticks.
  - **How to change the sound anytime:** Edit `SOUND_NORMAL`, `SOUND_CRITICAL`, or `VOLUME` at the top of `~/.local/bin/dunst-sound.sh` (or simply replace `~/.local/share/sounds/custom/notify.wav` / `critical.wav` with any `.wav`, `.oga`, `.ogg`, `.flac`, or `.mp3` file; built-in system sounds are in `/usr/share/sounds/freedesktop/stereo/`).

### 23. VS Code & Antigravity IDE Settings and Extension Sync ([ide/](ide/))
- **Synced Settings ([ide/antigravity-settings.json](ide/antigravity-settings.json), [ide/vscode-settings.json](ide/vscode-settings.json)):**
  - Enabled Auto Save (`"files.autoSave": "afterDelay"`), Prettier default formatter (`esbenp.prettier-vscode`) with format on save & paste, smooth caret animation (`"on"`), expand cursor blinking, word wrap, auto-update JS/TS imports on file move, `explorer.confirmDelete: false`, `git.confirmSync: false`, right sidebar, compact menu bar, and integrated `zsh` terminal with `CaskaydiaCove Nerd Font` + font ligatures.
  - Preserved Antigravity IDE's native color theme and built-in AI features (skipping `One Dark Pro Night Flat`, `workbench.settings.showAISearchToggle: false`, `chat.disableAIFeatures: true`, and stale macOS `/var/folders/...` Postman paths).
- **Synced Extensions ([ide/antigravity-extensions.txt](ide/antigravity-extensions.txt), [ide/vscode-extensions.txt](ide/vscode-extensions.txt)):**
  - Installed all **43 Open VSX-compatible extensions** in Antigravity IDE (out of 52 in VS Code), including Prettier, GitLens, Tailwind CSS, Ruff, Python/Debugpy, Rust Analyzer, Go, Red Hat Java + Java Pack, MySQL/SQLite tools, Postman, EchoAPI, Docker/Containers, CMake/Makefile, Material Icon Theme, Live Server/Five Server, Quokka, tldraw, WakaTime, and GitHub Actions.
  - **10 VS Code-only / unavailable on Open VSX:** `ms-python.vscode-pylance`, `ms-vscode.cpptools`, `ms-vscode.cpptools-extension-pack`, `ms-vscode.cpp-devtools`, `ms-vscode-remote.remote-containers`, `ms-vscode.js-debug-nightly`, `casseopeian.casseopeian-light-pink`, `manishsencha.readme-preview`, `bracketpaircolordlw.bracket-pair-color-dlw`, and `bianxianyang.htmlplay`.
- **Reproducible Restore:** Run [ide/sync-ide-extensions.sh](ide/sync-ide-extensions.sh) to deploy settings and install all tracked extensions on a fresh setup.

##  In-Depth Documentation Index

For complete step-by-step guides, configs, and architectural explanations:
* **[SYSTEM_CONFIGS.md](SYSTEM_CONFIGS.md)** — Exhaustive system guide covering package lists, battery fixes, sleep safety, terminal fonts, power button protections, display scaling, screenshot persistence, and storage maintenance.
* **[CHANGELOG.md](CHANGELOG.md)** — Detailed history of system modifications (Phases 1 through 35).
* **[eduroam-jkuat/README.md](eduroam-jkuat/README.md)** — Step-by-step enterprise Wi-Fi installation, certificate validation, and diagnostic tool documentation.
