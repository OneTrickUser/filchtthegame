// Getragener Plattenstahl: Dellen, Kratzer, Fingerflecken, blanke Kanten (COLOR.r), Schmutz in Fugen (COLOR.g = AO), Messing (COLOR.b)
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;
uniform vec3 steel : source_color = vec3(0.60, 0.60, 0.62);
uniform vec3 brass : source_color = vec3(0.78, 0.55, 0.26);
varying vec3 op; varying vec3 on;
float h3(vec3 p) { p = fract(p * 0.3183099 + 0.1); p *= 17.0; return fract(p.x * p.y * p.z * (p.x + p.y + p.z)); }
float vn(vec3 x) { vec3 i = floor(x), f = fract(x); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(h3(i), h3(i + vec3(1,0,0)), f.x), mix(h3(i + vec3(0,1,0)), h3(i + vec3(1,1,0)), f.x), f.y),
		mix(mix(h3(i + vec3(0,0,1)), h3(i + vec3(1,0,1)), f.x), mix(h3(i + vec3(0,1,1)), h3(i + vec3(1,1,1)), f.x), f.y), f.z); }
float fb(vec3 p) { return vn(p) * 0.5 + vn(p * 2.1) * 0.27 + vn(p * 4.3) * 0.15 + vn(p * 8.7) * 0.08; }
float scratch(vec3 p) {
	float s = 0.0;
	for (int k = 0; k < 3; k++) {
		float a = float(k) * 1.1 + 0.4; vec2 q = vec2(p.x + p.z * 0.8, p.y); q = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * q;
		float n = vn(vec3(q.x * 420.0, q.y * 14.0, float(k) * 9.0));
		s = max(s, smoothstep(0.86, 0.95, n) * smoothstep(0.5, 0.75, vn(vec3(q * 11.0, float(k)))));
	}
	return s;
}
float height(vec3 p) { return fb(p * 16.0) * 0.0016 + fb(p * 70.0) * 0.00022; }
void vertex() { op = VERTEX; on = NORMAL; }
void fragment() {
	float ao = COLOR.g, edge = COLOR.r, br = COLOR.b;
	float n1 = fb(op * 9.0), n2 = fb(op * 38.0 + 4.0);
	float dirt = clamp(smoothstep(0.75, 0.15, ao) * (0.55 + 0.9 * n2) + smoothstep(0.58, 0.8, n1) * 0.35, 0.0, 1.0) * (1.0 - edge * 0.6);
	float sc = scratch(op);
	float wear = clamp(edge * (0.5 + 0.9 * n2) + sc * 0.5, 0.0, 1.0);
	vec3 base = mix(steel, brass, br);
	vec3 c = base * (0.62 + 0.35 * n1);
	c = mix(c, base * 1.25, wear * 0.7);
	c = mix(c, mix(vec3(0.075, 0.055, 0.04), vec3(0.16, 0.075, 0.035), n2), dirt * 0.8);
	ALBEDO = c;
	METALLIC = mix(1.0, 0.25, dirt * 0.8);
	ROUGHNESS = clamp(mix(0.30 + 0.22 * n1 + 0.10 * n2, 0.2, wear * 0.6) + dirt * 0.4, 0.14, 0.95);
	AO = ao; AO_LIGHT_AFFECT = 0.45;
	// Dellen: Normale aus Höhenfeld im Objektraum
	float e = 0.0012; float h = height(op);
	vec3 g = vec3(height(op + vec3(e,0,0)) - h, height(op + vec3(0,e,0)) - h, height(op + vec3(0,0,e)) - h) / e;
	vec3 nn = normalize(on); g -= nn * dot(g, nn);
	vec3 vnv = normalize((VIEW_MATRIX * MODEL_MATRIX * vec4(normalize(nn - g * 0.9), 0.0)).xyz);
	NORMAL = FRONT_FACING ? vnv : -vnv;
}
