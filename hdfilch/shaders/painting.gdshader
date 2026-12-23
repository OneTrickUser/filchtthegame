// Ölgemälde (prozedural): dunkle Landschaft / Porträt-Silhouette mit Firnis und Craquelé.
shader_type spatial;
uniform int kind = 0;
uniform vec3 c1 : source_color = vec3(0.25, 0.18, 0.1);
uniform vec3 c2 : source_color = vec3(0.06, 0.08, 0.06);
uniform vec3 c3 : source_color = vec3(0.6, 0.45, 0.3);
uniform vec2 size = vec2(1.3, 1.7);
float h(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5); }
float n(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3. - 2. * f);
	return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
float fbm(vec2 p) { float s = 0., a = .5; for (int i = 0; i < 5; i++) { s += a * n(p); p *= 2.1; a *= .5; } return s; }
void fragment() {
	vec2 q = (UV + vec2(size.x * 0.5, 0.0)) / size;     // 0..1
	vec3 col;
	if (kind == 0) {        // Porträt: dunkler Hintergrund, Figur
		col = mix(c2, c2 * 1.6, fbm(q * 4.0));
		vec2 hd = (q - vec2(0.5, 0.66)) * vec2(1.0, 0.8);
		float head = smoothstep(0.13, 0.11, length(hd));
		float body = smoothstep(0.02, 0.0, abs(q.x - 0.5) - (0.32 - q.y * 0.18)) * step(q.y, 0.55);
		col = mix(col, c1 * (0.7 + 0.5 * fbm(q * 9.0)), body);
		col = mix(col, c3 * (0.75 + 0.4 * fbm(q * 14.0)), head);
	} else if (kind == 1) { // Landschaft mit Burg
		float hor = 0.42 + 0.06 * fbm(vec2(q.x * 3.0, 1.0));
		col = mix(c3 * 0.9, c2 * 0.7, smoothstep(hor, hor + 0.4, q.y));
		col = mix(col, c1 * (0.6 + 0.4 * fbm(q * 6.0)), step(q.y, hor));
		float tw = step(abs(q.x - 0.62), 0.03) * step(q.y, hor + 0.25) + step(abs(q.x - 0.7), 0.05) * step(q.y, hor + 0.15);
		col = mix(col, c2 * 0.5, clamp(tw, 0.0, 1.0) * step(hor - 0.02, q.y));
	} else {                // Stillleben/Pferd: Farbflächen
		col = mix(c2, c1, smoothstep(0.3, 0.7, fbm(q * 3.0 + 2.0)));
		col = mix(col, c3, smoothstep(0.6, 0.62, fbm(q * 5.0)) * 0.6);
	}
	float crack = smoothstep(0.02, 0.0, abs(fbm(UV * 40.0) - 0.5));
	col *= 1.0 - crack * 0.25;
	col *= vec3(1.0, 0.92, 0.75);                       // vergilbter Firnis
	float vig = smoothstep(0.75, 0.3, length(q - 0.5));
	ALBEDO = col * (0.55 + 0.45 * vig);
	ROUGHNESS = 0.35 + 0.2 * fbm(UV * 20.0);
	SPECULAR = 0.45;
}
