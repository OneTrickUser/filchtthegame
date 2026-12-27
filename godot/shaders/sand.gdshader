// Strand: Körnung, Windrippel, nasser Saum (folgt derselben Brandungslinie wie meer.gdshader)
shader_type spatial;
render_mode diffuse_burley;
uniform vec3 farbe : source_color = vec3(0.62, 0.50, 0.34);
uniform vec3 nass : source_color = vec3(0.30, 0.225, 0.145);
uniform float saum = 1.0;          // 0 = trockener Sand ohne Wasserlinie (Sandburg)
uniform float ufer = -29.0;
varying vec3 wp;
float h2(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vn(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y); }
float hoehe(vec2 p, float dicht) {
	float r = sin(p.y * 17.0 + vn(p * vec2(0.8, 1.7)) * 9.0 + vn(p * 3.1) * 2.0) * 0.5 + 0.5;
	return r * r * 0.0115 * smoothstep(0.35, 0.65, vn(p * 0.23 + 4.0)) * dicht + vn(p * 7.0) * 0.012 + vn(p * 2.1) * 0.03;
}
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = saum > 0.5 ? wp.xz : wp.xz + wp.y * vec2(0.7, 0.4);
	float br = ufer + 1.5 * sin(TIME * 0.55 + vn(vec2(p.x * 0.12, 0.0)) * 5.0) + vn(vec2(p.x * 0.5, 3.0)) * 0.8;
	float n = saum * (1.0 - smoothstep(ufer + 1.6, ufer + 4.2, p.y + vn(p * 0.8) * 1.2)); float glanz = saum * (1.0 - smoothstep(br, br + 2.2, p.y));
	float e = 0.012; float fw = max(fwidth(p.x), fwidth(p.y)); float nah = 1.0 - smoothstep(0.01, 0.10, fw);
	if (saum > 0.5 && nah > 0.0) {
		float h = hoehe(p, 1.0 - n);
		vec3 nw = normalize(vec3(h - hoehe(p + vec2(e, 0.0), 1.0 - n), e, h - hoehe(p + vec2(0.0, e), 1.0 - n)));
		nw = normalize(mix(vec3(0.0, 1.0, 0.0), nw, nah * (1.0 - 0.75 * n)));
		NORMAL = normalize((VIEW_MATRIX * vec4(nw, 0.0)).xyz);
	}
	float korn = mix(0.5, h2(floor(p * 420.0)), 1.0 - smoothstep(0.0012, 0.006, fw));
	vec3 c = farbe * (0.84 + 0.22 * vn(p * 0.35) + 0.10 * vn(p * 5.0)) * (0.86 + 0.28 * korn);
	float m = step(0.9965, h2(floor(p * 55.0) + 3.0)) * nah * saum;          // Muschelsplitter
	c = mix(c, vec3(0.78, 0.72, 0.64), m);
	ALBEDO = mix(c, nass * (0.9 + 0.2 * korn), max(n, 1.0 - saum) * 0.92);
	ROUGHNESS = mix(mix(0.96, 0.62, n), 0.16, glanz * 0.85); SPECULAR = mix(0.25, 0.6, glanz);
}
