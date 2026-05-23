#!/usr/bin/env bash
# Deploy configs to a RetroPie host.
#   Usage: ./scripts/deploy.sh pi@retropie.local
set -euo pipefail

TARGET="${1:-pi@retropie.local}"
REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PI_DIR="$REPO_ROOT/pi"

if [[ ! -d "$PI_DIR" ]]; then
  echo "Missing $PI_DIR" >&2
  exit 1
fi

echo "Deploying to $TARGET..."

ssh "$TARGET" "mkdir -p /tmp/retropie-deploy"
rsync -av --no-perms --no-times "$PI_DIR/" "$TARGET:/tmp/retropie-deploy/"

ssh "$TARGET" bash -se <<'REMOTE'
set -euo pipefail
S=/tmp/retropie-deploy

# Boot firmware
sudo cp -v $S/boot/* /boot/ 2>/dev/null || true

# Systemd
sudo cp -v $S/etc/systemd/system/*.service /etc/systemd/system/ 2>/dev/null || true
sudo systemctl daemon-reload
sudo systemctl enable kintaro.service 2>/dev/null || true

# Theme
sudo mkdir -p /etc/emulationstation/themes
sudo rsync -a $S/etc/emulationstation/themes/ /etc/emulationstation/themes/

# Kintaro script
sudo mkdir -p /opt/Kintaro
sudo cp -v $S/opt/Kintaro/* /opt/Kintaro/ 2>/dev/null || true

# RetroPie configs (audio, joypad, runcommand, per-system emulator defaults)
sudo rsync -a --exclude='*.log' $S/opt/retropie/configs/ /opt/retropie/configs/

# Home dir user files
rsync -a $S/home/pi/.emulationstation/ /home/pi/.emulationstation/

echo "Done. Reboot Pi to apply boot/* changes."
REMOTE

echo "Deployed. Don't forget to:"
echo " 1. Copy ROMs to /home/pi/RetroPie/roms/SYSTEM/"
echo " 2. Reboot Pi"
