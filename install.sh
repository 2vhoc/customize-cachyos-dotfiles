#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKUP_DIR="$HOME/.config/dotfiles-backup-$(date +%Y%m%d_%H%M%S)"
REMOVE_KONSOLE=0

for arg in "$@"; do
    case "$arg" in
        --remove-konsole) REMOVE_KONSOLE=1 ;;
    esac
done

echo "=== CachyOS KDE Plasma 6.8 Dotfiles Installer ==="

echo "[1/8] Backing up existing KDE configs to $BACKUP_DIR..."
mkdir -p "$BACKUP_DIR"
for f in kdeglobals kwinrc breezerc plasmarc plasmashellrc krunnerrc spectaclerc plasma-localerc kglobalshortcutsrc; do
    if [[ -f "$HOME/.config/$f" ]]; then
        cp -p "$HOME/.config/$f" "$BACKUP_DIR/"
    fi
done

echo "[2/8] Installing official dependencies via pacman..."
OFFICIAL_PKGS=(
    ghostty fish inter-font ttf-jetbrains-mono-nerd ttf-opensans
    fzf eza bat ripgrep fd btop duf micro fastfetch spectacle
    qt6-tools gtk-update-icon-cache unzip p7zip zstd iproute2
    git python3 curl wl-clipboard
)
if pacman -Si cachyos-fish-config >/dev/null 2>&1; then
    OFFICIAL_PKGS+=(cachyos-fish-config)
fi
sudo pacman -S --needed "${OFFICIAL_PKGS[@]}"

echo "[3/8] Installing AUR dependencies (kwin-effects-better-blur-dx)..."
if command -v yay >/dev/null 2>&1; then
    yay -S --needed kwin-effects-better-blur-dx || echo "[!] Warning: could not install kwin-effects-better-blur-dx via yay."
elif command -v paru >/dev/null 2>&1; then
    paru -S --needed kwin-effects-better-blur-dx || echo "[!] Warning: could not install kwin-effects-better-blur-dx via paru."
else
    echo "[!] Neither yay nor paru found — install kwin-effects-better-blur-dx manually if desired."
fi

echo "[4/8] Copying config/ -> ~/.config/ and local/share/ -> ~/.local/share/..."
mkdir -p "$HOME/.config" "$HOME/.local/share"
cp -a "$REPO_DIR/config/." "$HOME/.config/"
cp -a "$REPO_DIR/local/share/." "$HOME/.local/share/"

# Register Plasma/KWin packages explicitly via kpackagetool6
if command -v kpackagetool6 >/dev/null 2>&1; then
    kpackagetool6 --type Plasma/Applet --upgrade "$REPO_DIR/local/share/plasma/plasmoids/dev.workstation.polybarstats" >/dev/null 2>&1 \
        || kpackagetool6 --type Plasma/Applet --install "$REPO_DIR/local/share/plasma/plasmoids/dev.workstation.polybarstats" >/dev/null 2>&1 || true
    kpackagetool6 --type KWin/Script --upgrade "$REPO_DIR/local/share/kwin/scripts/quicktile-gaps-3px" >/dev/null 2>&1 \
        || kpackagetool6 --type KWin/Script --install "$REPO_DIR/local/share/kwin/scripts/quicktile-gaps-3px" >/dev/null 2>&1 || true
    kpackagetool6 --type KWin/Effect --upgrade "$REPO_DIR/local/share/kwin/effects/kwin4_effect_geometry_change" >/dev/null 2>&1 \
        || kpackagetool6 --type KWin/Effect --install "$REPO_DIR/local/share/kwin/effects/kwin4_effect_geometry_change" >/dev/null 2>&1 || true
fi

echo "[5/8] Building WhiteSur-MacStatus-Dark icon theme (no Apple logos, original app icons)..."
"$REPO_DIR/scripts/build-icons.sh"

echo "[6/8] Setting up shortcuts and 28px Polybar top panel..."
"$REPO_DIR/scripts/apply-shortcuts.sh"
python3 "$REPO_DIR/scripts/setup-panel.py"

echo "[7/8] Applying theme, all KWin animations (300ms), blur, fonts, and caches..."
rm -f "$HOME/.cache/plasma_theme_"*.kcache
fc-cache -f
plasma-apply-colorscheme CoolGraphiteDark || true
plasma-apply-desktoptheme CoolGraphiteGlass || true
"$REPO_DIR/scripts/apply-kwin-animations.sh"
systemctl --user set-environment LC_TIME=en_US.UTF-8 || true
kbuildsycoca6 --noincremental || true

if command -v qdbus6 >/dev/null 2>&1; then
    for eff in diminactive maximize magiclamp glide; do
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

# Switch default shell to fish if needed
FISH_BIN="$(command -v fish || true)"
if [[ -n "$FISH_BIN" && "$SHELL" != "$FISH_BIN" ]]; then
    echo "[*] Setting default shell to $FISH_BIN..."
    chsh -s "$FISH_BIN" || echo "[!] Could not change shell automatically; run: chsh -s $FISH_BIN"
fi

# Optional Konsole removal
if pacman -Q konsole >/dev/null 2>&1; then
    if [[ "$REMOVE_KONSOLE" -eq 1 ]]; then
        sudo pacman -Rns --noconfirm konsole || true
    elif [[ -t 0 ]]; then
        read -r -p "Go Konsole (da co Ghostty lam mac dinh)? [y/N]: " ans
        if [[ "$ans" =~ ^[Yy]$ ]]; then
            sudo pacman -Rns konsole || true
        fi
    fi
fi

echo "[8/8] Validating Ghostty & Fish..."
ghostty +validate-config || true
fish -n "$HOME/.config/fish/config.fish" "$HOME/.config/fish/conf.d/"*.fish || true

echo ""
echo "[DONE] Hoan tat! Dang xuat va dang nhap lai 1 lan de KWin/kglobalaccel nhan day du phim tat, shell fish va LC_TIME."
echo "Neu muon cai tuy chon glyph-sddm (xem luu y trong README.md): ./scripts/install-glyph-sddm.sh"
