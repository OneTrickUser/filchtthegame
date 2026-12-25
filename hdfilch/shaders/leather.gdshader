// Altes Leder: Narbung, Knickfalten, abgestoßene helle Kanten (COLOR.g), Schmutz (COLOR.r = AO)
shader_type spatial;
render_mode specular_schlick_ggx;
uniform sampler2D t_nor : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 tint : source_color = vec3(0.11, 0.065, 0.04);
uniform vec3 worn : source_color = vec3(0.42, 0.27, 0.16);
uniform float gloss = 0.5;
float h2(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vn(vec2 x) { vec2 i = floor(x), f = fract(x); f = f * f * (3.0 - 2.0 * f); return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y); }
float fb(vec2 p) { return vn(p) * 0.5 + vn(p * 2.3) * 0.28 + vn(p * 5.1) * 0.15 + vn(p * 11.0) * 0.07; }
void fragment() {
	float m1 = fb(UV * 3.0), m2 = fb(UV * 21.0);
	float w = clamp(COLOR.g * (0.3 + 1.2 * m2) + smoothstep(0.62, 0.78, m2 * 0.5 + m1 * 0.5) * 0.4, 0.0, 1.0);
	vec3 c = tint * (0.6 + 0.8 * m1);
	c = mix(c, worn * (0.6 + 0.6 * m2), w * 0.6) * mix(0.35, 1.0, COLOR.r);
	ALBEDO = c; ROUGHNESS = clamp(mix(0.75, 0.38, gloss) + 0.25 * (m1 - 0.4) + w * 0.18, 0.2, 1.0);
	NORMAL_MAP = texture(t_nor, UV * 1.6).rgb; NORMAL_MAP_DEPTH = 1.1; AO = COLOR.r; AO_LIGHT_AFFECT = 0.4;
}
