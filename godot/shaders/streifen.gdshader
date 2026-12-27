// Gestreifter Stoff (Liegestuhl, Handtuch, Markise): Streifen quer zur Bahn (UV.y), Gewebe als feines Korn
shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform vec3 a : source_color = vec3(0.7, 0.68, 0.6);
uniform vec3 b : source_color = vec3(0.12, 0.25, 0.42);
uniform float zahl = 6.0;
uniform float breite = 0.5;        // Anteil der Farbe b
uniform float kante = 0.0;         // Zierstreifen an den Enden (UV.x), Anteil
uniform float faden = 180.0;
float h2(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
void fragment() {
	float w = fwidth(UV.y * zahl) + 0.001; float s = fract(UV.y * zahl);
	float m = smoothstep(0.5 - breite * 0.5 - w, 0.5 - breite * 0.5 + w, s) * (1.0 - smoothstep(0.5 + breite * 0.5 - w, 0.5 + breite * 0.5 + w, s));
	if (kante > 0.0) { float e = min(UV.x, 1.0 - UV.x); m = max(step(e, kante * 2.4) * step(kante, e), m * step(kante * 3.0, e)); }
	vec2 g = UV * vec2(faden * 2.0, faden); float fein = clamp(1.0 - fwidth(g.x) * 0.7, 0.0, 1.0);
	float k = mix(1.0, 0.82 + 0.26 * abs(sin(g.x * 3.14159)) * abs(sin(g.y * 3.14159)) + 0.10 * h2(floor(g)), fein);
	ALBEDO = mix(a, b, m) * k; ROUGHNESS = 0.95; SPECULAR = 0.15; BACKLIGHT = ALBEDO * 0.35;
	if (!FRONT_FACING) NORMAL = -NORMAL;
}
