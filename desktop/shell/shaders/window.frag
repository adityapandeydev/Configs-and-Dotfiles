#version 440
// A window picture with the same rounded corners, border and blur Hyprland draws.
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float radius;
    float edge;
    vec2 size;
    vec4 line;
    vec2 origin;     // where the window is, and how large the screen is
    vec2 screen;
};
layout(binding = 1) uniform sampler2D source;
layout(binding = 2) uniform sampler2D behind;
float box(vec2 p, vec2 half_, float r) { vec2 q = abs(p) - half_ + r; return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r; }
void main() {
    vec2 p = (qt_TexCoord0 - 0.5) * size, inner = size * 0.5 - edge;
    float in_ = clamp(0.5 - box(p, inner, radius), 0.0, 1.0), out_ = clamp(0.5 - box(p, size * 0.5, radius + edge), 0.0, 1.0);
    vec4 c = texture(source, p / (inner * 2.0) + 0.5);
    c = (c + vec4(texture(behind, (origin + qt_TexCoord0 * size) / screen).rgb * 0.75, 1.0) * (1.0 - c.a)) * in_;
    fragColor = (c + vec4(line.rgb * line.a, line.a) * (edge > 0.0 ? out_ * (1.0 - in_) : 0.0)) * qt_Opacity;
}
