shader_type sky;
// Nachthimmel: Verlauf, Sterne, Mond
uniform vec3 moon_dir = vec3(-0.45, 0.68, -0.58);
float hash(vec3 p) { return fract(sin(dot(p, vec3(12.9898, 78.233, 37.719))) * 43758.5453); }
void sky() {
	vec3 d = EYEDIR;
	float h = clamp(d.y, -1.0, 1.0);
	vec3 col = mix(vec3(0.035, 0.045, 0.075), vec3(0.008, 0.012, 0.03), smoothstep(0.0, 0.7, h));
	col += vec3(0.05, 0.045, 0.06) * exp(-abs(h) * 8.0);
	vec3 g = floor(d * 300.0);
	float s = hash(g);
	if (s > 0.997 && h > 0.05) { col += vec3(0.8, 0.85, 1.0) * (s - 0.997) * 300.0 * smoothstep(0.05, 0.3, h); }
	vec3 md = normalize(moon_dir);
	float m = dot(d, md);
	col += vec3(0.9, 0.92, 1.0) * smoothstep(0.9993, 0.9996, m) * 3.0;
	col += vec3(0.25, 0.3, 0.45) * pow(max(m, 0.0), 80.0) * 0.6;
	COLOR = col;
}
