// Überzug für durchflossene Rohre: feuchter Schimmer, der durch das Rohr wandert
shader_type spatial;
render_mode blend_add, unshaded, depth_draw_never, shadows_disabled;
uniform vec3 farbe : source_color = vec3(0.3, 0.6, 1.0);
varying vec3 p;
void vertex() { p = VERTEX; }
void fragment() {
	float nv = clamp(dot(normalize(NORMAL), VIEW), 0.0, 1.0);
	float s = 0.5 + 0.5 * sin((abs(p.x) + abs(p.y)) * 42.0 - TIME * 7.0);
	ALBEDO = farbe * (0.10 + 0.16 * pow(1.0 - nv, 2.0) + 0.24 * s * s * s);
	ALPHA = 0.9;
}
