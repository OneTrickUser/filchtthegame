// Gespenst: perlweiß und durchscheinend, innere Schichten bleiben unsichtbar (Tiefe wird vorab geschrieben), nach unten hin löst es sich auf.
shader_type spatial;
render_mode blend_mix, unshaded, depth_draw_always, cull_disabled, shadows_disabled;
uniform sampler2D t_alb : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D bild : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform vec3 ton : source_color = vec3(1.0);        // Eigenfarbe der Fläche, wird entfärbt
uniform bool haar = false;
uniform bool auge = false;                          // Iris aus der Lage im Auge statt aus der Textur
uniform float kante = 0.42;
uniform float da = 1.0;                              // 0 = ganz weg, 1 = da
uniform float hell = 1.0;
uniform float fuss = 0.0;                            // Höhe (Welt), ab der es nach unten ausläuft
varying vec3 wp;
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	vec4 t = texture(t_alb, UV);
	if (haar && t.a * 1.5 < 0.32) discard;
	float grau = dot(t.rgb * ton, vec3(0.3, 0.55, 0.15));
	if (auge) {      // wie eye.gdshader: durchsichtige Hornhaut weg, gesättigt = Iris, schwarz = Pupille
		if (t.a < 0.5) discard;
		float mx = max(t.r, max(t.g, t.b)), mn = min(t.r, min(t.g, t.b));
		grau = mix(mix(0.85, 0.22, smoothstep(0.55, 0.8, (mx - mn) / max(mx, 0.004))), 0.0, smoothstep(0.03, 0.004, mx));
	}
	float nv = clamp(abs(dot(normalize(NORMAL), VIEW)), 0.0, 1.0);
	float rand = pow(1.0 - nv, 2.2);
	float licht = 0.58 + 0.42 * clamp(normalize(NORMAL).y * 0.45 + nv * 0.75, 0.0, 1.0);
	float schlier = 0.5 + 0.5 * sin(wp.y * 7.0 - TIME * 0.8 + 2.0 * sin(wp.x * 5.0 + TIME * 0.5) + 1.5 * sin(wp.z * 6.0));
	vec3 perl = mix(vec3(0.20, 0.26, 0.32), vec3(0.80, 0.90, 0.98), clamp(pow(grau, 0.55) * 1.05, 0.0, 1.0));
	vec3 c = perl * licht * (0.52 + 0.08 * schlier) + vec3(0.55, 0.72, 0.88) * rand * (haar ? 0.08 : kante);
	float a = (haar ? 0.55 : 0.60 + 0.30 * rand) * da;
	a *= smoothstep(-0.02, 0.62, wp.y - fuss + 0.03 * sin(wp.x * 11.0 + TIME) + 0.03 * sin(wp.z * 13.0 - TIME * 1.2));
	vec3 hinten = textureLod(bild, clamp(SCREEN_UV - normalize(NORMAL).xy * 0.010, vec2(0.002), vec2(0.998)), 0.6).rgb;
	ALBEDO = mix(hinten, c * hell, a);
}
