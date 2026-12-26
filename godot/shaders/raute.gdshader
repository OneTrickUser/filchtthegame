// Narrenkostüm: Rauten in zwei Farben mit Goldnaht
shader_type spatial;
uniform sampler2D t_nor : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 c1 : source_color; uniform vec3 c2 : source_color; uniform float n = 2.2;
void fragment() {
	vec2 u = UV * n; vec2 r = vec2(u.x + u.y * 0.6, u.x - u.y * 0.6); vec2 f = abs(fract(r) - 0.5); float k = mod(floor(r.x) + floor(r.y), 2.0);
	vec3 c = mix(c1, c2, k); float e = smoothstep(0.47, 0.485, max(f.x, f.y)); c = mix(c, vec3(0.55, 0.38, 0.12), e);
	ALBEDO = c * mix(vec3(0.45), vec3(1.0), COLOR.r); NORMAL_MAP = texture(t_nor, UV * 3.0).rgb; ROUGHNESS = 0.7; SPECULAR = 0.3; RIM = 0.3; RIM_TINT = 0.7; AO = COLOR.r;
}
