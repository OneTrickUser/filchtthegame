// Katzenauge: bernsteinfarbene Iris, Schlitzpupille, leuchtet im Dunkeln leicht (Tapetum)
shader_type spatial;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
void fragment() {
	vec2 p = UV * 2.0 - 1.0; float r = length(p); float a = atan(p.y, p.x);
	float slit = smoothstep(0.02, -0.04, abs(p.x) - 0.17 * sqrt(max(0.0, 1.0 - p.y * p.y / 0.42)));
	float ray = h(vec2(floor(a * 40.0), 1.0)) * 0.3 + 0.7;
	vec3 iris = mix(vec3(0.62, 0.50, 0.10), vec3(0.78, 0.36, 0.05), smoothstep(0.2, 0.75, r)) * ray;
	iris *= mix(1.0, 0.25, smoothstep(0.66, 0.84, r));
	vec3 c = mix(iris, vec3(0.02, 0.015, 0.01), smoothstep(0.80, 0.90, r)); c = mix(c, vec3(0.003), slit);
	ALBEDO = c; ROUGHNESS = 0.06; SPECULAR = 0.6; CLEARCOAT = 1.0; CLEARCOAT_ROUGHNESS = 0.02;
	EMISSION = iris * (1.0 - slit) * (1.0 - smoothstep(0.7, 0.85, r)) * 0.22;
}
