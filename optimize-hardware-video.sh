#!/usr/bin/env bash
set -euo pipefail

echo "=========================================================="
echo " Optimizing Hardware Video Acceleration & Intel Drivers"
echo "=========================================================="

# 1. Install libva-utils and ensure correct Intel VA-API drivers
echo "[1/3] Installing libva-utils for VA-API hardware diagnostics..."
sudo pacman -S --needed --noconfirm libva-utils libva-intel-driver intel-media-driver

# 2. Set LIBVA_DRIVER_NAME=i965 for Broadwell Iris 6100 in /etc/environment
echo "[2/3] Setting LIBVA_DRIVER_NAME=i965 in /etc/environment..."
sudo sed -i '/LIBVA_DRIVER_NAME/d' /etc/environment
echo "LIBVA_DRIVER_NAME=i965" | sudo tee -a /etc/environment >/dev/null

# 3. Check vainfo profile support
echo "[3/3] Testing VA-API hardware acceleration..."
LIBVA_DRIVER_NAME=i965 vainfo || echo "Notice: Check vainfo output above"

echo ""
echo "Done! The Intel Broadwell GPU driver (i965) is now locked in for system-wide hardware decoding."
