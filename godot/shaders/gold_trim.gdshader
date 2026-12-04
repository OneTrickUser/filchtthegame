// Goldbesatz auf Dumbledores Robe – je weiter das Spiel, desto mehr Gold (level 0..1)
shader_type spatial;
render_mode cull_back;

uniform float level = 0.2;
uniform float hem_y = 0.04;      // Unterkante dieses Teils (Saum / Ärmelaufschlag)
uniform float star_seed = 0.0;
uniform float clip_y = -100000.0;   // Sitzen: unterhalb abschneiden (wie cloak_clip)
varying vec3 p;
varying float wy;

void vertex() {
	p = VERTEX;
	VERTEX += NORMAL * 0.0025;
	wy = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y;
}

float h(vec2 c) {
	return fract(sin(dot(c + star_seed, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	if (wy < clip_y) discard;
	float a = 0.0;
	// Saum- bzw. Ärmelband, wird breiter; ab der Hälfte ein zweites Band darüber
	float band = 0.025 + 0.09 * level;
	float y = p.y - hem_y;
	a = max(a, step(0.0, y) * step(y, band));
	if (level > 0.45) {
		float y2 = y - band - 0.04;
		a = max(a, step(0.0, y2) * step(y2, 0.012 + 0.02 * level));
	}
	// Sterne und Monde rundum
	float ang = atan(p.x, p.z) / 6.28318 + 0.5;
	vec2 gr = vec2(ang * 16.0, p.y * 8.5);
	vec2 c = floor(gr);
	vec2 f = fract(gr) - 0.5;
	f += (vec2(h(c + 3.1), h(c + 7.7)) - 0.5) * 0.3;
	float on = step(h(c), level * 0.7) * step(hem_y + band + 0.05, p.y);
	float star = step(min(abs(f.x), abs(f.y)), 0.035) * step(abs(f.x) + abs(f.y), 0.3);
	star = max(star, step(length(f), 0.08));
	if (h(c + 11.0) > 0.7) { // Mondsichel
		star = step(length(f), 0.17) * step(0.15, length(f - vec2(0.07, 0.04)));
	}
	a = max(a, on * star);
	// Ab 3/4: senkrechte Goldborte vorne
	if (level > 0.7) {
		float fx = abs(abs(p.x - 0.0) - 0.035);
		a = max(a, step(0.0, p.z) * step(fx, 0.012) * step(hem_y + band, p.y));
	}
	if (a < 0.5) discard;
	ALBEDO = vec3(1.0, 0.76, 0.28);
	METALLIC = 0.85;
	ROUGHNESS = 0.3;
	EMISSION = vec3(0.12, 0.08, 0.02);
}
