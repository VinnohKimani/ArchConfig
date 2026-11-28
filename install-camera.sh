#!/usr/bin/env bash
set -euo pipefail

echo "============================================="
echo " Installing MacBook FaceTime HD Camera Driver"
echo "============================================="

# 1. Install kernel headers and DKMS
echo "[1/5] Installing linux-headers and dkms..."
sudo pacman -S --needed --noconfirm linux-headers dkms

# 2. Add user to video group if needed
echo "[2/5] Ensuring user is in video group..."
sudo usermod -aG video "$USER"

# 3. Install facetimehd packages (available in chaotic-aur / AUR)
echo "[3/5] Installing facetimehd firmware, calibration data, and DKMS driver..."
yay -S --needed --noconfirm facetimehd-firmware facetimehd-data facetimehd-dkms-git

# 4. Ensure module loads on boot
echo "[4/5] Configuring kernel module autoload..."
echo "facetimehd" | sudo tee /etc/modules-load.d/facetimehd.conf >/dev/null

# 5. Load module immediately
echo "[5/5] Loading facetimehd module..."
sudo modprobe -r bcm3510 2>/dev/null || true
sudo modprobe facetimehd

echo ""
echo "=== Camera Verification ==="
ls -l /dev/video* 2>/dev/null || echo "Check dmesg if /dev/video is not yet visible"
echo "Done! Please refresh Google Meet in your browser."
