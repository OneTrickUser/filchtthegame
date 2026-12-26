// Orientteppich: Medaillon, Rautenfeld, dreifache Bordüre, Wollfaser (Objektkoordinaten, Mitte = 0)
shader_type spatial;
uniform sampler2D fibre_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec2 size = vec2(2.0, 3.0);
uniform vec3 field : source_color = vec3(0.32, 0.05, 0.05);
uniform vec3 border : source_color = vec3(0.07, 0.08, 0.16);
uniform vec3 gold : source_color = vec3(0.56, 0.4, 0.17);
uniform vec3 creme : source_color = vec3(0.6, 0.52, 0.38);
varying vec3 p;
float h(vec2 q) { return fract(sin(dot(q, vec2(127.1, 311.7))) * 43758.5453); }
float n(vec2 q) { vec2 i = floor(q), f = fract(q); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
float st(float a, float b, float w) { return smoothstep(w, w * 0.3, abs(a - b)); }
void vertex() { p = VERTEX; }
void fragment() {
	vec2 q = floor(p.xz * 90.0) / 90.0; vec2 a = abs(q); vec2 hs = size * 0.5; float rand = min(hs.x - a.x, hs.y - a.y); float s = min(size.x, size.y);
	vec3 c = field; vec2 g = q * 9.0; float d = abs(fract(g.x + g.y) - 0.5) + abs(fract(g.x - g.y) - 0.5);
	c = mix(c, field * 0.55, smoothstep(0.62, 0.7, d)); c = mix(c, gold, smoothstep(0.16, 0.12, d) * 0.9);
	float m = length(q / vec2(s * 0.30, s * 0.42)); float zack = 0.05 * sin(atan(q.y, q.x) * 16.0);
	if (m + zack < 1.0) { c = border; c = mix(c, gold, smoothstep(0.10, 0.02, abs(m + zack - 0.93))); c = mix(c, creme, smoothstep(0.35, 0.3, abs(fract(m * 4.0 + sin(atan(q.y, q.x) * 8.0) * 0.3) - 0.5)) * step(m, 0.8) * 0.55); c = mix(c, field, smoothstep(0.3, 0.26, m + zack)); }
	float b = s * 0.13; if (rand < b) { c = border; float l = a.x / hs.x > a.y / hs.y ? q.y : q.x; l = (hs.x - a.x < hs.y - a.y) ? q.y : q.x; float r = (rand - b * 0.5) / b; float ros = length(vec2((fract(l * 5.0) - 0.5) * 0.2, r * b)) / (b * 0.32); c = mix(c, field * 1.2, smoothstep(1.0, 0.85, ros)); c = mix(c, creme, smoothstep(0.45, 0.35, ros)); c = mix(c, gold, max(st(rand, b * 0.96, 0.010), st(rand, b * 0.10, 0.012))); }
	if (rand < 0.012) c = creme * 0.7;
	c *= 0.42 + 0.3 * n(p.xz * 3.0) + 0.12 * n(p.xz * 60.0);
	ALBEDO = c; ROUGHNESS = 0.97; SPECULAR = 0.15; RIM = 0.2; NORMAL_MAP = texture(fibre_n, p.xz * 5.0).rgb; NORMAL_MAP_DEPTH = 0.7;
}
