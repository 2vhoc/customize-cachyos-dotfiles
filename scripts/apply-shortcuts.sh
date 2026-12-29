#!/usr/bin/env bash
set -euo pipefail

SC_FILE="$HOME/.config/kglobalshortcutsrc"
touch "$SC_FILE"

kwriteconfig6 --file "$SC_FILE" --group services --group org.kde.konsole.desktop --key _launch 'none,none,Konsole'
kwriteconfig6 --file "$SC_FILE" --group services --group com.mitchellh.ghostty.desktop --key _launch 'Ctrl+Alt+T,Ctrl+Alt+T,Ghostty'
kwriteconfig6 --file "$SC_FILE" --group services --group org.kde.krunner.desktop --key _launch 'Alt+Space\tAlt+F2\tSearch,Alt+Space\tAlt+F2\tSearch,KRunner'

# Fix double-escaped \\t that kwriteconfig6 can emit
python3 - <<'PY'
import os
p = os.path.expanduser("~/.config/kglobalshortcutsrc")
with open(p, "r", encoding="utf-8") as f:
    s = f.read()
s2 = s.replace("\\\\t", "\\t")
with open(p, "w", encoding="utf-8") as f:
    f.write(s2)
PY

echo "[OK] Shortcuts updated (Ctrl+Alt+T -> Ghostty, Alt+Space -> KRunner)."
