// Dreckschicht über dem sauberen Boden (Wischparadies): „maske“ sagt, wo noch Schmutz liegt.
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back;
uniform sampler2D maske : filter_linear, repeat_disable;
uniform sampler2D dreck : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D dreck_n : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec2 mass = vec2(17.0, 27.0);
void fragment() {
	vec2 w = UV * mass;
	float m = texture(maske, UV).r;
	vec4 d = texture(dreck, w * 0.42);
	float k = dot(d.rgb, vec3(0.4));
	float a = smoothstep(0.30 - k * 0.5, 0.62 - k * 0.3, m);     // ausgefranster Rand
	ALBEDO = d.rgb * mix(vec3(0.52, 0.42, 0.30), vec3(0.36, 0.30, 0.22), texture(dreck, w * 0.09).r);
	NORMAL_MAP = texture(dreck_n, w * 0.42).rgb;
	NORMAL_MAP_DEPTH = 1.1;
	ROUGHNESS = mix(0.25, 0.9, a);                                // frisch gewischter Rand glänzt nass
	ALPHA = a;
}
