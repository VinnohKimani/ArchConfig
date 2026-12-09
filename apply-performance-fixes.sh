#!/usr/bin/env bash
# apply-performance-fixes.sh — Apply lz4 ZRAM, balanced VM sysctl, and mbpfan thermal control
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "=================================================================="
echo " Applying MacBook Pro 2015 Performance & Thermal Fixes"
echo "=================================================================="

echo "[1/4] Installing lz4 ZRAM config (/etc/systemd/zram-generator.conf)..."
sudo install -m 0644 "$REPO_DIR/zram-generator.conf" /etc/systemd/zram-generator.conf
sudo swapoff /dev/zram0 2>/dev/null || true
sudo systemctl daemon-reload
sudo systemctl restart systemd-zram-setup@zram0.service

echo "[2/4] Installing balanced VM sysctl (/etc/sysctl.d/99-vm.conf)..."
sudo install -m 0644 "$REPO_DIR/99-vm.conf" /etc/sysctl.d/99-vm.conf
sudo sysctl --system >/dev/null

echo "[3/4] Installing and enabling mbpfan (MacBook thermal fan control)..."
if ! pacman -Qq mbpfan-git >/dev/null 2>&1 && ! pacman -Qq mbpfan >/dev/null 2>&1; then
    sudo pacman -S --needed --noconfirm mbpfan-git
fi
sudo install -m 0644 "$REPO_DIR/mbpfan.conf" /etc/mbpfan.conf
sudo systemctl enable --now mbpfan.service
sudo systemctl restart mbpfan.service

echo "[4/4] Verifying live configuration..."
echo "--- ZRAM ---"
zramctl
echo "--- VM Sysctl ---"
sysctl vm.swappiness vm.watermark_scale_factor vm.vfs_cache_pressure
echo "--- mbpfan ---"
systemctl is-active mbpfan.service
echo "--- Thermals & Fan ---"
sensors | grep -E "Package id|Core |Right Side" || true

echo ""
echo "Done! Restart Brave so the updated ~/.config/brave-flags.conf takes effect."
