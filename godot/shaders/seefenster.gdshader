// Fenster im Kerker von Slytherin: trübes, grünes Seewasser mit wanderndem Licht und ab und zu einem Schatten.
shader_type spatial;
render_mode unshaded;
uniform float saat = 0.0;
float h(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5453); }
float n(vec2 p) { vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void fragment() {
	vec2 p = UV * vec2(1.5, 2.0) + saat;
	float t = TIME * 0.16;
	float k = abs(n(p * 3.0 + vec2(t, -t * 0.7)) - n(p * 3.4 + vec2(-t * 0.8, t))) ;
	float ader = pow(1.0 - clamp(k * 3.2, 0.0, 1.0), 5.0);
	float strahl = smoothstep(0.35, 0.8, n(vec2(p.x * 2.4 + p.y * 0.5 + t * 0.6, saat))) * (1.0 - UV.y);
	vec3 c = mix(vec3(0.004, 0.030, 0.026), vec3(0.020, 0.150, 0.110), 1.0 - UV.y);
	c += vec3(0.05, 0.22, 0.15) * strahl * 0.7 + vec3(0.10, 0.34, 0.24) * ader * 0.28 * (1.0 - UV.y * 0.6);
	vec2 f = vec2(fract(TIME * 0.021 + saat * 0.37) * 5.0 - 2.0, 0.55 + 0.12 * sin(TIME * 0.3 + saat));     // Schatten zieht vorbei
	vec2 q = (UV - f) * vec2(2.2, 7.0 + 2.0 * sin(UV.x * 9.0 + TIME));
	c *= 1.0 - 0.75 * smoothstep(1.0, 0.45, length(q));
	ALBEDO = c;
}
