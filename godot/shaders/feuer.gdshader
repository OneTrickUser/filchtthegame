// Flammenfetzen für Partikel: Rauschen frisst den Rand auf, heißer Kern gelb, außen orange bis dunkelrot.
// Normale Mischung statt additiv: die Farbe bleibt orange, egal wie viele Partikel übereinander liegen.
// NICHT blend_premul_alpha: Godot 4.4.1 stürzt damit in Forward+ ab (Shader-Variante MODE_SEPARATE_SPECULAR).
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, shadows_disabled;
uniform sampler2D rausch : repeat_enable, filter_linear_mipmap;
uniform vec3 tief = vec3(0.42, 0.03, 0.004);
uniform vec3 mitte = vec3(1.0, 0.20, 0.018);
uniform vec3 hell = vec3(1.0, 0.62, 0.13);
uniform float staerke = 1.0;
varying float leben;
varying vec2 saat;
void vertex() {
	leben = clamp(INSTANCE_CUSTOM.y / max(INSTANCE_CUSTOM.w, 0.001), 0.0, 1.0);
	saat = vec2(float(INSTANCE_ID % 17) * 0.317, float(INSTANCE_ID % 11) * 0.531);
	float s = length(MODEL_MATRIX[0].xyz);
	float a = INSTANCE_CUSTOM.x;
	mat4 w = mat4(normalize(INV_VIEW_MATRIX[0]), normalize(INV_VIEW_MATRIX[1]), normalize(INV_VIEW_MATRIX[2]), MODEL_MATRIX[3]);
	w = w * mat4(vec4(cos(a), -sin(a), 0.0, 0.0), vec4(sin(a), cos(a), 0.0, 0.0), vec4(0.0, 0.0, 1.0, 0.0), vec4(0.0, 0.0, 0.0, 1.0));
	w = w * mat4(vec4(s, 0.0, 0.0, 0.0), vec4(0.0, s, 0.0, 0.0), vec4(0.0, 0.0, s, 0.0), vec4(0.0, 0.0, 0.0, 1.0));
	MODELVIEW_MATRIX = VIEW_MATRIX * w;
}
void fragment() {
	float r = length(UV - 0.5) * 2.0;
	float n = texture(rausch, UV * 0.55 + saat + vec2(0.0, TIME * 0.35)).r * 0.65 + texture(rausch, UV * 1.3 - saat).r * 0.35;
	float d = (1.0 - r) * 1.35 - (n - 0.2) * (0.75 + leben * 0.9) - leben * 0.18;
	float a = smoothstep(0.0, 0.32, d) * smoothstep(1.0, 0.75, r) * smoothstep(0.0, 0.08, leben) * (1.0 - smoothstep(0.72, 1.0, leben));
	float heiss = clamp(d * 1.25 * (1.15 - leben), 0.0, 1.0);
	vec3 c = mix(tief, mitte, smoothstep(0.05, 0.45, heiss));
	c = mix(c, hell, smoothstep(0.45, 0.95, heiss));
	ALBEDO = c * mix(1.75, 0.8, leben) * staerke;
	ALPHA = a * mix(0.55, 0.4, leben);
}
