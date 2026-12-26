// Zugefrorener See: dunkles Eis mit Rissen und Luftblasen, darüber verwehter Schnee
shader_type spatial;
uniform sampler2D schnee : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D schnee_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
varying vec3 wp;
float h2(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
vec2 h22(vec2 p) { return fract(sin(vec2(dot(p, vec2(127.1, 311.7)), dot(p, vec2(269.5, 183.3)))) * 43758.5453); }
float vn(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y); }
float riss(vec2 p) { vec2 i = floor(p), f = fract(p); float a = 9.0, b = 9.0; for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) { vec2 g = vec2(float(x), float(y)); float d = length(g + h22(i + g) - f); if (d < a) { b = a; a = d; } else if (d < b) b = d; } return b - a; }
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	vec2 p = wp.xz + vec2(vn(wp.xz * 0.6), vn(wp.zx * 0.6 + 7.0)) * 0.9; float w = length(fwidth(wp.xz));
	float r1 = 1.0 - smoothstep(0.0, 0.018 + w * 0.3, riss(p * 0.16)), r2 = 1.0 - smoothstep(0.0, 0.03 + w, riss(p * 0.7 + 3.0));
	float tr = vn(wp.xz * 0.09) * 0.55 + vn(wp.xz * 0.31) * 0.3 + vn(wp.xz * 1.3) * 0.15;
	vec3 eis = mix(vec3(0.02, 0.045, 0.06), vec3(0.08, 0.14, 0.17), tr); eis += r1 * vec3(0.22, 0.27, 0.3) + r2 * 0.07 * (1.0 - smoothstep(0.02, 0.2, w)); eis += step(0.985, vn(wp.xz * 9.0)) * 0.1;
	float s = smoothstep(0.50, 0.66, vn(wp.xz * vec2(0.055, 0.11)) * 0.5 + vn(wp.xz * vec2(0.21, 0.4)) * 0.3 + vn(wp.xz * vec2(1.1, 2.3)) * 0.2);
	vec3 sc = texture(schnee, wp.xz * 0.5).rgb * vec3(0.95, 0.98, 1.03); ALBEDO = mix(eis, sc, s); ROUGHNESS = mix(0.13 + 0.18 * tr + r1 * 0.3, 0.7, s); SPECULAR = 0.6;
	vec3 t = texture(schnee_n, wp.xz * 0.5).xyz * 2.0 - 1.0; vec3 n = normalize(vec3(t.x * 0.5 * s + (vn(wp.xz * 2.0) - 0.5) * 0.02, 1.0, -t.y * 0.5 * s + (vn(wp.zx * 2.0) - 0.5) * 0.02)); NORMAL = normalize((VIEW_MATRIX * vec4(n, 0.0)).xyz);
}
