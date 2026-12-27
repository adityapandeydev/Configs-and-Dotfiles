#version 440
// Two screens wrapped around a globe, one on each side.
// bend 0: the front screen lies flat and fills the display exactly. bend 1: a full globe.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float bend;
    float turn;      // how far the globe has turned, in radians
    float aspect;    // height / width
    vec4 body;
    vec4 glow;
};
layout(binding = 1) uniform sampler2D front;
layout(binding = 2) uniform sampler2D back;

const float PI = 3.14159265;
const float EYE = 2.2;       // distance of the eye, in half screen widths
const float WRAP = 1.38;     // half of the angle one screen covers
const float PULL = 0.34;     // how far the eye steps back

// at: position on the screen in half widths. Rounded edge, clean at any size.
vec4 face(sampler2D tex, vec2 at, vec2 dx, vec2 dy, float round_) {
    vec2 size = vec2(1.0, aspect), uv = at / size * 0.5 + 0.5;
    vec4 c = textureGrad(tex, uv, dx / size * 0.5, dy / size * 0.5);
    vec2 q = abs(at) - size + round_;
    float d = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - round_;
    float px = max(length(dx), length(dy));
    return vec4(c.rgb, bend < 0.0012 ? step(d, 0.0) : clamp(0.5 - d / px, 0.0, 1.0));
}

void main() {
    vec2 p = (qt_TexCoord0 * 2.0 - 1.0) * vec2(1.0, aspect);
    float away = EYE + PULL * bend;
    if (bend < 0.0012) {
        vec2 at = p * away / EYE;
        vec4 c = abs(turn) < PI * 0.5 ? face(front, at, dFdx(at), dFdy(at), 0.0) : face(back, at, dFdx(at), dFdy(at), 0.0);
        fragColor = vec4(mix(body.rgb, c.rgb, c.a), 1.0) * qt_Opacity;
        return;
    }
    float R = 1.0 / (WRAP * bend);
    vec3 ray = normalize(vec3(p, EYE));
    // The nearest point of the globe is always at z = 0, its middle at z = R.
    float b = ray.z * (away + R), c0 = away * (away + 2.0 * R), disc = b * b - c0;
    float limb = sqrt(max((away + R) * (away + R) - b * b, 0.0)) / R;       // 1 on the edge of the globe
    float soft = max(fwidth(limb), 1e-5);

    vec3 space = body.rgb * 0.55 + glow.rgb * 0.30 * exp(-5.0 * max(limb - 1.0, 0.0)) * bend;
    float t = c0 / (b + sqrt(max(disc, 0.0)));
    vec3 hit = ray * t - vec3(0.0, 0.0, away);
    float lon = atan(hit.x, R - hit.z), lat = asin(clamp(hit.y / R, -1.0, 1.0));

    // Derivatives before any wrapping, so there is no seam.
    vec2 flat_ = vec2(lon, lat) * R, dx = dFdx(flat_), dy = dFdy(flat_);
    float a = lon + turn, here = mod(a + PI, 2.0 * PI) - PI, there = mod(a, 2.0 * PI) - PI;
    float corner = 0.045 * smoothstep(0.0, 0.5, bend);
    vec4 f = face(front, vec2(here * R, flat_.y), dx, dy, corner), k = face(back, vec2(there * R, flat_.y), dx, dy, corner);

    vec3 col = mix(body.rgb * 1.25, glow.rgb, 0.10);
    col = mix(col, f.rgb, f.a);
    col = mix(col, k.rgb, k.a);
    float facing = sqrt(max(1.0 - limb * limb, 0.0));
    col *= mix(1.0, 0.30 + 0.70 * smoothstep(0.0, 0.75, facing), bend);
    col += glow.rgb * 0.22 * pow(1.0 - facing, 4.0) * bend;
    fragColor = vec4(mix(col, space, smoothstep(1.0 - soft, 1.0 + soft * 0.5, limb)), 1.0) * qt_Opacity;
}
