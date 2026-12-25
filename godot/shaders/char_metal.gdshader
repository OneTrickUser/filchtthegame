// Kleinteile aus Metall: angelaufen in Vertiefungen (COLOR.r = AO), blank an Kanten (COLOR.g)
shader_type spatial;
uniform vec3 base : source_color = vec3(0.5);
float h2(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vn(vec2 x) { vec2 i = floor(x), f = fract(x); f = f * f * (3.0 - 2.0 * f); return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y); }
void fragment() {
	float n = vn(UV * 90.0) * 0.6 + vn(UV * 230.0) * 0.4; float d = clamp(1.0 - COLOR.r + (n - 0.5) * 0.7 - COLOR.g * 0.4, 0.0, 1.0);
	ALBEDO = mix(base * (0.75 + 0.4 * n + 0.3 * COLOR.g), vec3(0.08, 0.055, 0.035), d * 0.7);
	METALLIC = mix(1.0, 0.4, d); ROUGHNESS = clamp(0.32 + 0.3 * n + d * 0.35 - COLOR.g * 0.1, 0.18, 0.95); AO = COLOR.r;
}
