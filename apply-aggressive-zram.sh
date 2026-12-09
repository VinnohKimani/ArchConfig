#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="/home/vinnoh/Development/ArchConfig"

echo "=========================================================="
echo " Applying Aggressive ZSTD ZRAM & High-Swappiness Memory Architecture"
echo "=========================================================="

echo "[1/4] Copying new ZRAM generator configuration (zstd algorithm)..."
sudo install -m 0644 "$REPO_DIR/zram-generator.conf" /etc/systemd/zram-generator.conf

echo "[2/4] Restarting systemd-zram-setup@zram0 with zstd compression..."
sudo swapoff /dev/zram0 2>/dev/null || true
sudo systemctl daemon-reload
sudo systemctl restart systemd-zram-setup@zram0.service || sudo swapon -p 100 /dev/zram0 || true

echo "[3/4] Applying aggressive kernel memory parameters (swappiness=180, scale_factor=150)..."
sudo install -m 0644 "$REPO_DIR/99-vm.conf" /etc/sysctl.d/99-vm.conf
sudo sysctl --system >/dev/null

echo "[4/4] Verifying active configuration..."
echo "--- Active Swap Devices ---"
swapon --show
echo "--- ZRAM Algorithm & Compression ---"
zramctl
echo "--- Kernel Swappiness ---"
sysctl vm.swappiness vm.watermark_scale_factor

echo ""
echo "Done! The kernel is now configured to aggressively compress idle/background pages"
echo "into ZRAM using zstd, freeing physical RAM for active apps and video playback."
