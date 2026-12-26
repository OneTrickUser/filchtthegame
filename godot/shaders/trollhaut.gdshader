// Trollhaut: graugrün wie verwitterter Granit, speckige Kanten, Moos in den Falten
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D t_diff : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D t_nor : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D t_haut : filter_linear_mipmap_anisotropic;
uniform vec3 ton : source_color = vec3(0.45, 0.48, 0.4);
void fragment() {
	vec3 d = texture(t_diff, UV * 5.0).rgb; float l = dot(d, vec3(0.3, 0.6, 0.1)); vec3 h = texture(t_haut, UV).rgb * 2.0;
	float g = texture(t_diff, UV * 1.7 + 0.3).g; vec3 c = ton * (0.35 + 1.5 * l) * mix(vec3(1.0), h, 0.5); c = mix(c, c * vec3(0.72, 0.85, 0.5), smoothstep(0.35, 0.15, g) * 0.8);
	ALBEDO = c * mix(vec3(0.35, 0.36, 0.3), vec3(1.0), COLOR.r); NORMAL_MAP = texture(t_nor, UV * 5.0).rgb; NORMAL_MAP_DEPTH = 0.9; ROUGHNESS = 0.78 - 0.2 * l; SPECULAR = 0.4; AO = COLOR.r;
}
