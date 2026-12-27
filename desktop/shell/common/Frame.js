.pragma library
// Builds one outline for the bar and every panel growing out of the screen edges.
// Panels: {edge, at, len, dep}. Coordinates are mapped so each edge is drawn the same way.
// R / Rb: top and bottom corner radius. o: draw bare edges this far outside the screen.
function build(W, H, bar, R, Rb, o, panels) {
    if (bar < 0.5) bar = -o;
    var inset = { t: bar, r: -o, b: -o, l: -o };
    var map = {
        t: function (s, d) { return [s, d] },
        r: function (s, d) { return [W - d, s] },
        b: function (s, d) { return [W - s, H - d] },
        l: function (s, d) { return [d, H - s] }
    };
    var corners = [[W + o, bar], [W + o, H + o], [-o, H + o], [-o, bar]];
    var runs = [["t", R, W - R, false], ["r", bar + R, H - Rb, false], ["b", Rb, W - Rb, true], ["l", Rb, H - bar - R, true]];
    var out = "", first = "";
    function pt(e, s, d) { var p = map[e](s, d); return p[0].toFixed(2) + " " + p[1].toFixed(2) }
    for (var i = 0; i < 4; i++) {
        var e = runs[i][0], s0 = runs[i][1], s1 = runs[i][2], rev = runs[i][3], L = (e === "t" || e === "b") ? W : H, b = inset[e];
        var start = pt(e, s0, b);
        if (i === 0) { first = start; out += "M" + start } else out += "Q" + corners[i - 1].join(" ") + " " + start;
        var here = panels.filter(function (p) { return p.edge === e && p.dep > 0.8 && p.len > 4 })
            .map(function (p) { return { c: rev ? L - p.at : p.at, l: p.len, d: p.dep } })
            .sort(function (x, y) { return x.c - y.c });
        var s = s0;
        for (var k = 0; k < here.length; k++) {
            var p = here[k], f = Math.min(26, p.d / 2, p.l / 4);
            var A = Math.max(p.c - p.l / 2, s + f), B = Math.min(p.c + p.l / 2, s1 - f), D = b + p.d;
            if (B - A < 2 * f) continue;
            out += "L" + pt(e, A - f, b) + "Q" + pt(e, A, b) + " " + pt(e, A, b + f) + "L" + pt(e, A, D - f) + "Q" + pt(e, A, D) + " " + pt(e, A + f, D)
                + "L" + pt(e, B - f, D) + "Q" + pt(e, B, D) + " " + pt(e, B, D - f) + "L" + pt(e, B, b + f) + "Q" + pt(e, B, b) + " " + pt(e, B + f, b);
            s = B + f;
        }
        out += "L" + pt(e, s1, b);
    }
    return out + "Q" + corners[3].join(" ") + " " + first + "Z";
}
