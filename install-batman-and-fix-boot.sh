#!/usr/bin/env bash
set -euo pipefail

REFIND_CONF="/boot/EFI/refind/refind.conf"
BATMAN_SRC="/home/vinnoh/Development/ArchConfig/refind-theme-batman"
BATMAN_DEST="/boot/EFI/refind/themes/batman"

echo "================================================================="
echo " Installing Batman Neon Theme & Fixing Initial Apple Boot Picker"
echo "================================================================="

# 1. Install Batman Theme
echo "[1/4] Installing Batman theme to /boot/EFI/refind/themes/batman..."
sudo mkdir -p "$BATMAN_DEST"
sudo cp -r "$BATMAN_SRC"/* "$BATMAN_DEST/"

# Remove Red Dead theme if present
sudo rm -rf /boot/EFI/refind/themes/rdr2 /home/vinnoh/Development/ArchConfig/refind-theme-rdr2 2>/dev/null || true

# 2. Bind the neon Arch icon directly to Arch kernel
echo "[2/4] Binding neon Arch Linux logo to /boot/EFI/Linux/arch-linux.png..."
sudo cp -f "$BATMAN_DEST/icons/os_arch.png" /boot/EFI/Linux/arch-linux.png

# 3. Clean up rEFInd configuration (only Arch and macOS)
echo "[3/4] Configuring rEFInd theme and strict entry filtering..."
sudo sed -i '/^include themes\//d' "$REFIND_CONF"
echo "include themes/batman/theme.conf" | sudo tee -a "$REFIND_CONF" >/dev/null

# Remove AppleDouble ghost files
find /boot -name "._*" -delete 2>/dev/null || true

# Clean up blacklist entries
sudo sed -i '/# --- RDR2 CLEAN BOOT FILTER ---/,/# --- END RDR2 FILTER ---/d' "$REFIND_CONF"
sudo sed -i '/# --- BATMAN CLEAN BOOT FILTER ---/,/# --- END BATMAN FILTER ---/d' "$REFIND_CONF"

cat << 'FILTER_EOF' | sudo tee -a "$REFIND_CONF" >/dev/null
# --- BATMAN CLEAN BOOT FILTER ---
scan_all_linux_kernels false
dont_scan_dirs EFI/BOOT,EFI/kali,EFI/tools,EFI/OC,grub
dont_scan_files BOOTX64.EFI,BOOTX64_backup.EFI,grubx64.efi,core.efi,grub.efi
# --- END BATMAN FILTER ---
FILTER_EOF

# 4. Fix MacBook EFI Startup Order so rEFInd loads directly
echo "[4/4] Setting rEFInd (0080) as the primary boot target in NVRAM..."
sudo efibootmgr -o 0080,0000

echo ""
echo "================================================================="
echo "SUCCESS!"
echo "1. Batman Neon theme is activated."
echo "2. Ghost entries and grey screens are blacklisted."
echo "3. EFI NVRAM updated: Laptop will boot directly into rEFInd without stopping at the 4-icon Apple disk screen."
echo "================================================================="
