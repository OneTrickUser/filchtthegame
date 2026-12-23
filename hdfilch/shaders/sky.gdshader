shader_type sky;
// Winternacht: Verlauf, Sterne (funkeln), Milchstraßen-Schleier, Mond mit Halo, dünne Wolkenbänder
uniform vec3 moon_dir = vec3(-0.6, 0.55, -0.25);
uniform float moon_size = 0.9994;
float hash(vec3 p) { return fract(sin(dot(p, vec3(12.9898, 78.233, 37.719))) * 43758.5453); }
float n2(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	float a = hash(vec3(i, 0)); float b = hash(vec3(i + vec2(1, 0), 0));
	float c = hash(vec3(i + vec2(0, 1), 0)); float d = hash(vec3(i + vec2(1, 1), 0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}
float fbm(vec2 p) { float s = 0.0, a = 0.5; for (int i = 0; i < 5; i++) { s += a * n2(p); p *= 2.03; a *= 0.5; } return s; }
void sky() {
	vec3 d = EYEDIR;
	float h = clamp(d.y, -1.0, 1.0);
	vec3 col = mix(vec3(0.045, 0.058, 0.09), vec3(0.006, 0.01, 0.026), smoothstep(0.0, 0.65, h));
	col += vec3(0.06, 0.05, 0.065) * exp(-abs(h) * 9.0);
	if (AT_CUBEMAP_PASS) {
		COLOR = col;
	} else {
		vec3 g = floor(d * 420.0);
		float s = hash(g);
		float tw = 0.7 + 0.3 * sin(TIME * (2.0 + s * 5.0) + s * 40.0);
		if (s > 0.9965 && h > 0.04) { col += vec3(0.8, 0.86, 1.0) * (s - 0.9965) * 260.0 * tw * smoothstep(0.04, 0.3, h); }
		// Milchstraße
		vec3 mw = normalize(vec3(0.3, 0.2, 1.0));
		float band = exp(-pow(dot(d, mw) * 3.2, 2.0));
		col += vec3(0.05, 0.05, 0.07) * band * fbm(d.xz * 8.0 + d.y * 3.0) * smoothstep(0.0, 0.3, h);
		// Wolkenbänder
		vec2 cp = d.xz / max(h, 0.05) * 0.6 + vec2(TIME * 0.004, 0.0);
		float cl = smoothstep(0.5, 0.85, fbm(cp));
		vec3 md = normalize(moon_dir);
		float m = dot(d, md);
		vec3 moonlit = vec3(0.16, 0.18, 0.24) * (0.4 + 1.2 * pow(max(m, 0.0), 6.0));
		col = mix(col, moonlit, cl * 0.75 * smoothstep(0.02, 0.25, h));
		// Mond
		float disk = smoothstep(moon_size - 0.00015, moon_size + 0.00005, m);
		vec3 mc = vec3(0.95, 0.95, 0.9) * (0.85 + 0.15 * fbm(d.xy * 900.0));
		col = mix(col, mc * 4.0, disk * (1.0 - cl * 0.6));
		col += vec3(0.3, 0.34, 0.46) * pow(max(m, 0.0), 90.0) * 0.9 + vec3(0.1, 0.12, 0.18) * pow(max(m, 0.0), 12.0) * 0.4;
	}
	COLOR = col;
}
