// Unter dem Tarnumhang: man sieht durch die Figur hindurch, das Bild dahinter ist nur leicht verbogen,
// am Umriss schimmert der Stoff. Jede Schicht zeigt denselben Hintergrund – so scheinen keine inneren Teile durch.
shader_type spatial;
render_mode unshaded, depth_draw_always, cull_back, shadows_disabled;
uniform sampler2D bild : hint_screen_texture, repeat_disable, filter_linear_mipmap;
uniform sampler2D t_hair : source_color, filter_linear_mipmap, repeat_disable;
uniform bool haar = false;         // Haarkarten: Strähnen aus der Textur ausschneiden
uniform float staerke = 1.0;       // 1 = gerade übergeworfen, 0 = fast weg
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	if (haar && textureLod(t_hair, UV, 0.0).a * 1.5 < 0.32) discard;
	vec3 n = normalize(NORMAL);
	float rand = pow(1.0 - clamp(abs(dot(n, VIEW)), 0.0, 1.0), 2.6);
	vec2 falte = vec2(sin(wp.y * 9.0 + TIME * 1.3 + sin(wp.x * 7.0)), cos(wp.x * 8.0 + wp.z * 8.0 - TIME * 0.9));
	vec2 uv = SCREEN_UV - n.xy * (0.012 + 0.018 * rand) + falte * 0.0025;
	vec3 c = textureLod(bild, clamp(uv, vec2(0.002), vec2(0.998)), 0.8).rgb;
	float faden = smoothstep(0.965, 1.0, sin(wp.y * 34.0 + 3.0 * sin(wp.x * 6.0 + TIME * 0.7) + 2.0 * sin(wp.z * 7.0)));
	vec3 silber = vec3(0.50, 0.60, 0.78);
	if (haar) rand *= 0.35;
	ALBEDO = c * (1.0 - 0.10 * staerke) + silber * (rand * 0.55 + faden * 0.05 + 0.012) * staerke;
}
