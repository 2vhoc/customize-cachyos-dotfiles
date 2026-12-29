#!/usr/bin/env bash
set -euo pipefail

TMP_REPO="/tmp/WhiteSur-icon-theme"
TMP_STAGE="/tmp/whitesur-stage"
TMP_OUT="/tmp/WhiteSur-MacStatus-Dark"
DEST="$HOME/.local/share/icons/WhiteSur-MacStatus-Dark"

echo "[*] Cloning WhiteSur-icon-theme (shallow)..."
rm -rf "$TMP_REPO" "$TMP_STAGE" "$TMP_OUT"
git clone --depth 1 https://github.com/vinceliuice/WhiteSur-icon-theme.git "$TMP_REPO"

echo "[*] Staging WhiteSur bold variant..."
mkdir -p "$TMP_STAGE"
"$TMP_REPO/install.sh" -d "$TMP_STAGE" -n WhiteSur -b

echo "[*] Building hybrid theme (status + places only, zero app overrides, zero Apple logos)..."
python3 - <<'PY'
import os, re, shutil

src_dark = "/tmp/whitesur-stage/WhiteSur-dark"
dst = "/tmp/WhiteSur-MacStatus-Dark"
os.makedirs(dst, exist_ok=True)

for sub in ("status", "places"):
    shutil.copytree(os.path.join(src_dark, sub), os.path.join(dst, sub), symlinks=False)

os.symlink("status", os.path.join(dst, "status@2x"))
os.symlink("places", os.path.join(dst, "places@2x"))

# Add missing Plasma 6 audio symbolic aliases if needed
for sz in ("16", "22", "24"):
    d = os.path.join(dst, "status", sz)
    if not os.path.isdir(d):
        continue
    for name, primary, fallback in [
        ("audio-volume-high-danger-symbolic.svg", "audio-volume-high-danger.svg", "audio-volume-high-symbolic.svg"),
        ("audio-volume-high-warning-symbolic.svg", "audio-volume-high-warning.svg", "audio-volume-high-symbolic.svg"),
    ]:
        p = os.path.join(d, name)
        target = primary if os.path.exists(os.path.join(d, primary)) else fallback
        if not os.path.exists(p) and os.path.exists(os.path.join(d, target)):
            os.symlink(target, p)

# Strip all Apple / start-here / distributor logos
for root, _, files in os.walk(dst):
    for fn in files:
        low = fn.lower()
        if "start-here" in low or "distributor" in low or "apple" in low:
            os.remove(os.path.join(root, fn))

existing_dirs, scaled_dirs = [], []
for sub in ("places", "status"):
    base = os.path.join(dst, sub)
    for entry in sorted(os.listdir(base)):
        if os.path.isdir(os.path.join(base, entry)):
            existing_dirs.append(f"{sub}/{entry}")
            scaled_dirs.append(f"{sub}@2x/{entry}")

with open(os.path.join(src_dark, "index.theme"), "r", encoding="utf-8") as f:
    raw = f.read()

sections, cur, buf = {}, None, []
for line in raw.splitlines():
    m = re.match(r"^\[(.+)\]$", line.strip())
    if m:
        if cur is not None:
            sections[cur] = "\n".join(buf).strip()
        cur, buf = m.group(1), []
    elif cur is not None:
        buf.append(line)
if cur is not None:
    sections[cur] = "\n".join(buf).strip()

valid_dirs = [d for d in existing_dirs if d in sections]
valid_scaled = [d for d in scaled_dirs if d in sections]

lines = [
    "[Icon Theme]",
    "Name=WhiteSur MacStatus Dark",
    "Comment=WhiteSur macOS status tray icons and blue folders (no Apple logos, original app icons)",
    "Inherits=breeze-dark,breeze,hicolor",
    "Example=folder",
    "",
    "DisplayDepth=32",
    "LinkOverlay=link_overlay",
    "LockOverlay=lock_overlay",
    "ZipOverlay=zip_overlay",
    "DesktopDefault=48",
    "DesktopSizes=16,22,32,48,64,96,128,256",
    "ToolbarDefault=22",
    "ToolbarSizes=16,22,32,48",
    "MainToolbarDefault=22",
    "MainToolbarSizes=16,22,32,48",
    "SmallDefault=16",
    "SmallSizes=16,22,32,48",
    "PanelDefault=48",
    "PanelSizes=16,22,32,48,64,96,128,256",
    "DialogDefault=32",
    "DialogSizes=16,22,32,48,64,128,256",
    "FollowsColorScheme=true",
    "KDE-Extensions=.svg",
    "",
    "Directories=" + ",".join(valid_dirs),
    "ScaledDirectories=" + ",".join(valid_scaled),
    "",
]
for d in valid_dirs + valid_scaled:
    lines.extend([f"[{d}]", sections[d], ""])

with open(os.path.join(dst, "index.theme"), "w", encoding="utf-8") as f:
    f.write("\n".join(lines))
PY

echo "[*] Installing to $DEST..."
mkdir -p "$(dirname "$DEST")"
rm -rf "$DEST"
cp -a "$TMP_OUT" "$DEST"
if command -v gtk-update-icon-cache >/dev/null 2>&1; then
    gtk-update-icon-cache -f -t "$DEST"
fi

rm -rf "$TMP_REPO" "$TMP_STAGE" "$TMP_OUT"
rm -f "$HOME/.cache/icon-cache.kcache" "$HOME/.cache/plasma_theme_"*.kcache
echo "[OK] WhiteSur-MacStatus-Dark installed cleanly."
