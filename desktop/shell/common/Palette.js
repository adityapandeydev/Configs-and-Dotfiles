.pragma library
// Two colours from the wallpaper, and everything the shell draws made from them.
// The main colour covers most of the picture and tints bars and panels. The second one
// stands out from it and marks what is active. Text is then moved lighter or darker until
// it is readable, whatever the picture looks like. Works in OKLCH, where equal lightness looks equal.

function toLch(hex) {
    const [r, g, b] = [1, 3, 5].map(i => { const v = parseInt(hex.substr(i, 2), 16) / 255; return v <= 0.04045 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4) })
    const l = Math.cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b), m = Math.cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b), s = Math.cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b)
    const A = 1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s, B = 0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s
    return { l: 0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s, c: Math.hypot(A, B), h: (Math.atan2(B, A) * 180 / Math.PI + 360) % 360 }
}
function linear(L, C, H) {
    const a = C * Math.cos(H * Math.PI / 180), b = C * Math.sin(H * Math.PI / 180)
    const l = Math.pow(L + 0.3963377774 * a + 0.2158037573 * b, 3), m = Math.pow(L - 0.1055613458 * a - 0.0638541728 * b, 3), s = Math.pow(L - 0.0894841775 * a - 1.2914855480 * b, 3)
    return [4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s, -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s, -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s]
}
function hex(L, C, H) {   // less colourful until a screen can show it
    let rgb = linear(L, C, H)
    while (C > 0 && rgb.some(v => v < -0.0005 || v > 1.0005)) { C = Math.max(0, C - 0.004); rgb = linear(L, C, H) }
    return "#" + rgb.map(v => { v = Math.max(0, Math.min(1, v)); v = v <= 0.0031308 ? v * 12.92 : 1.055 * Math.pow(v, 1 / 2.4) - 0.055; return Math.round(v * 255).toString(16).padStart(2, "0") }).join("")
}
function light(hex) { const [r, g, b] = [1, 3, 5].map(i => { const v = parseInt(hex.substr(i, 2), 16) / 255; return v <= 0.04045 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4) }); return 0.2126 * r + 0.7152 * g + 0.0722 * b }
function contrast(a, b) { const x = light(a), y = light(b); return (Math.max(x, y) + 0.05) / (Math.min(x, y) + 0.05) }
function apart(a, b) { const d = Math.abs(a - b) % 360; return d > 180 ? 360 - d : d }

// Moves the lightness away from the backgrounds until the contrast is enough on all of them.
function readable(L, C, H, grounds, enough, dark) {
    for (let i = 0; i < 80; i++) {
        const c = hex(L, C, H)
        if (grounds.every(g => contrast(c, g) >= enough)) return c
        L += dark ? 0.01 : -0.01
        if (L > 1 || L < 0) break
    }
    return dark ? "#ffffff" : "#000000"
}

// list: [{ n: amount, hex: "#rrggbb" }]
function choose(list) {
    const all = list.reduce((s, c) => s + c.n, 0) || 1
    const seen = list.map(c => Object.assign(toLch(c.hex), { share: c.n / all })).filter(c => c.l > 0.12 && c.l < 0.97)
    // Neighbouring hues count together, so many shades of one colour beat a single odd one.
    const near = (h, width, weigh) => seen.reduce((s, c) => s + weigh(c) * Math.max(0, 1 - apart(c.h, h) / width), 0)
    const strong = seen.filter(c => c.c > 0.025)
    const colour = strong.reduce((s, c) => s + c.share * c.c, 0)
    if (!strong.length || colour < 0.005) {   // black, white and grey: let a small vivid detail speak
        const spark = seen.filter(c => c.c > 0.04 && c.l > 0.2).reduce((a, b) => !a || b.c * Math.sqrt(b.share) > a.c * Math.sqrt(a.share) ? b : a, null)
        return { grey: true, main: { h: spark ? spark.h : 255, c: 0.014 }, second: spark ? { h: spark.h, c: Math.max(0.1, spark.c) } : { h: 250, c: 0.07 } }
    }
    let main = null, top = 0
    for (const c of strong) { const v = near(c.h, 40, x => x.share * Math.min(x.c, 0.14)); if (v > top) { top = v; main = c } }
    let second = null; top = 0
    for (const c of strong) {
        const d = apart(c.h, main.h)
        if (d < 35 || c.c < 0.045) continue
        const v = Math.sqrt(c.share) * c.c * (0.7 + 0.3 * Math.min(1, d / 90))
        if (v > top) { top = v; second = c }
    }
    const width = strong.filter(c => apart(c.h, main.h) < 40), most = Math.max(...width.map(c => c.c))
    // One-coloured picture: a neighbouring hue keeps it in harmony.
    if (!second || top < 0.007) second = { h: (main.h + (main.h > 20 && main.h < 110 ? -28 : 32) + 360) % 360, c: Math.max(0.09, most), made: true }
    return { grey: false, main: { h: main.h, c: most }, second: { h: second.h, c: second.c, made: !!second.made } }
}

function make(list, dark) {
    const p = choose(list), h = p.main.h, H = p.second.h
    const tint = p.grey ? 0.014 : Math.max(0.035, Math.min(0.075, p.main.c * 0.6)), pop = Math.max(p.grey ? 0.07 : 0.1, Math.min(0.19, p.second.c * 1.25))
    const shell = dark ? hex(0.265, tint, h) : hex(0.905, tint * 0.75, h)
    const raised = dark ? hex(0.35, tint * 1.12, h) : hex(0.845, tint * 0.95, h)
    const page = dark ? hex(0.225, tint * 0.8, h) : hex(0.965, tint * 0.35, h)
    const grounds = [shell, raised, page]
    const accent = readable(dark ? (H > 60 && H < 200 ? 0.82 : 0.70) : 0.50, pop, H, grounds, 4.5, dark)
    const inks = [hex(0.2, 0.03, H), hex(0.99, 0.008, H)]
    return {
        shell: shell, raised: raised, page: page,
        icon: dark ? hex(0.43, tint * 1.12, h) : hex(0.79, tint, h),
        ink: readable(dark ? 0.965 : 0.25, 0.014, h, grounds, 7, dark),
        muted: readable(dark ? 0.76 : 0.46, 0.03, h, grounds, 4.5, dark),
        accent: accent, accentInk: contrast(inks[0], accent) > contrast(inks[1], accent) ? inks[0] : inks[1],
        danger: readable(dark ? 0.66 : 0.55, 0.2, 24, grounds, 3, dark)
    }
}

// Colours for the terminal prompt. The terminal is always dark, so this does not follow light mode.
function prompt(list) {
    const p = choose(list), h = p.main.h, H = p.second.h, ground = "#1e1e2e"
    const main = p.grey ? 0.02 : Math.max(0.06, Math.min(0.13, p.main.c)), pop = Math.max(p.grey ? 0.07 : 0.1, Math.min(0.17, p.second.c * 1.2))
    const out = {}
    const block = (name, L, C, hue) => {
        const inks = [hex(0.2, 0.03, hue), hex(0.98, 0.01, hue)]
        let back = hex(L, C, hue)
        const ink = contrast(inks[0], back) > contrast(inks[1], back) ? inks[0] : inks[1]
        for (let i = 0; i < 40 && contrast(ink, back) < 5.5; i++) { L += ink === inks[0] ? 0.01 : -0.01; back = hex(L, C, hue) }
        out[name] = back; out[name + "_text"] = ink
    }
    block("user", H > 60 && H < 200 ? 0.82 : 0.74, pop, H)
    block("folder", 0.80, main * 0.85, h)
    block("git", 0.46, main, h)
    block("code", 0.36, main * 0.8, h)
    block("clock", 0.42, pop * 0.65, H)
    out.body = hex(0.30, main * 0.6, h)
    out.body_text = readable(0.95, 0.012, h, [out.body], 8, true)
    out.body_quiet = readable(0.78, 0.04, h, [out.body], 5, true)
    out.arrow = readable(0.80, pop, H, [ground], 6, true)
    out.wrong = readable(0.70, 0.19, 24, [ground], 5, true)
    return out
}

// Colours for fastfetch: its panel, and the jet shaded from dark to light in the main colour.
function fetch(list) {
    const p = choose(list), h = p.main.h, H = p.second.h, ground = "#1e1e2e", t = prompt(list)
    const main = p.grey ? 0.02 : Math.max(0.05, Math.min(0.12, p.main.c)), pop = Math.max(p.grey ? 0.07 : 0.1, Math.min(0.17, p.second.c * 1.2))
    const out = {
        ink: readable(0.93, 0.012, h, [ground], 9, true), label: t.arrow, quiet: readable(0.72, 0.03, h, [ground], 6, true),
        line: hex(0.62, main * 0.7, h), head: readable(0.82, main * 0.8, h, [ground], 7, true),
        good: hex(0.76, pop, H), warn: hex(0.86, 0.15, 90), bad: t.wrong, empty: hex(0.46, main * 0.5, h),
        glass0: hex(0.70, pop, H), glass1: hex(0.87, pop * 0.7, H), fire0: hex(0.75, pop, H), fire1: hex(0.95, pop * 0.35, H)
    }
    const shades = [0.36, 0.47, 0.58, 0.69, 0.81, 0.94], strength = [0.8, 0.95, 1, 1, 0.75, 0.3]
    shades.forEach((L, i) => out["jet" + i] = hex(L, main * strength[i], h))
    return out
}

// Colours for the lock and the login screen, as lines of an SDDM theme.conf. "dim" is how much the
// wallpaper is darkened: just enough for white text on nearly all of it.
function look(list, dark) {
    const c = make(list, dark), all = list.reduce((s, p) => s + p.n, 0) || 1
    const shade = (hex, d) => "#" + [1, 3, 5].map(i => Math.round(parseInt(hex.substr(i, 2), 16) * (1 - d)).toString(16).padStart(2, "0")).join("")
    let dim = 0.5
    while (dim < 0.72 && list.reduce((s, p) => s + (contrast("#ffffff", shade(p.hex, dim)) < 4.5 ? p.n : 0), 0) / all > 0.03) dim += 0.02
    return ["shell", "raised", "ink", "muted", "accent", "accentInk"].map(k => `${k}="${c[k]}"`).concat(`dim="${dim.toFixed(2)}"`).join("\n")
}
