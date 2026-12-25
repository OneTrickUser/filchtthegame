// Getragener Stoff: Fotostoff + großflächige Flecken, abgewetzte Kanten (COLOR.g), Saumschmutz (COLOR.b), AO (COLOR.r), Flusen-Schimmer
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D t_diff : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D t_nor : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D t_arm : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 tint : source_color = vec3(0.3, 0.22, 0.16);
uniform vec3 worn : source_color = vec3(0.45, 0.36, 0.27);
uniform float tex_keep = 0.6;       // wie viel Struktur aus der Fotofarbe bleibt
uniform float uvs = 1.0;
uniform float nstr = 1.0;
uniform float rough = 0.95;
uniform float sheen = 0.25;
uniform float knit = 0.0;           // Strickmuster (Maschen) statt Gewebe
float h2(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vn(vec2 x) { vec2 i = floor(x), f = fract(x); f = f * f * (3.0 - 2.0 * f); return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y); }
float fb(vec2 p) { return vn(p) * 0.5 + vn(p * 2.3) * 0.28 + vn(p * 5.1) * 0.15 + vn(p * 11.0) * 0.07; }
float mesh_h(vec2 p) {              // V-Maschen
	vec2 c = vec2(fract(p.x) - 0.5, p.y); float s = abs(c.x); float v = fract(c.y - s * 1.1);
	return sin(v * PI) * (1.0 - smoothstep(0.36, 0.5, s)) * smoothstep(0.0, 0.08, s);
}
void fragment() {
	vec2 uv = UV * uvs;
	vec3 d = texture(t_diff, uv).rgb; vec3 arm = texture(t_arm, uv).rgb;
	float l = dot(d, vec3(0.3, 0.59, 0.11));
	float m1 = fb(UV * 1.7), m2 = fb(UV * 9.0 + 3.0);
	vec3 c = tint * mix(1.0, l / max(0.02, dot(textureLod(t_diff, uv, 8.0).rgb, vec3(0.3, 0.59, 0.11))), tex_keep);
	vec3 n = texture(t_nor, uv).rgb;
	if (knit > 0.0) {
		vec2 k = UV * vec2(22.0, 19.0); float e = 0.06; float fade = clamp(1.3 - length(fwidth(k)) * 1.6, 0.0, 1.0);
		float h = mesh_h(k); vec2 g = vec2(mesh_h(k + vec2(e, 0)) - h, mesh_h(k + vec2(0, e)) - h) / e * fade;
		n = normalize(vec3(-g * 0.22, 1.0)) * 0.5 + 0.5; c = tint * mix(0.75, mix(0.42, 1.15, h), fade) * (0.85 + 0.3 * l);
	}
	c *= 0.72 + 0.56 * m1;
	float w = clamp(COLOR.g * (0.35 + 1.0 * m2) + smoothstep(0.62, 0.8, m1 * 0.6 + m2 * 0.4) * 0.35, 0.0, 1.0);
	c = mix(c, worn * (0.7 + 0.6 * l), w * 0.55);
	c = mix(c, vec3(0.12, 0.085, 0.055), clamp(COLOR.b * (0.3 + 1.1 * m2), 0.0, 0.85));
	c *= mix(vec3(0.45, 0.42, 0.42), vec3(1.0), COLOR.r);
	ALBEDO = c;
	NORMAL_MAP = n; NORMAL_MAP_DEPTH = nstr;
	ROUGHNESS = clamp(rough * mix(0.85, 1.0, arm.g) + COLOR.b * 0.05, 0.05, 1.0); SPECULAR = 0.25;
	AO = COLOR.r * mix(1.0, arm.r, 0.6); AO_LIGHT_AFFECT = 0.35;
	RIM = sheen; RIM_TINT = 0.7;
}
