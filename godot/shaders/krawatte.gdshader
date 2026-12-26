// Hauskrawatte: schräge Streifen, feiner Seidenglanz
shader_type spatial;
uniform vec3 c1 : source_color; uniform vec3 c2 : source_color;
void fragment() {
	float d = UV.x * 0.8 + UV.y; float w = fwidth(d) * 6.0 + 0.02; float t = fract(d * 6.0); float s = smoothstep(0.62 - w, 0.62 + w, t) * (1.0 - smoothstep(0.92 - w, 0.92 + w, t));
	vec3 c = mix(c1, c2 * 0.8, s); float r = sin((UV.x - UV.y) * 900.0); ALBEDO = c * (0.92 + 0.08 * r) * mix(vec3(0.5), vec3(1.0), COLOR.r); ROUGHNESS = 0.45; SPECULAR = 0.4; RIM = 0.3; RIM_TINT = 0.7; AO = COLOR.r;
}
