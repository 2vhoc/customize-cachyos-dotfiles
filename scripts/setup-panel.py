#!/usr/bin/env python3
"""Configure KDE Plasma 6 top panel as a slim 28px Polybar-style bar."""
import os
import re
import subprocess
import sys

HOME = os.path.expanduser("~")
APPLETS_RC = os.path.join(HOME, ".config", "plasma-org.kde.plasma.desktop-appletsrc")
PLASMA_RC = os.path.join(HOME, ".config", "plasmashellrc")
LOGO_PATH = os.path.join(HOME, ".local", "share", "icons", "tokyo-arch-logo.svg")


def run(cmd, check=True):
    return subprocess.run(cmd, check=check)


def main():
    if not os.path.exists(APPLETS_RC):
        print(f"[!] {APPLETS_RC} not found — log into Plasma once first.", file=sys.stderr)
        sys.exit(1)

    print("[*] Stopping plasmashell before editing panel layout...")
    run(["systemctl", "--user", "stop", "plasma-plasmashell.service"], check=False)

    with open(APPLETS_RC, "r", encoding="utf-8") as f:
        text = f.read()

    parts = re.split(r"(?m)^(?=\[)", text)

    # Detect the first panel containment ID (plugin=org.kde.panel)
    panel_id = None
    for part in parts:
        first = part.splitlines()[0] if part.splitlines() else ""
        m = re.match(r"^\[Containments\]\[(\d+)\]$", first)
        if m and re.search(r"^plugin=org\.kde\.panel$", part, re.M):
            panel_id = m.group(1)
            break

    if not panel_id:
        print("[!] No org.kde.panel containment found.", file=sys.stderr)
        run(["systemctl", "--user", "start", "plasma-plasmashell.service"], check=False)
        sys.exit(1)

    print(f"[*] Configuring Panel {panel_id} (28px, flat top edge)...")
    run(["kwriteconfig6", "--file", PLASMA_RC, "--group", "PlasmaViews", "--group", f"Panel {panel_id}", "--key", "floating", "0"])
    run(["kwriteconfig6", "--file", PLASMA_RC, "--group", "PlasmaViews", "--group", f"Panel {panel_id}", "--group", "Defaults", "--key", "thickness", "28"])

    # Scan existing applet IDs inside this panel
    applet_plugins = {}
    max_id = 1
    for part in parts:
        first = part.splitlines()[0] if part.splitlines() else ""
        m = re.match(rf"^\[Containments\]\[{panel_id}\]\[Applets\]\[(\d+)\]$", first)
        if m:
            aid = m.group(1)
            max_id = max(max_id, int(aid))
            pm = re.search(r"^plugin=(.+)$", part, re.M)
            if pm:
                applet_plugins[aid] = pm.group(1).strip()

    def find_all(plugin):
        return [aid for aid, p in applet_plugins.items() if p == plugin]

    kickoff_ids = find_all("org.kde.plasma.kickoff")
    tasks_ids = find_all("org.kde.plasma.icontasks") or find_all("org.kde.plasma.taskmanager")
    clock_ids = find_all("org.kde.plasma.digitalclock")
    tray_ids = find_all("org.kde.plasma.systemtray")
    spacer_ids = find_all("org.kde.plasma.panelspacer")
    stats_ids = find_all("dev.workstation.polybarstats")
    remove_ids = set(
        find_all("org.kde.plasma.pager")
        + find_all("org.kde.plasma.marginsseparator")
        + find_all("org.kde.plasma.showdesktop")
        + find_all("org.kde.plasma.systemmonitor")
    )

    kickoff_id = kickoff_ids[0] if kickoff_ids else None
    tasks_id = tasks_ids[0] if tasks_ids else None
    clock_id = clock_ids[0] if clock_ids else None
    tray_id = tray_ids[0] if tray_ids else None

    new_blocks = []

    def alloc_id():
        nonlocal max_id
        max_id += 1
        return str(max_id)

    while len(spacer_ids) < 2:
        sid = alloc_id()
        spacer_ids.append(sid)
        new_blocks.append(f"[Containments][{panel_id}][Applets][{sid}]\nimmutability=1\nplugin=org.kde.plasma.panelspacer\n\n")
    spacer_l, spacer_r = spacer_ids[0], spacer_ids[1]

    if stats_ids:
        stats_id = stats_ids[0]
        remove_ids.update(stats_ids[1:])
    else:
        stats_id = alloc_id()
        new_blocks.append(f"[Containments][{panel_id}][Applets][{stats_id}]\nimmutability=1\nplugin=dev.workstation.polybarstats\n\n")

    order = [x for x in (kickoff_id, tasks_id, spacer_l, clock_id, spacer_r, stats_id, tray_id) if x]
    order_str = ";".join(order)

    out = []
    seen_kickoff_gen = False
    seen_tasks_gen = False
    seen_clock_app = False
    seen_panel_gen = False

    for part in parts:
        first = part.splitlines()[0] if part.splitlines() else ""
        # Remove unwanted applets
        rm_match = re.match(rf"^\[Containments\]\[{panel_id}\]\[Applets\]\[(\d+)\](?:\[|$)", first)
        if rm_match and rm_match.group(1) in remove_ids:
            continue
        if first == f"[Containments][{panel_id}]":
            if re.search(r"^location=", part, re.M):
                part = re.sub(r"^location=.*$", "location=3", part, flags=re.M)
            else:
                part = part.rstrip() + "\nlocation=3\n\n"
        elif kickoff_id and first == f"[Containments][{panel_id}][Applets][{kickoff_id}][Configuration][General]":
            seen_kickoff_gen = True
            if re.search(r"^icon=", part, re.M):
                part = re.sub(r"^icon=.*$", f"icon={LOGO_PATH}", part, flags=re.M)
            else:
                part = part.rstrip() + f"\nicon={LOGO_PATH}\n\n"
        elif tasks_id and first == f"[Containments][{panel_id}][Applets][{tasks_id}][Configuration][General]":
            seen_tasks_gen = True
            if re.search(r"^launchers=", part, re.M):
                part = re.sub(r"^launchers=.*$", "launchers=", part, flags=re.M)
            else:
                part = part.rstrip() + "\nlaunchers=\n\n"
        elif clock_id and first == f"[Containments][{panel_id}][Applets][{clock_id}][Configuration][Appearance]":
            seen_clock_app = True
            part = (
                f"[Containments][{panel_id}][Applets][{clock_id}][Configuration][Appearance]\n"
                "autoFontAndSize=false\n"
                "customDateFormat=ddd, MMM dd yyyy,\n"
                "dateDisplayFormat=BesideTime\n"
                "dateFormat=custom\n"
                "fontFamily=JetBrainsMono Nerd Font\n"
                "fontSize=9\n"
                "fontWeight=500\n"
                "showDate=true\n"
                "showSeconds=Never\n"
                "use24hFormat=0\n\n"
            )
        elif first == f"[Containments][{panel_id}][General]":
            seen_panel_gen = True
            if re.search(r"^AppletOrder=", part, re.M):
                part = re.sub(r"^AppletOrder=.*$", f"AppletOrder={order_str}", part, flags=re.M)
            else:
                part = part.rstrip() + f"\nAppletOrder={order_str}\n\n"
        out.append(part)

    if kickoff_id and not seen_kickoff_gen:
        new_blocks.append(f"[Containments][{panel_id}][Applets][{kickoff_id}][Configuration][General]\nicon={LOGO_PATH}\n\n")
    if tasks_id and not seen_tasks_gen:
        new_blocks.append(f"[Containments][{panel_id}][Applets][{tasks_id}][Configuration][General]\nlaunchers=\n\n")
    if clock_id and not seen_clock_app:
        new_blocks.append(
            f"[Containments][{panel_id}][Applets][{clock_id}][Configuration][Appearance]\n"
            "autoFontAndSize=false\n"
            "customDateFormat=ddd, MMM dd yyyy,\n"
            "dateDisplayFormat=BesideTime\n"
            "dateFormat=custom\n"
            "fontFamily=JetBrainsMono Nerd Font\n"
            "fontSize=9\n"
            "fontWeight=500\n"
            "showDate=true\n"
            "showSeconds=Never\n"
            "use24hFormat=0\n\n"
        )
    if not seen_panel_gen:
        new_blocks.append(f"[Containments][{panel_id}][General]\nAppletOrder={order_str}\n\n")

    out.extend(new_blocks)
    with open(APPLETS_RC, "w", encoding="utf-8") as f:
        f.write("".join(out))

    print(f"[OK] Panel {panel_id} updated: AppletOrder={order_str}")
    run(["kbuildsycoca6", "--noincremental"], check=False)
    run(["systemctl", "--user", "start", "plasma-plasmashell.service"])


if __name__ == "__main__":
    main()
