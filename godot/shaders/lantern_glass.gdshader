// Rußiges Laternenglas: innen warmer Schein, zu den Rändern hin verschmiert
shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
uniform float on = 1.0;
float h2(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vn(vec2 x) { vec2 i = floor(x), f = fract(x); f = f * f * (3.0 - 2.0 * f); return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y); }
void fragment() {
	vec2 e = min(UV, 1.0 - UV); float edge = 1.0 - smoothstep(0.0, 0.32, min(e.x, e.y)); float n = vn(UV * 7.0) * 0.6 + vn(UV * 23.0) * 0.4;
	float soot = clamp(edge * (0.4 + n) + smoothstep(0.45, 0.0, UV.y) * 0.45 * n, 0.0, 1.0);
	float glow = exp(-dot((UV - vec2(0.5, 0.52)) * vec2(2.2, 2.0), (UV - vec2(0.5, 0.52)) * vec2(2.2, 2.0)) * 1.8);
	ALBEDO = vec3(0.10, 0.06, 0.03); ROUGHNESS = 0.15 + 0.4 * soot; SPECULAR = 0.4;
	EMISSION = on * vec3(1.0, 0.42, 0.10) * (0.16 + 0.95 * glow) * (1.0 - soot * 0.75);
	ALPHA = clamp(0.20 + 0.42 * glow * on + soot * 0.5, 0.0, 0.92);
}
