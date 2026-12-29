"use strict";

const OUTER_GAP = 7;

function applyGaps(window) {
    if (!window || !window.normalWindow || window.move || window.resize || window.fullScreen) {
        return;
    }
    const tile = window.tile;
    if (!tile) {
        return;
    }
    // Skip custom tiles that already define padding
    if (tile.padding !== undefined && tile.padding > 0) {
        return;
    }
    if (window._applyingGap) {
        return;
    }

    const t = tile.absoluteGeometry;
    const area = workspace.clientArea(KWin.MaximizeArea, window);
    if (!t || !area || t.width <= 0 || t.height <= 0) {
        return;
    }

    const atLeft = Math.abs(t.x - area.x) <= 2;
    const atRight = Math.abs((t.x + t.width) - (area.x + area.width)) <= 2;
    const atTop = Math.abs(t.y - area.y) <= 2;
    const atBottom = Math.abs((t.y + t.height) - (area.y + area.height)) <= 2;

    const leftGap = atLeft ? OUTER_GAP : 4;
    const rightGap = atRight ? OUTER_GAP : 3;
    const topGap = atTop ? OUTER_GAP : 4;
    const bottomGap = atBottom ? OUTER_GAP : 3;

    const newGeo = {
        x: Math.round(t.x + leftGap),
        y: Math.round(t.y + topGap),
        width: Math.round(t.width - leftGap - rightGap),
        height: Math.round(t.height - topGap - bottomGap),
    };

    const cur = window.frameGeometry;
    if (
        Math.abs(cur.x - newGeo.x) > 1 ||
        Math.abs(cur.y - newGeo.y) > 1 ||
        Math.abs(cur.width - newGeo.width) > 1 ||
        Math.abs(cur.height - newGeo.height) > 1
    ) {
        window._applyingGap = true;
        window.frameGeometry = newGeo;
        window._applyingGap = false;
    }
}

function setupWindow(window) {
    if (!window || !window.normalWindow) {
        return;
    }
    window._applyingGap = false;
    window.tileChanged.connect(function () {
        applyGaps(window);
    });
    window.frameGeometryChanged.connect(function () {
        if (window.tile && !window.move && !window.resize) {
            applyGaps(window);
        }
    });
    window.interactiveMoveResizeFinished.connect(function () {
        if (window.tile) {
            applyGaps(window);
        }
    });
    applyGaps(window);
}

workspace.windowAdded.connect(setupWindow);
workspace.windowList().forEach(setupWindow);
