// Kettengeflecht: versetzte Ringe aus der UV (Meter)
shader_type spatial;
render_mode cull_disabled;
float ring(vec2 p) {
	float h = 0.0;
	for (int k = 0; k < 2; k++) {
		vec2 q = p + vec2(0.5, 0.5) * float(k); vec2 f = fract(q) - 0.5;
		float d = abs(length(f) - 0.40); h = max(h, sqrt(max(0.0, 1.0 - (d * d) / 0.0144)) * (0.75 + 0.25 * sin(atan(f.y, f.x) + float(k) * 3.14159)));
	}
	return h;
}
void fragment() {
	vec2 p = UV / vec2(0.0095, 0.0085); float e = 0.05;
	float h = ring(p); vec2 g = vec2(ring(p + vec2(e, 0)) - h, ring(p + vec2(0, e)) - h) / e;
	float fade = clamp(1.0 - length(fwidth(p)) * 1.2, 0.0, 1.0);
	h = mix(0.5, h, fade); g *= fade;
	ALBEDO = vec3(0.42, 0.41, 0.40) * mix(0.06, 1.0, h); METALLIC = 0.95; ROUGHNESS = 0.42;
	AO = COLOR.g * mix(0.4, 1.0, h); AO_LIGHT_AFFECT = 0.6;
	vec3 n = normalize(NORMAL), t = normalize(dFdx(VERTEX)); vec3 dp1 = dFdx(VERTEX), dp2 = dFdy(VERTEX); vec2 du1 = dFdx(UV), du2 = dFdy(UV);
	vec3 T = dp1 * du2.y - dp2 * du1.y, B = dp2 * du1.x - dp1 * du2.x; float inv = max(dot(T, T), dot(B, B));
	if (inv > 0.0) { T *= inversesqrt(inv); B *= inversesqrt(inv); NORMAL = normalize(n - (T * g.x + B * g.y) * 0.35 * sign(du1.x * du2.y - du2.x * du1.y)); }
}
