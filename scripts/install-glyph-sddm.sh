#!/usr/bin/env bash
set -euo pipefail

echo "================================================================"
echo "  OPTIONAL: Install xCaptaiN09/glyph-sddm (replaces plasmalogin)"
echo "================================================================"
echo ""
echo "Luu y quan trong tren CachyOS Plasma 6.8:"
echo "  1. May mac dinh dung 'plasma-login-manager' (plasmalogin.service),"
echo "     KHONG dung SDDM. Chuyen sang SDDM co the anh huong cau hinh"
echo "     steam-deckify / gamescope-session neu ban co dung."
echo "  2. SDDM chi thay doi man hinh DANG NHAP luc bat may."
echo "     Man hinh KHOA khi sleep/wake hoac Meta+L van la kscreenlocker!"
echo ""
read -r -p "Ban van muon cai SDDM + glyph-sddm? [y/N]: " ans
if [[ ! "$ans" =~ ^[Yy]$ ]]; then
    echo "Da huy."
    exit 0
fi

sudo pacman -S --needed sddm qt6-declarative qt6-svg qt6-5compat

TMP_DIR="/tmp/glyph-sddm"
rm -rf "$TMP_DIR"
git clone --depth 1 https://github.com/xCaptaiN09/glyph-sddm.git "$TMP_DIR"
sudo rm -rf /usr/share/sddm/themes/glyph
sudo mkdir -p /usr/share/sddm/themes/glyph
sudo cp -r "$TMP_DIR"/* /usr/share/sddm/themes/glyph/
rm -rf "$TMP_DIR"

sudo mkdir -p /etc/sddm.conf.d
printf "[Theme]\nCurrent=glyph\n" | sudo tee /etc/sddm.conf.d/theme.conf >/dev/null

if systemctl is-enabled plasmalogin.service >/dev/null 2>&1; then
    sudo systemctl disable plasmalogin.service
fi
sudo systemctl enable sddm.service

echo ""
echo "[OK] Da cai glyph-sddm va bat sddm.service!"
echo "Xem thu truoc khi reboot bang lenh:"
echo "  sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/glyph"
