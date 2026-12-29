#!/usr/bin/env bash
set -euo pipefail

KDEGLOBALS="$HOME/.config/kdeglobals"
KWINRC="$HOME/.config/kwinrc"
BREEZERC="$HOME/.config/breezerc"

echo "[*] Applying unified animation, blur, font, icon, and KWin settings..."

# --- kdeglobals: animation factor, icons, default terminal, fonts ---
kwriteconfig6 --file "$KDEGLOBALS" --group KDE --key AnimationDurationFactor 1.0
kwriteconfig6 --file "$KDEGLOBALS" --group Icons --key Theme WhiteSur-MacStatus-Dark
kwriteconfig6 --file "$KDEGLOBALS" --group General --key TerminalApplication ghostty
kwriteconfig6 --file "$KDEGLOBALS" --group General --key TerminalService com.mitchellh.ghostty.desktop
kwriteconfig6 --file "$KDEGLOBALS" --group General --key font 'Open Sans,11,-1,5,400,0,0,0,0,0,0,0,0,0,0,1'
kwriteconfig6 --file "$KDEGLOBALS" --group General --key menuFont 'Open Sans,11,-1,5,400,0,0,0,0,0,0,0,0,0,0,1'
kwriteconfig6 --file "$KDEGLOBALS" --group General --key toolBarFont 'Open Sans,11,-1,5,400,0,0,0,0,0,0,0,0,0,0,1'
kwriteconfig6 --file "$KDEGLOBALS" --group General --key smallestReadableFont 'Open Sans,9,-1,5,400,0,0,0,0,0,0,0,0,0,0,1'
kwriteconfig6 --file "$KDEGLOBALS" --group General --key fixed 'JetBrainsMono Nerd Font,11,-1,5,400,0,0,0,0,0,0,0,0,0,0,1'
kwriteconfig6 --file "$KDEGLOBALS" --group WM --key activeFont 'Open Sans,11,-1,5,400,0,0,0,0,0,0,0,0,0,0,1'

# --- breezerc: clean borderless look & subtle shadow ---
kwriteconfig6 --file "$BREEZERC" --group Common --key OutlineIntensity OutlineOff
kwriteconfig6 --file "$BREEZERC" --group Windeco --key DrawBackgroundGradient false
kwriteconfig6 --file "$BREEZERC" --group Windeco --key DrawBorderOnMaximizedWindows false
kwriteconfig6 --file "$BREEZERC" --group Windeco --key DrawSizeGrip false
kwriteconfig6 --file "$BREEZERC" --group Windeco --key ShadowSize ShadowSmall
kwriteconfig6 --file "$BREEZERC" --group Windeco --key ShadowStrength 45

# --- kwinrc: unified 300ms animations & plugins ---
kwriteconfig6 --file "$KWINRC" --group Desktops --key Number 1
kwriteconfig6 --file "$KWINRC" --group Desktops --key Rows 1

kwriteconfig6 --file "$KWINRC" --group Plugins --key scaleEnabled true
kwriteconfig6 --file "$KWINRC" --group Plugins --key slideEnabled true
kwriteconfig6 --file "$KWINRC" --group Plugins --key slidebackEnabled true
kwriteconfig6 --file "$KWINRC" --group Plugins --key squashEnabled true
kwriteconfig6 --file "$KWINRC" --group Plugins --key fullscreenEnabled true
kwriteconfig6 --file "$KWINRC" --group Plugins --key fadingpopupsEnabled true
kwriteconfig6 --file "$KWINRC" --group Plugins --key slidingpopupsEnabled true
kwriteconfig6 --file "$KWINRC" --group Plugins --key kwin4_effect_geometry_changeEnabled true
kwriteconfig6 --file "$KWINRC" --group Plugins --key quicktile-gaps-3pxEnabled true
kwriteconfig6 --file "$KWINRC" --group Plugins --key diminactiveEnabled false
kwriteconfig6 --file "$KWINRC" --group Plugins --key maximizeEnabled false
kwriteconfig6 --file "$KWINRC" --group Plugins --key magiclampEnabled false
kwriteconfig6 --file "$KWINRC" --group Plugins --key glideEnabled false

# Per-effect parameters (300ms unified)
kwriteconfig6 --file "$KWINRC" --group Effect-scale --key Duration 300
kwriteconfig6 --file "$KWINRC" --group Effect-scale --key InScale 0.92
kwriteconfig6 --file "$KWINRC" --group Effect-scale --key OutScale 0.92
kwriteconfig6 --file "$KWINRC" --group Effect-slide --key Duration 300
kwriteconfig6 --file "$KWINRC" --group Effect-slide --key HorizontalGap 30
kwriteconfig6 --file "$KWINRC" --group Effect-kwin4_effect_geometry_change --key Duration 300
kwriteconfig6 --file "$KWINRC" --group Effect-kwin4_effect_geometry_change --key CrossFade false

# Blur (both native KWin blur and Better Blur DX)
kwriteconfig6 --file "$KWINRC" --group Effect-blur --key BlurStrength 10
kwriteconfig6 --file "$KWINRC" --group Effect-blur --key NoiseStrength 0
kwriteconfig6 --file "$KWINRC" --group Effect-better_blur_dx --key BlurStrength 10
kwriteconfig6 --file "$KWINRC" --group Effect-better_blur_dx --key NoiseStrength 0
kwriteconfig6 --file "$KWINRC" --group Effect-better_blur_dx --key CornerRadius 5
kwriteconfig6 --file "$KWINRC" --group Effect-better_blur_dx --key BlurDecorations true
kwriteconfig6 --file "$KWINRC" --group Effect-better_blur_dx --key BlurMenus true
kwriteconfig6 --file "$KWINRC" --group Effect-better_blur_dx --key BlurDocks true

# Task switcher, focus policy, Night Color, native Breeze ~5px rounding
kwriteconfig6 --file "$KWINRC" --group TabBox --key LayoutName coverswitch
kwriteconfig6 --file "$KWINRC" --group TabBox --key HighlightWindows true
kwriteconfig6 --file "$KWINRC" --group Windows --key FocusPolicy FocusFollowsMouse
kwriteconfig6 --file "$KWINRC" --group Windows --key DelayFocusInterval 100
kwriteconfig6 --file "$KWINRC" --group NightColor --key Active true
kwriteconfig6 --file "$KWINRC" --group NightColor --key Mode Constant
kwriteconfig6 --file "$KWINRC" --group NightColor --key NightTemperature 4600
kwriteconfig6 --file "$KWINRC" --group org.kde.kdecoration2 --key library org.kde.breeze
kwriteconfig6 --file "$KWINRC" --group org.kde.kdecoration2 --key theme Breeze
kwriteconfig6 --file "$KWINRC" --group org.kde.kdecoration2 --key BorderSize None
kwriteconfig6 --file "$KWINRC" --group org.kde.kdecoration2 --key ButtonsOnLeft ''
kwriteconfig6 --file "$KWINRC" --group org.kde.kdecoration2 --key ButtonsOnRight IAX

# Enforce 7px padding on any existing [Tiling][*][*] sections
python3 - <<'PY'
import os, re
p = os.path.expanduser("~/.config/kwinrc")
if os.path.exists(p):
    with open(p, "r", encoding="utf-8") as f:
        text = f.read()
    parts = re.split(r"(?m)^(?=\[)", text)
    out = []
    updated = 0
    for part in parts:
        first = part.splitlines()[0] if part.splitlines() else ""
        if first.startswith("[Tiling]["):
            if re.search(r"^padding=", part, re.M):
                part = re.sub(r"^padding=.*$", "padding=7", part, flags=re.M)
            else:
                part = part.rstrip() + "\npadding=7\n\n"
            updated += 1
        out.append(part)
    if updated:
        with open(p, "w", encoding="utf-8") as f:
            f.write("".join(out))
        print(f"[*] Updated {updated} [Tiling] section(s) to padding=7.")
PY

echo "[OK] All KWin animation, blur, font, icon, and decoration settings applied."
