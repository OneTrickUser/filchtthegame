// Wasser: strahl=1 fallender Strahl (UV.y = Weg), sonst ruhige Fläche mit Wellen; ring = Mittelpunkt der Einschlagringe (Welt xz), w<0 = keine
shader_type spatial;
render_mode blend_mix, depth_draw_always, cull_back, diffuse_burley, specular_schlick_ggx;
uniform bool strahl = false;
uniform vec3 tief : source_color = vec3(0.02, 0.06, 0.07);
uniform vec3 flach : source_color = vec3(0.1, 0.2, 0.2);
uniform vec2 ring = vec2(9999.0);
uniform float wellen = 1.0;
uniform float alpha = 0.86;
uniform vec2 flow = vec2(0.0);
uniform float gruetze = 0.0;      // Entengrütze: 0 = keine, 1 = fast zu
varying vec3 wp;
float h2(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vn(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y); }
// weiches Rauschen ohne sichtbare Kästchen (5. Grad, jede Lage gedreht)
float vw(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0); return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y); }
float hgt(vec2 p) {
	p -= flow * TIME;
	vec2 q = p + 0.45 * vec2(vw(p * 0.55 + TIME * 0.09), vw(p * 0.55 + 9.0 - TIME * 0.11));
	const mat2 R = mat2(vec2(0.764, 0.645), vec2(-0.645, 0.764));
	float s = 0.0, a = 1.0, f = 1.35;
	for (int i = 0; i < 5; i++) {
		s += a * vw(q * f + vec2(0.55, 0.25) * TIME * (0.5 + 0.25 * float(i)));
		q = R * q; f *= 1.87; a *= 0.50;
	}
	s *= 0.021 * wellen;
	float r = distance(p + flow * TIME, ring);
	return s + (r < 3.0 ? sin(r * 26.0 - TIME * 9.0) * 0.006 * exp(-r * 1.6) : 0.0);
}
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float fr = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	if (strahl) {
		float n = vn(vec2(UV.x * 14.0, UV.y * 5.0 - TIME * 7.0)) * 0.6 + vn(vec2(UV.x * 30.0, UV.y * 13.0 - TIME * 12.0)) * 0.4;
		ALBEDO = mix(vec3(0.35, 0.45, 0.48), vec3(0.85, 0.9, 0.92), smoothstep(0.45, 0.8, n));
		ALPHA = mix(0.18, 0.75, smoothstep(0.35, 0.8, n)) + fr * 0.3;
		ROUGHNESS = 0.08; SPECULAR = 0.7;
	} else {
		float e = 0.02; float h = hgt(wp.xz);
		vec3 nw = normalize(vec3(h - hgt(wp.xz + vec2(e, 0.0)), e, h - hgt(wp.xz + vec2(0.0, e))));
		// kleiner als ein Bildpunkt: Wellen glätten und dafür rauer werden, sonst rauscht der See in der Ferne
		vec2 fw = max(abs(dFdx(wp.xz)), abs(dFdy(wp.xz)));
		float fern = smoothstep(0.03, 0.30, max(fw.x, fw.y));
		nw = normalize(mix(nw, vec3(0.0, 1.0, 0.0), fern * 0.96));
		// flach über das Wasser geschaut: Wellen kippen sonst unter den Horizont und spiegeln den Boden (gelbgrüne Flecken)
		float steil = clamp((INV_VIEW_MATRIX * vec4(VIEW, 0.0)).y * 2.2, 0.12, 1.0);
		nw = normalize(vec3(nw.x * steil, nw.y, nw.z * steil));
		NORMAL = normalize((VIEW_MATRIX * vec4(nw, 0.0)).xyz);
		fr = 0.04 + 0.96 * pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 5.0);
		float r = distance(wp.xz, ring);
		float foam = smoothstep(0.32, 0.08, r + (vn(wp.xz * 22.0 + TIME * 2.0) - 0.5) * 0.25);
		ALBEDO = mix(mix(flach, tief, 0.6), vec3(0.8), foam * 0.8);
		ROUGHNESS = mix(mix(0.04, 0.24, fern), 0.5, foam); SPECULAR = 0.6;
		ALPHA = clamp(alpha + fr * 0.3 + foam, 0.0, 1.0);
		if (gruetze > 0.0) {
			float fl = vn(wp.xz * 0.9) * 0.55 + vn(wp.xz * 2.3 + 7.0) * 0.3 + vn(wp.xz * 6.0) * 0.15;
			float korn = vn(wp.xz * 46.0);
			float g = smoothstep(1.0 - gruetze, 1.12 - gruetze, fl + (korn - 0.5) * 0.22);
			ALBEDO = mix(ALBEDO, mix(vec3(0.07, 0.12, 0.02), vec3(0.24, 0.32, 0.07), korn), g);
			ROUGHNESS = mix(ROUGHNESS, 0.75, g); SPECULAR = mix(SPECULAR, 0.25, g);
			NORMAL = normalize(mix(NORMAL, normalize((VIEW_MATRIX * vec4(normalize(vec3(korn - 0.5, 1.6, vn(wp.zx * 46.0) - 0.5)), 0.0)).xyz), g));
		}
	}
}
