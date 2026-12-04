// Umhang einer sitzenden Figur: alles unterhalb der Sitzfläche (Weltkoordinate clip_y) wird weggeschnitten
shader_type spatial;
render_mode cull_disabled;

uniform vec4 albedo : source_color = vec4(1.0);
uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_enable;
uniform bool use_tex = false;
uniform bool use_vcol = false;
uniform float rough = 0.8;
uniform float metal = 0.0;
uniform vec3 uv_scale = vec3(1.0);
uniform vec3 uv_offset = vec3(0.0);
uniform float clip_y = -100000.0;
varying float wy;

void vertex() {
	UV = UV * uv_scale.xy + uv_offset.xy;
	wy = (MODEL_MATRIX * vec4(VERTEX, 1.0)).y;
}

void fragment() {
	if (wy < clip_y) discard;
	vec4 c = albedo;
	if (use_tex) c *= texture(tex, UV);
	if (use_vcol) c *= COLOR;
	ALBEDO = FRONT_FACING ? c.rgb : c.rgb * 0.3;
	ROUGHNESS = rough;
	METALLIC = metal;
}
