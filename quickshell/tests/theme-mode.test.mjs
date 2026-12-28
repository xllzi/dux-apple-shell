import test from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import vm from "node:vm";

const theme = readFileSync(new URL("../Common/Theme.qml", import.meta.url), "utf8");

function functionSource(name, indent) {
    const found = theme.match(new RegExp(`^${indent}function ${name}\\([^)]*\\)(?:: string)? \\{\\n[\\s\\S]*?^${indent}\\}`, "m"));
    if (!found)
        throw new Error(`${name} not found in Theme.qml`);
    return found[0].replace(/\): string \{/, ") {").trimStart();
}

function themeMode(isLightMode) {
    const timer = { running: false, lightMode: false };
    const context = vm.createContext({
        isLightMode,
        lightModeTransitionTimer: timer,
        setLightMode(light, savePrefs, transition) {
            assert.equal(transition, true);
            timer.lightMode = light;
            timer.running = true;
        }
    });
    context.root = context;
    vm.runInContext(functionSource("toggleLightMode", "    "), context);
    vm.runInContext(functionSource("toggle", "        "), context);
    const land = () => {
        timer.running = false;
        context.isLightMode = timer.lightMode;
    };
    return { toggle: () => context.toggle(), land };
}

test("theme toggles during the mode transition flip the pending mode and report it", () => {
    const mode = themeMode(false);
    assert.equal(mode.toggle(), "light");
    assert.equal(mode.toggle(), "dark");
    assert.equal(mode.toggle(), "light");
    mode.land();
    assert.equal(mode.toggle(), "dark");
});

test("glass respects local opacity, explicit surface colors and a clear bar without blur", () => {
    const context = vm.createContext({
        glassBase: "neutral",
        blurLayersActive: true,
        withAlpha: (base, alpha) => ({ base, alpha })
    });
    vm.runInContext(functionSource("glassSurfaceFor", "    "), context);
    assert.deepEqual(context.glassSurfaceFor(0.5), { base: "neutral", alpha: 0.25 });
    context.blurLayersActive = false;
    assert.deepEqual(context.glassSurfaceFor(0.5, "custom"), { base: "custom", alpha: 1 });
    assert.equal(context.glassSurfaceFor(0).alpha, 0);
});

test("connected surfaces share the bar override and respect a frame-only blur opt-out", () => {
    const context = vm.createContext({
        glassBase: "neutral",
        blurLayersActive: true,
        withAlpha: (base, alpha) => ({ base, alpha }),
        SettingsData: {
            hostSurfaceColor: "default",
            barSurfaceColor: config => config?.surfaceCustomColor ?? "host"
        }
    });
    vm.runInContext(functionSource("glassSurfaceFor", "    "), context);
    const surface = (config, blur) => context.glassSurfaceFor(0.5, context.barGlassBase(config), blur);
    assert.equal(context.glassSurfaceFor(0.5, "custom", false).alpha, 1);
    vm.runInContext(functionSource("barGlassBase", "    "), context);
    assert.deepEqual(surface(null, true), { base: "neutral", alpha: 0.25 });
    context.SettingsData.hostSurfaceColor = "custom";
    assert.deepEqual(surface(null, false), { base: "host", alpha: 1 });
    assert.deepEqual(surface({ surfaceColor: "custom", surfaceCustomColor: "green" }, true), { base: "green", alpha: 0.25 });
});
