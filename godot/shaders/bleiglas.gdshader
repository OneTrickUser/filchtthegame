// Bleiverglaste Fenster: Rautenscheiben mit Bleistegen; warm = Licht dahinter (jede Scheibe etwas anders), sonst dunkel mit Himmelsglanz
shader_type spatial;
uniform float warm = 1.0;
uniform float energie = 2.0;
uniform vec3 licht : source_color = vec3(1.0, 0.66, 0.32);
uniform float raute = 0.24;
varying vec3 wo;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
void vertex() { wo = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz; }
void fragment() {
	vec2 q = vec2(UV.x + UV.y * 0.62, UV.x - UV.y * 0.62) / raute; vec2 z = floor(q), f = abs(fract(q) - 0.5);
	float w = max(fwidth(q.x), fwidth(q.y)); float blei = smoothstep(0.5 - 0.055 - w, 0.5 - 0.04 + w * 0.5, max(f.x, f.y)) * (1.0 - smoothstep(0.35, 1.2, w));
	float r = h(z + 3.7), r2 = h(z + 11.3);
	vec3 c = mix(licht, licht * vec3(1.05, 0.78, 0.5), r) * (0.45 + 0.75 * r2); c = mix(c, c * vec3(0.6, 1.0, 0.75), step(0.93, r)); c = mix(c, licht * 0.72, smoothstep(0.3, 1.2, w));
	float dunst = 0.75 + 0.35 * sin(UV.y * 1.7 + 0.6);
	ALBEDO = mix(vec3(0.02, 0.025, 0.035), vec3(0.01), blei); ROUGHNESS = mix(0.08 + 0.12 * r, 0.7, blei); SPECULAR = 0.7;
	vec2 k = (vec2(r, r2) - 0.5) * 0.09; NORMAL = normalize(NORMAL + (VIEW_MATRIX * vec4(k.x, k.y, 0.0, 0.0)).xyz);
	EMISSION = (c * energie * warm * dunst + vec3(0.012, 0.018, 0.035) * (1.0 - warm)) * (1.0 - blei * 0.93);
}
