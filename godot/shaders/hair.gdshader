// Haarkarten: Normale zeigt immer vom Kopf weg (kein Umklappen auf der Rückseite), doppelter Haarglanz längs der Strähne
shader_type spatial;
render_mode cull_disabled, depth_prepass_alpha, diffuse_lambert_wrap;
uniform sampler2D t_hair : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec3 tint : source_color = vec3(1.0);
uniform float gloss = 0.35;
uniform float glanz_ton = 0.0;      // 1 = Glanz in Haarfarbe (dunkle Haare werden nicht grau)
varying vec3 nv; varying vec3 tv;
void vertex() { nv = (MODELVIEW_MATRIX * vec4(NORMAL, 0.0)).xyz; tv = (MODELVIEW_MATRIX * vec4(BINORMAL, 0.0)).xyz; }
void fragment() {
	vec4 t = texture(t_hair, UV);
	ALBEDO = t.rgb * tint * mix(0.55, 1.0, COLOR.r) * mix(0.8, 1.08, COLOR.g);
	ALPHA = clamp(t.a * 1.5, 0.0, 1.0); ALPHA_SCISSOR_THRESHOLD = 0.32; ALPHA_ANTIALIASING_EDGE = 0.25; ALPHA_TEXTURE_COORDINATE = UV * vec2(textureSize(t_hair, 0));
	NORMAL = normalize(nv); ROUGHNESS = 0.6; SPECULAR = 0.3; AO = COLOR.r; AO_LIGHT_AFFECT = 0.5; BACKLIGHT = t.rgb * tint * 0.25;
}
void light() {
	vec3 T = normalize(tv); vec3 H = normalize(LIGHT + VIEW);
	float nl = clamp((dot(NORMAL, LIGHT) + 0.35) / 1.35, 0.0, 1.0);
	DIFFUSE_LIGHT += nl * ATTENUATION * LIGHT_COLOR / PI;
	float th = dot(T, H); float s1 = pow(sqrt(max(0.0, 1.0 - th * th)), 70.0), th2 = dot(normalize(T + NORMAL * 0.18), H), s2 = pow(sqrt(max(0.0, 1.0 - th2 * th2)), 22.0);
	vec3 gc = mix(vec3(1.0), tint / max(0.05, max(tint.r, max(tint.g, tint.b))) * (0.35 + 0.65 * max(tint.r, max(tint.g, tint.b))), glanz_ton);
	SPECULAR_LIGHT += (s1 * 0.10 + s2 * 0.07 * (1.0 - glanz_ton * 0.8)) * gc * gloss * nl * ATTENUATION * LIGHT_COLOR;
}
