"use strict";

class GeometryChangeEffect {
    constructor() {
        effect.configChanged.connect(this.loadConfig.bind(this));
        effect.animationEnded.connect(this.onAnimationEnded.bind(this));

        const manageFn = this.manage.bind(this);
        effects.windowAdded.connect(manageFn);
        effects.stackingOrder.forEach(manageFn);

        this.loadConfig();
    }

    loadConfig() {
        const duration = effect.readConfig("Duration", 300);
        this.duration = animationTime(duration);
        this.excludedWindowClasses = effect.readConfig("ExcludedWindowClasses", "krunner,yakuake").split(",");
        this.crossFade = effect.readConfig("CrossFade", false);
    }

    manage(window) {
        window.geometryChangeData = {
            createdTime: Date.now(),
            maximizedStateAboutToChange: false,
            anim: null,
            animCount: 0,
            blurActive: false,
        };
        window.windowFrameGeometryChanged.connect(
            this.onWindowFrameGeometryChanged.bind(this),
        );
        window.windowMaximizedStateAboutToChange.connect(
            this.onWindowMaximizedStateAboutToChange.bind(this),
        );
    }

    onAnimationEnded(window) {
        const d = window && window.geometryChangeData;
        if (!d) {
            return;
        }
        if (d.animCount > 0) {
            d.animCount--;
        }
        if (d.animCount === 0 && d.blurActive) {
            d.anim = null;
            d.blurActive = false;
            window.setData(Effect.WindowForceBlurRole, null);
        }
    }

    isWindowClassExluded(windowClass) {
        return windowClass.split(" ").some(part => this.excludedWindowClasses.includes(part));
    }

    onWindowFrameGeometryChanged(window, oldGeometry) {
        if (!window.geometryChangeData) {
            return;
        }
        const d = window.geometryChangeData;
        const windowTypeSupportsAnimation = window.normalWindow || window.dialog || window.modal;
        const maximizationChange = d.maximizedStateAboutToChange;
        d.maximizedStateAboutToChange = false;

        if (
            !window.managed ||
            !window.visible ||
            !window.onCurrentDesktop ||
            window.minimized ||
            !windowTypeSupportsAnimation ||
            this.isWindowClassExluded(window.windowClass)
        ) {
            return;
        }

        if (maximizationChange && effects.activeEffects.includes("maximize")) {
            return;
        }

        const windowAgeMs = Date.now() - d.createdTime;
        if (windowAgeMs < 0) {
            d.createdTime = Date.now();
        } else if (windowAgeMs < 50) {
            return;
        }

        const newGeometry = window.geometry;
        if (
            oldGeometry.width <= 0 ||
            oldGeometry.height <= 0 ||
            newGeometry.width <= 0 ||
            newGeometry.height <= 0
        ) {
            return;
        }

        const xDelta = newGeometry.x - oldGeometry.x;
        const yDelta = newGeometry.y - oldGeometry.y;
        const widthDelta = newGeometry.width - oldGeometry.width;
        const heightDelta = newGeometry.height - oldGeometry.height;

        const sizeChangedSignificantly = Math.abs(widthDelta) > 20 || Math.abs(heightDelta) > 20;
        const posChangedSignificantly = Math.abs(xDelta) > 20 || Math.abs(yDelta) > 20;

        // Ignore tiny CSD shadow/border adjustments
        if (!sizeChangedSignificantly && !posChangedSignificantly) {
            return;
        }

        // Keep manual edge/corner resizing 1:1 with the cursor
        if (window.resize && !maximizationChange) {
            return;
        }

        // Keep normal dragging 1:1, but animate drag-down unmaximize & drag-to-top maximize
        if (window.move && !sizeChangedSignificantly && !maximizationChange) {
            return;
        }

        // Cancel any previous in-flight geometry animation cleanly
        if (d.anim) {
            cancel(d.anim);
            d.anim = null;
        }

        const widthRatio = oldGeometry.width / newGeometry.width;
        const heightRatio = oldGeometry.height / newGeometry.height;

        const animations = [
            {
                type: Effect.Translation,
                from: {
                    value1: -xDelta - widthDelta / 2,
                    value2: -yDelta - heightDelta / 2,
                },
                to: {
                    value1: 0,
                    value2: 0,
                },
            },
            {
                type: Effect.Scale,
                from: {
                    value1: widthRatio,
                    value2: heightRatio,
                },
                to: {
                    value1: 1,
                    value2: 1,
                },
            },
        ];

        if (this.crossFade) {
            animations.push({
                type: Effect.CrossFadePrevious,
                from: 0,
                to: 1,
            });
        }

        d.animCount += animations.length;
        d.blurActive = true;
        window.setData(Effect.WindowForceBlurRole, true);

        d.anim = animate({
            window: window,
            duration: this.duration,
            curve: QEasingCurve.OutQuart,
            animations: animations,
        });
    }

    onWindowMaximizedStateAboutToChange(window, horizontal, vertical) {
        if (window.geometryChangeData) {
            window.geometryChangeData.maximizedStateAboutToChange = true;
        }
    }
}

new GeometryChangeEffect();
