// Bleiglas: Rauten aus Blei, Scheiben leicht ungleichmäßig. UV in Metern (aus dem Blender-Profil).
// warm > 0: von innen beleuchtet (Kerzenschein); sonst dunkles, durchscheinendes Mondglas.
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, shadows_disabled;
uniform float warm = 1.0;
uniform vec3 glow : source_color = vec3(1.0, 0.62, 0.28);
uniform float glow_energy = 3.0;
uniform vec3 glass : source_color = vec3(0.12, 0.16, 0.22);
uniform float alpha_glass = 0.25;
uniform float cell = 0.16;
uniform float flicker_seed = 0.0;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

void fragment() {
	vec2 uv = UV;
	vec2 r = vec2(uv.x + uv.y, uv.y - uv.x) / cell;        // Rauten
	vec2 f = fract(r);
	vec2 id = floor(r);
	float edge = min(min(f.x, 1.0 - f.x), min(f.y, 1.0 - f.y));
	float lead = 1.0 - smoothstep(0.035, 0.07, edge);
	float pane = hash(id);
	float t = TIME * 3.0 + flicker_seed * 17.0;
	float fl = 0.85 + 0.1 * sin(t) * sin(t * 1.7 + 1.3) + 0.05 * sin(t * 4.3);
	vec3 c = mix(glass, glass * 1.6, pane * 0.5);
	vec3 e = glow * glow_energy * warm * (0.7 + 0.5 * pane) * fl * (1.0 - smoothstep(0.0, 0.25, edge * 0.0));
	ALBEDO = mix(c, vec3(0.05), lead);
	EMISSION = e * (1.0 - lead);
	ROUGHNESS = mix(0.06, 0.7, lead);
	METALLIC = lead * 0.6;
	SPECULAR = 0.6;
	ALPHA = mix(mix(alpha_glass, 1.0, warm), 1.0, lead);
}
