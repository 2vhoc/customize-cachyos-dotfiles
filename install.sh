#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.config/dotfiles-backup-$(date +%Y%m%d_%H%M%S)"

echo "=== CachyOS KDE Plasma 6.8 Dotfiles Installer ==="

echo "[1/7] Backing up existing KDE configs to $BACKUP_DIR..."
mkdir -p "$BACKUP_DIR"
for f in kdeglobals kwinrc breezerc plasmarc plasmashellrc krunnerrc spectaclerc plasma-localerc kglobalshortcutsrc; do
    if [[ -f "$HOME/.config/$f" ]]; then
        cp -p "$HOME/.config/$f" "$BACKUP_DIR/"
    fi
done

echo "[2/7] Installing packages via pacman..."
sudo pacman -S --needed \
    ghostty inter-font ttf-jetbrains-mono-nerd ttf-opensans \
    fzf eza bat ripgrep fd btop duf micro fastfetch \
    git python3

echo "[3/7] Copying config/ -> ~/.config/ and local/share/ -> ~/.local/share/..."
mkdir -p "$HOME/.config" "$HOME/.local/share"
cp -a "$REPO_DIR/config/." "$HOME/.config/"
cp -a "$REPO_DIR/local/share/." "$HOME/.local/share/"

echo "[4/7] Building WhiteSur-MacStatus-Dark icon theme (no Apple logos, original app icons)..."
"$REPO_DIR/scripts/build-icons.sh"

echo "[5/7] Setting up shortcuts and 28px Polybar top panel..."
"$REPO_DIR/scripts/apply-shortcuts.sh"
python3 "$REPO_DIR/scripts/setup-panel.py"

echo "[6/7] Applying color scheme, Plasma Glass theme, font cache, and KWin effects..."
rm -f "$HOME/.cache/plasma_theme_"*.kcache
fc-cache -f
plasma-apply-colorscheme CoolGraphiteDark || true
plasma-apply-desktoptheme CoolGraphiteGlass || true
systemctl --user set-environment LC_TIME=en_US.UTF-8 || true
kbuildsycoca6 --noincremental || true

if command -v qdbus6 >/dev/null 2>&1; then
    for eff in diminactive maximize magiclamp; do
        qdbus6 org.kde.KWin /Effects org.kde.kwin.Effects.unloadEffect "$eff" >/dev/null 2>&1 || true
    done
    for eff in kwin4_effect_geometry_change squash fullscreen fadingpopups slideback; do
        qdbus6 org.kde.KWin /Effects org.kde.kwin.Effects.unloadEffect "$eff" >/dev/null 2>&1 || true
        qdbus6 org.kde.KWin /Effects org.kde.kwin.Effects.loadEffect "$eff" >/dev/null 2>&1 || true
    done
    for eff in blur scale slide; do
        qdbus6 org.kde.KWin /Effects org.kde.kwin.Effects.reconfigureEffect "$eff" >/dev/null 2>&1 || true
    done
    qdbus6 org.kde.KWin /KWin reconfigure >/dev/null 2>&1 || true
    qdbus6 org.kde.KWin /Scripting org.kde.kwin.Scripting.start >/dev/null 2>&1 || true
fi

echo "[7/7] Validating Ghostty & Fish..."
ghostty +validate-config || true
fish -n "$HOME/.config/fish/config.fish" "$HOME/.config/fish/conf.d/"*.fish || true

echo ""
echo "[DONE] Hoan tat! Dang xuat va dang nhap lai 1 lan de KWin/kglobalaccel nhan day du phim tat va LC_TIME."
echo "Neu muon go Konsole: sudo pacman -Rns konsole"
echo "Neu muon ep blur sau cho Dolphin/System Settings: yay -S kwin-effects-better-blur-dx"
echo "Neu muon cai tuy chon glyph-sddm (xem luu y trong README.md): ./scripts/install-glyph-sddm.sh"
