// Fischhaut: UV.x läuft vom Rücken (0) über den Bauch (0,5) zurück, UV.y vom Maul zum Schwanz
shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform vec3 ruecken : source_color = vec3(0.10, 0.14, 0.10);
uniform vec3 seite : source_color = vec3(0.55, 0.58, 0.55);
uniform vec3 bauch : source_color = vec3(0.82, 0.80, 0.72);
uniform float flecken = 0.0;
uniform vec2 schuppen = vec2(46.0, 40.0);
uniform float metall = 0.35;
float h(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5453); }
float n(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void fragment() {
	float r = 0.5 - 0.5 * cos(UV.x * 6.28318); // 0 Rücken … 1 Bauch
	float q = n(UV * vec2(24.0, 18.0)); r += (q - 0.5) * 0.10;
	vec3 c = mix(ruecken, seite, smoothstep(0.10, 0.42, r)); c = mix(c, bauch, smoothstep(0.62, 0.90, r));
	float s = abs(fract(UV.x) - 0.5) * 2.0;
	float fl = smoothstep(0.56, 0.68, n(vec2(s * 16.0, UV.y * 26.0))) * (1.0 - smoothstep(0.55, 0.8, r)); c = mix(c, vec3(0.60, 0.58, 0.32), fl * flecken);
	vec2 g = UV * schuppen; float reihe = floor(g.y); g.x += mod(reihe, 2.0) * 0.5; vec2 f = fract(g) - vec2(0.5, 0.0); float d = length(f * vec2(1.1, 0.95));
	float kopf = smoothstep(0.20, 0.24, UV.y); float nah = clamp(1.2 - fwidth(UV.y * schuppen.y) * 1.6, 0.0, 1.0) * kopf;
	float kante = smoothstep(0.10, 0.0, abs(d - 0.52)); c *= mix(1.0, 0.80 + 0.32 * smoothstep(0.55, 0.0, d) - 0.25 * kante, nah);
	ALBEDO = c; METALLIC = metall * (1.0 - r * 0.4); ROUGHNESS = 0.26 + 0.12 * q; SPECULAR = 0.7; CLEARCOAT = 0.7; CLEARCOAT_ROUGHNESS = 0.08;
}
