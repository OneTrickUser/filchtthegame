// Boden der Erinnerung: nasser Stein, der nach außen in silbrigen Schlieren verschwindet
shader_type spatial;
render_mode blend_mix, depth_draw_always;
varying vec2 q;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float n(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void vertex() { q = VERTEX.xz; }
void fragment() {
	float r = length(q);
	float w = n(q * 0.6 + TIME * 0.08) * 0.6 + n(q * 1.7 - TIME * 0.11) * 0.4;
	float s = smoothstep(0.42, 0.5, n(q * 1.3 + 2.0 * vec2(w))) - smoothstep(0.5, 0.58, n(q * 1.3 + 2.0 * vec2(w)));
	vec2 z = q * vec2(1.1, 0.9); z.x += 0.5 * mod(floor(z.y), 2.0); vec2 k = abs(fract(z) - 0.5);
	float fuge = smoothstep(0.46, 0.49, max(k.x, k.y));
	ALBEDO = mix(vec3(0.17, 0.18, 0.20) * (0.7 + 0.5 * n(q * 6.0)), vec3(0.04), fuge * 0.7);
	ROUGHNESS = 0.42; SPECULAR = 0.5;
	EMISSION = vec3(0.35, 0.45, 0.65) * s * smoothstep(2.5, 7.0, r) * 0.35;
	ALPHA = 1.0 - smoothstep(5.0, 8.5, r + (w - 0.5) * 3.5);
}
