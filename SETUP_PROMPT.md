# 🚀 Antigravity Setup Prompt for New Arch Linux Machine

Copy and paste the prompt below into Antigravity on a new Arch Linux installation to replicate this exact HyDE + Hyprland + Rofi + Waybar desktop environment, developer suite, and configuration tweaks.

---

```markdown
I want to set up this machine with the HyDE (Hyprland Desktop Environment) suite on Arch Linux, styled with the same Rofi application launcher, Waybar status bar, and Wallbash dynamic theming as my other machine.

My reference configurations and dotfiles are in my repository:
https://github.com/VinnohKimani/ArchConfig.git

Please perform the following:

1. **Verify Base System & AUR Helper:**
   - Ensure the system is updated (`sudo pacman -Syu`).
   - Check if `yay` or `paru` is installed; if not, install `yay`.

2. **Install HyDE (Hyprland Desktop Environment):**
   - Clone and run the official HyDE installer:
     `git clone --depth 1 https://github.com/HyDE-Project/HyDE ~/HyDE`
     `cd ~/HyDE/Scripts && ./install.sh`
   - Ensure essential packages are present: `hyprland`, `hyprlock`, `hypridle`, `waybar`, `rofi-wayland`, `dunst`, `kitty`, and `zram-generator`.

3. **Clone and Apply My ArchConfig Repository:**
   - Clone `https://github.com/VinnohKimani/ArchConfig.git` into `~/Development/ArchConfig`.
   - Apply user preference files to `~/.config/`:
     - Waybar configuration: `config.jsonc`, `macos.jsonc`, and `user-style.css`.
     - Hyprland keybindings & window rules: Link or merge `hyprland.lua` into `~/.config/hypr/`.
     - Monitor configuration: Detect screen resolution and adapt `monitors.conf` appropriately for this machine's display.

4. **Configure Rofi & Theme Switcher:**
   - Ensure Rofi is set to the tabbed application launcher (`Apps`, `Windows`, `Run`, `Files`) on `Super + A`.
   - Configure the HyDE Theme & Wallpaper Selector card menu on `Super + W` / `Super + Shift + T`.

5. **Hardware & Power Tuning (Check Machine Type):**
   - Check the hardware (`lspci`, `lscpu`).
   - If this is also a MacBook Pro (MacBookPro12,1), run `apply-system-fixes.sh` from the repository to enable the CS4208 woofers and power patches.
   - If this is a generic PC / non-MacBook, only configure ZRAM and swap tuning from `zram-generator.conf` and `99-vm.conf`.

Please inspect the system hardware first, explain the steps you are taking, and proceed with the installation.
```
