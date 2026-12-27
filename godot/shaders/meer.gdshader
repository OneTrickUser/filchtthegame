// Meer am Strand: läuft den Sand hinauf und wieder zurück, Schaumkante, Brecher weiter draußen
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;
uniform vec3 tief : source_color = vec3(0.015, 0.075, 0.10);
uniform vec3 flach : source_color = vec3(0.09, 0.22, 0.21);
uniform float ufer = -29.0;
uniform float spiegel = -2.6;
uniform float gefaelle = 0.0533;
varying vec3 wp;
float h2(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vn(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y); }
float linie(float x) { return ufer + 1.5 * sin(TIME * 0.55 + vn(vec2(x * 0.12, 0.0)) * 5.0) + vn(vec2(x * 0.5, 3.0)) * 0.8; }
float hgt(vec2 p) {
	float d = clamp((ufer - p.y) / 12.0, 0.0, 1.0);
	return (vn(p * 1.1 + vec2(0.0, TIME * 0.7)) * 0.10 + vn(p * 2.7 + vec2(TIME * 0.3, TIME * 0.9)) * 0.045 + vn(p * 7.0 + TIME) * 0.012) * (0.25 + 0.75 * d);
}
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float strand = spiegel + (wp.z - ufer) * gefaelle;
	float y = max(spiegel, strand + 0.012);
	VERTEX.y += y - wp.y; wp.y = y;
}
void fragment() {
	vec2 p = wp.xz; float e = 0.05; float h = hgt(p);
	vec3 nw = normalize(vec3(h - hgt(p + vec2(e, 0.0)), e, h - hgt(p + vec2(0.0, e))));
	float fw = max(fwidth(p.x), fwidth(p.y)); float fern = smoothstep(0.08, 0.9, fw);
	nw = normalize(mix(nw, vec3(0.0, 1.0, 0.0), fern * 0.93));
	NORMAL = normalize((VIEW_MATRIX * vec4(nw, 0.0)).xyz);
	float l = linie(p.x); float rand = l - p.y;            // > 0: im Wasser
	float tiefe = max(0.0, (ufer - p.y) * gefaelle);
	float zell = vn(p * 3.0 + vec2(0.0, TIME * 0.4)) * 0.6 + vn(p * 9.0 - TIME * 0.3) * 0.4;
	float saum = smoothstep(1.5, 0.0, rand) * smoothstep(0.35, 0.62, zell + 0.35 * smoothstep(0.55, 0.0, rand));
	float bw = 0.0;                                         // Brecher: Bänder, die zum Ufer laufen
	for (int i = 0; i < 3; i++) {
		float ph = fract(TIME * 0.045 + float(i) / 3.0 + 0.05 * vn(vec2(p.x * 0.03, float(i)))); float z = ufer - 26.0 * (1.0 - ph) - 1.0 + (vn(vec2(p.x * 0.10, float(i) * 7.0 + TIME * 0.05)) - 0.5) * 5.0;
		float d = z - p.y; float brk = smoothstep(0.35, 0.75, vn(vec2(p.x * 0.06 + float(i) * 3.0, TIME * 0.08)));
		bw += smoothstep(-0.25, 0.1, d) * smoothstep(2.6, 0.1, d) * smoothstep(0.30, 0.75, zell + 0.25) * brk * smoothstep(0.15, 0.6, ph);
	}
	float schaum = clamp(max(saum, bw * 0.85), 0.0, 1.0) * (1.0 - fern * 0.5);
	float fr = 0.04 + 0.96 * pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 5.0);
	ALBEDO = mix(mix(flach, tief, smoothstep(0.0, 1.3, tiefe)), vec3(0.86, 0.9, 0.9), schaum);
	ROUGHNESS = mix(mix(0.05, 0.22, fern), 0.7, schaum); SPECULAR = 0.55;
	ALPHA = smoothstep(0.0, 0.12, rand) * clamp(0.32 + tiefe * 1.5 + fr * 0.4 + schaum, 0.0, 1.0);
}
