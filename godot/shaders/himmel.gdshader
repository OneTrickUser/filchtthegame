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
uniform float berge = 0.0;    // schottische Berge am Horizont (0 = keine)
uniform vec3 cloud_lit : source_color = vec3(1.0, 0.9, 0.8);
uniform vec3 cloud_dark : source_color = vec3(0.4, 0.4, 0.5);
float hash(vec3 p) { return fract(sin(dot(p, vec3(12.9898, 78.233, 37.719))) * 43758.5453); }
float n2(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(vec3(i, 0)), hash(vec3(i + vec2(1, 0), 0)), f.x), mix(hash(vec3(i + vec2(0, 1), 0)), hash(vec3(i + vec2(1, 1), 0)), f.x), f.y);
}
float fbm(vec2 p) { float s = 0.0, a = 0.5; mat2 r = mat2(vec2(0.8, 0.6), vec2(-0.6, 0.8)); for (int i = 0; i < 6; i++) { s += a * n2(p); p = r * p * 2.03 + 7.1; a *= 0.5; } return s; }
// Höhe eines Bergzugs in Blickrichtung (nahtlos, weil auf dem Kreis abgetastet)
float grat(vec2 c, float f, float o) {
	float s = 0.0, a = 0.55; vec2 p = c * f + o;
	for (int i = 0; i < 5; i++) { float r = 1.0 - abs(2.0 * n2(p) - 1.0); s += a * r * r; p = p * 2.07 + 11.3; a *= 0.47; }
	return s;
}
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
		if (berge > 0.0 && h < 0.34 && h > -0.12) {
			vec2 c = normalize(d.xz); float hoch = max(h, 0.0);
			for (int i = 0; i < 3; i++) {
				float fi = float(i);
				float f = 2.1 + fi * 1.3, o = 3.7 + fi * 17.0;
				float g0 = grat(c, f, o);
				float ho = berge * (0.012 + (0.205 - fi * 0.05) * smoothstep(0.18, 0.95, g0));
				float kante = smoothstep(ho + 0.0016, ho - 0.0016, h);
				if (kante > 0.0) {
					// Licht: Gefälle quer zur Blickrichtung gegen die Sonne, dazu Rinnen im Fels
					vec2 q = vec2(-c.y, c.x);
					float g1 = grat(normalize(c + q * 0.012), f, o);
					float quer = dot(md.xz, q) >= 0.0 ? 1.0 : -1.0;
					float rinne = n2(vec2(dot(c, q.yx) * 3.0 + atan(c.y, c.x) * 34.0, h * 60.0 + g0 * 9.0));
					float hell = clamp(0.5 + (g0 - g1) * 7.0 * quer + (rinne - 0.5) * 0.7, 0.05, 1.0);
					float schnee = smoothstep(0.055, 0.12, hoch * (1.25 - fi * 0.28) + (rinne - 0.5) * 0.07);
					vec3 fels = mix(mid, ground, 0.62) * mix(0.42, 1.0, hell);
					vec3 weiss = mix(mid * 0.85, mix(horizon, vec3(1.0), 0.35) * mix(vec3(1.0), disc_col, 0.35), hell) * mix(1.0, 0.75, moon);
					vec3 berg = mix(fels, weiss, schnee * 0.85);
					float dunst = clamp(0.66 - fi * 0.17 + 0.34 * (1.0 - smoothstep(0.0, 0.075, hoch)), 0.0, 1.0);
					col = mix(col, mix(berg, mix(horizon, mid, 0.35), dunst), kante);
				}
			}
		}
	}
	COLOR = col * energy;
}
