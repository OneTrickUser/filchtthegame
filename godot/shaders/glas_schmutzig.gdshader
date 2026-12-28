// Gewächshausglas: unten vermoost und beschlagen, oben klar, mit Regenschlieren
shader_type spatial;
render_mode blend_mix, cull_disabled, depth_draw_never, shadows_disabled;
varying vec3 p;
float h(vec2 q) { return fract(sin(dot(q, vec2(127.1, 311.7))) * 43758.5453); }
float n(vec2 q) { vec2 i = floor(q); vec2 f = fract(q); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { p = VERTEX; }
void fragment() {
	float l = abs(NORMAL.x) > 2.0 ? p.z : p.x + p.z;
	float wolke = n(vec2(l * 1.7, p.y * 1.3)) * 0.6 + n(vec2(l * 6.0, p.y * 4.0)) * 0.4;
	float unten = 1.0 - smoothstep(0.85, 2.1, p.y + wolke * 0.7);
	float dach = smoothstep(3.1, 4.6, p.y) * 0.10;
	float streif = smoothstep(0.72, 0.95, n(vec2(l * 22.0, p.y * 0.7))) * 0.14;
	ALBEDO = mix(vec3(0.62, 0.72, 0.66), vec3(0.20, 0.29, 0.13), unten * wolke * 1.2);
	ALPHA = clamp(0.07 + 0.42 * unten * (0.4 + wolke) + dach * wolke + streif, 0.0, 0.8);
	ROUGHNESS = 0.12 + 0.5 * unten;
	SPECULAR = 0.6;
}
