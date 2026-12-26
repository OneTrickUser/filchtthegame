shader_type sky;
// Himmel für alle Tageszeiten: Verlauf, weiche Wolken, Sterne, Mond oder Sonne (LIGHT0)
uniform vec3 top : source_color = vec3(0.1, 0.2, 0.5);
uniform vec3 mid : source_color = vec3(0.4, 0.5, 0.7);
uniform vec3 horizon : source_color = vec3(0.8, 0.7, 0.7);
uniform vec3 ground : source_color = vec3(0.1, 0.1, 0.1);
uniform float energy = 1.0;
uniform float gi = 1.0;       // Streulicht stärker als sichtbar (hellt Mondschatten auf)
uniform vec3 disc_dir = vec3(-0.6, 0.5, 0.3);
uniform vec3 disc_col : source_color = vec3(1.0, 0.8, 0.6);
uniform float halo = 1.0;
uniform float moon = 0.0;
uniform float stars = 0.0;
uniform float cloud = 0.5;
uniform vec3 cloud_lit : source_color = vec3(1.0, 0.9, 0.8);
uniform vec3 cloud_dark : source_color = vec3(0.4, 0.4, 0.5);
float hash(vec3 p) { return fract(sin(dot(p, vec3(12.9898, 78.233, 37.719))) * 43758.5453); }
float n2(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(vec3(i, 0)), hash(vec3(i + vec2(1, 0), 0)), f.x), mix(hash(vec3(i + vec2(0, 1), 0)), hash(vec3(i + vec2(1, 1), 0)), f.x), f.y);
}
float fbm(vec2 p) { float s = 0.0, a = 0.5; mat2 r = mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8)); for (int i = 0; i < 6; i++) { s += a * n2(p); p = r * p * 2.03 + 7.1; a *= 0.5; } return s; }
void sky() {
	vec3 d = EYEDIR; float h = d.y;
	vec3 md = normalize(disc_dir); float m = max(dot(d, md), 0.0);
	vec3 col = mix(horizon, mid, smoothstep(0.0, 0.22, h));
	col = mix(col, top, smoothstep(0.12, 0.8, h));
	// Horizont leuchtet in Richtung Sonne/Mond stärker
	col += disc_col * halo * (pow(m, 6.0) * 0.12 + pow(m, 40.0) * 0.18) * (1.0 - 0.6 * moon);
	col = mix(col, ground, smoothstep(0.0, -0.12, h));
	if (AT_CUBEMAP_PASS) {
		col *= gi;
	} else {
		if (stars > 0.0 && h > 0.0) {
			vec3 g = floor(d * 420.0); float s = hash(g);
			if (s > 0.9965) { col += vec3(0.8, 0.86, 1.0) * (s - 0.9965) * 260.0 * stars * (0.7 + 0.3 * sin(TIME * (2.0 + s * 5.0) + s * 40.0)) * smoothstep(0.04, 0.3, h); }
			float band = exp(-pow(dot(d, normalize(vec3(0.3, 0.2, 1.0))) * 3.2, 2.0));
			col += vec3(0.05, 0.05, 0.07) * stars * band * fbm(d.xz * 8.0 + d.y * 3.0) * smoothstep(0.0, 0.3, h);
		}
		vec2 cp = d.xz / (max(h, 0.0) + 0.12) * 0.55 + vec2(TIME * 0.003, 0.0);
		float f0 = fbm(cp); float thr = mix(0.72, 0.36, cloud);
		float cl = smoothstep(thr, thr + 0.22, f0);
		// Selbstschatten: Dichte Richtung Licht abtasten
		float f1 = fbm(cp + md.xz * 0.22);
		float lit = clamp(0.62 + (f0 - f1) * 3.2, 0.0, 1.0);
		vec3 cc = mix(cloud_dark, cloud_lit, lit) + disc_col * pow(m, 8.0) * 0.35 * halo * (1.0 - cl * 0.7);
		cc = mix(cc, col, 0.55 * (1.0 - smoothstep(0.0, 0.3, h)));
		cl *= smoothstep(0.0, 0.1, h);
		if (moon > 0.5) {
			float disk = smoothstep(0.99925, 0.99945, m);
			vec3 mc = vec3(0.95, 0.94, 0.88) * (0.72 + 0.4 * fbm(d.xy * 60.0));
			col = mix(col, mc * 3.0, disk);
			col += disc_col * (pow(m, 500.0) * 0.35 + pow(m, 60.0) * 0.12) * halo;
		} else {
			col += disc_col * (smoothstep(0.9993, 0.9997, m) * 12.0 + pow(m, 700.0) * 1.5) * halo;
		}
		col = mix(col, cc, cl * 0.92);
	}
	COLOR = col * energy;
}
